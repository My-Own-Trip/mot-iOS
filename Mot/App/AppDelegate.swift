//
//  AppDelegate.swift
//  Mot
//
//  Created by 아라 on 8/16/25.
//

import UIKit
import Firebase
import FirebaseCore
import FirebaseMessaging
import UserNotifications
import Kingfisher

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        
        FirebaseApp.configure()
        
        Messaging.messaging().delegate = self
        
        registerForPushNotifications(application)
        
        NetworkMoniteringService.shared.startMonitoring()
        
        let cache = ImageCache.default
        cache.memoryStorage.config.totalCostLimit = 25 * 1024 * 1024 // 캐시메모리 최대 25MB
        cache.diskStorage.config.sizeLimit = 100 * 1024 * 1024 // 디스크캐시 최대 100MB
        cache.diskStorage.config.expiration = .days(7) // 7일 후 캐시 삭제
        
        return true
    }
    
    // APNS에 디바이스 토큰 등록 성공시
    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        print("APNS token: \(deviceToken)")
        // 파이어베이스에 등록
        Messaging.messaging().apnsToken = deviceToken
    }
    
    func registerForPushNotifications(_ application: UIApplication) {
        // 앱 실행 시 알림 권한 요청
        UNUserNotificationCenter.current().delegate = self
        
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
            guard error == nil else { return }
            
            // 알림 권한 허용 시 APNS 등록
            DispatchQueue.main.async {
                application.registerForRemoteNotifications()
            }
        }
    }
}

extension AppDelegate: UNUserNotificationCenterDelegate {
    // Foreground에서 푸시 알림 왔을 때
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        
        let userInfo = notification.request.content.userInfo
        if let roomId = userInfo["room_id"] as? String {
            let coord = AppCoordinator.shared
            
            // 현재 해당 채팅방에 있는 경우
            if !coord.shouldShowNotification(for: roomId) {
                // 배너 표시 x
                completionHandler([.badge])
                return
            } else {
                UIApplication.shared.applicationIconBadgeNumber += 1
                NotificationCenter.default.post(
                    name: .updateChatRoom,
                    object: nil,
                    userInfo: ["roomId" : roomId]
                )
                
                completionHandler([.list, .banner, .badge])
            }
        }
    }
    
    // Background 푸시 알림 탭
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        
        let userInfo = response.notification.request.content.userInfo as NSDictionary
        
        print(#function)
        print(userInfo)
        
        if let aps = userInfo["aps"] as? [String: Any],
           let alert = aps["alert"] as? [String: Any],
           let nick = alert["subtitle"] as? String,
           let roomId = userInfo["room_id"] as? String {
            
            UIApplication.shared.applicationIconBadgeNumber -= AppStorageManager.shared.unreadCount[roomId] ?? 0
            
            if AppCoordinator.shared.shouldShowNotification(for: roomId) {
                NotificationCenter.default.post(
                    name: .openChatRoom,
                    object: nil,
                    userInfo: ["roomId": roomId, "nick": nick]
                )
            }
        }
    }
}

extension AppDelegate: MessagingDelegate {
    // FCM 토큰 업데이트
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        print("Firebase registration token: \(String(describing: fcmToken))")
        guard let fcmToken else { return }
        // UserDefaults에 fcmToken 저장
        AppStorageManager.shared.deviceToken = fcmToken
        let dataDict: [String: String] = ["token": fcmToken]
        NotificationCenter.default.post(
            name: Notification.Name("FCMToken"),
            object: nil,
            userInfo: dataDict
        )
    }
}
