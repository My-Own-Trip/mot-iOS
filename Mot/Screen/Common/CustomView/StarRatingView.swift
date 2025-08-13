//
//  StarRatingView.swift
//  Mot
//
//  Created by 김정윤 on 8/13/25.
//

import SwiftUI

struct StarRatingView: View {
    private let maxRating = 5
    @State private var rating = 0
    private let size: CGFloat = 28
    private let space: CGFloat = 4
    private let width: CGFloat = 32 * 5 // size + space * 별 개수 5
    private var getRate: (Int) -> Void
    
    init(_ getRate: @escaping (Int) -> Void) {
        self.getRate = getRate
    }
    
    var body: some View {
        HStack(spacing: space) {
            GeometryReader { geo in
                HStack(spacing: space) {
                    ForEach(0..<maxRating, id: \.self) { idx in
                        Image(idx < rating ?
                              ImgName.Button.starFill.rawValue : ImgName.Button.starEmpty.rawValue)
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: size, height: size)
                        .foregroundStyle(idx < rating ? .rosyPink : .gray45)
                        .animation(.easeInOut(duration: 0.2), value: rating)
                    }
                }
                .gesture(
                    DragGesture(minimumDistance: 0) // 탭했을 때도 인식하게 하기 위해 minimumDistance = 0
                        .onChanged { value in
                            // 별 하나의 너비 = 전체 별 프레임 너비 / 별 개수
                            let starWidth = geo.size.width / CGFloat(maxRating)
                            // 현재 드래그 위치 / 별 너비 + 1 = 채우고자 하는 별의 개수
                            let newRating = Int(value.location.x / starWidth) + 1
                            // min(maxRating, newRating) : 만약 newRating이 5 이상 넘어가는 것 같으면 5로 보정
                            // max(0, ...) : 0보다 내려가는 것 같으면 0으로 보정
                            rating = max(0, min(maxRating, newRating))
                        }
                        .onEnded { value in
                            // 드래그 끝난 시점에 같은 동작해주기
                            let starWidth = geo.size.width / CGFloat(maxRating)
                            let newRating = Int(value.location.x / starWidth) + 1
                            rating = max(0, min(maxRating, newRating))
                            getRate(rating)
                        }
                )
            }
        }
        .frame(width: width, height: size) // width : 별+간격 맞춤 
    }
}
