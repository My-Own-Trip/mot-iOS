//
//  CommunityDetailStore.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import Foundation

final class CommunityDetailStore: MVIProtocol {
    @Published var state: State
    
    init(postId: String) {
        self.state = State(
            postId: postId,
            postDetail: .init(postId: "", title: "", content: "", category: .none, country: .none, activityId: "", activityTitle: "", comments: [], isLike: false, longitude: 0, latitude: 0, files: [], userID: "", nick: "", profileImage: "", createdAt: ""),
            thumbExtList: [],
            selectedTabIdx: 0,
            comment: "",
            commentCntString: "",
            isPlaying: false,
            selectedCommentForReply: nil,
            replyTargetNick: "",
            isEnable: false
        )
    }
    
    struct State {
        let postId: String // 상세정보 보고있는 게시물 아이디
        let postDetail: PostDetailModel // 게시물 상세정보
        let thumbExtList: [String] // 이미지들 파일명 리스트
        let selectedTabIdx: Int// 선택한 이미지 idx
        let comment: String // 댓글
        let commentCntString: String // 댓글 개수
        let isPlaying: Bool // 영상 재생 여부
        let selectedCommentForReply: CommentModel? // 답글달기 위한 댓글
        let replyTargetNick: String // 답글달려고하는 유저의 "@닉네임 "
        let isEnable: Bool// 댓글, 답글 달 수 있는지 여부
            // return !comment.replacingOccurrences(of: replyTargetNick, with: "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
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
        case selectedImageIdx(Int)
        case updateComment(String)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .viewOnAppear:
            Task {
                do {
                    let result = try await NetworkService.shared.fetchPostDetail(postId: state.postId)
                    let replyCnt = result.comments.map { $0.replies.count }.reduce(0, +)
                    
                    state = State(
                        postId: state.postId,
                        postDetail: result.toPostDetailModel(),
                        thumbExtList: result.files.map { String($0.suffix(3)) },
                        selectedTabIdx: state.selectedTabIdx,
                        comment: state.comment,
                        commentCntString: "댓글 (\(result.comments.count + replyCnt))",
                        isPlaying: state.isPlaying,
                        selectedCommentForReply: state.selectedCommentForReply,
                        replyTargetNick: state.replyTargetNick,
                        isEnable: state.isEnable
                    )
                } catch {
                    print(error)
                }
            }
            
        case .playVideo:
            state = State(
                postId: state.postId,
                postDetail: state.postDetail,
                thumbExtList: state.thumbExtList,
                selectedTabIdx: state.selectedTabIdx,
                comment: state.comment,
                commentCntString: state.commentCntString,
                isPlaying: true,
                selectedCommentForReply: state.selectedCommentForReply,
                replyTargetNick: state.replyTargetNick,
                isEnable: state.isEnable
                )
                
        case .toggleVideo(let status):
                    state = State(
                        postId: state.postId,
                        postDetail: state.postDetail,
                        thumbExtList: state.thumbExtList,
                        selectedTabIdx: state.selectedTabIdx,
                        comment: state.comment,
                        commentCntString: state.commentCntString,
                        isPlaying: status,
                        selectedCommentForReply: state.selectedCommentForReply,
                        replyTargetNick: state.replyTargetNick,
                        isEnable: state.isEnable
                        )
        case .likePost:
            let id = state.postDetail.postId
            let likeStatus = !state.postDetail.isLike
            
            Task {
                do {
                    let query = UpdatePostLikeRequest(likeStatus: likeStatus)
                    let result = try await NetworkService.shared.updatePostLike(id: id, request: query).likeStatus
                    var postDetail = state.postDetail
                    postDetail.isLike = result
                    
                    state = State(
                        postId: state.postId,
                        postDetail: postDetail,
                        thumbExtList: state.thumbExtList,
                        selectedTabIdx: state.selectedTabIdx,
                        comment: state.comment,
                        commentCntString: state.commentCntString,
                        isPlaying: state.isPlaying,
                        selectedCommentForReply: state.selectedCommentForReply,
                        replyTargetNick: state.replyTargetNick,
                        isEnable: state.isEnable
                        )
                } catch {
                    print(error)
                }
            }
            
        case .selectCommentToReply(let comment):
            let replyTargetNick = "@" + comment.nick + " "
            
            state = State(
                postId: state.postId,
                postDetail: state.postDetail,
                thumbExtList: state.thumbExtList,
                selectedTabIdx: state.selectedTabIdx,
                comment: replyTargetNick,
                commentCntString: state.commentCntString,
                isPlaying: state.isPlaying,
                selectedCommentForReply: comment,
                replyTargetNick: replyTargetNick,
                isEnable: !replyTargetNick.replacingOccurrences(of: replyTargetNick, with: "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                )
            
        case .cancelReply:
            let comment = ""
            
            state = State(
                postId: state.postId,
                postDetail: state.postDetail,
                thumbExtList: state.thumbExtList,
                selectedTabIdx: state.selectedTabIdx,
                comment: comment,
                commentCntString: state.commentCntString,
                isPlaying: state.isPlaying,
                selectedCommentForReply: nil,
                replyTargetNick: comment,
                isEnable: !comment.replacingOccurrences(of: comment, with: "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                )
            
        case .blockDeleteReplyTargetNick(let comment):
            let new: String
            
            if !comment.hasPrefix(state.replyTargetNick) {
                new = state.replyTargetNick
            } else {
                new = comment
            }
            
            state = State(
                postId: state.postId,
                postDetail: state.postDetail,
                thumbExtList: state.thumbExtList,
                selectedTabIdx: state.selectedTabIdx,
                comment: new,
                commentCntString: state.commentCntString,
                isPlaying: state.isPlaying,
                selectedCommentForReply: state.selectedCommentForReply,
                replyTargetNick: state.replyTargetNick,
                isEnable: !new.replacingOccurrences(of: state.replyTargetNick, with: "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                )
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
            
        case .selectedImageIdx(let idx):
            state = State(
                postId: state.postId,
                postDetail: state.postDetail,
                thumbExtList: state.thumbExtList,
                selectedTabIdx: idx,
                comment: state.comment,
                commentCntString: state.commentCntString,
                isPlaying: state.isPlaying,
                selectedCommentForReply: state.selectedCommentForReply,
                replyTargetNick: state.replyTargetNick,
                isEnable: state.isEnable
                )
            
        case .updateComment(let newComment):
            state = State(
                postId: state.postId,
                postDetail: state.postDetail,
                thumbExtList: state.thumbExtList,
                selectedTabIdx: state.selectedTabIdx,
                comment: newComment,
                commentCntString: state.commentCntString,
                isPlaying: state.isPlaying,
                selectedCommentForReply: state.selectedCommentForReply,
                replyTargetNick: state.replyTargetNick,
                isEnable: !newComment.replacingOccurrences(of: state.replyTargetNick, with: "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                )
            
        }
    }
}
