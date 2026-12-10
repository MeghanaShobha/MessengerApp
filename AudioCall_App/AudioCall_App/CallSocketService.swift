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
            return nil
        }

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
        socket.removeAllHandlers()
        socket.disconnect()
    }

    private func setupSocketListeners() {
        socket.on(clientEvent: .connect) { [weak self] _, _ in
            DispatchQueue.main.async {
                self?.isConnected = true
                self?.lastError = nil
            }
        }

        socket.on(clientEvent: .disconnect) { [weak self] _, _ in
            DispatchQueue.main.async {
                self?.isConnected = false
            }
        }

        socket.on(clientEvent: .error) { [weak self] data, _ in
            DispatchQueue.main.async {
                self?.lastError = "\(data)"
            }
        }
    }

    func connect() {
        guard socket.status != .connected, socket.status != .connecting else { return }
        socket.connect()
    }

    func disconnect() {
        socket.disconnect()
    }
}
