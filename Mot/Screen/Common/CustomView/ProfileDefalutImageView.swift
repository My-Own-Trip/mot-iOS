//
//  ProfileDefalutImageView.swift
//  Mot
//
//  Created by 김정윤 on 8/16/25.
//

import SwiftUI

struct ProfileDefaultImageView: View {
    private var isEditView: Bool
    @Binding var uiImage: UIImage?   // ✅ Binding으로 받아오기
    
    init(isEditView: Bool = false, uiImage: Binding<UIImage?> = .constant(nil)) {
        self.isEditView = isEditView
        self._uiImage = uiImage
    }
    
    @ViewBuilder
    var body: some View {
        if isEditView { // 프로필 변집뷰면서 사용자가 이미지를 수정하려고 선택한 경우
            if let uiImage = uiImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .frame(width: 136, height: 136)
                    .aspectRatio(contentMode: .fit)
                    .asProfileImageView(isEditView: isEditView)
            } else { // 프로필 변집뷰면서 사용자가 선택한 이미지가 없는 경우
                Image(ImgName.Button.camera.rawValue)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 60, height: 60)
                    .foregroundStyle(.white)
                    .asProfileImageView(isEditView: isEditView)
            }
        } else { // 프로필뷰에서 사용자 프로필 이미지가 없는 경우 
            Image(ImgName.TabBar.profileFill.rawValue)
                .renderingMode(.template)
                .resizable()
                .frame(width: 60, height: 60)
                .foregroundStyle(.white)
                .asProfileImageView(isEditView: isEditView)
        }
    }
}

