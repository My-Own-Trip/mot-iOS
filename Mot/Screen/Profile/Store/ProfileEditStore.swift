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
        self.state.userId = profile.userId
        self.state.introduction = profile.introduction
        self.state.nickname = profile.nickname
        self.state.profileImageURL = profile.profileImage
    }
    
    struct State {
        var userId = "" // 유저아이디
        var nickname = "" // 닉네임
        var introduction = "" // 소개말
        var profileImageURL: URL? = nil // 프로필 이미지 URL
        var selectedImageData: Data? = nil // 선택한 프로필 이미지 데이터
        var isEnabled: Bool { // 저장할 수 있는지 여부
            !introduction.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            !nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        var isEnded = false // 편집 저장끝났는지
    }
    
    enum Intent {
        case selectedImage(Data?)
        case editProfile
        case blockCharacters(String)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .selectedImage(let imageData):
            state.selectedImageData = imageData
            
        case .blockCharacters(let newValue):
            // 제거할 문자 집합 정의
            let block = CharacterSet(charactersIn: ".,?*-@")
            // 입력값에서 해당 문자 제거
            let filtered = newValue.components(separatedBy: block).joined()
            if filtered != newValue {
                state.nickname = filtered
            }
            
        case .editProfile:
            Task {
                do {
                    // 프로필 이미지 업로드
                    guard let selectedImageData = state.selectedImageData else { return }
                    guard let profileImageURL = try await NetworkService.shared.postProfileImage(userId: state.userId, image: selectedImageData)?.profileImage else { return }
                
                    let query = ProfileEditQuery(nick: state.nickname, profileImage: profileImageURL, introduction: state.introduction)
          
                    let _ = try await NetworkService.shared.putProfileEdit(query: query)
                    state.isEnded = true
                } catch {
                    print(error)
                }
            }
        }
    }
}

