//
//  CustomWebView.swift
//  Mot
//
//  Created by 김정윤 on 7/31/25.
//

import SwiftUI
import WebKit

struct CustomWebView: UIViewRepresentable {
    // WebView 내에서 JS메시지 처리가능하도록 Coordinator 생성
    // - WKScriptMessageHandler, WKNavigationDelegate 역할
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        // JS메시지를 받을 이름 등록
        let contentController = WKUserContentController()
        contentController.add(context.coordinator, name: "click_attendance_button")
        contentController.add(context.coordinator, name: "complete_attendance")
        
        // 위 핸들러 등록
        let config = WKWebViewConfiguration()
        config.userContentController = contentController
        
        // 해당 설정으로 웹뷰 구성
        // - 페이지 로딩 완료 감지를 위한 delegate 설정
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator

        // URL 및 Header 설정
        @BundleWrapper(BundleData.eventPath) var eventPath
        guard let url = URL(string: eventPath) else { return webView }
        var request = URLRequest(url: url)
        let headers = Header.merge(.apiKey)
        request.allHTTPHeaderFields = headers
        // 설정된 URL로 webview 열기
        webView.load(request)
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
    
    }
    
    // MARK: Coordinator
    // - JS -> iOS 수신 및 iOS -> JS 송신
    // - 웹뷰 delegate 역할
    class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate {
        var parent: CustomWebView
        var webView: WKWebView?

        init(_ parent: CustomWebView) {
            self.parent = parent
        }
        
        // 받아온 메시지에 따라 이벤트 처리
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            switch message.name {
            case "click_attendance_button":
                sendAccessToken()
            case "complete_attendance":
                if let count = message.body as? Int {
                    showAttendanceAlert(count: count)
                }
            default:
                break
            }
        }

        // iOS -> JS로 토큰 전달
        func sendAccessToken() {
            @BundleWrapper(BundleData.auth) var accessToken
            webView?.evaluateJavaScript("requestAttendance('\(accessToken)')", completionHandler: { result, error in
                if let error = error {
                    print("JS Error: \(error.localizedDescription)")
                }
            })
        }
        
        // 출석 완료됨 확인 가능
        func showAttendanceAlert(count: Int) {
            // SwiftUI 쪽에 전달하려면 Combine 또는 Binding 활용
            print("출석 완료: \(count)회") // 임시 처리
        }

        // webView 주입
        // - 웹 페이지 로딩이 완전히 끝나면 호출됨 -> 자동으로 이 함수가 불려짐
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            self.webView = webView // Coordinator 내 webview 저장
        }
    }
}
