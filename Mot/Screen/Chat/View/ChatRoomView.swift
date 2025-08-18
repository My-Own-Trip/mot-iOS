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
        VStack(spacing: 0) {
            chattingView()
                .onTapGesture {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                                    to: nil, from: nil, for: nil)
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
        .toolbarBackground(.white, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

// MARK: Chat Log View
extension ChatRoomView {
    private func chattingView() -> some View {
        let groupedByDate = Dictionary(grouping: store.state.chatList) { $0.createdDateText }
        let sortedDates = groupedByDate.keys.sorted()

        return ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 12) {
                ForEach(sortedDates, id: \.self) { date in
                    dateView(date)
                    
                    let logs = groupedByDate[date] ?? []
                    let groupedBySenderTime = groupLogsBySenderAndTime(logs)

                    ForEach(groupedBySenderTime, id: \.self) { group in
                        if let first = group.first {
                            if first.sender.userID == UserDefaultsManager.userID {
                                myLogView(group)
                            } else {
                                partnerLogView(first.sender, items: group)
                            }
                        }
                    }
                }
            }
            .reverse()
        }
        .padding(.bottom, 8)
        .padding(.horizontal)
        .reverse()
        .overlay(alignment: .bottomTrailing) {
            selectedImageListView
        }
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
        LazyVStack(alignment: isMine ? .trailing : .leading, spacing: 6) {
            ForEach(Array(items.enumerated()), id: \.0) { idx, item in
                VStack(alignment: .trailing, spacing: 2) {
                    imageView(item.files)
                    
                    HStack(alignment: .bottom) {
                        if isMine { Spacer() }
                        if isMine && idx == items.count - 1 {
                            sendTimeView(item.createdTimeText)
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
                            sendTimeView(item.createdTimeText)
                        }
                        if !isMine { Spacer() }
                    }
                }
                .onAppear {
                    if item == store.state.firstLog {
                        store.send(.fetchHistory)
                        print("🥑", Date(), "뿅")
                    }
                    print("🥑", Date())
                }
            }
        }
    }
    
    private func imageView(_ files: [String]) -> some View {
        VStack(alignment: .trailing, spacing: 2) {
            switch files.count {
            case 1: singleImageView(files.first ?? "")
            default: multipleImageView(files)
            }
        }
        .frame(maxWidth: UIScreen.main.bounds.width * 0.7)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(radius: 0.2)
    }
    
    private func singleImageView(_ imgUrlString: String) -> some View {
        return CustomKFImage(url: imgUrlString.thumbURL)
            .scaledToFit()
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private func multipleImageView(_ files: [String]) -> some View {
        let maxWidth = UIScreen.main.bounds.width * 0.7
        let firstRowCount = files.count > 3 ? 2 : files.count
        let secondRowCount = max(0, files.count - firstRowCount)
        let firstRowWidth = maxWidth / CGFloat(firstRowCount) - 2
        let secondRowWidth = secondRowCount > 0 ? maxWidth / CGFloat(secondRowCount) - 2 : 0
        
        return Group {
            HStack(spacing: 2) {
                ForEach(Array(files.prefix(firstRowCount)), id: \.self) { image in
                    CustomKFImage(url: image.thumbURL)
                        .scaledToFill()
                        .frame(width: firstRowWidth, height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: 2))
                }
            }
            
            HStack(spacing: 2) {
                ForEach(Array(files.dropFirst(firstRowCount)), id: \.self) { image in
                    CustomKFImage(url: image.thumbURL)
                        .scaledToFill()
                        .frame(width: secondRowWidth, height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: 2))
                }
            }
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
}
