//
//  ProfileView.swift
//  Mot
//
//  Created by 김정윤 on 7/30/25.
//

import SwiftUI
import PhotosUI

struct ProfileView: View {
    @State private var pickerItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    @StateObject private var store = ProfileStore()
    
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
                .scrollDismissesKeyboard(.immediately)
                .refreshable {
                    store.send(.viewOnAppear) // 새로고침 시 뷰 다시 불러오기
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.top)
            .background(.gray15)
        }
        .onAppear {
            store.send(.viewOnAppear)
        }
        .sheet(isPresented: $store.state.isPresentingReviewView) {
            reviewView()
                .presentationDetents([.medium])
                .padding(.horizontal, 20)
                .onAppear {
                    store.send(.reviewViewAppear)
                }
                .onDisappear {
                    store.send(.reviewViewDisappear)
                    pickerItem = nil
                    selectedImage = nil
                }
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
        let profileImageURL = store.state.profile.profileImage
        
        return ZStack {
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
            
            
            if let profileImageURL {
                CustomKFImage(url: profileImageURL)
                    .asProfileImageView()
            } else {
                ProfileDefaultImageView()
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
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 12)
                .fill(.white)
            
            VStack(alignment: .center, spacing: 16) {
                profileIntroductionView()
                totalAmountView()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 20)
            
            NavigationLink {
                ProfileEditView(profile: store.state.profile)
            } label: {
                Text("수정")
                    .font(.regularCaption1)
                    .foregroundStyle(.gray60)
                    .padding(.vertical, 4)
                    .padding(.horizontal, 8)
                    .overlay {
                        Capsule()
                            .stroke(.rosyPink, lineWidth: 1)
                    }
                    .clipShape(Capsule())
                    .padding(.top)
                    .padding(.trailing)
            }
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
            Text(store.state.profile.nickname)
                .font(.boldTitle1)
                .foregroundStyle(.gray90)
                .frame(height: 24)
            
            Text(store.state.profile.introduction)
                .font(.regularCaption1)
                .foregroundStyle(.gray60)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
            
            HStack(spacing: 8) {
                ForEach(Array(store.state.top3CategoryName.enumerated()), id: \.offset) { idx, item in
                    tagView("\(idx+1)위 \(item)")
                }
            }
        }
        
    }
    
    // MARK: TotalAmountView
    private func totalAmountView() -> some View {
        ZStack {
            StrokedRoundedRectangle()
            
            HStack {
                Spacer()
                totalAmountView(.totalAmount)
                
                Spacer()
                ZStack { }
                    .frame(width: 1, height: 32)
                    .background(.gray30)
                Spacer()
                
                totalAmountView(.totalPoint)
                Spacer()
            }
            .padding()
        }
        .padding(.horizontal, 8)
    }
    
    // MARK: TotalAmountView
    private func totalAmountView(_ type: ProfileAmountType) -> some View {
        VStack {
            Image(ImgName.Icon.won.rawValue)
                .renderingMode(.template)
                .resizable()
                .frame(width: 28, height: 28)
                .foregroundStyle(.dustGreen)
            Text(type == .totalAmount ? store.state.totalAmount: store.state.totalPoint)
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
            
            ForEach(Array(store.state.orderList.enumerated()), id: \.element.orderID) { idx, item in
                NavigationLink {
                    LazyView(ActivityDetailView(activityId: item.activity.activityID))
                } label: {
                    myActivityCellView(item)
                        .padding(.bottom, idx == store.state.orderList.count - 1 ? 80 : 0)
                }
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
                      button: TitleButton.sortOrder(store.state.orderSortType)) {
                store.send(.sortOrder)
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
                
                TextField(text: Binding(get: { store.state.searchKeyword },
                                        set: { store.send(.typing($0)) })) {
                    Text("내 액티빅티를 검색해보세요")
                        .font(.mediumBody2)
                        .foregroundStyle(.gray75)
                }
                                        .font(.mediumBody2)
                                        .onChange(of: store.state.searchKeyword) { newValue in
                                            store.send(.search(newValue))
                                        }
            }
            .padding(.horizontal)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(.white)
    }
    
    // MARK: MyActivityCellView
    private func myActivityCellView(_ item: MyOrderModel) -> some View {
        ZStack {
            StrokedRoundedRectangle()
            VStack(spacing: 12) {
                myActivityContentView(item)
                reviewButtonView(item)
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: MyActivityContentView
    private func myActivityContentView(_ item: MyOrderModel) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text(item.activity.title)
                    .font(.boldTitle1)
                    .foregroundStyle(.gray75)
                
                Text(item.reservationDateAndCategory)
                    .font(.mediumCaption1)
                    .foregroundStyle(.gray45)
                
                HStack {
                    Text(item.activity.country)
                        .font(.boldBody3)
                        .foregroundStyle(.gray60)
                    Text("\(item.activity.price)원")
                        .font(.boldBody3)
                        .foregroundStyle(.rosyPink)
                }
            }
            
            Spacer()
            
            if item.activity.isVideo {
                CustomVideoView(videoURL: item.activity.thumbnail, isPlaying: .constant(false))
                    .disabled(true)
                    .asRoundedThumbnailView()
            } else {
                CustomKFImage(url: item.activity.thumbnail)
                    .asRoundedThumbnailView()
            }
        }
    }
    
    // MARK: ReviewButtonView
    private func reviewButtonView(_ item: MyOrderModel) -> some View {
        StrokedRoundedRectangle()
            .frame(height: 40)
            .overlay {
                if let review = item.review {
                    HStack {
                        Image(ImgName.Button.starFill.rawValue)
                            .renderingMode(.template)
                            .resizable()
                            .frame(width: 20, height: 20)
                            .foregroundStyle(.rosyPink)
                        
                        Text(review.rating.formatted())
                            .font(.boldBody1)
                            .foregroundStyle(.gray75)
                    }
                } else {
                    Text("리뷰 작성")
                        .font(.boldBody1)
                        .foregroundStyle(item.isCompletedReservation ? .rosyPink : .gray45)
                }
            }
            .debounce {
                if let review = item.review {
                    print("이미 리뷰 있음")
                    store.send(.selectedReview(acitivity: item.activity,
                                               reviewId: review.id))
                } else {
                    if item.isCompletedReservation {
                        print("리뷰 작성 가능")
                        store.send(.selectActivityForReview(activity: item.activity,
                                                            orderCode: item.orderCode))
                    } else {
                        print("아직 리뷰 못행")
                    }
                }
            }
    }
    
    // MARK: ReviewView
    private func reviewView() -> some View {
        VStack(spacing: 20){
            reviewNavigationBarView()
            
            HStack(alignment: .center, spacing: 16) {
                VStack(alignment: .center, spacing: 12) {
                    Text(store.state.selectedActivityForReview.title)
                        .font(.boldTitle1)
                        .foregroundStyle(.gray90)
                    
                    StarRatingView(rate: $store.state.reviewRate,
                                   isEditMode: store.state.isEditReviewMode) { rate in
                        store.send(.reviewRate(rate))
                    }
                }
                
                reviewImagePickerView()
            }
            
            StrokedTextEditor(text: $store.state.reviewContent)
                .disabled(!store.state.isEditReviewMode)
        }
    }
    
    private func reviewAcitivityTitleView(_ text: String) -> some View {
        Text(text)
            .font(.boldTitle1)
            .foregroundStyle(.gray90)
    }
    
    // MARK: ReviewNavigationBarView
    private func reviewNavigationBarView() -> some View {
        HStack {
            Button {
                store.send(.cancelReview)
            } label: {
                Text("취소")
                    .font(.mediumBody2)
                    .foregroundStyle(.gray75)
            }
            
            Spacer()
            
            if !store.state.isEditReviewMode {
                readReviewModeNavigationBarView()
            } else {
                Text("저장")
                    .font(.mediumBody2)
                    .foregroundStyle(.gray75)
                    .debounce {
                        if let _ = store.state.reviewDetail {
                            store.send(.updateReview)
                        } else {
                            store.send(.postReview)
                        }
                    }
            }
        }
    }
    
    // MARK: ReadReviewModeNavigationBarView
    private func readReviewModeNavigationBarView() -> some View {
        HStack {
            Text("편집")
                .font(.mediumBody2)
                .foregroundStyle(.gray75)
                .debounce {
                    store.send(.reviewEditModeOn)
                }
            
            Text("삭제")
                .font(.mediumBody2)
                .foregroundStyle(.red)
                .debounce {
                    store.send(.deleteReviewTapped)
                }
                .alert("리뷰 삭제", isPresented: $store.state.isPresentingdeleteReviewAlertView) {
                    Button(role: .cancel, action: {}) {
                        Text("취소")
                    }
                    
                    Button(role: .destructive) {
                        print("tap delete")
                    } label: {
                        Text("삭제")
                    }
                }
        }
    }
    
    private func reviewImagePickerView() -> some View {
        let imageURL = store.state.reviewDetail?.reviewImageURL
        
        return PhotosPicker(selection: $pickerItem, matching: .images) {
            if let selectedImage {
                // 새로 선택한 이미지가 있다면
                Image(uiImage: selectedImage)
                    .resizable()
                    .asRoundedThumbnailView(size: 120)
                    .aspectRatio(contentMode: .fit)
            } else if let imageURL {
                // 서버에 저장된 기존 이미지
                CustomKFImage(url: imageURL)
                    .asRoundedThumbnailView(size: 120)
                    .aspectRatio(contentMode: .fit)
            } else {
                // 아무것도 없을 때 placeholder
                Image(systemName: "photo")
                    .foregroundStyle(.white)
                    .asRoundedThumbnailView(size: 120)
            }
        }
        .onChange(of: pickerItem) { newPhoto in
            guard let newPhoto else { return }
            newPhoto.loadTransferable(type: Data.self) { result in
                switch result {
                case .success(let data):
                    if let data, data.isEnableImage {
                        guard let newImage = UIImage(data: data) else { return }
                        DispatchQueue.main.async {
                            selectedImage = newImage
                            store.send(.selectedReviewImageData(data))
                        }
                    }
                case .failure:
                    print("failed")
                }
            }
        }
        .disabled(!store.state.isEditReviewMode)
    }
}

