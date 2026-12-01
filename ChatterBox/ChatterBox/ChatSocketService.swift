//
//  ChatSocketService.swift
//  ChatterBox
//
//  Created by Meghana IOS on 30/11/26.
//

import SwiftUI
import Combine
import SocketIO

struct MessageModel: Identifiable, Codable {
    var id: Int
    var name: String
    var content: String
    var isMe: Bool
    var seen: Bool
    var time: Double
    var edited: Bool = false
    var editedAt: Double? = nil

    var date: Date {
        Date(timeIntervalSince1970: time / 1000)
    }

    enum CodingKeys: String, CodingKey {
        case id, name, content, isMe, seen, time, edited, editedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        content = try container.decode(String.self, forKey: .content)
        isMe = try container.decode(Bool.self, forKey: .isMe)
        seen = try container.decode(Bool.self, forKey: .seen)
        time = try container.decode(Double.self, forKey: .time)
        edited = try container.decodeIfPresent(Bool.self, forKey: .edited) ?? false
        editedAt = try container.decodeIfPresent(Double.self, forKey: .editedAt)
    }
}

final class ChatSocketService: ObservableObject {

    @Published var nextPerson: [String] = []
    @Published var messages: [MessageModel] = []
    @Published var isConnected = false
    @Published var secondPerson: String = ""
    @Published var isType = false
    @Published var peerOnline = false
    @Published var currentUserId: String = ""

    private var seenMessageIDs = Set<Int>()
    private var socket: SocketIOClient!
    private var manager: SocketManager!

    init() {
        manager = SocketManager(
            socketURL: URL(string: "https://friday-everyday-effective.ngrok-free.dev")!,
            config: [
                .log(true),
                .compress,
                .extraHeaders(["ngrok-skip-browser-warning": "true"])
            ]
        )

        socket = manager.defaultSocket
        Events()
    }

    func Events() {

        socket.on(clientEvent: .connect) { [weak self] _, _ in
            DispatchQueue.main.async {
                self?.isConnected = true
                print("Socket is connected")
            }
        }

        socket.on(clientEvent: .disconnect) { [weak self] _, _ in
            DispatchQueue.main.async {
                self?.isConnected = false
                print("Socket is disconnected")
            }
        }

        socket.on("message") { [weak self] data, ack in
            guard let self,
                  var message = self.decodes(MessageModel.self, from: data)
            else {
                print("Message decoding failed")
                return
            }
            DispatchQueue.main.async {
                let myName = self.currentUserId
                    .split(separator: "@").first.map(String.init) ?? self.currentUserId
                message.isMe = message.name.lowercased() == myName.lowercased()
                self.messages.append(message)
                if !message.isMe { self.secondPerson = message.name }
                print("name:", message.name, "me:", myName, "isMe:", message.isMe)
            }
        }

        socket.on("typing") { [weak self] data, ack in
            print("Typing event received:", data)
            guard let info = data.first as? [String: Any],
                  let isTyping = info["isTyping"] as? Bool else {
                return
            }
            DispatchQueue.main.async {
                self?.isType = isTyping
            }
        }

        socket.on("user:online") { [weak self] data, ack in
            DispatchQueue.main.async {
                self?.peerOnline = true
                print("Other user is online")
            }
        }

        socket.on("user:offline") { [weak self] data, ack in
            DispatchQueue.main.async {
                self?.peerOnline = false
                print("Other user is offline")
            }
        }

        socket.on("seen") { [weak self] data, _ in
            guard let self, data.first as? Bool == true else { return }
            DispatchQueue.main.async {
                print("Message seen by other person")
                for i in self.messages.indices where self.messages[i].isMe {
                    self.messages[i].seen = true
                }
            }
        }

        socket.on("editMessage") { [weak self] data, _ in
            guard let dict = data.first as? [String: Any],
                  let id = dict["id"] as? Int,
                  let content = dict["content"] as? String else { return }

            let edited = dict["edited"] as? Bool ?? true
            let editedAt = dict["editedAt"] as? Double

            DispatchQueue.main.async {
                if let index = self?.messages.firstIndex(where: { $0.id == id }) {
                    self?.messages[index].content = content
                    self?.messages[index].edited = edited
                    self?.messages[index].editedAt = editedAt
                }
            }
        }
        
        socket.on("deleteMessage") { [weak self] data, _ in
                  let id = (data.first as? [String: Any])?["id"] as? Int ?? data.first as? Int
                  guard let id else { return }

                  DispatchQueue.main.async {
                      self?.messages.removeAll { $0.id == id }
                  }
              }

        socket.on("online:names") { [weak self] data, ack in
            guard let self else { return }
            let names = data.first as? [String] ?? []
            DispatchQueue.main.async {
                let myName = self.currentUserId
                    .split(separator: "@").first.map(String.init) ?? self.currentUserId
                let others = names.filter { $0.lowercased() != myName.lowercased() }
                self.nextPerson = others
                if let first = others.first { self.secondPerson = first }
                self.peerOnline = !others.isEmpty
            }
        }
    }

    func connect(userId: String) {
        currentUserId = userId
        socket.connect(withPayload: ["userId": userId])
        print("Connecting user:", userId)
    }

    func disconnect() {
        socket.disconnect()

        DispatchQueue.main.async {
            self.isConnected = false
            self.peerOnline = false
            self.isType = false
            self.secondPerson = ""
            self.nextPerson.removeAll()
            self.messages.removeAll()
        }

        print("User disconnected")
    }

    func sendMessage(message: String) {
        emit("message", item: message)
        print("Message sent:", message)
    }

    func emit(_ event: String, item: SocketData) {
        socket.emit(event, item)
    }

    func typing(isType: Bool) {
        emit("typing", item: isType)
    }

    func markMessageAsSeen() {
        socket.emit("seen", true)
    }

    func presentinChatScreen(val: Bool) {
        emit("present", item: val)
        socket.emit("online:names")
        print("Chat screen status:", val)
    }

    func editMessage(id: Int, newContent: String) {
        socket.emit("editMessage", ["id": id, "content": newContent])
    }
    
    func deleteMessage(id: Int) {
           socket.emit("deleteMessage", ["id": id])
       }

    func decodes<T: Decodable>(_ type: T.Type, from data: [Any]) -> T? {
        guard let json = data.first,
              let bytes = try? JSONSerialization.data(withJSONObject: json)
        else {
            print("JSON conversion failed")
            return nil
        }

        do {
            return try JSONDecoder().decode(T.self, from: bytes)
        } catch {
            print("JSON decoding error:", error)
            return nil
        }
    }
}
