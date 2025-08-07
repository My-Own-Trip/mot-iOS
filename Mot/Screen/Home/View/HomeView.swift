//
//  HomeView.swift
//  Mot
//
//  Created by 김정윤 on 7/30/25.
//

import SwiftUI

struct HomeView: View {
    @ObservedObject private var store: HomeStore = HomeStore()
    
    var body: some View {
        ScrollView {
            filteringView
                .padding(.top, 16)
        }
        .background(Color.white)
        .navigationBarItems(leading: logoView)
        .navigationBarItems(trailing: navigationBarTrailingView)
    }
}

// MARK: Navigation Bar Item
extension HomeView {
    private var logoView: some View {
        Text("mot.")
            .font(.title2)
            .foregroundStyle(.rosyPink)
    }
    
    private var navigationBarTrailingView: some View {
        HStack {
            Button {
                // TODO: 알림 뷰 전환 액션 send
            } label: {
                Image(ImgName.NavigationBar.noti.rawValue)
                    .frame(width: 28, height: 28)
            }

            Button {
                store.send(.searchBtnTapped)
            } label: {
                Image(ImgName.NavigationBar.search.rawValue)
                    .frame(width: 28, height: 28)
            }
        }
        .foregroundStyle(.gray75)
    }
}

// MARK: Filtering View
extension HomeView {
    private var filteringView: some View {
        ScrollView(.horizontal) {
            LazyHStack {
                ForEach(Category.allCases, id: \.self) { category in
                    if category == .none {
                        countryBottonView
                    } else {
                        categoryCellView(category)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .scrollIndicators(.hidden)
    }
    
    private var countryBottonView: some View {
        Button {
            store.send(.countryToggleBtnTapped)
        } label: {
            HStack {
                Text("나라")
                Image(ImgName.Button.chevronDown.rawValue)
                    .resizable()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(.gray75)
            }
        }
        .asBorderd()
    }
    
    private func categoryCellView(_ category: Category) -> some View {
        Button {
            store.send(.selectedCategory(category))
        } label: {
            Text(category.rawValue)
                .asBorderd()
                .background(.white)
        }
    }
}
