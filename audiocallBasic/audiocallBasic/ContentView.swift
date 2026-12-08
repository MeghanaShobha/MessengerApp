//
//  ContentView.swift
//  audiocallBasic
//
//  Created by Meghana IOS on 30/11/26.
//


import SwiftUI
import SocketIO

struct ContentView: View {

    private let manager: SocketManager

    @StateObject private var socketService: CallSocketService
    @State private var userId = ""
    @State private var isLoggedIn = false

    init() {
        let socketManager = SocketManager(
            socketURL: URL(string: "https://your-server-domain.com")!,
            config: [.log(true), .compress]
        )

        manager = socketManager

        _socketService = StateObject(
            wrappedValue: CallSocketService(
                socket: socketManager.defaultSocket
            )
        )
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 25) {

                if isLoggedIn {

                    AudioCallView(
                        socketService: socketService
                    )

                } else {

                    Image(systemName: "phone.badge.waveform")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)

                    Text("Audio Call App")
                        .font(.largeTitle)
                        .bold()

                    TextField(
                        "Enter your user ID",
                        text: $userId
                    )
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)

                    Button("Connect") {

                        let id = userId.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        )

                        guard !id.isEmpty else {
                            return
                        }

                        socketService.connect(userId: id)
                        isLoggedIn = true
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(
                        userId.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                    )
                }

                Spacer()
            }
            .padding()
            .navigationTitle("AudioCallApp")
        }
    }
}

#Preview {
    ContentView()
}
