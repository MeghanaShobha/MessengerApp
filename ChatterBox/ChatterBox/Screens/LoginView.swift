//
//  LoginView.swift
//  ChatterBox
//
//  Created by Meghana IOS on 30/11/26.
//


import SwiftUI

struct LoginView: View {
    var onLogin: (String) -> Void

    @State private var userId = ""

    var body: some View {
        VStack(spacing: 25) {
            Image(systemName: "message.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)

            Text("ChatterBox")
                .font(.largeTitle)
                .bold()

            TextField("Enter your email or User ID", text: $userId)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)

            Button {
                let id = userId.trimmingCharacters(in: .whitespacesAndNewlines)
                if !id.isEmpty {
                    onLogin(id)
                }
            } label: {
                Text("Login")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            .disabled(userId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(30)
    }
}

#Preview {
    LoginView { userId in
        print(userId)
    }
}
