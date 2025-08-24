//
//  ChatRoomView.swift
//  Mot
//
//  Created by 아라 on 8/13/25.
//

import SwiftUI
import PhotosUI
import Combine

struct ChatRoomView: View {
    @EnvironmentObject var tabBarStore: TabBarStore
    @ObservedObject private var store: ChatRoomStore
    @State private var selectedImages: [PhotosPickerItem] = []
    private let partnerNick: String
    
    init(roomID: String, partnerNick: String) {
        store = ChatRoomStore(roomId: roomID)
        self.partnerNick = partnerNick
        selectedImages.reserveCapacity(5)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            chattingView()
                .onTapGesture {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                                    to: nil, from: nil, for: nil)
                }
            inputView
        }
        .onAppear {
            tabBarStore.state.isHidden = true
            store.send(.onAppear)
        }
        .onDisappear {
            tabBarStore.state.isHidden = false
            store.send(.onDisappear)
        }
        .navigationTitle(Text(partnerNick))
        .toolbarBackground(.white, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

// MARK: Chat Log View
extension ChatRoomView {
    private func chattingView() -> some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 0) {
                faliureMessageView()
                    .reverse()
                
                ForEach(Array(store.state.chatList.reversed().enumerated()), id: \.0) { idx, item in
                    switch item {
                    case .date(let date):
                        dateView(date)
                            .padding(.vertical, 12)
                    case .message(let chat):
                        if chat.bySelf {
                            myLogView(idx: idx, chat)
                        } else {
                            partnerLogView(idx: idx, chat)
                        }
                    }
                }
                .reverse()
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.bottom, 8)
        .padding(.horizontal)
        .reverse()
        .overlay(alignment: .bottomTrailing) {
            selectedImageListView
        }
    }
    
    private func isFirst(curIndex: Int, curItem: ChatLogModel) -> Bool {
        let revIdx = store.state.chatList.count - 1 - curIndex
        let pre = revIdx > 0 ? store.state.chatList[revIdx - 1] : nil
        
        let isFirst: Bool = {
            guard let pre = pre else { return true }
            switch pre {
            case .date:
                return true // 이전 요소가 날짜 구분선이면 무조건 첫번째
            case .message(let preChat):
                // 이전 메시지와 현재 메세지 보낸 사람이 다르거나, 시간대가 다른 경우 true
                return preChat.sender.userID != curItem.sender.userID || preChat.createdTimeText != curItem.createdTimeText
            }
        }()
        
        return isFirst
    }
    
    private func isLast(curIndex: Int, curItem: ChatLogModel) -> Bool {
        let revIdx = store.state.chatList.count - 1 - curIndex
        let next = revIdx < store.state.chatList.count - 1 ? store.state.chatList[revIdx + 1] : nil
        
        let isLast: Bool = {
            guard let next = next else { return true }
            switch next {
            case .date:
                return true // 다음 요소가 날짜 구분선이면 무조건 마지막
            case .message(let nextChat):
                // 다음 메세지와 현재 메세지 보낸 사람이 다르거나, 시간대가 다른 경우 true
                return nextChat.sender.userID != curItem.sender.userID || nextChat.createdTimeText != curItem.createdTimeText
            }
        }()
        
        return isLast
    }
    
    private func dateView(_ date: String) -> some View {
        Text(date)
            .font(.mediumCaption1)
            .foregroundStyle(.gray90)
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.gray30)
            }
    }
    
    private func partnerLogView(idx: Int, _ item: ChatLogModel) -> some View {
        let isFirst = isFirst(curIndex: idx, curItem: item)
        let isLast = isLast(curIndex: idx, curItem: item)
        
        return HStack(alignment: .top, spacing: 4) {
            if isFirst {
                profileImgView(item.sender.profileImage)
            } else {
                Rectangle()
                    .fill(.clear)
                    .frame(width: 32)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                if isFirst {
                    Text(item.sender.nick)
                        .font(.regularCaption1)
                        .foregroundStyle(.gray75)
                }
                
                logView(item, isMine: false, isLast: isLast)
            }
            
            Spacer()
        }
        .padding(.top, isFirst ? 4: 0)
    }
    
    private func myLogView(idx: Int, _ item: ChatLogModel) -> some View {
        HStack {
            Spacer()
            logView(item, isMine: true, isLast: isLast(curIndex: idx, curItem: item))
        }
    }
    
    private func logView(_ item: ChatLogModel, isMine: Bool, isLast: Bool) -> some  View {
        VStack(alignment: isMine ? .trailing : .leading, spacing: 2) {
            imageView(item.files) { urlString in
                AnyView(CustomKFImage(url: urlString.thumbURL))
            }
            .padding(.vertical, item.files.isEmpty ? 0 : 2)
            
            HStack(alignment: .bottom, spacing: 4) {
                if isMine && isLast {
                    sendTimeView(item.createdTimeText)
                }
                
                bubbleView(item.content, isMine: isMine)
                
                if !isMine && isLast {
                    sendTimeView(item.createdTimeText)
                }
            }
            .padding(.bottom, isLast ? 4 : 2)
        }
        .onAppear {
            if store.state.firstLogId == item.chatID {
                store.send(.fetchHistory)
            }
        }
    }
    
    private func bubbleView(_ message: String, isMine: Bool, isFailed: Bool = false) -> some View {
        Text(message)
            .font(.mediumBody3)
            .foregroundStyle(isFailed ? .gray75 : .gray90)
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(isMine ? .lightRosy : .gray15)
            }
    }
    
    private func sendTimeView(_ time: String) -> some View {
        Text(time)
            .font(.regularCaption2)
            .foregroundStyle(.gray60)
    }
}

extension ChatRoomView {
    /// 같은 발신자 + 같은 시각대 메시지 묶음
    private func groupLogsBySenderAndTime(_ logs: [ChatLogModel]) -> [[ChatLogModel]] {
        var result: [[ChatLogModel]] = []
        var current: [ChatLogModel] = []

        for log in logs {
            if let last = current.last {
                let lastKey = last.sender.userID + last.createdTimeText
                let currentKey = log.sender.userID + log.createdTimeText
                if lastKey == currentKey {
                    current.append(log)
                } else {
                    result.append(current)
                    current = [log]
                }
            } else {
                current = [log]
            }
        }
        if !current.isEmpty {
            result.append(current)
        }
        return result
    }
}

// MARK: Input View
extension ChatRoomView {
    private var selectedImageListView: some View {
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
        .opacity(store.state.selectedImageList.isEmpty ? 0 : 1)
        .background(
            RoundedCorner(radius: 12, corners: [.topLeft, .topRight])
                .fill(.gray75.opacity(store.state.selectedImageList.isEmpty ? 0 : 0.5))
        )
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
                selectedImages.removeAll(keepingCapacity: true)
            } label: {
                Image(systemName: "arrow.up.circle" + (store.state.isEnableSendButton ? ".fill" : ""))
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundStyle(store.state.isEnableSendButton ? .rosyPink : .gray60)
            }
            .disabled(!store.state.isEnableSendButton)
        }
        .padding(.vertical, 6)
        .padding(.horizontal)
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
    
    private func faliureMessageView() -> some View {
        VStack(spacing: 6) {
            ForEach(store.state.pendingMessage, id: \.self) { item in
                Button {
                    store.send(.resendMessage(item))
                } label: {
                    VStack(alignment: .trailing, spacing: 2) {
                        if item.failedFiles.isEmpty {
                            imageView(item.successFiles, isFailed: true) { urlString in
                                AnyView(CustomKFImage(url: urlString.thumbURL))
                            }
                        } else {
                            imageView(item.failedFiles, isFailed: true) { imgData in
                                AnyView(
                                    (Image(imgData) ?? Image(systemName: "xmark.circle"))
                                        .resizable()
                                        .scaledToFill()
                                        .clipped()
                                )
                            }
                        }
                        
                        pendingMessageTextView(item.content)
                    }
                }
            }
        }
    }
    
    private func pendingMessageTextView(_ message: String) -> some View {
        HStack(spacing: 4) {
            Spacer()
            Image(systemName: "arrow.clockwise")
                .resizable()
                .scaledToFill()
                .frame(width: 12, height: 12)
                .foregroundStyle(.gray60)
            
            bubbleView(message, isMine: true, isFailed: true)
        }
    }
}

// MARK: Image View
extension ChatRoomView {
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
    
    private func imageView<T: Hashable>(_ files: [T], isFailed: Bool = false, content: @escaping (T) -> AnyView) -> some View {
        VStack {
            switch files.count {
            case 0:
                EmptyView()
            case 1:
                singleImageView(files.first!, content: content)
            default:
                multipleImageView(files, content: content)
            }
        }
        .frame(width: UIScreen.main.bounds.width * 0.7)
        .overlay {
            if isFailed {
                Color.black
                    .overlay {
                        Image(systemName: "photo")
                            .resizable()
                            .scaledToFill()
                            .frame(width:28, height: 28)
                            .foregroundStyle(.white)
                    }
                    .opacity(0.5)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(radius: 0.2)
    }

    private func singleImageView<T>(_ item: T, content: @escaping (T) -> AnyView) -> some View {
        content(item)
            .scaledToFill()
    }
    
    private func multipleImageView<T: Hashable>(_ files: [T], content: @escaping (T) -> AnyView) -> some View {
        let maxWidth = UIScreen.main.bounds.width * 0.7
        let firstRowCount = files.count > 3 ? 2 : files.count
        let secondRowCount = max(0, files.count - firstRowCount)
        let firstRowWidth = maxWidth / CGFloat(firstRowCount) - 2
        let secondRowWidth = secondRowCount > 0 ? maxWidth / CGFloat(secondRowCount) - 2 : 0

        return VStack(spacing: files.count > 3 ? 2 : 0) {
            HStack(spacing: 2) {
                ForEach(Array(files.prefix(firstRowCount)), id: \.self) { item in
                    content(item)
                        .scaledToFill()
                        .frame(width: firstRowWidth, height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: 2))
                }
            }
            
            HStack(spacing: 2) {
                ForEach(Array(files.dropFirst(firstRowCount)), id: \.self) { item in
                    content(item)
                        .scaledToFill()
                        .frame(width: secondRowWidth, height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: 2))
                }
            }
        }
    }
}
