//
//  LoginStore.swift
//  Mot
//
//  Created by 김정윤 on 8/23/25.
//

import Foundation

final class LoginStore: MVIProtocol {
    @Published var state = State()
    
    struct State {
        var email = "sesac_re_jack@gmail.com"
        var password = "sesac1234@@"
        var isValidEmail = false
        var login = false
        var accessToken = ""
        var refreshToken = ""
        var deviceToken = ""
        var isEnable: Bool {
            isValidEmail
            && !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }
    
    enum Intent {
        case login
        case validateEmail
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .login:
            Task {
                do {
                    let query = EmailLoginQuery(email: state.email, password: state.password)
                    let result = try await NetworkService.shared.emailLogin(query: query)
                    state.accessToken = result.accessToken
                    state.refreshToken = result.refreshToken
                    state.login = true
                    print(result)
                } catch {
                    print(error)
                }
            }
            
        case .validateEmail:
            let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
            let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
            let isValid = emailPredicate.evaluate(with: state.email)
            state.isValidEmail = isValid
        }
    }
}
