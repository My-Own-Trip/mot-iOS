//
//  LoginView.swift
//  Mot
//
//  Created by 김정윤 on 8/23/25.
//

import SwiftUI

struct LoginView: View {
    @AppStorage(AppStorageKey.isUser.rawValue) var isUser: Bool = false
    @StateObject private var store = LoginStore()
    @StateObject private var appStorage = AppStorageManager.shared
    
    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 48) {
                Text("mot.")
                    .foregroundStyle(.rosyPink)
                    .font(.title1)
                
                VStack(spacing: 12) {
                    emailView($store.state.email)
                        .onChange(of: store.state.email) { newValue in
                            store.send(.validateEmail)
                        }
                    passwordView($store.state.password)
                }
                
                loginButtonView()
            }
            .padding(.horizontal, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.gray15)
        .onChange(of: store.state.login) { newValue in
            guard newValue else { return }
            appStorage.accessToken = store.state.accessToken
            appStorage.refreshToken = store.state.refreshToken
            appStorage.isUser = true
        }
    }
}

extension LoginView {
    // MARK: emailView
    private func emailView(_ binding: Binding<String>) -> some View {
        ZStack {
            StrokedRoundedRectangle(strokeColor: .rosyPink)
            
            TextField("이메일을 입력해주세요", text: binding)
                .tint(.rosyPink)
                .foregroundStyle(.gray90)
                .padding(.horizontal, 8)
        }
        .frame(height: 48)
    }
    
    // MARK: PasswordView
    private func passwordView(_ binding: Binding<String>) -> some View {
        ZStack {
            StrokedRoundedRectangle(strokeColor: .rosyPink)
            
            SecureField("비밀번호를 입력해주세요", text: binding)
                .tint(.rosyPink)
                .foregroundStyle(.gray90)
                .padding(.horizontal, 8)
        }
        .frame(height: 48)
    }
    
    // MARK: LoginButtonView
    private func loginButtonView() -> some View {
        Button {
            store.send(.login)
        } label: {
            Text("로그인")
                .foregroundStyle(.white)
        }
        .frame(height: 48)
        .frame(maxWidth: .infinity)
        .font(.mediumBody1)
        .background(store.state.isEnable ? .rosyPink : .gray45)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .disabled(!store.state.isEnable)
    }
}
