//
//  ProfileDefalutImageView.swift
//  Mot
//
//  Created by 김정윤 on 8/16/25.
//

import SwiftUI

struct ProfileDefalutImageView: View {
    private var isEditView: Bool
    
    init(isEditView: Bool = false) {
        self.isEditView = isEditView
    }
    
    var body: some View {
        Image(isEditView ? ImgName.Button.camera.rawValue : ImgName.TabBar.profileFill.rawValue)
            .renderingMode(.template)
            .resizable()
            .frame(width: 60, height: 60)
            .foregroundStyle(.white)
            .asProfileImageView(isEditView: isEditView)
    }
}
