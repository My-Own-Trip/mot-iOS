//
//  PayView.swift
//  Mot
//
//  Created by 김정윤 on 8/9/25.
//

import SwiftUI
import WebKit
import iamport_ios

struct PayView: UIViewRepresentable {
    @Environment(\.dismiss) var dismiss
    @BundleWrapper(BundleData.userCode) var userCode
    @BundleWrapper(BundleData.appScheme) var appScheme
    let paymentItem: PaymentItem
    let completionHandler: ((String?, String?) -> Void) // success, failed
    
    init(from paymentItem: PaymentItem, completionHandler: @escaping (String?, String?) -> Void) {
        self.paymentItem = paymentItem
        self.completionHandler = completionHandler
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        requestIamportPayment(webView)
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) { }
    
    private func requestIamportPayment(_ webView: WKWebView) {
        /// INIpayTest - 아임포트가 제공하는 이니시스 테스트 상점 ID
        let payment = IamportPayment(
            pg: PG.html5_inicis.makePgRawName(pgId: "INIpayTest"),
            merchant_uid: paymentItem.merchantId,
            amount: "\(paymentItem.amount)").then {
                $0.pay_method = "card"
                $0.name = paymentItem.ProductName
                $0.buyer_name = "김정윤"
                $0.app_scheme = appScheme // 결제 후 돌아올 앱스킴
            }
        
        Iamport.shared.paymentWebView(webViewMode: webView, userCode: userCode, payment: payment) { response in
            print(String(describing: response))
            
            guard let response else {
                dismiss()
                completionHandler(nil, "알 수 없는 문제가 발생했습니다")
                return
            }
            
            if let success = response.success, success  {
                guard let impUid = response.imp_uid, let _ = response.merchant_uid else {
                    dismiss()
                    completionHandler(nil, "impUID 또는 merchantUID가 nil입니다")
                    return
                }
                // 결제 성공했다면 completionHandler로 impUID 보내기
                completionHandler(impUid, nil)
            } else {
                // 결제가 취소됐다면
                dismiss()
                print("결제 취소")
                completionHandler(nil, "결제가 취소되었습니다")
            }
        }
    }
}
