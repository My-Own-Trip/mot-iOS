//
//  MVIProtocol.swift
//  Mot
//
//  Created by 아라 on 7/29/25.
//

import Foundation

@MainActor
protocol MVIProtocol: ObservableObject {
    associatedtype State
    associatedtype Intent
    
    func send(_ intent: Intent)
}
