//
//  TextInputView.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import SwiftUI

struct TextInputView<Leading: View>: View {
    private let placeholder: String
    private var isEnable: Bool
    private let action: () -> Void
    private let leadingView: Leading?
    @Binding var text: String
    @FocusState.Binding var isFocused: Bool
    @State private var height: CGFloat = 44
    
    init(placeholder: String = "", text: Binding<String>, isFocused: FocusState<Bool>.Binding, // 추가
         isEnable: Bool, action: @escaping () -> Void, @ViewBuilder leadingView: () -> Leading? = { EmptyView() }) {
        self.placeholder = placeholder
        self._text = text
        self._isFocused = isFocused
        self.isEnable = isEnable
        self.action = action
        self.leadingView = leadingView()
    }
    
    
    var body: some View {
        HStack(alignment: .bottom) {
            if let leadingView {
                leadingView
                    .offset(y: -6)
            } else {
                Spacer()
            }
            
            TextField(placeholder,
                      text: $text,
                      axis: .vertical)
            .lineLimit(5)
            .fixedSize(horizontal: false, vertical: true)
            .font(.regularBody1)
            .foregroundStyle(.gray90)
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.gray15)
            }
            .focused($isFocused)
            .onReadSize { size in
                height = size.height + 22
            }
            
            Button {
                action()
            } label: {
                Image(systemName: "arrow.up.circle" + (isEnable ? ".fill" : ""))
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundStyle(isEnable ? .rosyPink : .gray60)
            }
            .disabled(!isEnable)
            .offset(y: -6)
        }
        .padding(.vertical, 8)
        .padding(.horizontal)
    }
}

extension View {
    @ViewBuilder
    public func onReadSize(_ perform: @escaping (CGSize) -> Void) -> some View {
        self.customBackground {
            GeometryReader { geometry in
                // 뷰의 크기를 알기 위해 투명 배경을 통해 사이즈 측정
                Color.clear
                    .preference(key: SizePreferenceKey.self, value: geometry.size)
            }
        }
        // Preference Key가 변경될 때마다 클로저로 크기 정보 전달
        .onPreferenceChange(SizePreferenceKey.self, perform: perform)
    }
    
    @ViewBuilder
    func customBackground<V: View>(alignment: Alignment = .center, @ViewBuilder content: () -> V) -> some View {
        // 뷰의 백그라운드와 같은 역할
        self.background(alignment: alignment, content: content)
    }
}

// PreferenceKey 채택 통해 뷰 계층 내 값 공유 가능
struct SizePreferenceKey: PreferenceKey {
    static var defaultValue: CGSize = .zero
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) { }
}

