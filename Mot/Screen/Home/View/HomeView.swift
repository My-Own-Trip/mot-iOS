//
//  HomeView.swift
//  Mot
//
//  Created by 김정윤 on 7/30/25.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var store: HomeStore = HomeStore()
    
    var body: some View {
        ZStack {
            Color.gray15
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                ZStack(alignment: .topLeading) {
                    VStack(spacing: 0) {
                        filteringView
                            .padding(.top, 16)
                        
                        newActivityView
                        
                        TitleView(title: .exciting)
                            .padding(.top)
                        activityListView()
                            .padding(.bottom, 80)
                    }
                    
                    // 나라 토글 버튼 누르면 나라 필터링뷰 보이게
                    if store.state.isOpenCountryList {
                        countryFilterView()
                    }
                }
            }
            .disabled(store.state.isLoading)
            
            // 뷰 불러오는동안 로딩 화면
            if store.state.isLoading {
                LoadingView()
            }
        }
        .navigationBarItems(leading: logoView)
        .navigationBarItems(trailing: navigationBarTrailingView)
        .onAppear {
            store.send(.onAppear)
        }
        .padding(.bottom, 60)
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

            NavigationLink {
                LazyView(ActivitySearchView())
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
        }
        .asBorderd(store.state.currentCategory == category)
    }
}

// MARK: New Activity View
extension HomeView {
    var newActivityView: some View {
        VStack {
            TitleView(title: .newExciting)
            
            GeometryReader { geo in
                let centerCardSize: CGFloat = 300
                let sideCardSize: CGFloat = 260
                let spacing: CGFloat = 8
                let totalWidth = CGFloat(store.state.newActivityList.count - 1) * (sideCardSize + spacing) + centerCardSize // HStack 전체 너비
                
                HStack(spacing: spacing) {
                    ForEach(Array(zip(store.state.newActivityList.indices, store.state.newActivityList)), id: \.0) { index, item in
                        ZStack {
                            NavigationLink(destination: LazyView(ActivityDetailView(activityId: item.activityID)),
                                           tag: item, // selection과 item이 같아지면 Destination으로 이동 
                                           selection: $store.state.itemForDetail) {
                                EmptyView()
                            }
                            newActivityCardView(item, isCurrent: index == store.state.currentActivityIndex)
                                .onTapGesture {
                                    if !store.state.isDragging {
                                        store.send(.tappedNewActivityView(item))
                                    }
                                }
                        }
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
                if item.thumbnail.isVideo {
                    ZStack {
                        CustomVideoView(videoURL: item.thumbnail.thumbURL, isPlaying: .constant(false))
                            .disabled(true)
                        // 영상 재생 부분(가운데)까지 터치 인식되게 하기 위해 아주 옅은 fakeview
                        Rectangle()
                            .fill(.white.opacity(0.01))
                    }
                        
                } else {
                    CustomKFImage(url: item.thumbnail.thumbURL)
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
                store.send(.startDrag)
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
                
                store.send(.stopDrag)
            }
    }
}

// MARK: ActivityListView
extension HomeView {
    private func activityListView() -> some View {
        LazyVStack(spacing: 24) {
            ForEach(Array(store.state.activityList.enumerated()), id: \.offset) { idx, item in
                ActivityCellView(item, idx: idx, keepButtonAction: {
                    store.send(.keep(item, idx: idx))
                })
                .frame(width: 360)
                .onAppear {
                    if item.activityID == store.state.activityList.last?.activityID {
                        store.send(.loadMoreActivites)
                    }
                }
            }
        }
        .padding(.vertical)
        .frame(maxWidth: .infinity)
        .background(.gray15)
    }
}

// MARK: LoadingView
extension HomeView {
    // MARK: CountryFilterView
    private func countryFilterView() -> some View {
        VStack(spacing: 8) {
            ForEach(Country.allCases, id: \.self) { item in
                if item != .none {
                    Text(item.rawValue)
                        .asBorderd(store.state.currentCountry == item)
                        .debounce {
                            store.send(.selectedCountry(item))
                            store.send(.countryToggleBtnTapped)
                        }
                }
            }
        }
        .padding(.top, 56)
        .padding(.leading)
        .animation(.easeInOut, value: store.state.isOpenCountryList)
    }
}

// MARK: ActivityCellView
struct ActivityCellView: View {
    let item: ActivityModel
    let idx: Int
    let keepButtonAction: () -> Void
    @State private var isAppear: Bool = false

    init(_ item: ActivityModel, idx: Int, keepButtonAction: @escaping () -> Void) {
        self.item = item
        self.idx = idx
        self.keepButtonAction = keepButtonAction
    }
    
    @State private var isPlaying = false

    var body: some View {
        VStack(spacing: 12) {
            cellImageView(item)
            tapView(item)
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            isAppear = true
        }
        .onDisappear {
            isAppear = false
        }
    }

    // MARK: TapView
    private func tapView(_ item: ActivityModel) -> some View {
        NavigationLink {
            LazyView(ActivityDetailView(activityId: item.activityID))
        } label: {
            VStack {
                cellTitleView(item)
                cellDescView(item)
            }
        }
    }
    
    // MARK: CellImageView
    private func cellImageView(_ item: ActivityModel) -> some View {
        ZStack(alignment: .topLeading) {
            ZStack {
                if let url = item.thumbnails.first?.thumbURL, item.thumbnails.first?.isVideo ?? false {
                    if isAppear {
                        CustomVideoView(videoURL: url,  isPlaying: $isPlaying)
                            .overlay {
                                if !isPlaying {
                                    playButtonView()
                                }
                            }
                            .onDisappear {
                                isPlaying = false
                                isAppear = false
                            }
                    }
                } else {
                    CustomKFImage(url: item.thumbnails.first?.thumbURL)
                }
            }
            .frame(width: 360, height: 200)
            .aspectRatio(contentMode: .fill)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.lightRosy, lineWidth: 8)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            // 이미지 내 버튼과 정보
            VStack(alignment: .leading) {
                HStack {
                    // 좋아요 버튼
                    Image(item.isKeep ? ImgName.Button.heartFill.rawValue : ImgName.Button.heartEmpty.rawValue)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 24, height: 24, alignment: .topLeading)
                        .foregroundStyle(.white)
                        .debounce {
                            keepButtonAction()
                        }
                    
                    Spacer()
                    // 위치 정보
                    HStack(spacing: 2) {
                        Image(ImgName.Icon.location.rawValue)
                            .renderingMode(.template)
                            .resizable()
                            .frame(width: 12, height: 12)
                            .foregroundStyle(.white)
                        
                        Text(item.country)
                            .font(.semiboldCaption2)
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .overlay {
                        Capsule()
                            .stroke(Color.white, lineWidth: 1)
                    }
                    .clipShape(Capsule())
                    
                }
                .padding(.horizontal, 12)
                .padding(.top, 12)
                
                Spacer()
                
                if !item.tags.isEmpty {
                    HStack {
                        Spacer()
                        HStack(spacing: 4) {
                            Image(item.tagImageName)
                                .resizable()
                                .renderingMode(.template)
                                .frame(width: 14, height: 14)
                            Text(item.tagCategory)
                                .font(.semiboldCaption2)
                            Text(item.tagName)
                                .font(.mediumCaption2)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray30.opacity(0.6))
                        .clipped()
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.white, lineWidth: 1)
                        )
                        Spacer()
                    }
                    .padding(.bottom, 12)
                    .offset(y: 20)
                }
            }
        }
    }
    
    // MARK: CellTitelView
    private func cellTitleView(_ item: ActivityModel) -> some View {
        HStack(spacing: 12) {
            Text(item.title)
                .font(.boldBody1)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(alignment: .leading)
            
            iconHStackView(.heart, "\(item.keepCount)개")
            iconHStackView(.point, "\(item.pointReward)P")
            Spacer()
        }
        .foregroundStyle(.gray90)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 4)
        .padding(.top, 8)
    }
    
    // MARK: IconHStackView : 좋아요, 포인트
    private func iconHStackView(_ type: ActivityViewEnum.ActivityIconType, _ text: String) -> some View {
        return HStack(spacing: 2) {
            Image(type == .heart ? ImgName.Button.heartFill.rawValue : ImgName.Icon.point.rawValue)
                .renderingMode(.template)
                .resizable()
                .frame(width: 20, height: 20)
                .foregroundStyle(type == .heart ? .rosyPop : .dustGreen)
            
            Text(text)
                .font(.boldBody1)
                .lineLimit(1)
                .truncationMode(.tail)
        }
    }
    
    // MARK: CellDescView
    private func cellDescView(_ item: ActivityModel) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(item.title)
                .foregroundStyle(.gray60)
                .font(.regularCaption1)
                .lineLimit(2)
                .truncationMode(.tail)
            
            HStack(alignment: .center, spacing: 20) {
                ZStack(alignment: .leading) {
                    Text(item.previousPrice)
                        .font(.boldBody1)
                        .foregroundStyle(.gray30)
                    
                    // 화살표 이미지 (위에서 오른쪽으로 뻗고 꺾이는 형태)
                    Image(ImgName.Arrow.discount.rawValue) // 이미지 이름
                        .aspectRatio(contentMode: .fit)
                }
                HStack(spacing: 8) {
                    Text(item.currentPrice)
                        .font(.boldBody1)
                        .foregroundStyle(.gray90)
                    
                    Text(item.rate)
                        .font(.boldBody1)
                        .foregroundStyle(.deepRosy)
                }
            }
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: PlayButtonView
    private func playButtonView() -> some View {
        Image(ImgName.Button.playButton.rawValue)
            .resizable()
            .frame(width: 32, height: 32)
    }
}

