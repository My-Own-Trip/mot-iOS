//
//  EmailLoginQuery.swift
//  Mot
//
//  Created by 김정윤 on 8/23/25.
//

import Foundation

struct EmailLoginQuery: Encodable {
    let email: String
    let password: String
    let deviceToken: String = "eyJraWQiOiJweWFSUXBBYm5ZIiwiYWxnIjoiUlMyNTYifQ.eyJpc3MiOiJodHRwczovL2FwcGxlaWQuYXBwbGUuY29tIiwiYXVk.."
}
