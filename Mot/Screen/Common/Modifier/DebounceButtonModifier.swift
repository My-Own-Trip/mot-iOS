//
//  DebounceButtonModifier.swift
//  Mot
//
//  Created by 김정윤 on 8/12/25.
//

import SwiftUI

struct DebouncedButtonModifier: ViewModifier {
    @State private var isDisabled = false
    let action: () -> Void
    let debounceTime: TimeInterval = 0.5
    
    func body(content: Content) -> some View {
        content
            .disabled(isDisabled)
            .onTapGesture {
                guard !isDisabled else { return }
                isDisabled = true
                action()
                // 3초간 비활성화 후 활성화
                DispatchQueue.main.asyncAfter(deadline: .now() + debounceTime) {
                    isDisabled = false
                }
            }
    }
}

extension View {
    func debounce(_ action: @escaping () -> Void) -> some View {
        self.modifier(DebouncedButtonModifier(action: action))
    }
}
