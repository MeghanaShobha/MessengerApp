//
//  ContentView.swift
//  ChatterBox
//
//  Created by Meghana IOS on 30/11/26.
//



import SwiftUI

struct ContentView: View {
    @StateObject private var Services = ChatSocketService()
    @State private var isLoggedIn = false
    @State private var userId = ""

    var body: some View {
        Group {
            if isLoggedIn {
                HomeView(Services: Services, userId: userId) {
                    Services.disconnect()
                    userId = ""
                    isLoggedIn = false
                }
            } else {
                LoginView { enteredUserId in
                    userId = enteredUserId
                    Services.connect(userId: enteredUserId)
                    isLoggedIn = true
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
