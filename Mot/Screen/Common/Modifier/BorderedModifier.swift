//
//  BorderedModifier.swift
//  Mot
//
//  Created by 아라 on 8/8/25.
//

import SwiftUI

private struct BorderedModifier: ViewModifier {
     func body(content: Content) -> some View {
        content
             .font(.mediumBody3)
             .foregroundStyle(.gray75)
             .padding(.vertical, 7.5)
             .padding(.horizontal, 17.5)
             .background(.white)
             .frame(height: 31)
             .overlay {
                 RoundedRectangle(cornerRadius: 16)
                     .stroke(Color.gray30, lineWidth: 1)
             }
             .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
}

extension View {
    func asBorderd() -> some View {
        modifier(BorderedModifier())
    }
}
