//
//  ProfileView.swift
//  Mot
//
//  Created by 김정윤 on 7/30/25.
//

import SwiftUI
import PhotosUI

struct ProfileView: View {
    @State private var selectedImage: PhotosPickerItem? = nil
    @State private var keyword = ""
    
    var body: some View {
        ZStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 20) {
                navigationTitleView()
                
                ScrollView(.vertical) {
                    VStack(spacing: 24) {
                        profileImageView()
                        profileContentView()
                        myActivityListView()
                    }
                }
                .padding(.bottom, 100)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.top)
            .background(.gray15)
        }
        
    }
    
}

extension ProfileView {
    // MARK: NavigationTitleView
    private func navigationTitleView() -> some View {
        ZStack {
            // 가운데 텍스트
            Text("PROFILE")
                .font(.title2)
                .foregroundColor(.rosyPink)
            
            // 오른쪽 아이콘
            HStack {
                Spacer()
                Image(ImgName.NavigationBar.setting.rawValue)
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 28, height: 28)
                    .foregroundColor(.gray45)
            }
        }
        .padding(.horizontal)
        .padding(.top)
        .frame(height: 44)
        .background(.gray15)
    }
    
    // MARK: ProfileImageView
    private func profileImageView() -> some View {
        ZStack {
            Circle()
                .fill(.white)
                .frame(width: 160, height: 160)
                .overlay {
                    Circle()
                        .stroke(lineWidth: 1)
                        .foregroundStyle(.lightRosy)
                }
                .clipShape(Circle())
                .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
            
            PhotosPicker(selection: $selectedImage) {
                Image(systemName: "star.fill")
                    .clipShape(Circle())
                    .frame(width: 136, height: 136)
                    .background(.gray)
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
        .padding(.top, 8)
    }
    
    // MARK: TagView
    private func tagView(_ title: String) -> some View {
        Text(title)
            .font(.boldBody3)
            .foregroundStyle(.white)
            .padding(.vertical, 8)
            .padding(.horizontal, 14)
            .background(.rosyPink)
            .clipShape(Capsule())
    }
    
    // MARK: ProfileContentView
    private func profileContentView() -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(.white)
            
            VStack(alignment: .center, spacing: 16) {
                profileIntroductionView()
                totalAmountView()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 20)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(lineWidth: 1)
                .foregroundStyle(.rosyPink)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 20)
    }
    
    // MARK: ProfileIntroductionView
    private func profileIntroductionView() -> some View {
        VStack(spacing: 16) {
            Text("씩씩한 새싹이")
                .font(.boldTitle1)
                .foregroundStyle(.gray90)
                .frame(height: 24)
            
            Text("액티빅티를 즐기고 기록하는 것을 좋아하는 새싹이입니다.")
                .font(.regularCaption1)
                .foregroundStyle(.gray60)
                .frame(height: 20)
            
            HStack(spacing: 8) {
                tagView("1위 투어")
                tagView("2위 액티비티")
                tagView("3위 체험")
            }
        }
    }
    
    // MARK: TotalAmountView
    private func totalAmountView() -> some View {
        ZStack {
            StrokedRoundedRectangle()
            
            HStack {
                Spacer()
                totalView(.totalAmount)
                
                Spacer()
                ZStack { }
                    .frame(width: 1, height: 32)
                    .background(.gray30)
                Spacer()
                
                totalView(.totalPoint)
                Spacer()
            }
            .padding()
        }
        .padding(.horizontal, 8)
    }
    
    // MARK: PriceView
    private func totalView(_ type: ProfileAmountType) -> some View {
        VStack {
            Image(ImgName.Icon.won.rawValue)
                .renderingMode(.template)
                .resizable()
                .frame(width: 28, height: 28)
                .foregroundStyle(.dustGreen)
            Text("1,342,545원")
                .font(.boldBody3)
                .foregroundStyle(.gray75)
            Text(type.title)
                .font(.mediumCaption1)
                .foregroundStyle(.gray45)
        }
    }
    
    // MARK: MyActivityListView
    private func myActivityListView() -> some View {
        VStack(spacing: 20) {
            myActivityListHeaderView()
            
            ForEach(0..<5) { idx in
                myActivityCellView()
            }
        }
        .background(.white)
    }
    
    // MARK: MyActivityListHeaderView
    private func myActivityListHeaderView() -> some View {
        VStack(spacing: 4) {
            Divider()
                .background(.rosyPink)
            
            TitleView(title: .myActivity,
                      foreGroundColor: .gray45,
                      backgroundColor: .white,
                      button: TitleButton.sort(.createdAt)) {
                print("sort btn tapped")
            }
            searchBarView()
        }
    }
    
    // MARK: SearchBarView
    private func searchBarView() -> some View {
        ZStack {
            Capsule()
                .fill(.white)
                .frame(height: 44)
                .overlay {
                    Capsule()
                        .stroke(lineWidth: 1)
                        .foregroundStyle(.rosyPink)
                }
                .clipShape(Capsule())
            
            HStack {
                Image(ImgName.NavigationBar.search.rawValue)
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(.deepRosy)
                    .frame(width: 20, height: 20)
                
                TextField(text: $keyword) {
                    Text("내 액티빅티를 검색해보세요")
                        .font(.mediumBody2)
                        .foregroundStyle(.gray75)
                }
                .font(.mediumBody2)
            }
            .padding(.horizontal)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(.white)
    }
    
    // MARK: MyActivityCellView
    private func myActivityCellView() -> some View {
        ZStack {
            StrokedRoundedRectangle()
            VStack(spacing: 12) {
                myActivityContentView()
                reviewButtonView()
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: MyActivityContentView
    private func myActivityContentView() -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("겨울 새싹 스키 원정대")
                    .font(.boldTitle1)
                    .foregroundStyle(.gray75)
                
                Text("2025년 4월 21일 오후 3:00 (익사이팅)")
                    .font(.mediumCaption1)
                    .foregroundStyle(.gray45)
                
                HStack {
                    Text("스위스 융프라우")
                        .font(.boldBody3)
                        .foregroundStyle(.gray60)
                    Text("123,000원")
                        .font(.boldBody3)
                        .foregroundStyle(.rosyPink)
                }
            }
            
            Spacer()
            
            Image(systemName: "star.fill")
                .resizable()
                .frame(width: 80, height: 80)
                .background(.gray)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
    
    // MARK: ReviewButtonView
    private func reviewButtonView() -> some View {
        Button {
            print("review button tapped!")
        } label: {
            StrokedRoundedRectangle()
                .frame(height: 40)
                .overlay {
                    Text("리뷰 작성")
                        .font(.boldBody1)
                        .foregroundStyle(.gray45)
                        .hidden()
                    
                    HStack {
                        Image(ImgName.Button.starFill.rawValue)
                            .renderingMode(.template)
                            .resizable()
                            .frame(width: 20, height: 20)
                            .foregroundStyle(.rosyPink)
                        
                        Text("5.0")
                            .font(.boldBody1)
                            .foregroundStyle(.gray75)
                    }
                }
        }
    }
}
