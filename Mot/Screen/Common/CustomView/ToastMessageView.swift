//
//  ToastMessageView.swift
//  Mot
//
//  Created by 아라 on 8/21/25.
//

import SwiftUI

struct ToastMessageView: View {
    private let type: ToastMessage
    
    init(_ type: ToastMessage) {
        self.type = type
    }
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: type.imageName)
                .foregroundStyle(.white)
            
            Text(type.rawValue)
                .font(.boldBody3)
                .foregroundStyle(.gray15)
        }
        .padding()
        .background {
            RoundedRectangle(cornerRadius: 32)
                .fill(.gray90.opacity(0.5))
        }
    }
}

#Preview {
    ToastMessageView(.networkDisconnect)
}
