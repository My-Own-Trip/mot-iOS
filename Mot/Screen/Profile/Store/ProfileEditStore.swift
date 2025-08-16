//
//  ProfileEditStore.swift
//  Mot
//
//  Created by 김정윤 on 8/16/25.
//

import Foundation

final class ProfileEditStore: MVIProtocol {
    @Published var state: State = .init()
    
    init(profile: ProfileModel) {
        self.state.introduction = profile.introduction
        self.state.nickname = profile.nickname
        self.state.profileImageURL = profile.profileImage
    }
    
    struct State {
        var nickname = ""
        var introduction = ""
        var profileImageURL: URL? = nil
        var selectedImageData: Data? = nil
        var isEnabled: Bool {
            !introduction.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            !nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }
    
    enum Intent {
        case selectedImage(Data?)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .selectedImage(let imageData):
            state.selectedImageData = imageData
        }
    }
}

