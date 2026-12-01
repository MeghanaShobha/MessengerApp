//
//  ChatView.swift
//  ChatterBox
//
//  Created by Meghana IOS on 30/11/26.
//

import SwiftUI

struct ChatView: View {
    @ObservedObject var Services: ChatSocketService
    let peerName: String
    @State private var TextMessage = ""
    @State private var editingMessage: MessageModel? = nil

    var body: some View {
        VStack(spacing: 0) {
            headerView
            Divider()
            messagesView
            Divider()
            if let editing = editingMessage {
                editingBanner(for: editing)
            }
            messageInputView
        }
        .onAppear {
            Services.presentinChatScreen(val: true)
            Services.markMessageAsSeen()
        }
        .onDisappear {
            Services.presentinChatScreen(val: false)
        }
        .onChange(of: Services.isConnected) { _, connected in
            if connected {
                Services.presentinChatScreen(val: true)
                Services.markMessageAsSeen()
            }
        }
    }

    private var headerView: some View {
        HStack {
            Image(systemName: "person.circle.fill")
                .font(.largeTitle)

            VStack(alignment: .leading) {
                Text(Services.secondPerson.isEmpty ? peerName : Services.secondPerson)
                    .font(.headline)

                Text(Services.peerOnline ? "Online" : "Offline")
                    .font(.caption)
                    .foregroundColor(Services.peerOnline ? .green : .gray)

                if Services.isType {
                    Text("Typing...")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }

            Spacer()
        }
        .padding()
    }

    private var messagesView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(Services.messages) { message in
                        messageRow(message)
                            .id(message.id)
                    }
                }
                .padding()
            }
            .onChange(of: Services.messages.count) { _, _ in
                if let lastMessage = Services.messages.last {
                    withAnimation {
                        proxy.scrollTo(lastMessage.id, anchor: .bottom)
                    }

                    if !lastMessage.isMe {
                        Services.markMessageAsSeen()
                    }
                }
            }
        }
    }

    private func messageRow(_ message: MessageModel) -> some View {
        HStack {
            if message.isMe {
                Spacer()
            }

            VStack(alignment: message.isMe ? .trailing : .leading, spacing: 5) {
                Text(message.content)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(message.isMe ? Color.blue : Color.gray)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .contextMenu {
                        if message.isMe {
                            Button {
                                editingMessage = message
                                TextMessage = message.content
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }

                            Button(role: .destructive) {
                                if editingMessage?.id == message.id {
                                    editingMessage = nil
                                    TextMessage = ""
                                }
                                Services.deleteMessage(id: message.id)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }

                HStack(spacing: 4) {
                    if message.edited {
                        Text("Edited")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }

                    Text(message.date, style: .time)
                        .font(.caption2)
                        .foregroundColor(.gray)

                    if message.isMe {
                        Image(systemName: message.seen ? "checkmark.circle.fill" : "checkmark.circle")
                            .font(.caption2)
                            .foregroundColor(message.seen ? .green : .gray)
                    }
                }
            }

            if !message.isMe {
                Spacer()
            }
        }
    }

    private func editingBanner(for message: MessageModel) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Editing message")
                    .font(.caption.bold())
                    .foregroundColor(.blue)
                Text(message.content)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }

            Spacer()

            Button {
                editingMessage = nil
                TextMessage = ""
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
        .background(Color(.secondarySystemBackground))
    }

    private var messageInputView: some View {
        HStack {
            TextField(editingMessage == nil ? "Type a message..." : "Edit message...", text: $TextMessage)
                .textFieldStyle(.roundedBorder)
                .onChange(of: TextMessage) { _, newValue in
                    if editingMessage == nil {
                        Services.typing(isType: !newValue.isEmpty)
                    }
                }

            Button(action: MessageSending) {
                Image(systemName: editingMessage == nil ? "paperplane.fill" : "checkmark")
                    .foregroundColor(.white)
                    .padding(12)
                    .background(editingMessage == nil ? Color.blue : Color.green)
                    .clipShape(Circle())
            }
            .disabled(TextMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding()
    }

    private func MessageSending() {
        let message = TextMessage.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !message.isEmpty else { return }

        if let editing = editingMessage {
            Services.editMessage(id: editing.id, newContent: message)
            editingMessage = nil
        } else {
            Services.sendMessage(message: message)
            Services.typing(isType: false)
        }

        TextMessage = ""
    }
}

#Preview {
    ChatView(
        Services: ChatSocketService(),
        peerName: "Chat"
    )
}
