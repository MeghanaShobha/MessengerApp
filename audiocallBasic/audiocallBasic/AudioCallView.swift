//
//  AudioCallView.swift
//  audiocallBasic
//
//  Created by Meghana IOS on 30/11/26.
//


import SwiftUI

struct AudioCallView: View {

    @StateObject private var callManager: AudioCallManager

    @State private var receiverId = ""

    init(socketService: CallSocketService) {
        _callManager = StateObject(
            wrappedValue: AudioCallManager(
                socketService: socketService
            )
        )
    }

    var body: some View {

        VStack(spacing: 30) {

            Text("Audio Call")
                .font(.largeTitle)
                .bold()

            Spacer()

            if callManager.isIncomingCall {

                incomingCallView

            } else {

                callControlsView
            }

            Spacer()

            Text(callManager.callStatus)
                .font(.headline)
                .foregroundColor(.secondary)
        }
        .padding()
    }

    // MARK: INCOMING CALL VIEW

    private var incomingCallView: some View {

        VStack(spacing: 25) {

            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 100))
                .foregroundColor(.blue)

            Text(callManager.callerName)
                .font(.title)

            Text("Incoming Audio Call")
                .font(.headline)
                .foregroundColor(.green)

            HStack(spacing: 60) {

                Button {
                    callManager.acceptCall()
                } label: {

                    Image(systemName: "phone.fill")
                        .font(.largeTitle)
                        .foregroundColor(.white)
                        .padding(25)
                        .background(.green)
                        .clipShape(Circle())
                }

                Button {
                    callManager.rejectCall()
                } label: {

                    Image(systemName: "phone.down.fill")
                        .font(.largeTitle)
                        .foregroundColor(.white)
                        .padding(25)
                        .background(.red)
                        .clipShape(Circle())
                }
            }
        }
    }

    // MARK: CALL CONTROLS

    private var callControlsView: some View {

        VStack(spacing: 25) {

            Image(systemName: "waveform")
                .font(.system(size: 80))
                .foregroundColor(.blue)

            TextField(
                "Enter receiver user ID",
                text: $receiverId
            )
            .textFieldStyle(.roundedBorder)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)

            Button {
                callManager.startCall(to: receiverId)
            } label: {

                Label(
                    "Start Audio Call",
                    systemImage: "phone.fill"
                )
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(.green)
                .cornerRadius(12)
            }
            .disabled(receiverId.isEmpty)

            HStack(spacing: 60) {

                Button {
                    callManager.toggleMute()
                } label: {

                    Image(
                        systemName: callManager.isMuted
                        ? "mic.slash.fill"
                        : "mic.fill"
                    )
                    .font(.largeTitle)
                    .foregroundColor(.blue)
                }

                Button {
                    callManager.endCall()
                } label: {

                    Image(systemName: "phone.down.fill")
                        .font(.largeTitle)
                        .foregroundColor(.white)
                        .padding(20)
                        .background(.red)
                        .clipShape(Circle())
                }
            }
        }
    }
}
