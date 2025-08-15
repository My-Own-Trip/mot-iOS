//
//  ChatRoomView.swift
//  Mot
//
//  Created by 아라 on 8/13/25.
//

import SwiftUI
import PhotosUI

struct ChatRoomView: View {
    @EnvironmentObject var tabBarState: TabBarState
    @ObservedObject private var store: ChatRoomStore
    @State private var selectedImages: [PhotosPickerItem] = []
    private let partnerNick: String
    
    init(roomID: String, partnerNick: String) {
        store = ChatRoomStore(roomId: roomID)
        self.partnerNick = partnerNick
        selectedImages.reserveCapacity(5)
    }
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                ForEach(Array(store.state.chatList.enumerated()), id: \.0) { idx, dateItems in
                    VStack {
                        dateView(dateItems)
                        chatLogView(dateItems)
                    }
                    .padding(.horizontal)
                }
            }
            .scrollDismissesKeyboard(.immediately)
            .padding(.bottom, 8)
            .overlay(alignment: .bottomTrailing) {
                selectedImageListView
            }
            .onAppear {
                scrollToLast(proxy: proxy)
            }
            .onChange(of: store.state.chatList) { _ in
                scrollToLast(proxy: proxy)
            }
            
            inputView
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
    private func scrollToLast(proxy: ScrollViewProxy) {
        guard let lastDateItems = store.state.chatList.last,
              let lastTimeItems = lastDateItems.last,
              let lastMessageItems = lastTimeItems.last else { return }

        withAnimation {
            proxy.scrollTo(lastMessageItems.chatID, anchor: .bottom)
        }
    }
}

// MARK: Chat Log View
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

// MARK: Input View
extension ChatRoomView {
    private var selectedImageListView: some View {
        VStack(spacing: 0) {
            Divider()
            
            HStack {
                ForEach(store.state.selectedImageList, id: \.self) { data in
                    if let image = Image(data) {
                        image
                            .resizable()
                            .frame(width: 44, height: 44)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(alignment: .topTrailing) {
                                Button {
                                    store.send(.deleteImage(data))
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .resizable()
                                        .frame(width: 12, height: 12)
                                        .foregroundStyle(.gray15)
                                }
                                .padding(.leading, 8)
                                .padding(.bottom, 8)
                            }
                    }
                }
                
                Spacer()
            }
            .padding()
        }
        .opacity(store.state.selectedImageList.isEmpty ? 0 : 1)
        .background(.gray75.opacity(store.state.selectedImageList.isEmpty ? 0 : 0.5))
    }
    
    private var inputView: some View {
        HStack {
            photoPickerView

            TextField("", text: $store.state.currentInput)
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.gray15)
                }
                .scrollDismissesKeyboard(.immediately)
                .onChange(of: store.state.currentInput) { newValue in
                    store.send(.editingMessage(newValue))
                }
            
            Button {
                store.send(.sendMessage)
            } label: {
                Image(systemName: "arrow.up.circle" + (store.state.isEnableSendButton ? ".fill" : ""))
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundStyle(store.state.isEnableSendButton ? .rosyPink : .gray60)
            }
            .disabled(!store.state.isEnableSendButton)
        }
        .padding(.top, 6)
        .padding(.horizontal)
        .padding(.bottom)
    }
    
    private var photoPickerView: some View {
        PhotosPicker(selection: $selectedImages, maxSelectionCount: 5, matching: .images) {
            Image(systemName: "plus.circle.fill")
                .resizable()
                .frame(width: 24, height: 24)
        }
        .onChange(of: selectedImages) { newValue in
            var newImgDataList: [Data] = []
            
            Task {
                for newPhoto in newValue {
                    if let data = try await newPhoto.loadTransferable(type: Data.self),
                       data.isEnableImage {
                        newImgDataList.append(data)
                    }
                }
                
                store.send(.addImage(newImgDataList))
            }
        }
    }
}


