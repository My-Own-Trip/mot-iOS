//
//  StrokedRoundedRectangle.swift
//  Mot
//
//  Created by 김정윤 on 8/11/25.
//

import SwiftUI

struct StrokedRoundedRectangle: View {
    private let cornerRadius: CGFloat
    private let strokeColor: Color
    
    init(cornerRadius: CGFloat = 12, strokeColor: Color = .gray30) {
        self.cornerRadius = cornerRadius
        self.strokeColor = strokeColor
    }
    
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(.white)
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(lineWidth: 1)
                    .foregroundStyle(strokeColor)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
