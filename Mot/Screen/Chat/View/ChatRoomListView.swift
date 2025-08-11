//
//  ChatRoomListView.swift
//  Mot
//
//  Created by 아라 on 8/11/25.
//

import SwiftUI

struct ChatRoomListView: View {
    @ObservedObject private var store = ChatRoomListStore()
    
    var body: some View {
        ScrollView {
            VStack {
                bannerView()
            }
        }
        .navigationBarItems(leading: titleView)
        .onAppear {
            store.send(.onAppear)
        }
        .sheet(isPresented: Binding<Bool>(
            get: { store.state.isOpenedWebView },
            set: { store.state.isOpenedWebView = $0 }
        )) {
            CustomWebView()
        }
    }
}

// MARK: NavigationView
extension ChatRoomListView {
    private var titleView: some View {
        Text("채팅")
            .font(.title2)
            .foregroundStyle(.rosyPink)
    }
}

// MARK: BannerView
extension ChatRoomListView {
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
                store.send(.bannerTapped)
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
    
    // MARK: BannerCntView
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
}
