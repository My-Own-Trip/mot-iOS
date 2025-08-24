//
//  PostTagView.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import SwiftUI

struct PostTagView: View {
    private let title: String
    private let image: String?
    
    init(_ title: String, _ image: String? = nil) {
        self.title = title
        self.image = image
    }

    var body: some View {
        HStack(spacing: 4) {
            if let image {
                Image(image)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 12, height: 12)
                    .foregroundStyle(.rosyPink)
            }
            
            Text(title)
                .font(.semiboldCaption1)
                .foregroundStyle(.rosyPink)
                .lineLimit(1)
        }
        .padding(.vertical, 2)
        .padding(.horizontal, 7)
        .background(.gray15)
        .frame(height: 20)
        .overlay {
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.lightRosy, lineWidth: 1)
        }
    }
}
