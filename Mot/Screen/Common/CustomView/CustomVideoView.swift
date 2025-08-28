//
//  CustomVideoView.swift
//  Mot
//
//  Created by 김정윤 on 8/1/25.
//

import SwiftUI
import AVKit

struct CustomVideoView: UIViewControllerRepresentable {
    let videoURL: URL?
    @Binding var isPlaying: Bool

    // SwiftUI <-> UIKit 간 데이터 연결을 돕기 위한 인스턴스
    func makeCoordinator() -> Coordinator {
        Coordinator(isPlaying: $isPlaying)
    }

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        guard let url = videoURL else { return .init() }
        
        // 헤더 보내기 위한 asset 정의
        let asset = AVURLAsset(url: url,
                               options: ["AVURLAssetHTTPHeaderFieldsKey": Header.merge(.auth, .apiKey)])
        // 재생할 데이터
        let playerItem = AVPlayerItem(asset: asset)
        let player = AVPlayer(playerItem: playerItem)

        // AVPlayerViewController 구성
        let controller = AVPlayerViewController()
        controller.player = player
        controller.videoGravity = .resizeAspectFill // 화면 꽉 차게

        // 플레이어의 상태를 확인하기 위해 kvo 등록
        context.coordinator.observePlayer(player)

        return controller
    }

    // SwiftUI 상태 변화에 따라 뷰 갱신
    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        guard let player = uiViewController.player else { return }
        
        // 현재 비디오 상태 - 재생 중인지?
        let isActuallyPlaying = player.timeControlStatus == .playing

        // 만약 뷰에서 온 데이터는 재생 중인데 실제 영상이 재생중이 아니라면 -> 재생
        // 뷰에서 온 데이터는 재생 중이 아닌데 실제 영상이 재생 중이라면 -> 재생 멈춤
        if isPlaying != isActuallyPlaying {
            if isPlaying {
                player.play()
            } else {
                player.pause()
            }
        }
    }
    
    // 뷰가 사라질 때 호출돼 메모리 정리
     static func dismantleUIViewController(_ uiViewController: AVPlayerViewController, coordinator: Coordinator) {
         if let player = uiViewController.player {
             player.pause() // 영상 멈추고
             player.replaceCurrentItem(with: nil) // 현재 재생 아이템 메모리에서 내리기
         }
         uiViewController.player = nil // 플레이어 자체를 메모리에서 내리기
     }

    // MARK: Coordinator
    class Coordinator: NSObject {
        @Binding var isPlaying: Bool // View에서 전달받은 isPlaying
        private var observation: NSKeyValueObservation?

        init(isPlaying: Binding<Bool>) {
            self._isPlaying = isPlaying
        }

        // AVPlayer의 timeControlStatus가 변경될 때마다 호출
        func observePlayer(_ player: AVPlayer) {
            // 변경이 생겼을 때 감지
            observation = player.observe(\.timeControlStatus, options: [.new, .initial]) { [weak self] player, change in
                guard let self else { return }
                DispatchQueue.main.async {
                    switch player.timeControlStatus {
                    case .playing: // 실제로 재생 중이라면
                        self.isPlaying = true
                    case .paused: // 일시정지 상태라면
                        self.isPlaying = false
                    case .waitingToPlayAtSpecifiedRate: // 버퍼링 중이라면
                        self.isPlaying = false
                    @unknown default: // 그 외
                        self.isPlaying = false
                    }
                }
            }
        }

        deinit {
            print("🔥 deinit!")
            observation?.invalidate()
        }
    }
}
