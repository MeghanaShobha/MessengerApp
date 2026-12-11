//
//  ContentView.swift
//  AudioCall_App
//
//  Created by Meghana IOS on 08/12/26.
//


import SwiftUI

struct ContentView: View {
    
    private let serverURL = "https://friday-everyday-effective.ngrok-free.dev/"

    @State private var myUserId = ""
    @State private var socketService: CallSocketService?
    @State private var manager: AudioCallManager?

    var body: some View {
        if let socketService, let manager {
            DialerView(socketService: socketService, manager: manager) {
                socketService.disconnect()
                self.socketService = nil
                self.manager = nil
            }
        } else {
            VStack(spacing: 22) {
                Image(systemName: "phone.circle.fill")
                    .font(.system(size: 75))
                    .foregroundStyle(.blue)

                Text("Audio Call")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.blue)

                TextField("Enter your user ID (eg.Meghana)", text: $myUserId)
                    .padding()
                    .background(Color.blue.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.blue.opacity(0.7), lineWidth: 1)
                    }
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                Button("Connect") {
                    let id = myUserId.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !id.isEmpty else { return }

                    guard let service = CallSocketService(
                        serverURL: serverURL,
                        userId: id
                    ) else {
                        print("Invalid server URL")
                        return
                    }

                    socketService = service
                    manager = AudioCallManager(socketService: service)
                }
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(25)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding()
        }
    }
}

struct DialerView: View {

    @ObservedObject var socketService: CallSocketService
    @ObservedObject var manager: AudioCallManager
    var onCallEnded: () -> Void

    @State private var receiverId = ""

    var body: some View {

        VStack(spacing: 22) {

            Image(systemName: "phone.circle.fill")
                .font(.system(size: 65))
                .foregroundStyle(.blue)

            Text("Audio Call")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundStyle(Color.blue)

            HStack(spacing: 8) {

                Circle()
                    .fill(socketService.isConnected ? .green : .red)
                    .frame(width: 10, height: 10)

                Text(socketService.isConnected ? "Online" : "Offline")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(Color.green.opacity(0.08))
            .clipShape(Capsule())

            TextField("Receiver user ID", text: $receiverId)
                .padding()
                .background(Color.blue.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.blue.opacity(0.7), lineWidth: 1)
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            Button {
                manager.startCall(
                    to: receiverId.trimmingCharacters(in: .whitespacesAndNewlines)
                )
            } label: {
                Label("Call", systemImage: "phone.fill")
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            
                
            }
            .disabled(!socketService.isConnected || receiverId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            
            Text(socketService.isConnected
                 ? manager.statusText
                 : (socketService.lastError ?? "Connecting to server..."))
                .font(.footnote)
                .foregroundStyle(socketService.isConnected ? .blue : .red)
                .multilineTextAlignment(.center)

        }
        .padding(25)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .fullScreenCover(isPresented: Binding(
            get: { manager.state != .idle },
            set: { _ in }
        ), onDismiss: onCallEnded) {
            if manager.state == .incoming || manager.state == .calling {
                IncomingCallView(manager: manager)
            } else {
                AudioCallView(manager: manager)   
            }
        }
       

    }
}

#Preview {
    ContentView()
  
}
