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
    
    // 비디오에서 썸네일 추출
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
            
            // 이미지 압축 (Live Activity는 메모리 제한이 있음)
            if let resizedImage = resizeImage(uiImage, targetSize: CGSize(width: 200, height: 200)),
               let jpegData = resizedImage.jpegData(compressionQuality: 0.5) {
                return jpegData
            }
            
            return uiImage.jpegData(compressionQuality: 0.5)
        } catch {
            print("Failed to extract thumbnail: \(error)")
            return nil
        }
    }
    
    func downloadImage(_ url: URL?) async -> Data? {
        guard let url else {
            print("❌ URL is nil")
            return nil
        }
        
        print("📍 Downloading image from: \(url.absoluteString)")
        
        return await withCheckedContinuation { continuation in
            NetworkService.shared.session
                .request(url)
                .responseData { response in
                    switch response.result {
                    case .success(let data):
                        print("✅ Downloaded \(data.count) bytes")
                        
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
                        
                        // 이미지 리사이즈 및 압축 (Live Activity 제한: 4KB)
                        if let resizedImage = self.resizeImage(uiImage, targetSize: CGSize(width: 80, height: 80)),
                           let compressedData = resizedImage.jpegData(compressionQuality: 0.5) {
                            
                            // 4KB 초과 시 추가 압축
                            var finalData = compressedData
                            var quality: CGFloat = 0.5
                            
                            while finalData.count > 3800 && quality > 0.1 { // 3.8KB로 안전하게
                                quality -= 0.05
                                if let recompressed = resizedImage.jpegData(compressionQuality: quality) {
                                    finalData = recompressed
                                } else {
                                    break
                                }
                            }
                            
                            print("✅ Final size: \(finalData.count) bytes (quality: \(quality))")
                            
                            if finalData.count > 4000 {
                                print("⚠️ Still too large, using smaller size")
                                // 더 작은 사이즈로 재시도
                                if let smallerImage = self.resizeImage(uiImage, targetSize: CGSize(width: 50, height: 50)),
                                   let smallerData = smallerImage.jpegData(compressionQuality: 0.5) {
                                    print("✅ Smaller size: \(smallerData.count) bytes")
                                    continuation.resume(returning: smallerData)
                                    return
                                }
                            }
                            
                            continuation.resume(returning: finalData)
                        } else {
                            continuation.resume(returning: data)
                        }
                        
                    case .failure(let error):
                        print("❌ Failed to download image: \(error)")
                        
                        if let statusCode = response.response?.statusCode {
                            print("   Status code: \(statusCode)")
                            
                            // 419: 토큰 만료 (AuthInterceptor가 자동 처리)
                            // 418: 재로그인 필요 (AuthInterceptor가 알림 표시)
                            if statusCode == 419 {
                                print("   ⭐️ Token expired - AuthInterceptor will retry")
                            } else if statusCode == 418 {
                                print("   ⚠️ Re-login required")
                            }
                        }
                        
                        if let data = response.data,
                           let errorMessage = String(data: data, encoding: .utf8) {
                            print("   Error response: \(errorMessage)")
                        }
                        
                        continuation.resume(returning: nil)
                    }
                }
        }
    }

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
