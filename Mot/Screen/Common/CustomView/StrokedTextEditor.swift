//
//  StrokedTextEditor.swift
//  Mot
//
//  Created by 김정윤 on 8/16/25.
//

import SwiftUI

struct StrokedTextEditor: View {
    @Binding private var text: String
    private var bgColor: Color
    
    init(text: Binding<String>, bgColor: Color = .clear) {
        self._text = text
        self.bgColor = bgColor
    }
    
    var body: some View {
        TextEditor(text: $text)
            .padding()
            .foregroundColor(.black)
            .font(.regularBody1)
            .lineSpacing(5)
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: 200)
            .scrollContentBackground(.hidden) // TextEditor에 bg주기위해 사용
            .background(bgColor)
            .overlay(content: {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.rosyPink, lineWidth: 1)
            })
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .scrollDismissesKeyboard(.immediately)
    }
}
