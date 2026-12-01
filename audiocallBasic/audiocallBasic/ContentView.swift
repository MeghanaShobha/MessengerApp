//
//  ContentView.swift
//  audiocallBasic
//
//  Created by Meghana IOS on 30/11/26.
//


import SwiftUI


struct ContentView: View {

    @StateObject private var socketService = CallSocketService()

    @State private var userId = ""
    @State private var isLoggedIn = false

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

                        guard !userId.isEmpty else {
                            return
                        }

                        socketService.connect(
                            userId: userId
                        )

                        isLoggedIn = true
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(userId.isEmpty)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("AudioCallApp")
        }
    }
}
