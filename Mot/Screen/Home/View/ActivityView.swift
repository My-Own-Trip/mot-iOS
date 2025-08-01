//
//  ActivityView.swift
//  Mot
//
//  Created by 김정윤 on 7/30/25.
//

import SwiftUI
import Kingfisher

struct ActivityView: View {
    init(store: ActivityViewStore, categoryName: String = "EXCITING") {
        self.store = store
        self.store.state.navigationTitle = categoryName
    }
    
    @ObservedObject private var store: ActivityViewStore
    
    var body: some View {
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
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle(store.state.navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .onAppear {
            store.send(.viewOnAppear)
        }
        .sheet(isPresented: $store.state.isOpenedWebView) {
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
    }
    
    // MARK: BannerImageView
    private func bannerImageView(idx: Int, url: URL?) -> some View {
        GeometryReader { geometry in
            CustomKFImage(url: url, width: geometry.size.width, height: 100)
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
                ForEach(0..<5) { _ in
                    activityCellView(.horizontal)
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
        ScrollView(.vertical) {
            LazyVStack(spacing: 24) {
                ForEach(0..<10) {_ in
                    activityCellView(.vertical)
                }
            }
            .padding()
        }
        .frame(maxWidth: .infinity)

        .background(.gray15)
    }
    
    // MARK: ActivityCellView
    private func activityCellView(_ type: ActivityViewEnum.ActivityCellType) -> some View {
        VStack(spacing: 12) {
            cellImageView(type)
            cellTitleView(type)
            cellDescView(desc: "끝없이 펼쳐진 슬로프, 자유롭게 바람을 가르는 시간, 초보자 코스부터 짜릿한 파크존까지, 친구들과 함께하는 겨울 새싹 스키 원정대로 오세요!dfdjfakdjfkaf", pevPrice: "341,000원", price: "123,000원", rate: "63%")
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: CellImageView
    private func cellImageView(_ type: ActivityViewEnum.ActivityCellType) -> some View {
        ZStack(alignment: .topLeading) {
            Image(systemName: "star.fill")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(maxWidth: .infinity)
                .frame(height: type == .horizontal ? 120 : 180)
                .background(.gray)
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
                        print("like tapped!")
                    } label: {
                        Image(ImgName.Button.heartEmpty.rawValue)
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
                        
                        Text("스위스 융프라우")
                            .font(.semiboldCaption2)
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 4)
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
                        Image(ImgName.Icon.hot.rawValue)
                            .renderingMode(.template)
                            .resizable()
                            .frame(width: 12, height: 12)
                            .foregroundStyle(.white)
                        
                        Text("HOT")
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
                    HStack {
                        Spacer()
                        HStack(spacing: 8) {
                            Image(systemName: "sparkles")
                                .resizable()
                                .frame(width: 14, height: 14)
                            Text("NEW")
                                .font(.semiboldCaption2)
                                .bold()
                            Text("액티비티 오픈할인")
                                .font(.mediumCaption2)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.6))
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.white, lineWidth: 1)
                        )
                        Spacer()
                    }
                    .padding(.bottom, 12)
                }
            }
        }
    }
    
    // MARK: CellTitelView
    private func cellTitleView(_ cellType: ActivityViewEnum.ActivityCellType) -> some View {
        HStack(spacing: 12) {
            Text("겨울 새싹 스키 원정대")
                .font(.boldBody1)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(alignment: .leading)
            
            iconHStackView(.heart, "123개")
      
            if cellType == .vertical {
                iconHStackView(.point, "100P")
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 4)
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
    private func cellDescView(desc: String, pevPrice: String, price: String, rate: String) -> some View {
        VStack(alignment: .listRowSeparatorLeading, spacing: 12) {
            Text(desc)
                .foregroundStyle(.gray60)
                .font(.regularCaption1)
                .lineLimit(2)
                .truncationMode(.tail)
            
            HStack(alignment: .center, spacing: 20) {
                Text(pevPrice)
                    .font(.boldBody1)
                    .foregroundStyle(.gray30)
                    .overlay {
                        HStack {
                            Spacer()
                            Image(ImgName.Arrow.discount.rawValue)
                        }
                    }
                
                HStack(spacing: 8) {
                    Text(price)
                        .font(.boldBody1)
                        .foregroundStyle(.gray90)
                    
                    Text(rate)
                        .font(.boldBody1)
                        .foregroundStyle(.deepRosy)
                }
            }
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
    }
}
