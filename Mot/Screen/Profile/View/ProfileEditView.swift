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
    @State private var introduction = ""
    @State private var selectedProfileImageItem: PhotosPickerItem? = nil
    @State private var nickname = ""
    @State private var profileImageURL: URL? = nil
    @State private var selectedImage: UIImage? = nil
    private var isEnabled: Bool {
        !introduction.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            VStack(alignment: .center, spacing: 24) {
                titleView()
                profileImageView()
                nicknameTextFieldView()
                StrokedTextEditor(text: $introduction, bgColor: .gray15)
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 20)
        .background(.gray15)
        .navigationBar(leading: {}) {
            Text("저장")
                .font(.regularBody1)
                .foregroundStyle(isEnabled ? .rosyPink : .gray60)
                .debounce {
                    if isEnabled {
                        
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
        TextField(nickname, text: $nickname)
            .frame(height: 44)
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.rosyPink, lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: ProfileImageView
    private func profileImageView() -> some View {
        ZStack {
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
