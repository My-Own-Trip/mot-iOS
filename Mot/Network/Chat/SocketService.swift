//
//  SocketService.swift
//  Mot
//
//  Created by 아라 on 8/1/25.
//

import Foundation
import Combine
import SocketIO

final class SocketService: NSObject {
    static let shared = SocketService()
    
    private var manager: SocketManager!
    private var socket: SocketIOClient!
    
    @BundleWrapper(BundleData.baseURL)
    private var urlString
    
    private let messageSubject = PassthroughSubject<ChatLog, ChatError>()
    var messagePublisher: AnyPublisher<ChatLog, ChatError> {
        return messageSubject.eraseToAnyPublisher()
    }
    
    private override init() {
        super.init()
    }
    
    func connect(to roomId: String) {
        configureSocket(for: roomId)
        socket.connect()
    }
    
    func disconnect() {
        socket.disconnect()
    }
    
    private func configureSocket(for roomId: String) {
        manager = SocketManager(socketURL: URL(string: urlString)!,
                                config: [.log(true), .compress, .extraHeaders(Header.merge(.auth, .apiKey))])
        socket = manager.socket(forNamespace: "/chats-\(roomId)")
        
        socket.once(clientEvent: .connect) { [weak self] data, ack in
            guard let self else { return }
            print("🍄 소켓 연결", data, ack)
            receiveMessage()
        }
    
        socket.once(clientEvent: .disconnect) { data, ack in
            print("🍄‍🟫 소켓 해제", data, ack)
        }
    }
    
    private func receiveMessage() {
        socket.on("chat") { [weak self] dataArray, ack in
            guard let self,
                  let data = dataArray[0] as? NSDictionary,
                  let jsonData = try? JSONSerialization.data(withJSONObject: data) else { return }
            
            do {
                let log = try JSONDecoder().decode(ChatLog.self, from: jsonData)
                messageSubject.send(log)
            } catch {
                messageSubject.send(completion: .failure(.failedToReceiveMessage))
            }
        }
    }
}
