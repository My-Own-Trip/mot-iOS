//
//  ActivityView.swift
//  Mot
//
//  Created by 김정윤 on 7/30/25.
//

import SwiftUI
import Kingfisher
import _AVKit_SwiftUI

struct ActivityView: View {
    @State private var offsetY: CGFloat = .zero
    
    init(store: ActivityViewStore, categoryName: String = "EXCITING") {
        self.store = store
        self.store.state.navigationTitle = categoryName
    }
    
    @ObservedObject private var store: ActivityViewStore
    
    var body: some View {
        ZStack {
            ScrollView {
                LazyVStack(spacing: 0) {
                    bannerView()
                    
                    recommendActivityTitleView()
                    Divider()
                    recommendActivityListView()
                    
                    Divider()
                    TitleView(title: "익사이팅 액티비티")
                    activityListView()
                }
            }
            
            // 뷰 불러오는동안 로딩 화면
            if store.state.isLoading {
                loadingView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.bottom, 80)
        .navigationTitle(store.state.navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .onAppear {
            store.send(.viewOnAppear)
        }
        .sheet(isPresented: Binding<Bool>(
            get: { store.state.isOpenedWebView },
            set: { store.state.isOpenedWebView = $0 }
        )) {
            CustomWebView()
        }
    }
    
}

extension ActivityView {
    // MARK: BannerView
    private func bannerView() -> some View {
        TabView(selection: $store.state.currentBannerPage) {
            ForEach(Array(store.state.bannerList.enumerated()), id: \.offset) { idx, item in
                bannerButtonView(idx: idx, item: item)
            }
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        .frame(height: 100)
        .overlay(alignment: .bottomTrailing) {
            bannerCntText(current: store.state.currentBannerPage, total: store.state.bannerList.count)
        }
    }
    
    // MARK: BannerView
    private func bannerButtonView(idx: Int, item: Banner) -> some View {
        Button {
            if item.payload.isWebView {
                store.send(.openWebView)
            }
        } label: {
            bannerImageView(idx: idx, url: item.imageURL)
        }
        .disabled(store.state.isLoading)
    }
    
    // MARK: BannerImageView
    private func bannerImageView(idx: Int, url: URL?) -> some View {
        GeometryReader { geometry in
            CustomKFImage(url: url)
                .frame(width: geometry.size.width, height: 100)
                .tag(idx)
        }
    }
    
    // MARK: BannerCnt
    private func bannerCntText(current: Int, total: Int) -> some View {
        Text("\(current + 1) / \(total)")
            .font(.mediumCaption2)
            .foregroundColor(.white)
            .padding(.vertical, 4)
            .padding(.horizontal, 10)
            .background(Color.gray60.opacity(0.7))
            .clipShape(Capsule())
            .padding(.trailing, 12)
            .padding(.bottom, 12)
    }
    
    // MARK: recommentActivityTitleView
    private func recommendActivityTitleView() -> some View {
        TitleView(title: "추천 액티비티")
            .padding(.top, 4)
            .background(.gray15)
    }
    
    // MARK: RecommendActivityListView
    private func recommendActivityListView() -> some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 12) {
                ForEach(Array(store.state.activityList.enumerated()), id: \.offset) { idx, item in
                    ActivityCellView(.horizontal, item, idx: idx, keepButtonAction: {
                        store.send(.keep(item, idx: idx))
                    })
                        .frame(width: 240)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical)
        }
        .scrollIndicators(.hidden)
        
    }
    
    // MARK: ActivityListView
    private func activityListView() -> some View {
        LazyVStack(spacing: 24) {
            ForEach(Array(store.state.activityList.enumerated()), id: \.offset) { idx, item in
                ActivityCellView(.vertical, item, idx: idx, keepButtonAction: {
                    store.send(.keep(item, idx: idx))
                })
                    .frame(width: 350)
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
    
   
    // MARK: loadingView
    private func loadingView() -> some View {
        ZStack {
            Color.black.opacity(0.1)
                .ignoresSafeArea()
            ProgressView()
                .scaleEffect(1.5)
        }
    }
}

// MARK: ActivityCellView
struct ActivityCellView: View {
    let type: ActivityViewEnum.ActivityCellType
    let item: ActivityModel
    let idx: Int
    let keepButtonAction: () -> Void

    init(_ type: ActivityViewEnum.ActivityCellType, _ item: ActivityModel, idx: Int, keepButtonAction: @escaping () -> Void) {
        self.type = type
        self.item = item
        self.idx = idx
        self.keepButtonAction = keepButtonAction
    }
    
    @State private var isPlaying = false

    var body: some View {
        VStack(spacing: 12) {
            cellImageView(type, item)
            tapView(type, item)
        }
        .frame(maxWidth: .infinity)
    }

    private func tapView(_ type: ActivityViewEnum.ActivityCellType, _ item: ActivityModel) -> some View {
        NavigationLink {
            ActivityDetailView(store: ActivityDetailViewStore(activityId: item.activityID))
        } label: {
            VStack {
                cellTitleView(type, item)
                cellDescView(item)
            }
        }
    }
    
    private func cellImageView(_ type: ActivityViewEnum.ActivityCellType, _ item: ActivityModel) -> some View {
        ZStack(alignment: .topLeading) {
            ZStack {
                if let url = item.thumbnails.first?.thumbURL, item.thumbnails.first?.isVideo ?? false {
                    CustomVideoView(videoURL: url,  isPlaying: $isPlaying)
                        .overlay {
                            if !isPlaying {
                                playButtonView()
                            }
                        }
                } else {
                    CustomKFImage(url: item.thumbnails.first?.thumbURL)
                }
            }
            .frame(width: type == .horizontal ? 240 : 350,
                   height: type == .horizontal ? 120 : 180)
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
                    Button {
                        keepButtonAction()
                    } label: {
                        Image(item.isKeep ? ImgName.Button.heartFill.rawValue : ImgName.Button.heartEmpty.rawValue)
                            .renderingMode(.template)
                            .resizable()
                            .frame(width: 24, height: 24, alignment: .topLeading)
                            .foregroundStyle(.white)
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
                
                if type == .horizontal {
                    // HOT / NEW
                    HStack(spacing: 2) {
                        Image(ImgName.Icon.flower.rawValue)
                            .renderingMode(.template)
                            .resizable()
                            .frame(width: 12, height: 12)
                            .foregroundStyle(.white)
                        
                        Text("NEW")
                            .font(.semiboldCaption2)
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(.white.opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                    .padding(.leading, 12)
                    .padding(.bottom, 12)
                }
                
                if type == .vertical {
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
    }
    
    // MARK: CellTitelView
    private func cellTitleView(_ cellType: ActivityViewEnum.ActivityCellType, _ item: ActivityModel) -> some View {
        HStack(spacing: 12) {
            Text(item.title)
                .font(.boldBody1)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(alignment: .leading)
            
            iconHStackView(.heart, "\(Int.random(in: 1...100))개")
              
            
            if cellType == .vertical {
                iconHStackView(.point, "\(item.pointReward)P")
            }
            
            Spacer()
        }
        .foregroundStyle(.gray90)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 4)
        .padding(.top, cellType == .horizontal ? 0 : 8)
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
                Text(item.previousPrice)
                    .font(.boldBody1)
                    .foregroundStyle(.gray30)
                    .overlay {
                        HStack {
                            Spacer()
                            Image(ImgName.Arrow.discount.rawValue)
                        }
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
