//
//  HomeView.swift
//  Mot
//
//  Created by 김정윤 on 7/30/25.
//

import SwiftUI

struct HomeView: View {
    @ObservedObject private var store: HomeStore = HomeStore()
    @BundleWrapper(BundleData.baseURL) private var baseURL
    
    var body: some View {
        ZStack {
            Color.gray15
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    filteringView
                        .padding(.top, 16)
                    
                    newActivityView
                    
                    locationPostView
                }
            }
            .navigationBarItems(leading: logoView)
            .navigationBarItems(trailing: navigationBarTrailingView)
            .onAppear {
                store.send(.onAppear)
            }
        }
        .padding(.bottom, 60)
        .navigationDestination(isPresented: $store.state.isShowingAllActivityView.isShowing) {
            ActivityView(
                category: store.state.isShowingAllActivityView.category,
                country: store.state.isShowingAllActivityView.country
            )
        }
        .navigationDestination(isPresented: $store.state.isShowingActivityDetailView.isShowing) {
            // TODO: 액티비티 디테일 뷰로 전환 (isShowingActivityDetailView.id 활용 가능, activityID)
            EmptyView()
        }
        .navigationDestination(isPresented: $store.state.isShowingPostDetail.isShowing) {
            // TODO: 게시글 디테일 뷰로 전환 (isShowingPostDetail.id 활용 가능, postID)
            EmptyView()
        }
    }
}

// MARK: Navigation Bar Item
extension HomeView {
    private var logoView: some View {
        Text("mot.")
            .font(.title2)
            .foregroundStyle(.rosyPink)
    }
    
    private var navigationBarTrailingView: some View {
        HStack {
            Button {
                // TODO: 알림 뷰 전환 액션 send
            } label: {
                Image(ImgName.NavigationBar.noti.rawValue)
                    .frame(width: 28, height: 28)
            }

            Button {
                store.send(.searchBtnTapped)
            } label: {
                Image(ImgName.NavigationBar.search.rawValue)
                    .frame(width: 28, height: 28)
            }
        }
        .foregroundStyle(.gray75)
    }
}

// MARK: Filtering View
extension HomeView {
    private var filteringView: some View {
        ScrollView(.horizontal) {
            LazyHStack {
                ForEach(Category.allCases, id: \.self) { category in
                    if category == .none {
                        countryBottonView
                    } else {
                        categoryCellView(category)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .scrollIndicators(.hidden)
    }
    
    private var countryBottonView: some View {
        Button {
            store.send(.countryToggleBtnTapped)
        } label: {
            HStack(spacing: 2) {
                Text("나라")
                Image(ImgName.Button.chevronDown.rawValue)
                    .resizable()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(.gray75)
            }
        }
        .asBorderd()
    }
    
    private func categoryCellView(_ category: Category) -> some View {
        Button {
            store.send(.selectedCategory(category))
        } label: {
            Text(category.rawValue)
                .font(store.state.currentCategory == category ? .boldBody3 : .mediumBody3)
                .foregroundStyle(store.state.currentCategory == category ? .deepRosy : .gray75)
        }
        .asBorderd(store.state.currentCategory == category)
    }
}

// MARK: Activity View
extension HomeView {
    var newActivityView: some View {
        VStack {
            TitleView(title: "New 액티비티", button: .viewAll) {
                store.send(.allActivityBtnTapped)
            }
            
            GeometryReader { geo in
                let centerCardSize: CGFloat = 300
                let sideCardSize: CGFloat = 260
                let spacing: CGFloat = 8
                let totalWidth = CGFloat(store.state.newActivityList.count - 1) * (sideCardSize + spacing) + centerCardSize // HStack 전체 너비
                
                HStack(spacing: spacing) {
                    ForEach(Array(zip(store.state.newActivityList.indices, store.state.newActivityList)), id: \.0) { index, item in
                        newActivityCardView(item, isCurrent: index == store.state.currentActivityIndex)
                    }
                }
                .frame(width: totalWidth)
                .offset(x:
                            -CGFloat(store.state.currentActivityIndex) * (sideCardSize + spacing)
                        + (centerCardSize - sideCardSize)/2
                        + store.state.dragOffset
                )
                .padding(.horizontal, (geo.size.width - centerCardSize) / 2 - spacing * 2)
                .gesture(carouselDragGesture(centerCardSize))
            }
            .frame(height: 300)
        }
    }
    
    private func newActivityCardView(_ item: NewActivityModel, isCurrent: Bool) -> some View {
        ZStack {
            Group {
                if item.thumbnail.suffix(3) == "mp4" {
                    CustomVideoView(videoURL: URL(string: baseURL + item.thumbnail)!, isPlaying: false)
                } else {
                    CustomKFImage(url: URL(string: baseURL + item.thumbnail))
                }
            }
            .frame(width: isCurrent ? 300 : 260, height: isCurrent ? 300 : 260)
            .clipShape(RoundedRectangle(cornerRadius: isCurrent ? 24 : 22))
            
            activityContentView(item)
                .frame(width: isCurrent ? 300 : 260, height: isCurrent ? 300 : 260)
        }
    }
    
    private func activityContentView(_ item: NewActivityModel) -> some View {
        VStack(alignment: .leading) {
            if item.country != .none {
                locationView(item.country)
                    .padding(.top, 16)
                    .padding(.leading, 16)
            }
            
            Spacer()
            
            VStack(alignment: .leading) {
                Text(item.title)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .lineLimit(0)
                    .padding(.trailing, 20)
                
                HStack(spacing: 2) {
                    Image(ImgName.Icon.won.rawValue)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 16, height: 16)
                        .foregroundStyle(.white)
                    
                    Text(item.price.formatted() + "원")
                        .font(.subTitle)
                        .foregroundStyle(.gray15)
                    
                    Spacer()
                }
                
                // MARK: description View
            }
            .padding(.bottom, 20)
            .padding(.leading, 20)
        }
        .frame(maxWidth: .infinity)
    }
    
    private func locationView(_ country: Country) -> some View {
        HStack(spacing: 2) {
            Image(ImgName.Icon.location.rawValue)
                .renderingMode(.template)
                .resizable()
                .frame(width: 12, height: 12)
                .foregroundStyle(.white)
            
            Text(country.rawValue)
                .font(.mediumBody3)
                .foregroundStyle(.gray15)
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 6)
        .frame(height: 20)
        .overlay {
            RoundedCorner(radius: 10, corners: .allCorners)
                .fill(.gray30.opacity(0.5))
            
        }
        
    }
    
    private func carouselDragGesture(_ centerCardSize: CGFloat) -> some Gesture {
        DragGesture()
            .onChanged { value in
                store.send(.dragActivity(value.translation.width)) // 움직인 양 (좌: 음수, 우: 양수)
            }
            .onEnded { value in
                let currentDrageDistance = value.translation.width
                let minimumDistance = centerCardSize / 3
                let listCount = store.state.newActivityList.count
                let currentIndex = store.state.currentActivityIndex
                var newIndex = store.state.currentActivityIndex

                if currentDrageDistance > minimumDistance { // 오른쪽으로 minimum 보다 더 드래그 -> 이전 아이템
                    newIndex = max(currentIndex - 1, 0)
                } else if currentDrageDistance < -minimumDistance { // 왼쪽으로 minimum 보다 더 드래그 -> 다음 아이템
                    newIndex = min(currentIndex + 1, listCount - 1)
                }
                
                withAnimation(.easeInOut) {
                    store.send(.updateActivityIndex(newIndex))
                    store.send(.dragActivity(0))
                }
                
                if newIndex == 0 { // 다음 아이템이 마지막 요소라면
                    store.send(.updateActivityIndex(listCount - 2))
                } else if newIndex == listCount - 1 { // 다음 아이템이 첫번째 요소라면
                    store.send(.updateActivityIndex(1))
                }
            }
    }
}

// MARK: Location Post View
extension HomeView {
    private var locationPostView: some View {
        VStack(spacing: 0) {
            TitleView(title: "액티비티 포스트", button: .sort(store.state.currentSortType)) {
                store.send(.postSortBtnTapped)
            }
                      
            Divider()
                .background(.lightRosy)
            
            Group {
                distanceView
                    .padding(.vertical, 12)
                
                postListView
            }
            .background(.white)
        }
    }
    
    private var distanceView: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("Distance")
                    .foregroundStyle(.gray45)
                
                Text(store.state.currentDistanceText)
                    .foregroundStyle(.rosyPink)
            }
            .font(.boldBody3)
            
            progressView
        }
        .padding(.horizontal, 20)
    }
    
    private var progressView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.lightRosy, lineWidth: 1)
                .frame(height: 36)
                .background(.gray15)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            
            GeometryReader { geo in
                let width = geo.size.width
                let minBarWidth: CGFloat = 10
                let realWidth = width - minBarWidth
                
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(.gray30)
                    
                    RoundedRectangle(cornerRadius: 5)
                        .fill(.rosyPink)
                        .frame(width: minBarWidth + store.state.progressRatio * realWidth, height: 10)
                        .animation(.easeOut(duration: 0.15), value: store.state.currentDistance)
                    
                    Circle()
                        .fill(.white)
                        .frame(width: 4, height: 4)
                        .padding(.trailing, 3)
                        .background(
                            Circle()
                                .fill(Color.white.opacity(0.0001))
                                .frame(width: 44, height: 44) // 제스쳐 적용 범위를 늘리기 위함
                        )
                        .offset(x: minBarWidth + store.state.progressRatio * realWidth - 7)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    let locationX = min(max(minBarWidth, value.location.x), width)
                                    let rawProgress = (locationX - minBarWidth) / realWidth
                                   
                                    store.send(.dragProgress(rawProgress))
                                }
                                .onEnded { _ in
                                    withAnimation(.easeOut(duration: 0.3)) {
                                        store.send(.updateProgressValue(store.state.progressRatio))
                                    }
                                }
                        )
                }
            }
            .frame(height: 10)
            .padding(.horizontal, 20)
        }
    }
    
    private var postListView: some View {
        LazyVStack {
            ForEach(store.state.locationPostList, id: \.self) { item in
                VStack {
                    postHeaderView(item)
                    
                    postImageListView(item.files)
                        .padding(.vertical, 12)
                    
                    postContentView(item)
                        .padding(.bottom, 20)
                    
                    Divider()
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .onAppear {
                    guard item == store.state.locationPostList.last else { return }
                    
                    store.send(.updatePostList)
                }
            }
        }
    }
    
    private func postHeaderView(_ item: LocationPostModel) -> some View {
        HStack(alignment: .center, spacing: 1) {
            if let profileImgString = item.profileImage {
                CustomKFImage(url: URL(string: baseURL + profileImgString))
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())
            } else {
                Circle()
                    .fill(.gray30)
                    .frame(width: 32, height: 32)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.nick)
                    .font(.semiboldCaption1)
                    .foregroundStyle(.gray90)
                
                Text(item.createdAt)
                    .font(.mediumCaption2)
                    .foregroundStyle(.gray60)
            }
            .padding(.vertical, 1)
            .padding(.leading, 8)
            
            Spacer()
            
            Button {
                store.send(.postScrapBtnTapped(item))
            } label: {
                Image((item.isLike ? ImgName.Button.scrapFill : ImgName.Button.scrapEmpty).rawValue)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(item.isLike ? .yellowGold : .gray60)
            }
        }
        .padding(.leading, 2)
    }
    
    private func postImageListView(_ files: [String]) -> some View {
        Group {
            switch files.count {
            case 1: singleImageView(files)
            case 2: doubleImgaeView(files)
            case 3...: gridImageView(files)
            default: EmptyView()
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    
    private func thumbnailView(_ urlString: String) -> some View {
        return Group {
            if urlString.suffix(3) == "mp4" {
                if let url = URL(string: baseURL + urlString) {
                    CustomVideoView(videoURL: url, isPlaying: false)
                }
            } else {
                CustomKFImage(url: URL(string: baseURL + urlString))
            }
        }
    }
    
    private func singleImageView(_ image: [String]) -> some View {
        return thumbnailView(image[0])
            .frame(height: 160)
    }
    
    private func doubleImgaeView(_ images: [String]) -> some View {
        return Group {
            HStack(spacing: 4) {
                thumbnailView(images[0])
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                thumbnailView(images[1])
                    .clipShape(RoundedRectangle(cornerRadius: 4))
            }
            .frame(height: 160)
        }
    }
    
    private func gridImageView(_ images: [String]) -> some View {
        HStack(spacing: 4) {
            thumbnailView(images[0])
                .clipShape(RoundedRectangle(cornerRadius: 4))
            
            VStack(spacing: 4) {
                thumbnailView(images[1])
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                thumbnailView(images[2])
                    .clipShape(RoundedRectangle(cornerRadius: 4))
            }
        }
        .frame(height: 160)
    }
    
    private func postContentView(_ item: LocationPostModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(item.title)
                .font(.boldBody3)
                .foregroundStyle(.gray90)
            
            Text(item.content)
                .font(.regularCaption1)
                .foregroundStyle(.gray60)
            
            HStack(spacing: 10) {
                postTagView(item.country.rawValue, ImgName.Icon.location.rawValue)
                postTagView(item.activityTitle)
                Spacer()
            }
            
        }
    }
    
    private func postTagView(_ title: String, _ image: String? = nil) -> some View {
        HStack(spacing: 4) {
            if let image {
                Image(image)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 12, height: 12)
                    .foregroundStyle(.rosyPink)
            }
            
            Text(title)
                .font(.semiboldCaption1)
                .foregroundStyle(.rosyPink)
                .lineLimit(1)
        }
        .padding(.vertical, 2)
        .padding(.horizontal, 7)
        .background(.gray15)
        .frame(height: 20)
        .overlay {
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.lightRosy, lineWidth: 1)
        }
    }
}
