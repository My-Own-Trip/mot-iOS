//
//  ChatRoomListView.swift
//  Mot
//
//  Created by 아라 on 8/11/25.
//

import SwiftUI

struct ChatRoomListView: View {
    @EnvironmentObject private var coord: AppCoordinator
    @EnvironmentObject private var tabBarStore: TabBarStore
    @StateObject private var store = ChatRoomListStore()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if !store.state.bannerList.isEmpty {
                    bannerView()
                }
                listView
            }
        }
        .onAppear {
            store.send(.onAppear)
        }
        .onReceive(NotificationCenter.default.publisher(for: .updateChatRoom)) { notification in
            guard let userInfo = notification.userInfo,
                  let roomId = userInfo["roomId"] as? String else { return }
            store.send(.updateChatRoomList(roomId: roomId))
        }
        .navigationTitle("")
        .navigationBarItems(leading: titleView)
        .sheet(isPresented: Binding<Bool>(
            get: { store.state.isOpenedWebView },
            set: { store.send(.updateOpenBannerState($0)) }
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
        TabView(selection:  Binding<Int>(
            get: { store.state.currentBannerPage },
            set: { store.send(.updateCurrentBannerPage($0)) }
        )) {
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

// MARK: ListView {
extension ChatRoomListView {
    private var listView: some View {
        LazyVStack {
            ForEach(store.state.chatRoomList, id: \.self) { item in
                Button {
                    DispatchQueue.main.async {
                        coord.chatTabPath = [ChatTabPathItem(roomId: item.roomID, nick: item.partner.nick)]
                        store.send(.updateChatUnread(item))
                    }
                } label: {
                    chatRoolCellView(item)
                }
                
                Divider()
                    .opacity(0.2)
                    .padding(.horizontal)
            }
        }
        .padding(.top, 8)
    }
    
    private func chatRoolCellView(_ item: ChatRoomModel) -> some View {
        HStack {
            profileView(item.partner.profileImage)
            
            VStack(alignment: .leading) {
                Text(item.partner.nick)
                    .font(.boldBody2)
                    .foregroundStyle(.gray90)
                
                Spacer()
                
                Text(item.lastChat.content)
                    .font(.mediumBody3)
                    .foregroundStyle(.gray60)
                    .lineLimit(1)
            }
            .padding(.vertical)
            
            Spacer()
            
            VStack {
                Text(item.lastChat.updatedAt)
                    .foregroundStyle(.gray60)
                
                Spacer()
                
                if item.unread > 0 {
                    Text("\(item.unread)")
                        .foregroundStyle(.deepRosy)
                        .padding(.vertical, 2)
                        .padding(.horizontal, 4)
                        .background(RoundedRectangle(cornerRadius: 8).fill(.lightRosy))
                }
            }
            .font(.mediumCaption2)
            .padding(.vertical)
        }
        .padding(.horizontal)
    }
    
    private func profileView(_ imgString: String?) -> some View {
        Group {
            if let profileUrl = imgString?.thumbURL {
                CustomKFImage(url: profileUrl)
            } else {
                Rectangle()
                    .fill(.gray30)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .frame(width: 44, height: 44)
    }
}
