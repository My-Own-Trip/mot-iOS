//
//  ThumbnailManager.swift
//  Mot
//
//  Created by 김정윤 on 11/21/25.
//

import UIKit
import AVFoundation
import Alamofire

final class ThumbnailManager {
    private init() { }
    static let shared = ThumbnailManager()
    
    // MARK: 영상 썸네일 다운
    func extractThumbnail(_ url: URL?) async -> Data? {
        guard let url else { return nil }
      
        // 헤더 보내기 위한 asset 정의
        let asset = AVURLAsset(url: url,
                               options: ["AVURLAssetHTTPHeaderFieldsKey": Header.merge(.auth, .apiKey)])
        
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true
        
        // 첫 프레임 추출 (0초 시점)
        let time = CMTime(seconds: 0, preferredTimescale: 600)
        
        do {
            let cgImage = try imageGenerator.copyCGImage(at: time, actualTime: nil)
            let uiImage = UIImage(cgImage: cgImage)
            
            print("✅ Extracted thumbnail: \(uiImage.size)")
            
            // 4KB 이하로 압축
            return compressImageForLiveActivity(uiImage)
        } catch {
            print("❌ Failed to extract thumbnail: \(error)")
            return nil
        }
    }
    
    // MARK: 이미지 다운로드 (4KB 이하로 압축)
    func downloadImage(_ url: URL?) async -> Data? {
        guard let url else { return nil }
    
        return await withCheckedContinuation { [weak self] continuation in
            guard let self else { return }
            NetworkService.shared.session
                .request(url)
                .responseData { response in
                    switch response.result {
                    case .success(let data):
                        print("✅ Downloaded \(data.count) bytes (\(String(format: "%.1f", Double(data.count)/1024))KB)")
                        
                        // 이미지 검증
                        guard let uiImage = UIImage(data: data) else {
                            print("❌ Cannot create UIImage from data")
                            if let jsonString = String(data: data, encoding: .utf8) {
                                print("⚠️ Data is JSON/String: \(jsonString)")
                            }
                            continuation.resume(returning: nil)
                            return
                        }
                        
                        print("✅ Valid image: \(uiImage.size)")
                        
                        // 4KB 이하로 압축
                        let compressedData = self.compressImageForLiveActivity(uiImage)
                        continuation.resume(returning: compressedData)
                        
                    case .failure(let error):
                        print("❌ Failed to download image: \(error)")
                        continuation.resume(returning: nil)
                    }
                }
        }
    }
    

    // MARK: Live Activity용 이미지 압축 (4KB 이하)
    private func compressImageForLiveActivity(_ image: UIImage) -> Data? {
        // Live Activity에서 56x56으로 표시
        // Retina 디스플레이 대응으로 60x60 크기로 리사이즈
        guard let resizedImage = resizeImage(image, targetSize: CGSize(width: 60, height: 60)) else {
            print("❌ Failed to resize image")
            return nil
        }
        
        // 60x60은 일반적으로 품질 0.7에서도 4KB 이하
        if let compressedData = resizedImage.jpegData(compressionQuality: 0.7) {
            let sizeKB = Double(compressedData.count) / 1024
            print("✅ Compressed to \(compressedData.count) bytes (\(String(format: "%.1f", sizeKB))KB) at quality 0.7")
            
            // 4KB 이하면 바로 반환
            if compressedData.count <= 3800 {
                return compressedData
            }
            
            // 혹시 4KB 넘으면 품질만 낮춤
            print("⚠️ Size exceeds 3.8KB, reducing quality")
            var quality: CGFloat = 0.6
            while quality > 0.3 {
                if let recompressed = resizedImage.jpegData(compressionQuality: quality) {
                    print("🔄 Trying quality \(quality): \(recompressed.count) bytes")
                    if recompressed.count <= 3800 {
                        print("✅ Final size: \(recompressed.count) bytes (\(String(format: "%.1f", Double(recompressed.count)/1024))KB)")
                        return recompressed
                    }
                }
                quality -= 0.1
            }
        }
        
        // 그래도 안되면 더 작은 크기
        print("⚠️ Reducing size to 50x50")
        if let tinyImage = resizeImage(image, targetSize: CGSize(width: 50, height: 50)),
           let tinyData = tinyImage.jpegData(compressionQuality: 0.5) {
            print("✅ Tiny size: \(tinyData.count) bytes (\(String(format: "%.1f", Double(tinyData.count)/1024))KB)")
            return tinyData
        }
        
        print("❌ Could not compress image to under 4KB")
        return nil
    }
    
    // MARK: 이미지 리사이즈
    private func resizeImage(_ image: UIImage, targetSize: CGSize) -> UIImage? {
        let size = image.size
        let widthRatio = targetSize.width / size.width
        let heightRatio = targetSize.height / size.height
        let ratio = min(widthRatio, heightRatio)
        
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
        let rect = CGRect(origin: .zero, size: newSize)
        
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: rect)
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return newImage
    }
}
