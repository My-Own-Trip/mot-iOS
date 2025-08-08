//
//  IamportPaymentView.swift
//  Mot
//
//  Created by 김정윤 on 8/8/25.
//

import SwiftUI
import iamport_ios

struct IamportPaymentView: UIViewControllerRepresentable {
    var merchantUid: String
    var productName: String
    var price: Int
    var completionHandler: ((String) -> Void)
    
    func makeUIViewController(context: Context) -> UIViewController {
        let view = IamportPaymentViewController(merchantUid: merchantUid, productName: productName, price: price, completionHandler: completionHandler)
        view.completionHandler = completionHandler
        return view
    }
    
    func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {}
}

class IamportPaymentViewController: UIViewController {
    var merchantUid: String
    var productName: String
    var price: Int
    var completionHandler: ((String) -> Void)
    
    init(merchantUid: String, productName: String, price: Int, completionHandler: @escaping ((String) -> Void)) {
        self.merchantUid = merchantUid
        self.productName = productName
        self.price = price
        self.completionHandler = completionHandler
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        requestIamportPayment()
    }

    // 아임포트 SDK 결제 요청
    func requestIamportPayment() {
        let userCode = "iamport" // iamport 에서 부여받은 가맹점 식별코드
        let payment = createPaymentData()

        Iamport.shared.payment(viewController: self,
                               userCode: userCode, payment: payment) { [weak self] response in
    
            guard let self else { return }
            guard let response else { return }
            
            if let isSuccess = response.success, isSuccess {
                guard let uid = response.imp_uid else { return }
                completionHandler(uid)
            }
        }
    }
    
    // 아임포트 결제 데이터 생성
    func createPaymentData() -> IamportPayment {
        return IamportPayment(
            pg: PG.html5_inicis.makePgRawName(pgId: "INIpayTest"),
            merchant_uid: merchantUid,
            amount: "\(price)").then {
                $0.pay_method = "card"
                $0.name = productName
                $0.buyer_name = "김새싹"
                $0.app_scheme = "mot.sesac" // 결제 후 돌아올 앱스킴
            }
    }
}
