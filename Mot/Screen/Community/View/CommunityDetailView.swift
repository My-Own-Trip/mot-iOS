//
//  CommunityDetailView.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import SwiftUI

struct CommunityDetailView: View {
    @EnvironmentObject var tabBarState: TabBarState
    @State private var selectIdx = 0
    @State private var comment = ""
    @FocusState private var isFocused: Bool
    
    var body: some View {
        ZStack(alignment: .bottom) {
            communityContentView()
            commentView()
            
                    }
        .background(.gray15)
        .navigationBar(leading: {}) {
            Image(ImgName.Button.scrapEmpty.rawValue)
                .renderingMode(.template)
                .resizable()
                .frame(width: 24, height: 24)
                .foregroundStyle(.gray60)
                .debounce {
                    print("scrap")
                }
        }
        .toolbarRole(.editor)
        .navigationTitle("게시물")
        .onAppear {
            tabBarState.isHidden = true
        }
        .onDisappear {
            tabBarState.isHidden = false
        }
    }
}

extension CommunityDetailView {
    // MARK: CommunityContentView
    private func communityContentView() -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                textView("제목입니둥", isTitle: true)
                
                TabView(selection: $selectIdx) {
                    ForEach(0..<3) { idx in
                        Image(systemName: "star.fill")
                            .resizable()
                            .background(.rosyPink)
                    }
                }
                .frame(height: UIScreen.main.bounds.width)
                .tabViewStyle(.page)
                
                textView("fdmfaldmfaklfmalkdmfaklmflklkfalkfmaklfmdlakmfdlakmfalkmdflkamdfkladklfamdklfmalkdsmfakldmfkl", isTitle: false)
                
                commentTitleView()
            }
        }
        .padding(.vertical, 20)
        .scrollDismissesKeyboard(.immediately)
    }
    
    private func commentTitleView() -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Divider()
                .foregroundStyle(.gray60)
            Text("댓글")
                .font(.boldBody2)
                .foregroundStyle(.gray90)
                .padding(.horizontal, 20)
        }
    }
    
    // MARK: TextView
    private func textView(_ text: String, isTitle: Bool) -> some View {
        Text(text)
            .font(isTitle ? .boldBody1 : .mediumBody1)
            .foregroundStyle(isTitle ? .black : .gray90)
            .lineLimit(nil)
            .lineSpacing(5)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
    }
    
    // MARK: CommentView
    private func commentView() -> some View {
         HStack(alignment: .bottom, spacing: 8) {
                 ZStack {
                     GrowingTextField(placeholder: "댓글을 입력해보세요 :D", text: $comment)
                 }
                 
                 Button {
                     print("tapped")
                 } label: {
                     Image(systemName: "paperplane.fill")
                         .renderingMode(.template)
                         .resizable()
                         .frame(width: 24, height: 24)
                         .foregroundStyle(.rosyPink)
                 }
                 .offset(y: -8)
         }
         .padding(.horizontal)
         .padding(.vertical, 8)
         .background(.white)
    }
}
