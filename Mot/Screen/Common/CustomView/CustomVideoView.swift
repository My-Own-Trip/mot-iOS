//
//  CustomVideoView.swift
//  Mot
//
//  Created by 김정윤 on 8/1/25.
//

import SwiftUI
import AVKit

struct CustomVideoView: UIViewControllerRepresentable {
    let videoURL: URL

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        // URL과 헤더로 구성된 Asset
        let asset = AVURLAsset(url: videoURL,
                               options: ["AVURLAssetHTTPHeaderFieldsKey": Header.merge(.auth, .apiKey)])
        // 플레이 할 아이템
        let playerItem = AVPlayerItem(asset: asset)
        // 플레이어 구성
        let player = AVPlayer(playerItem: playerItem)

        let controller = AVPlayerViewController()
        controller.player = player
        controller.videoGravity = .resizeAspectFill // 꽉 차게
        player.play() // 🧐 cell이 보일때만 재생하게 하도록 추후 수정해보기 

        return controller
    }

    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
     
    }
}

