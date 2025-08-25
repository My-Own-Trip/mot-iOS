//
//  ReverseModifier.swift
//  Mot
//
//  Created by 아라 on 8/15/25.
//

import SwiftUI

struct ReverseModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .rotationEffect(Angle(degrees: 180))
            .scaleEffect(x: -1.0, y: 1.0, anchor: .center)
    }
}

extension View {
    func reverse() -> some View {
        ModifiedContent(content: self, modifier: ReverseModifier())
    }
}
