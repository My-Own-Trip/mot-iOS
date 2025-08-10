//
//  BorderedModifier.swift
//  Mot
//
//  Created by 아라 on 8/8/25.
//

import SwiftUI

private struct BorderedModifier: ViewModifier {
    private let isSelected: Bool
    
    init(_ isSelected: Bool) {
        self.isSelected = isSelected
    }

    func body(content: Content) -> some View {
        content
            .font(isSelected ? .boldBody3 : .mediumBody3)
            .foregroundStyle(isSelected ? .deepRosy : .gray75)
            .padding(.vertical, 7.5)
            .padding(.horizontal, 17.5)
            .background(isSelected ? .lightRosy : .white)
            .frame(height: 31)
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? .deepRosy : .gray30, lineWidth: isSelected ? 2 : 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
}

extension View {
    func asBorderd(_ isSelected: Bool = false) -> some View {
        modifier(BorderedModifier(isSelected))
    }
}
