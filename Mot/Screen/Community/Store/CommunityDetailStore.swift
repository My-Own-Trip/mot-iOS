//
//  CommunityDetailStore.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import Foundation

final class CommunityDetailStore: MVIProtocol {
    @Published var state: State = .init()
    
    init(postId: String) {
        self.state.postId = postId
    }
    
    struct State {
        var postId: String = "" // 상세정보 보고있는 게시물 아이디
        var postDetail: PostDetailModel = .init(postId: "", title: "", content: "", category: .none, country: .none, activityId: "", activityTitle: "", comments: [], isLike: false, longitude: 0, latitude: 0, files: [], userID: "", nick: "", profileImage: "", createdAt: "") // 게시물 상세정보
        var thumbExtList: [String] = [] // 이미지들 파일명 리스트
        var selectedTabIdx = 0 // 선택한 이미지 idx
        var comment = "" // 댓글
        var commentCntString = "" // 댓글 개수
        var isPlaying = false // 영상 재생 여부
        var selectedCommentForReply: CommentModel? = nil // 답글달기 위한 댓글
        var replyTargetNick = "" // 답글달려고하는 유저의 "@닉네임 "
        var isEnable: Bool { // 댓글, 답글 달 수 있는지 여부
            return !comment.replacingOccurrences(of: replyTargetNick, with: "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }
    
    enum Intent {
        case viewOnAppear
        case playVideo
        case toggleVideo(Bool)
        case likePost
        case selectCommentToReply(CommentModel)
        case cancelReply
        case blockDeleteReplyTargetNick(String)
        case sendComment
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .viewOnAppear:
            Task {
                do {
                    let result = try await NetworkService.shared.fetchPostDetail(postId: state.postId)
                    state.postDetail = result.toPostDetailModel()
                    state.thumbExtList = result.files.map { String($0.suffix(3)) }
                    
                    let replyCnt = result.comments.map { $0.replies.count }.reduce(0, +)
                    state.commentCntString = "댓글 (\(result.comments.count + replyCnt))"
                } catch {
                    print(error)
                }
            }
            
        case .playVideo:
            state.isPlaying = true
            
        case .toggleVideo(let status):
            state.isPlaying = status
            
        case .likePost:
            let id = state.postDetail.postId
            let likeStatus = !state.postDetail.isLike
            
            Task {
                do {
                    let query = UpdatePostLikeRequest(likeStatus: likeStatus)
                    let result = try await NetworkService.shared.updatePostLike(id: id, request: query).likeStatus
                    state.postDetail.isLike = result
                } catch {
                    print(error)
                }
            }
            
        case .selectCommentToReply(let comment):
            state.selectedCommentForReply = comment
            state.replyTargetNick = "@" + comment.nick + " "
            state.comment = state.replyTargetNick
            
        case .cancelReply:
            state.selectedCommentForReply = nil
            state.replyTargetNick = ""
            state.comment = ""
            
        case .blockDeleteReplyTargetNick(let comment):
            if !comment.hasPrefix(state.replyTargetNick) {
                state.comment = state.replyTargetNick
            } else {
                state.comment = comment
            }
            
        case .sendComment:
            Task {
                do {
                    let postId = state.postId
                    var query = CommentQuery(parentCommentId: nil, content: "")
                    
                    if let parentComment = state.selectedCommentForReply {
                        query.parentCommentId = parentComment.commentId
                        // 답글이 있는 경우, "@닉네임 " 제거해서 서버로 답글 전송 
                        query.content = state.comment.replacingOccurrences(of: state.replyTargetNick, with: "")
                    } else {
                        query.content = state.comment
                    }
                  
                    let _ = try await NetworkService.shared.postCommentOrReply(postId: postId, query: query).toCommentModel()
                    
                    send(.cancelReply)
                    send(.viewOnAppear)
                } catch {
                    // 댓글다는거 실패할 경우, 재시도 / 임시저장 / 취소 구성해주기
                    print(error)
                }
            }
        }
    }
}
