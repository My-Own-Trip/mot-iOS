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
        var postId: String = ""
        var postDetail: PostDetailModel = .init(postId: "", title: "", content: "", category: .none, country: .none, activityId: "", activityTitle: "", comments: [], isLike: false, longitude: 0, latitude: 0, files: [], userID: "", nick: "", profileImage: "", createdAt: "")
        var thumbExtList: [String] = []
        var selectedTabIdx = 0
        var comment = ""
        var commentCntString = ""
        var isPlaying = false
        var isEnable: Bool {
            return !comment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }
    
    enum Intent {
        case viewOnAppear
        case playVideo
        case toggleVideo(Bool)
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
        }
    }
}
