//
//  OrderedActivityThumbnailModifier.swift
//  Mot
//
//  Created by 김정윤 on 8/12/25.
//

import SwiftUI

private struct OrderedActivityThumbnailModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(width: 80, height: 80)
            .background(.rosyPink)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

extension View {
    func asOrderedActivityThumbnail() -> some View {
        modifier(OrderedActivityThumbnailModifier())
    }
}

