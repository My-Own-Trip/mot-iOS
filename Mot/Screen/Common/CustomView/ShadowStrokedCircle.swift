//
//  ShadowStrokedCircle.swift
//  Mot
//
//  Created by 김정윤 on 8/16/25.
//

import SwiftUI

struct ShadowStrokedCircle: View {
    var body: some View {
        Circle()
            .fill(.white)
            .frame(width: 160, height: 160)
            .overlay {
                Circle()
                    .stroke(lineWidth: 1)
                    .foregroundStyle(.lightRosy)
            }
            .clipShape(Circle())
            .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}
