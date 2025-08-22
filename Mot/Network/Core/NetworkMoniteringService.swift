//
//  MoniteringService.swift
//  Mot
//
//  Created by 아라 on 8/21/25.
//

import Foundation
import Network

final class NetworkMoniteringService: ObservableObject {
    static let shared = NetworkMoniteringService()
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    
    @Published private(set) var isConnected: Bool = true
    
    func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self else { return }
            
            DispatchQueue.main.async {
                self.isConnected = (path.status == .satisfied)
            }
        }
        monitor.start(queue: .main)
    }
    
    func stopMonitoring() {
        monitor.cancel()
    }
}
