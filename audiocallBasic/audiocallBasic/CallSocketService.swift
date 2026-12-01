//
//  CallSocketService.swift
//  audiocallBasic
//
//  Created by Meghana IOS on 30/11/26.
//



import Foundation
import Combine
import SocketIO
import WebRTC

final class CallSocketService: ObservableObject {

    private let socket: SocketIOClient

    init(socket: SocketIOClient) {
        self.socket = socket
    }

    func connect(userId: String) {
        socket.connect()
        socket.emit("user:connect", ["userId": userId])
    }

    func disconnect() {
        socket.disconnect()
    }

    func startCall(to: String, offer: RTCSessionDescription) {
        socket.emit("call:start", [
            "to": to,
            "offer": [
                "type": "offer",
                "sdp": offer.sdp
            ]
        ])
    }

    func answerCall(to: String, answer: RTCSessionDescription) {
        socket.emit("call:answer", [
            "to": to,
            "answer": [
                "type": "answer",
                "sdp": answer.sdp
            ]
        ])
    }

    func rejectCall(to: String) {
        socket.emit("call:reject", ["to": to])
    }

    func sendICE(to: String, candidate: RTCIceCandidate) {
        socket.emit("call:ice-candidate", [
            "to": to,
            "candidate": [
                "candidate": candidate.sdp,
                "sdpMLineIndex": candidate.sdpMLineIndex,
                "sdpMid": candidate.sdpMid ?? ""
            ]
        ])
    }

    func endCall(to: String) {
        socket.emit("call:end", ["to": to])
    }

    func on(
        _ event: String,
        handler: @escaping ([Any]) -> Void
    ) {
        socket.on(event) { data, _ in
            handler(data)
        }
    }
}
