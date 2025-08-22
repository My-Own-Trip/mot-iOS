//
//  LoadingView.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import SwiftUI

struct LoadingView: View {
    var body: some View {
        ZStack {
            Color.white
            Color.black.opacity(0.1)
                .ignoresSafeArea()
            ProgressView()
                .scaleEffect(1.5)
        }
    }
}
