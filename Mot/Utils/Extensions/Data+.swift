//
//  Data.swift
//  Mot
//
//  Created by 김정윤 on 8/14/25.
//

import Foundation

extension Data {
    /// 해당 데이터가 서버 내 업로드 가능한  jpeg나 png인지
    var isEnableImage: Bool {
        var buffer = [UInt8](repeating: 0, count: 8) // 첫 8바이트 저장할 공간
        self.copyBytes(to: &buffer, count: 8) // data에서 첫 8바이트 가져오기
        
        var type: String? = nil
        
        // JPEG
        if buffer[0] == 0xFF && buffer[1] == 0xD8 { // JPEG/JPG 파일은 항상 0xFF/0xD8으로 시작
            type = "jpeg"
        }
        // PNG : PNG 파일은 각 바이트의 시작이 89/50/4E/47/0D/0A/1A/0A
        if buffer[0] == 0x89 && buffer[1] == 0x50 && buffer[2] == 0x4E &&
           buffer[3] == 0x47 && buffer[4] == 0x0D && buffer[5] == 0x0A &&
           buffer[6] == 0x1A && buffer[7] == 0x0A {
            type = "png"
        }
        
        return ["jpeg", "png"].contains(type)
    }
}
