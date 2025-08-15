//
//  Image+.swift
//  Mot
//
//  Created by 아라 on 8/15/25.
//

import SwiftUI

extension Image {
    init?(_ data: Data) {
        guard let image = UIImage(data: data) else {
            self.init(systemName: "progress.indicator")
            return
        }
        
        self.init(uiImage: image)
    }
}
