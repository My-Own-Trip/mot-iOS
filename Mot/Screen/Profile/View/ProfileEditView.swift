//
//  ProfileEditView.swift
//  Mot
//
//  Created by 김정윤 on 8/16/25.
//

import SwiftUI
import PhotosUI

struct ProfileEditView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedProfileImageItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
  
    @StateObject private var store: ProfileEditStore
    
    init(profile: ProfileModel) {
        _store = StateObject(wrappedValue: ProfileEditStore(profile: profile))
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            VStack(alignment: .center, spacing: 24) {
                titleView()
                profileImageView()
                nicknameTextFieldView()
                StrokedTextEditor(text: $store.state.introduction, bgColor: .gray15)
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 20)
        .background(.gray15)
        .toolbarRole(.editor)
        .navigationBar(leading: {}) {
            Text("저장")
                .font(.regularBody1)
                .foregroundStyle(store.state.isEnabled ? .rosyPink : .gray60)
                .debounce {
                    if store.state.isEnabled {
                        store.send(.editProfile)
                    }
                }
        }
        .onChange(of: store.state.isEnded) { newValue in
            if newValue {
                dismiss()
            }
        }
    }
}

extension ProfileEditView {
    // MARK: TitleView
    private func titleView() -> some View {
        Text("PROFILE EDIT")
            .font(.title2)
            .foregroundColor(.rosyPink)
    }
    
    // MARK: NicknameTextFieldView
    private func nicknameTextFieldView() -> some View {
        TextField(store.state.nickname, text: $store.state.nickname)
            .frame(height: 44)
            .padding(.horizontal)
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.rosyPink, lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .onChange(of: store.state.nickname) { newValue in
                // 닉네임에 ., ,, ?, *, -, @ 사용못함 = 입력 못하게 해버리기 
                store.send(.blockCharacters(newValue))
            }
    }
    
    // MARK: ProfileImageView
    private func profileImageView() -> some View {
        let profileImageURL = store.state.profileImageURL
        
        return ZStack {
            ShadowStrokedCircle()
            
            PhotosPicker(selection: $selectedProfileImageItem, matching: .images) {
                if let profileImageURL, selectedImage == nil { // 사용자 설정 프로필 이미지가 있고 지금 선택한 이미지가 없는 경우에만 
                    CustomKFImage(url: profileImageURL)
                        .asProfileImageView(isEditView: true)
                } else {
                    ProfileDefaultImageView(isEditView: true, uiImage: $selectedImage)
                }
            }
            .onChange(of: selectedProfileImageItem) { newPhoto in
                guard let newPhoto else { return }
                newPhoto.loadTransferable(type: Data.self) { result in
                    switch result {
                    case .success(let data):
                        if let data, data.isEnableImage { // 데이터가 존재하고 그 데이터의 이미지가 png나 jpeg라면
                            guard let newImage = UIImage(data: data) else { return }
                            DispatchQueue.main.async {
                                selectedImage = newImage
                                guard let compressedImageData = newImage.compressedImageData else {
                                    // 압축한 이미지가 1mb가 넘는 경우
                                    // - 추후 토스트 메시지 보이게 하기
                                    selectedImage = nil // 현재 이미지로는 프로필 불가하니까 변경 못하게
                                    store.send(.selectedImage(nil))
                                    selectedProfileImageItem = nil // 갤러리에서 선택한 이미지 없게
                                    return
                                }
                                // 압축한 이미지가 1mb가 넘지 않는 경우
                                store.send(.selectedImage(compressedImageData))
                            }
                        }
                    case .failure:
                        print("failed")
                    }
                }
            }
        }
        .padding(.top, 8)
    }
}
