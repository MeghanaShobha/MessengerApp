//
//  IncomingCallView.swift
//  AudioCall_App
//
//  Created by Meghana IOS on 11/12/26.
//


import SwiftUI

struct IncomingCallView: View {
    @ObservedObject var manager: AudioCallManager

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.09, blue: 0.16),
                    Color(red: 0.12, green: 0.18, blue: 0.30)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 30) {
                Text("Audio Call")
                    .font(.title3)
                    .foregroundColor(.white)
                Spacer()

                Circle()
                    .fill(Color.blue.opacity(0.4))
                    .frame(width: 130, height: 130)
                    .overlay {
                        Text(String(manager.remoteName.prefix(1)).uppercased())
                            .font(.system(size: 55))
                            .foregroundColor(.white)
                    }
                Text(manager.remoteName)
                    .font(.title)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)

                Text(manager.statusText)
                    .foregroundColor(.gray)

                Spacer()

                HStack(spacing: 70) {
                    callButton(icon: "phone.down.fill", color: .red, label: "End Call") {
                        if manager.state == .incoming {
                            manager.rejectCall()
                        } else {
                            manager.endCall()
                        }
                    }
                    callButton(icon: "phone.fill", color: .green, label: "Pick Up") {
                        manager.acceptCall()
                    }
                    .disabled(manager.state != .incoming)
                    .opacity(manager.state == .incoming ? 1 : 0.4)
                }
                .padding(.bottom, 40)
            }
            .padding()
        }
    }

    private func callButton(
        icon: String,
        color: Color,
        label: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 65, height: 65)
                    .background(color)
                    .clipShape(Circle())
                Text(label)
                    .foregroundColor(.white)
            }
        }
    }
}

#Preview {
    IncomingCallView(manager: .preview(state: .incoming, status: "Incoming call..."))
}
