//
//  TitleView.swift
//  Mot
//
//  Created by 김정윤 on 7/30/25.
//

import SwiftUI

struct TitleView: View {
    private let title: String
    private let button: TitleButton?
    private let completion: (() -> Void)?
    
    init(title: Title, button: TitleButton? = nil, completion: (() -> Void)? = nil) {
        self.title = title.rawValue
        self.button = button
        self.completion = completion
    }
    
    var body: some View {
        HStack(alignment: .center) {
            Text(title)
                .foregroundStyle(.gray90)
                .font(.boldBody2)
            Spacer()
            
            if let button {
                Button {
                    completion?()
                } label: {
                    HStack(spacing: 4) {
                        Spacer()
                        
                        Text(button.title)
                            .font(.semiboldCaption1)
                        
                        if let imgName = button.imageName {
                            Image(imgName)
                                .renderingMode(.template)
                                .resizable()
                                .frame(width: 16, height: 16)
                        }
                    }
                    .foregroundStyle(.rosyPink)
                }
            }
        }
        .frame(height: 52)
        .padding(.horizontal, 24)
        .background(.gray15)
    }
}
