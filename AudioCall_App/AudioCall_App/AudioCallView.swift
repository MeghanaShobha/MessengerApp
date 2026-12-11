//
//  AudioCallView.swift
//  AudioCall_App
//
//  Created by Meghana IOS on 08/12/26.
//
//

import SwiftUI

struct AudioCallView: View {
    @ObservedObject var manager : AudioCallManager
    var body: some View {
        ZStack{
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.09, blue: 0.16),
                    Color(red: 0.12, green: 0.18, blue: 0.30)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            VStack(spacing: 30){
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
                
                Text(statusLine)
                    .foregroundColor(.gray)
                
                Spacer()
                
                if manager.state == .incoming{
                    incomingControls
                }else{
                    activeControls
                }
            }
            .padding()
            
        }
    }
    private var statusLine: String{
        manager.state == .connected ? "Connected · \(formatted(manager.duration))"
        : manager.statusText
    }
    
    private var incomingControls: some View {
        HStack(spacing: 70) {
            circleButton(icon: "phone.down.fill", color: .red, label: "Decline") {
                manager.rejectCall()
            }
            circleButton(icon: "phone.fill", color: .green, label: "Accept") {
                manager.acceptCall()
            }
        }
        .padding(.bottom, 40)
    }
    
    private var activeControls: some View {
        VStack(spacing: 40) {
            HStack(spacing : 45){
                circleButton(
                    icon: manager.isMuted ? "mic.slash.fill" : "mic.fill",
                    color: .gray.opacity(0.4),
                    label: manager.isMuted ? "Unmute" : "Mute",
                    size: 65
                ){manager.toggleMute()}
                circleButton(
                    icon : manager.isSpeakerOn ? "speaker.wave.3.fill" : "speaker.fill",
                    color: .gray.opacity(0.4),
                    label: "Speaker",
                    size : 65
                ){manager.toggleSpeaker()}
            }
                circleButton(icon: "phone.down.fill",color: .red,label:"EndCall"){
                    manager.endCall()
                }
            }
            .padding(.bottom,40)
        }
        private func circleButton(
            icon:String,
            color:Color,
            label:String,
            size:CGFloat = 50,
            action:@escaping ()->()
        ) -> some View {
            Button(action: action) {
                VStack(spacing: 10){
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(.white)
                        .frame(width: size, height: size)
                        .background(color)
                        .clipShape(Circle())
                    Text(label)
                        .foregroundColor(.white)
                }
            }
        }
        private func formatted(_ seconds: TimeInterval)-> String{
            let total = Int(seconds)
            return String(format: "%02d:%02d", total / 60, total % 60)
        }
    }

#Preview("Connected") {
    AudioCallView(manager: .preview(state: .connected))
}

#Preview("Incoming") {
    AudioCallView(manager: .preview(state: .incoming, status: "Incoming call..."))
}

#Preview("Calling") {
    AudioCallView(manager: .preview(state: .calling, status: "Ringing..."))
}
