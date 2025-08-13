//
//  RoundedThumbnailViewModifier.swift
//  Mot
//
//  Created by 김정윤 on 8/12/25.
//

import SwiftUI

private struct RoundedThumbnailViewModifier: ViewModifier {
    let size: CGFloat
    
    func body(content: Content) -> some View {
        content
            .frame(width: size, height: size)
            .background(.rosyPink)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

extension View {
    func asRoundedThumbnailView(size: CGFloat = 80) -> some View {
        modifier(RoundedThumbnailViewModifier(size: size))
    }
}

