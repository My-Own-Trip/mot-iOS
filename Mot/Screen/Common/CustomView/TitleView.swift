//
//  TitleView.swift
//  Mot
//
//  Created by 김정윤 on 7/30/25.
//

import SwiftUI

struct TitleView: View {
    let title: String
    
    var body: some View {
        HStack(alignment: .center) {
            Text(title)
                .foregroundStyle(.black)
                .font(.boldBody2)
            Spacer()
        }
        .frame(height: 52)
        .padding(.horizontal, 24)
        .background(.gray15)
    }
}
