//
//  UIImage+.swift
//  Mot
//
//  Created by 김정윤 on 8/17/25.
//

import UIKit

extension UIImage {
    /// 1mb까지 이미지를 압축한 데이터
    var compressedImageData: Data? {
        let maxFileSize = 1024 * 1024 // 1MB
        var compression: CGFloat = 1.0
        // 원본이미지
        guard var imageData = self.jpegData(compressionQuality: compression) else { return nil }
        
        // 이미지 용량이 1mb보다 크고 압축률이 0.01보다 클 때
        while imageData.count > maxFileSize && compression > 0.01 {
            compression -= 0.1 // 0.1씩 줄이면서 압축하기
            if let data = self.jpegData(compressionQuality: compression) {
                imageData = data
            }
        }
        
        // 압축한 이미지 데이터 반환
        return imageData
    }
}
