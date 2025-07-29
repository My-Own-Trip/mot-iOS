//
//  ContentView.swift
//  Mot
//
//  Created by 아라 on 7/28/25.
//

import SwiftUI

struct TabBarView: View {
    @State private var tag = 0
    
    var body: some View {
        TabView(selection: $tag) {
            Text("Home")
                .tabItem {
                    Image(tag == 0 ? ImgName.TabBar.homeFill.rawValue : ImgName.TabBar.homeEmpty.rawValue)
                }
                .tag(0)
            
            Text("Community")
                .tabItem {
                    Image(tag == 1 ? ImgName.TabBar.communityFill.rawValue : ImgName.TabBar.communityEmpty.rawValue)
                }
                .tag(1)
            
            Text("Chat")
                .tabItem {
                    Image(tag == 2 ? ImgName.TabBar.chatFill.rawValue : ImgName.TabBar.chatEmpty.rawValue)
                }
                .tag(2)
            
            Text("Profile")
                .tabItem {
                    Image(tag == 3 ? ImgName.TabBar.profileFill.rawValue : ImgName.TabBar.profileEmpty.rawValue)
                }
                .tag(3)
        }
    }
}

#Preview {
    TabBarView()
}
