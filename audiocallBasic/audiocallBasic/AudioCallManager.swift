//
//  AudioCallManager.swift
//  audiocallBasic
//
//  Created by Meghana IOS on 30/11/26.
//


import Foundation
import Combine
import WebRTC
import AVFoundation

final class AudioCallManager: NSObject, ObservableObject {

    @Published var callStatus = "Idle"
    @Published var isMuted = false
    @Published var isIncomingCall = false
    @Published var callerName = ""
    @Published var errorMessage = ""

    private let factory: RTCPeerConnectionFactory
    private let socketService: CallSocketService

    private var peerConnection: RTCPeerConnection?
    private var audioTrack: RTCAudioTrack?

    private var remoteUserId = ""
    private var pendingCandidates: [RTCIceCandidate] = []
    private var hasRemoteDescription = false

    init(socketService: CallSocketService) {
        self.socketService = socketService

        RTCInitializeSSL()
        factory = RTCPeerConnectionFactory()

        super.init()

        setupListeners()
    }

    // MARK: PEER CONNECTION

    private func createPeerConnection() {

        let configuration = RTCConfiguration()

        configuration.iceServers = [
            RTCIceServer(
                urlStrings: ["stun:stun.l.google.com:19302"]
            )
        ]

        let constraints = RTCMediaConstraints(
            mandatoryConstraints: nil,
            optionalConstraints: nil
        )

        peerConnection = factory.peerConnection(
            with: configuration,
            constraints: constraints,
            delegate: self
        )

        let audioSource = factory.audioSource(
            with: RTCMediaConstraints(
                mandatoryConstraints: nil,
                optionalConstraints: nil
            )
        )

        audioTrack = factory.audioTrack(
            with: audioSource,
            trackId: "audio0"
        )

        if let audioTrack {
            peerConnection?.add(
                audioTrack,
                streamIds: ["audioStream"]
            )
        }

        configureAudioSession()
    }

    // MARK: SESSION DESCRIPTION CONVERSION

    private func createSessionDescription(
        from data: [String: Any]
    ) -> RTCSessionDescription? {

        guard let sdp = data["sdp"] as? String,
              let typeString = data["type"] as? String else {
            print("Invalid SDP data")
            return nil
        }

        let type: RTCSdpType

        switch typeString {
        case "offer":
            type = .offer

        case "answer":
            type = .answer

        default:
            print("Invalid SDP type")
            return nil
        }

        return RTCSessionDescription(
            type: type,
            sdp: sdp
        )
    }

    // MARK: AUDIO SESSION

    private func configureAudioSession() {

        let session = AVAudioSession.sharedInstance()

        do {
            try session.setCategory(
                .playAndRecord,
                mode: .voiceChat,
                options: [
                    .allowBluetooth,
                    .defaultToSpeaker
                ]
            )

            try session.setActive(true)

            print("Audio session configured")

        } catch {
            print("Audio session error:", error)
        }
    }

    // MARK: START CALL

    func startCall(to userId: String) {

        guard !userId.isEmpty else {
            errorMessage = "Enter receiver ID"
            return
        }

        remoteUserId = userId
        pendingCandidates.removeAll()
        hasRemoteDescription = false

        createPeerConnection()

        let constraints = RTCMediaConstraints(
            mandatoryConstraints: [
                "OfferToReceiveAudio": "true"
            ],
            optionalConstraints: nil
        )

        peerConnection?.offer(
            for: constraints
        ) { [weak self] offer, error in

            guard let self,
                  let offer,
                  error == nil else {

                print("Offer creation failed:", error as Any)
                return
            }

            self.peerConnection?.setLocalDescription(offer) {
                error in

                guard error == nil else {
                    print("Local offer error:", error as Any)
                    return
                }

                // FIX 1: Pass RTCSessionDescription directly

                self.socketService.startCall(
                    to: userId,
                    offer: offer
                )

                DispatchQueue.main.async {
                    self.callStatus = "Calling..."
                }
            }
        }
    }

    // MARK: INCOMING CALL

    private func receiveCall(
        from userId: String,
        name: String,
        offer: [String: Any]
    ) {

        remoteUserId = userId
        callerName = name

        pendingCandidates.removeAll()
        hasRemoteDescription = false

        createPeerConnection()

        guard let remoteOffer = createSessionDescription(
            from: offer
        ) else {
            print("Invalid incoming offer")
            return
        }

        peerConnection?.setRemoteDescription(remoteOffer) {
            [weak self] error in

            guard let self else { return }

            if let error {
                print("Remote offer error:", error)
                return
            }

            self.hasRemoteDescription = true
            self.addPendingCandidates()

            DispatchQueue.main.async {
                self.isIncomingCall = true
                self.callStatus = "Incoming Call"
            }

            print("Remote offer set successfully")
        }
    }

    // MARK: ACCEPT CALL

    func acceptCall() {

        let constraints = RTCMediaConstraints(
            mandatoryConstraints: [
                "OfferToReceiveAudio": "true"
            ],
            optionalConstraints: nil
        )

        peerConnection?.answer(
            for: constraints
        ) { [weak self] answer, error in

            guard let self,
                  let answer,
                  error == nil else {

                print("Answer creation failed:", error as Any)
                return
            }

            self.peerConnection?.setLocalDescription(answer) {
                error in

                guard error == nil else {
                    print("Local answer error:", error as Any)
                    return
                }

                // FIX 2: Pass RTCSessionDescription directly

                self.socketService.answerCall(
                    to: self.remoteUserId,
                    answer: answer
                )

                DispatchQueue.main.async {
                    self.isIncomingCall = false
                    self.callStatus = "Connecting..."
                }
            }
        }
    }

    // MARK: RECEIVE ANSWER

    private func receiveAnswer(_ data: [String: Any]) {

        guard let answer = createSessionDescription(
            from: data
        ) else {
            print("Invalid incoming answer")
            return
        }

        peerConnection?.setRemoteDescription(answer) {
            [weak self] error in

            guard let self else { return }

            if let error {
                print("Remote answer error:", error)
                return
            }

            self.hasRemoteDescription = true
            self.addPendingCandidates()

            DispatchQueue.main.async {
                self.callStatus = "Connecting..."
            }

            print("Remote answer set successfully")
        }
    }

    // MARK: ICE CANDIDATES

    private func receiveICE(_ data: [String: Any]) {

        guard let sdp = data["candidate"] as? String,
              let index = data["sdpMLineIndex"] as? Int else {

            print("Invalid ICE candidate")
            return
        }

        let candidate = RTCIceCandidate(
            sdp: sdp,
            sdpMLineIndex: Int32(index),
            sdpMid: data["sdpMid"] as? String
        )

        if hasRemoteDescription {
            peerConnection?.add(candidate)
        } else {
            pendingCandidates.append(candidate)
        }
    }

    private func addPendingCandidates() {

        for candidate in pendingCandidates {
            peerConnection?.add(candidate)
        }

        pendingCandidates.removeAll()
    }

    // MARK: MUTE

    func toggleMute() {

        isMuted.toggle()

        audioTrack?.isEnabled = !isMuted

        print("Microphone muted:", isMuted)
    }

    // MARK: REJECT CALL

    func rejectCall() {

        socketService.rejectCall(to: remoteUserId)

        endLocalCall()
    }

    // MARK: END CALL

    func endCall() {

        if !remoteUserId.isEmpty {
            socketService.endCall(to: remoteUserId)
        }

        endLocalCall()
    }

    func endLocalCall() {

        peerConnection?.close()
        peerConnection = nil
        audioTrack = nil

        pendingCandidates.removeAll()
        hasRemoteDescription = false
        remoteUserId = ""

        try? AVAudioSession.sharedInstance().setActive(false)

        DispatchQueue.main.async {
            self.callStatus = "Call Ended"
            self.isIncomingCall = false
            self.isMuted = false
        }
    }

    // MARK: SOCKET LISTENERS

    private func setupListeners() {

        socketService.on("call:incoming") { [weak self] data in

            guard let self,
                  let info = data.first as? [String: Any],
                  let from = info["from"] as? String,
                  let offer = info["offer"] as? [String: Any] else {
                return
            }

            let name = info["name"] as? String ?? from

            self.receiveCall(
                from: from,
                name: name,
                offer: offer
            )
        }

        socketService.on("call:answered") { [weak self] data in

            guard let self,
                  let info = data.first as? [String: Any],
                  let answer = info["answer"] as? [String: Any] else {
                return
            }

            self.receiveAnswer(answer)
        }

        socketService.on("call:ice-candidate") { [weak self] data in

            guard let self,
                  let info = data.first as? [String: Any],
                  let candidate = info["candidate"] as? [String: Any] else {
                return
            }

            self.receiveICE(candidate)
        }

        socketService.on("call:rejected") { [weak self] _ in

            DispatchQueue.main.async {
                self?.endLocalCall()
            }
        }

        socketService.on("call:ended") { [weak self] _ in

            DispatchQueue.main.async {
                self?.endLocalCall()
            }
        }

        socketService.on("call:failed") { [weak self] data in

            guard let info = data.first as? [String: Any],
                  let reason = info["reason"] as? String else {
                return
            }

            DispatchQueue.main.async {
                self?.endLocalCall()
                self?.callStatus = reason
            }
        }
    }
}

// MARK: WEBRTC DELEGATE

extension AudioCallManager: RTCPeerConnectionDelegate {

    func peerConnection(
        _ peerConnection: RTCPeerConnection,
        didGenerate candidate: RTCIceCandidate
    ) {

        // FIX 3: Pass RTCIceCandidate directly

        socketService.sendICE(
            to: remoteUserId,
            candidate: candidate
        )

        print("ICE candidate generated")
    }

    func peerConnection(
        _ peerConnection: RTCPeerConnection,
        didChange stateChanged: RTCSignalingState
    ) {}

    func peerConnection(
        _ peerConnection: RTCPeerConnection,
        didAdd stream: RTCMediaStream
    ) {}

    func peerConnection(
        _ peerConnection: RTCPeerConnection,
        didRemove stream: RTCMediaStream
    ) {}

    func peerConnectionShouldNegotiate(
        _ peerConnection: RTCPeerConnection
    ) {}

    func peerConnection(
        _ peerConnection: RTCPeerConnection,
        didChange newState: RTCIceConnectionState
    ) {

        DispatchQueue.main.async {

            switch newState {

            case .connected, .completed:
                self.callStatus = "Connected"

            case .disconnected:
                self.callStatus = "Disconnected"

            case .failed:
                self.callStatus = "Connection Failed"

            case .closed:
                self.callStatus = "Call Ended"

            default:
                self.callStatus = "Connecting..."
            }
        }
    }

    func peerConnection(
        _ peerConnection: RTCPeerConnection,
        didChange newState: RTCIceGatheringState
    ) {}

    func peerConnection(
        _ peerConnection: RTCPeerConnection,
        didRemove candidates: [RTCIceCandidate]
    ) {}

    func peerConnection(
        _ peerConnection: RTCPeerConnection,
        didOpen dataChannel: RTCDataChannel
    ) {}
}
