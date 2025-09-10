//
//  ActivitySearchView.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import SwiftUI

struct ActivitySearchView: View {
    @StateObject private var store = ActivitySearchStore()
    
    var body: some View {
        VStack {
            SearchBar(searchType: .activity, text: Binding(get: { store.state.keyword }, set: { store.send(.changedKeyword($0))}))
                .onSubmit {
                    store.send(.search)
                }
            
            ZStack(alignment: .center) {
                ScrollView {
                    LazyVStack {
                        ForEach(Array(store.state.searchList.enumerated()), id: \.offset) { idx, item in
                            NavigationLink {
                                LazyView(ActivityDetailView(activityId: item.activityID))
                            } label: {
                                ActivityCellView(item, idx: idx, keepButtonAction: {
                                    store.send(.keep(item, idx: idx))
                                })
                                .padding(.horizontal, 20)
                            }
                        }
                    }
                }
                
                if store.state.searchList.isEmpty && store.state.isSubmit {
                    Text("해당 제목이 포함된 액티빅티가 없어요 :(")
                        .foregroundStyle(.gray75)
                        .font(.boldBody2)
                        .offset(y: -44)
                }
                
                if store.state.isLoading {
                    LoadingView()
                }
            }
        }
        .background(.gray15)
        .navigationTitle("액티빅티 검색")
        .toolbarRole(.editor)
        .onAppear {
            store.send(.search)
        }
    }
}


