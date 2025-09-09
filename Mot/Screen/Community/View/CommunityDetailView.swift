//
//  CommunityDetailView.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import SwiftUI

struct CommunityDetailView: View {
    @EnvironmentObject var tabBarStore: TabBarStore
    @FocusState private var isFocused: Bool
    @StateObject private var store: CommunityDetailStore
    
    init(postId: String) {
        _store = StateObject(wrappedValue: CommunityDetailStore(postId: postId))
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            communityContentView()
            commentView()
        }
        .background(.gray15)
        .toolbarRole(.editor)
        .navigationTitle("게시물")
        .navigationBar(leading: { }, trailing: {
            let isLike = store.state.postDetail.isLike
            Image(isLike ? ImgName.Button.scrapFill.rawValue : ImgName.Button.scrapEmpty.rawValue)
                .renderingMode(.template)
                .resizable()
                .frame(width: 24, height: 24)
                .foregroundStyle(isLike ? .yellowGold : .gray60)
                .debounce {
                    store.send(.likePost)
                }
        })
        .onAppear {
            tabBarStore.send(.tabBarHiddenState(true))
            store.send(.viewOnAppear)
        }
        .onDisappear {
            tabBarStore.send(.tabBarHiddenState(false))
        }
    }
}

extension CommunityDetailView {
    // MARK: CommunityContentView
    private func communityContentView() -> some View {
        let item = store.state.postDetail
        
        return ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                UserContentView(profileImageURL: item.profileImage?.thumbURL,
                                nickname: item.nick, createdAt: item.createdAt, buttonType: .postDetail)
                .padding(.horizontal, 20)
                
                textView(store.state.postDetail.title, isTitle: true)
                
                postImageView()
                
                textView(store.state.postDetail.content, isTitle: false)
                
                tagView()
                
                commentTitleView()
                commentListView()
            }
        }
        .scrollDismissesKeyboard(.immediately)
    }
    
    // MARK: PostImageView
    private func postImageView() -> some View {
        TabView(selection: Binding<Int>(
            get: { store.state.selectedTabIdx },
            set: { store.send(.selectedImageIdx($0)) }
        )) {
            ForEach(Array(store.state.postDetail.files.enumerated()), id: \.offset) { idx, item in
                if store.state.thumbExtList[idx].isVideo {
                    CustomVideoView(videoURL: item,
                                    isPlaying: Binding(get: { store.state.isPlaying },
                                                       set: { store.send(.toggleVideo($0)) }))
                        .overlay {
                            if !store.state.isPlaying {
                                Button {
                                    store.send(.playVideo)
                                } label: {
                                    Image(ImgName.Button.playButton.rawValue)
                                        .resizable()
                                        .frame(width: 48, height: 48)
                                }
                            }
                        }
                } else {
                    CustomKFImage(url: item)
                }
            }
        }
        .frame(height: UIScreen.main.bounds.width)
        .tabViewStyle(.page)
    }

    // MARK: CommentTitleView
    private func commentTitleView() -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Divider()
                .foregroundStyle(.gray60)
            Text(store.state.commentCntString)
                .font(.boldBody2)
                .foregroundStyle(.gray90)
                .padding(.horizontal, 20)
        }
    }
    
    // MARK: TextView
    private func textView(_ text: String, isTitle: Bool) -> some View {
        Text(text)
            .font(isTitle ? .boldBody1 : .mediumBody2)
            .foregroundStyle(isTitle ? .black : .gray90)
            .lineLimit(nil)
            .lineSpacing(5)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
    }
    
    // MARK: TagView
    private func tagView() -> some View {
        HStack {
            if !store.state.postDetail.country.rawValue.isEmpty {
                PostTagView(store.state.postDetail.country.rawValue, ImgName.Icon.location.rawValue)
            }
            PostTagView(store.state.postDetail.activityTitle)
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: CommentView
    private func commentView() -> some View {
        VStack(alignment: .leading, spacing: 0) {
            replyView()
            
            TextInputView(placeholder: "댓글을 입력해보세요 :D",
                          text: Binding<String>(
                            get: { store.state.comment },
                            set: { store.send(.updateComment($0)) }),
                          isFocused: $isFocused,
                          isEnable: store.state.isEnable) {
                store.send(.sendComment)
                isFocused = false
            }
                          .onChange(of: store.state.comment) { newValue in
                              store.send(.blockDeleteReplyTargetNick(newValue)) // "@닉네임 " 못 지우도록 방지
                          }
        }
        .background(.white)
    }
    
    // MARK: ReplyView
    @ViewBuilder // -> else일 때, 자동으로 EmptyView()
    private func replyView() -> some View {
        if let commentForReply = store.state.selectedCommentForReply {
            HStack {
                Text(commentForReply.nick + "님에게 답글 남기는 중..")
                    .font(.mediumCaption1)
                    .foregroundStyle(.gray75)
                
                Spacer()
                
                Button {
                    store.send(.cancelReply)
                    isFocused = false
                } label: {
                    Image(systemName: "xmark")
                        .resizable()
                        .frame(width: 8, height: 8)
                        .foregroundStyle(.gray75)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
    }
    
    // MARK: CommentListView
    private func commentListView() -> some View {
        let item = store.state.postDetail
        
        return VStack(alignment: .leading, spacing: 16) {
            ForEach(item.comments, id: \.self) { item in
                commentCellView(item)
                if !item.replies.isEmpty {
                    replyListView(item.replies)
                }
            }
        }
        .padding(.bottom, 80)
    }
    
    // MARK: commentCellView
    private func commentCellView(_ item: CommentModel) -> some View {
        HStack(alignment: .top, spacing: 8) {
            PostUserProfileImageView(item.profileImage)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(item.nick)
                        .font(.semiboldCaption1)
                        .foregroundStyle(.gray90)
                    
                    Text(item.createdAt)
                        .font(.mediumCaption2)
                        .foregroundStyle(.gray60)
                }
                
                Text(item.content)
                    .font(.mediumCaption1)
                    .foregroundStyle(.gray90)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                
                Button {
                    print("답글 달기")
                    store.send(.selectCommentToReply(item))
                    isFocused = true // 답글달려고 하면 키보드 올려주기 위해
                } label: {
                    Text("답글 달기")
                        .font(.mediumCaption2)
                        .foregroundStyle(.gray60)
                }
            }
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: ReplyListView
    private func replyListView(_ list: [ReplyModel]) -> some View {
        ForEach(list, id: \.self) { item in
            replyCellView(item)
        }
    }
    
    // MARK: ReplyCellView
    private func replyCellView(_ item: ReplyModel) -> some View {
        HStack(alignment: .top, spacing: 8) {
            PostUserProfileImageView(item.profileImage)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(item.nick)
                        .font(.semiboldCaption1)
                        .foregroundStyle(.gray90)
                    
                    Text(item.createdAt)
                        .font(.mediumCaption2)
                        .foregroundStyle(.gray60)
                }
                
                Text(item.content)
                    .font(.mediumCaption1)
                    .foregroundStyle(.gray90)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.leading, 56)
        .padding(.trailing, 20)
    }
}
