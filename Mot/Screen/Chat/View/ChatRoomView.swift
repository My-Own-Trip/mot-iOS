//
//  ChatRoomView.swift
//  Mot
//
//  Created by 아라 on 8/13/25.
//

import SwiftUI

struct ChatRoomView: View {
    @EnvironmentObject var tabBarState: TabBarState
    @ObservedObject private var store: ChatRoomStore
    private let partnerNick: String
    
    init(roomID: String, partnerNick: String) {
        store = ChatRoomStore(roomId: roomID)
        self.partnerNick = partnerNick
    }
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false){
                ForEach(Array(store.state.chatList.enumerated()), id: \.0) { idx, dateItems in
                    VStack {
                        dateView(dateItems)
                        chatLogView(dateItems)
                            .onAppear {
                                if idx == store.state.chatList.count - 1 {
                                    if let lastDateItems = store.state.chatList.last,
                                       let lastTimeItems = lastDateItems.last,
                                       let lastMessageItems = lastTimeItems.last {
                                        proxy.scrollTo(lastMessageItems.chatID)
                                    }
                                }
                            }
                        
                    }
                    .padding(.horizontal)
                }
            }
        }
        .onAppear {
            tabBarState.isHidden = true
            store.send(.onAppear)
        }
        .onDisappear {
            tabBarState.isHidden = false
            store.send(.onDisappear)
        }
        .navigationTitle(Text(partnerNick))
    }
}

extension ChatRoomView {
    private func dateView(_ item: [[ChatLogModel]]) -> some View {
        Group {
            if let last = item.last?.last {
                Text(last.createdDateText)
                    .font(.mediumCaption1)
                    .foregroundStyle(.gray90)
                    .padding(.vertical, 6)
                    .padding(.horizontal, 8)
                    .background {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.gray30)
                    }
            } else {
                EmptyView()
            }
        }
    }
    
    private func chatLogView(_ items: [[ChatLogModel]]) -> some View {
        VStack {
            ForEach(items, id: \.self) { timeList in
                if let firstMessage = timeList.first {
                    if firstMessage.sender.userID != UserDefaultsManager.userID {
                        partnerLogView(firstMessage.sender, items: timeList)
                            .padding(.vertical, 4)
                    } else {
                        myLogView(timeList)
                            .padding(.vertical, 4)
                    }
                }
            }
        }
    }
    
    private func partnerLogView(_ sender: SenderModel, items: [ChatLogModel]) -> some View {
        HStack(alignment: .top) {
            profileImgView(sender.profileImage)
            
            VStack(alignment: .leading) {
                Text(sender.nick)
                    .font(.regularCaption1)
                    .foregroundStyle(.gray75)
                
                bubbleView(items, isMine: false)
            }
            
            Spacer()
        }
    }
    
    private func myLogView(_ items: [ChatLogModel]) -> some View {
        bubbleView(items, isMine: true)
    }
    
    private func profileImgView(_ imgUrlString: String?) -> some View {
        Group {
            if let imgUrlString {
                CustomKFImage(url: imgUrlString.thumbURL)
            } else {
                Rectangle()
                    .fill(.gray30)
            }
        }
        .frame(width: 32, height: 32)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private func bubbleView(_ items: [ChatLogModel], isMine: Bool) -> some View {
        VStack(alignment: isMine ? .trailing : .leading) {
            ForEach(Array(items.enumerated()), id: \.0) { idx, item in
                HStack {
                    if isMine && idx == items.count - 1 {
                        Spacer()
                        Text(item.createdTimeText)
                            .font(.regularCaption2)
                            .foregroundStyle(.gray60)
                    }
                    
                    Text(item.content)
                        .id(item.chatID)
                        .font(.mediumBody3)
                        .foregroundStyle(.gray90)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(isMine ? .lightRosy : .gray15)
                        }
                    
                    if !isMine && idx == items.count - 1 {
                        Text(item.createdTimeText)
                            .font(.regularCaption2)
                            .foregroundStyle(.gray60)
                        
                        Spacer()
                    }
                }
            }
        }
    }
}
