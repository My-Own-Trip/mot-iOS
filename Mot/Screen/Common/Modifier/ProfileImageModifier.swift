//
//  ProfileImageModifier.swift
//  Mot
//
//  Created by 김정윤 on 8/12/25.
//

import Foundation
import SwiftUI

private struct ProfileImageModifier: ViewModifier {
    
    func body(content: Content) -> some View {
        content
            .clipShape(Circle())
            .frame(width: 136, height: 136)
            .background(.rosyPink)
            .clipShape(Circle())
            .overlay(alignment: .bottomTrailing) {
                ZStack {
                    Circle()
                        .fill(.white)
                        .frame(width: 36, height: 36)
                        .overlay {
                            Circle()
                                .stroke(lineWidth: 1)
                                .foregroundStyle(.lightRosy)
                        }
                        .clipShape(Circle())
                    
                    Image(ImgName.Button.camera.rawValue)
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: 20, height: 20)
                        .foregroundStyle(.rosyPink)
                }
            }
    }
}

extension View {
    func asProfileImageView() -> some View {
        modifier(ProfileImageModifier())
    }
}
