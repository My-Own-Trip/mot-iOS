//
//  CustomTabBar.swift
//  Mot
//
//  Created by 김정윤 on 8/12/25.
//

import SwiftUI

struct CustomTabBar: View {
    @Binding var selectedTab: TabItem
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            ZStack {
                // 배경
                Color.white
                    .clipShape(RoundedCorner(radius: 44, corners: [.topLeft, .topRight]))
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: -2)
                
                // 아이콘들
                HStack(spacing: 60) {
                    ForEach(TabItem.allCases, id: \.self) { tab in
                        // 탭 아이템
                        Button {
                            selectedTab = tab
                        } label: {
                            Image(selectedTab == tab ? tab.selectedImage : tab.unselectedImage)
                                .renderingMode(.template)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 32, height: 32)
                                .foregroundColor(selectedTab == tab ? .rosyPink : .gray60)
                        }
                    }
                }
                .padding(.top, 12)
                .padding(.bottom, safeAreaInsets.bottom > 0 ? safeAreaInsets.bottom : 12) // safeArea만큼 올려주기
            }
            .frame(height: 80 + safeAreaInsets.bottom) // 높이는 80 + safeArea
        }
        .edgesIgnoringSafeArea(.bottom) // 탭바 safeArea에 붙게
    }
    
    // 안전 영역 값 가져오기
    private var safeAreaInsets: UIEdgeInsets {
        UIApplication.shared.windows.first?.safeAreaInsets ?? .zero
    }
}
