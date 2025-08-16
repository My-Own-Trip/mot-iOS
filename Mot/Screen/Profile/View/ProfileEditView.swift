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
        .navigationBar(leading: {}) {
            Text("저장")
                .font(.regularBody1)
                .foregroundStyle(store.state.isEnabled ? .rosyPink : .gray60)
                .debounce {
                    if store.state.isEnabled {
                        
                    }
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
    }
    
    // MARK: ProfileImageView
    private func profileImageView() -> some View {
        let profileImageURL = store.state.profileImageURL
        
        return ZStack {
            ShadowStrokedCircle()
            
            PhotosPicker(selection: $selectedProfileImageItem, matching: .images) {
                if let profileImageURL {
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
                                store.send(.selectedImage(data))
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
