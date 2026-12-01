//
//  HomeView.swift
//  ChatterBox
//
//  Created by Meghana IOS on 30/11/26.
//


import SwiftUI

struct HomeView: View {
    @ObservedObject var Services: ChatSocketService
    let userId: String
    var onLogout: () -> Void

    @State private var selectedTab = 0

    var body: some View {
        NavigationStack {
            TabView(selection: $selectedTab) {

                AsyncImage(url: URL(string: "https://img.magnific.com/free-photo/beautiful-spring-landscape-with-blooming-flowers_23-2151913950.jpg?semt=ais_hybrid&w=740&q=80")) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    ProgressView()
                }
                .ignoresSafeArea()
                .tabItem {
                    Label("Home", systemImage: "house")
                }
                .tag(0)

                ChatView(
                    Services: Services,
                    peerName: Services.secondPerson.isEmpty ? "Chat" : Services.secondPerson
                )
                .tabItem {
                    Label("Chat", systemImage: "bubble.right")
                }
                .tag(1)
                
                Text("Audio call")
                .tabItem {
                        Label("Audio", systemImage: "mic.fill")
                    }
                    .tag(2)
                
                Text("Video call")
                .tabItem {
                        Label("Video", systemImage: "video.fill")
                    }
                    .tag(3)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Logout") {
                        onLogout()
                    }
                }
            }
        }
    }
}

#Preview {
    HomeView(
        Services: ChatSocketService(),
        userId: "",
        onLogout: {}
    )
}

