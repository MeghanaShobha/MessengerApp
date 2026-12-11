//
//  CallSocketService.swift
//  AudioCall_App
//
//  Created by Meghana IOS on 08/12/26.
//

import Foundation
import SocketIO
import Combine

final class CallSocketService: ObservableObject {

    private let manager: SocketManager
    let socket: SocketIOClient

    @Published private(set) var isConnected = false
    @Published private(set) var lastError: String?

    init?(serverURL: String, userId: String) {
        let trimmed = serverURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmed), url.scheme != nil else {
            print("Invalid server URL:", serverURL)
            return nil
        }
        print("Connecting to server:", trimmed)
        print("User ID:", userId)
        
        manager = SocketManager(
            socketURL: url,
            config: [
                .log(false),
                .compress,
                .forceWebsockets(true),
                .reconnects(true),
                .reconnectWait(2),
                .reconnectAttempts(-1),
                .connectParams(["userId": userId]),
                .extraHeaders(["ngrok-skip-browser-warning": "true"])
            ]
        )
        socket = manager.defaultSocket

        setupSocketListeners()
        connect()
    }

    deinit {
        print("Socket service deinitialized")
        socket.removeAllHandlers()
        socket.disconnect()
    }

    private func setupSocketListeners() {
        socket.on(clientEvent: .connect) { [weak self] data, _ in
            DispatchQueue.main.async {
                self?.isConnected = true
                self?.lastError = nil
                
                print("Socket connected successfully!")
                print("Connection data: ",data)
            }
        }

        socket.on(clientEvent: .disconnect) { [weak self] _, _ in
            DispatchQueue.main.async {
                self?.isConnected = false
                print("Socket disconnected!")
            }
        }

        socket.on(clientEvent: .error) { [weak self] data, _ in
            DispatchQueue.main.async {
                self?.lastError = "\(data)"
                print("Socket connection error!")
            }
        }
        
        socket.on(clientEvent: .reconnect) { data, ack in
            print("Socket reconnected")
        }

        socket.on(clientEvent: .reconnectAttempt) { data, ack in
            print("Attempting to reconnect")
        }
    }

    func connect() {
        guard socket.status != .connected, socket.status != .connecting else { return }
        socket.connect()
        print("Socket Connected")
    }

    func disconnect() {
        socket.disconnect()
        print("Socket Disconnected")
        
    }
}
