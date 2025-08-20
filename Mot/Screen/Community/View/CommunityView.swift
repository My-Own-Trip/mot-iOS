//
//  CommunityView.swift
//  Mot
//
//  Created by 김정윤 on 7/30/25.
//

import SwiftUI

struct CommunityView: View {
    @ObservedObject private var store = CommunityStore()
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                locationPostView
                postListView
            }
            .onAppear {
                store.send(.onAppear)
            }
            .navigationBarItems(leading: logoView, trailing: navigationBarTrailingView)
            
            sortMenuView
                .padding(.top, 2)
                .padding(.trailing, 60)
                .opacity(store.state.isShowingSortMenu ? 1.0 : 0.0)
        }
    }
}

// MARK: Navigation View
extension CommunityView {
    private var logoView: some View {
        Text("mot.")
            .font(.title2)
            .foregroundStyle(.rosyPink)
    }
    
    private var navigationBarTrailingView: some View {
        HStack {
            Button {
                store.send(.sortMenuBtnTapped)
            } label: {
                Image(ImgName.Button.sort.rawValue)
                    .renderingMode(.template)
                    .resizable()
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
    
    private var sortMenuView: some View {
        VStack(alignment: .trailing, spacing: 8) {
            ForEach(Array(PostSortType.allCases.enumerated()), id: \.1) { idx, type in
                Button {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        store.send(.selectSortType(type))
                    }
                } label: {
                    Text(type.title)
                        .font(.semiboldCaption1)
                        .foregroundStyle(store.state.currentSortType == type ? .deepRosy : .gray90)
                }
                .disabled(store.state.currentSortType == type)
                
                if idx < PostSortType.allCases.count - 1 {
                    Divider()
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal)
        .frame(maxWidth: 120)
        .background {
            RoundedRectangle(cornerRadius: 14)
                .fill(.white)
                .shadow(radius: 0.5)
        }
    }
}

// MARK: Location Distance View
extension CommunityView {
    private var locationPostView: some View {
        VStack(spacing: 0) {
            Group {
                distanceView
                    .padding(.vertical, 12)
                
                postListView
            }
            .background(.white)
        }
    }
    
    private var distanceView: some View {
        HStack(spacing: 12) {
            progressView
            
            Text(store.state.currentDistanceText)
                .foregroundStyle(.rosyPink)
                .frame(width: 48)
        }
        .font(.boldBody3)
        .padding(.horizontal, 20)
    }
    
    private var progressView: some View {
        ZStack {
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
        }
    }
}

extension CommunityView {
    private var postListView: some View {
        LazyVStack {
            ForEach(store.state.locationPostList, id: \.self) { item in
                NavigationLink {
                    LazyView(CommunityDetailView())
                } label: {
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
    }
    
    private func postHeaderView(_ item: LocationPostModel) -> some View {
        HStack(alignment: .center, spacing: 1) {
            if let profileImgString = item.profileImage {
                CustomKFImage(url: profileImgString.thumbURL)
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
                if let url = urlString.thumbURL {
                    CustomVideoView(videoURL: url, isPlaying: .constant(false))
                }
            } else {
                CustomKFImage(url: urlString.thumbURL)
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
