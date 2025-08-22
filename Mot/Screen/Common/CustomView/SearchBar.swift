//
//  SearchBar.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import SwiftUI

struct SearchBar: View {
    private var searchType: SearchBarType
    @Binding var text: String
    
    init(searchType: SearchBarType, text: Binding<String>) {
        self.searchType = searchType
        self._text = text
    }

    var body: some View {
        ZStack {
            Capsule()
                .fill(.white)
                .frame(height: 44)
                .overlay {
                    Capsule()
                        .stroke(lineWidth: 1)
                        .foregroundStyle(.rosyPink)
                }
                .clipShape(Capsule())
            
            HStack {
                Image(ImgName.NavigationBar.search.rawValue)
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(.deepRosy)
                    .frame(width: 20, height: 20)
                
                TextField(text: $text) {
                    Text(searchType.placeholder)
                        .font(.mediumBody2)
                        .foregroundStyle(.gray75)
                }
                .font(.mediumBody2)
            }
            .padding(.horizontal)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(searchType.bgColor)
    }
}
