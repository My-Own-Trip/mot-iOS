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
    
    init(category: Category, country: Country) {
        self.store.state.navigationTitle = category.navigationTitle
    }
    
    @ObservedObject private var store: ActivityViewStore = ActivityViewStore()
    
    var body: some View {
        ZStack {
            ScrollView {
                LazyVStack(spacing: 0) {
                    bannerView()
                }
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
}
