//
//  SocketService.swift
//  Mot
//
//  Created by 아라 on 8/1/25.
//

import Foundation
import SocketIO

final class SocketService: NSObject {
    static let shared = SocketService()
    
    private var manager: SocketManager!
    private var socket: SocketIOClient!
    
    @BundleWrapper(BundleData.baseURL)
    private var urlString
    
    private override init() {
        super.init()
        manager = SocketManager(socketURL: URL(string: urlString)!,
                                config: [.log(true), .compress, .extraHeaders(Header.merge(.auth, .apiKey))])
    }
    
    func connect(to roomId: String) -> AsyncStream<ChatLog> {
        let stream = setupSocketStream(for: roomId)
        socket.connect()
        return stream
    }
    
    func disconnect() {
        socket.off("chat")
        socket.disconnect()
        socket = nil
    }
    
    private func setupSocketStream(for roomId: String) -> AsyncStream<ChatLog> {
        socket = manager.socket(forNamespace: "/chats-\(roomId)")
        
        return AsyncStream { continuation in
            socket.once(clientEvent: .connect) { [weak self] data, ack in
                guard let self else { return }
                print("🍄 소켓 연결", data, ack)
                receiveMessage(using: continuation)
            }
            
            socket.once(clientEvent: .disconnect) { data, ack in
                print("🍄‍🟫 소켓 해제", data, ack)
                continuation.finish() // 소켓 연결 해제되면 stream 종료
            }
        }
    }
    
    private func receiveMessage(using continuation: AsyncStream<ChatLog>.Continuation) {
        socket.on("chat") { dataArray, ack in
            guard let data = dataArray[0] as? NSDictionary else { return }
            
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: data)
                let log = try JSONDecoder().decode(ChatLog.self, from: jsonData)
                continuation.yield(log)
            } catch {
                print("⚠️ 메시지 디코딩 에러")
            }
        }
    }
}
