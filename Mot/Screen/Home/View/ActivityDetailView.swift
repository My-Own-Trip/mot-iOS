//
//  ActivityDetailView.swift
//  Mot
//
//  Created by 김정윤 on 8/4/25.
//

import SwiftUI
import MapKit

struct ActivityDetailView: View {
    @EnvironmentObject var tabBarState: TabBarState
    
    init(store: ActivityDetailViewStore) {
        self.store = store
    }
    
    @ObservedObject private var store: ActivityDetailViewStore
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                ZStack(alignment: .top) {
//                    if store.state.paymentViewAppear {
//                        IamportPaymentView(merchantUid: store.state.merchantId,
//                                           productName: store.state.productName,
//                                           price: store.state.price, completionHandler: { response in
//                            
//                            store.send(.validateOrder(impUID: response))
//                        })
//                        .id(store.state.sheetAppearToggleCount)
//                    }
                    
                    bgImageView()
                    VStack(alignment: .leading, spacing: 24) {
                        activityContentView()
                        bkView()
                        infoContainerView()
                        priceView()
                        
                        titleView("액티빅티 커리큘럼")
                        curriculumView()
                        
                        titleView("액티빅티 예약설정")
                        reservationContainerView()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 400)
                }
                .padding(.bottom, 80)
            }
            tabBarView()
        }
        .ignoresSafeArea()
        .toolbarBackground(.hidden, for: .navigationBar)
        .background(.gray15)
        .onAppear {
            tabBarState.isHidden = true
            store.send(.viewOnAppear)
        }
        .fullScreenCover(isPresented: $store.state.paymentViewAppear, content: {
            PayView(from: store.state.paymentItem) { (impUID, errorMessage) in
                store.send(.validateOrder(impUID: impUID, errorMessage: errorMessage))
            }
        })
        .navigationBar(leading: {}) {
            Button {
                store.send(.keepActivity)
            } label: {
                Image(store.state.isKeep ? ImgName.Button.heartFill.rawValue : ImgName.Button.heartEmpty.rawValue)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 32, height: 32)
                    .padding()
                    .foregroundStyle(.white)
            }
        }
        
        .toolbarRole(.editor)
    }
}

extension ActivityDetailView {
    // MARK: TabBarView
    private func tabBarView() -> some View {
        HStack {
            Spacer()
            tabBarButtonView("채팅")
            tabBarButtonView("결제", isEnabled: store.state.isEnabledPayment)
        }
        .padding(.horizontal, 24)
        .padding(.vertical)
        .frame(height: 80)
        .background(.white)
        .padding(.bottom)
    }
    
    // MARK: TabBarButtonView
    private func tabBarButtonView(_ text: String, isEnabled: Bool = true) -> some View {
        Button {
            store.send(.pay)
        } label: {
            Text(text)
                .font(.boldBody1)
                .foregroundStyle(isEnabled ? .white : .gray45)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(isEnabled ? .deepRosy : .gray15)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .disabled(!isEnabled)
    }
    
    // MARK: BgImageView
    private func bgImageView() -> some View {
        ZStack {
            TabView(selection: Binding(get: { store.state.selectedThumbIdx } , set: { store.state.selectedThumbIdx = $0 })) {
                ForEach(Array(store.state.thumbList.enumerated()), id: \.offset) { idx, url in
                    if store.state.thumbExtList[idx] {
                        CustomVideoView(videoURL: url,
                                        isPlaying: Binding(get: { store.state.isPlaying },
                                                           set: { store.state.isPlaying = $0 }))
                        .overlay {
                            if !store.state.isPlaying {
                                Button {
                                    store.send(.playVideo)
                                } label: {
                                    Image(ImgName.Button.playButton.rawValue)
                                        .resizable()
                                        .frame(width: 48, height: 48)
                                }
                            }
                        }
                    } else {
                        CustomKFImage(url: url)
                            .scaledToFill()
                            .clipped()
                            .overlay(
                                LinearGradient(
                                    gradient: Gradient(colors: [.clear, .gray15]),
                                    startPoint: .center,
                                    endPoint: .bottom
                                )
                            )
                    }
                }
            }
            HStack {
                Spacer()
                thumbnailVStackView()
                    .frame(width: 60)
                    .padding(.trailing, 24)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .frame(height: 590)
        .tabViewStyle(.page)
        .background(.gray15)
    }
    
    // MARK: ActivityContentView
    private func activityContentView() -> some View {
        let item = store.state.item
        
        return VStack(alignment: .leading, spacing: 16) {
            Text(item.title)
                .font(.title1)
                .foregroundStyle(.gray90)
            
            HStack(spacing: 12) {
                Text(item.country)
                    .foregroundStyle(.gray60)
                    .font(.boldBody1)
                
                HStack(spacing: 2) {
                    Image(ImgName.Icon.point.rawValue)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(.dustGreen)
                    Text("\(item.pointReward)P")
                        .foregroundStyle(.gray90)
                        .font(.boldBody1)
                }
                
                HStack(spacing: 2) {
                    Image(ImgName.Button.starFill.rawValue)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(.rosyPop)
                    Text("4.8")
                        .foregroundStyle(.gray90)
                        .font(.boldBody1)
                }
            }
            
            Text(item.desc)
                .foregroundStyle(.gray60)
                .font(.regularCaption1)
                .lineSpacing(8)
        }
    }
    
    // MARK: Buy/Keep View
    private func bkView() -> some View {
        HStack {
            HStack(spacing: 2) {
                Image(ImgName.Icon.buy.rawValue)
                    .renderingMode(.template)
                    .resizable()
                    .foregroundStyle(.gray45)
                    .frame(width: 16, height: 16)
                
                Text("누적 구매 \(store.state.item.totalOrderCnt)회")
                    .foregroundStyle(.gray45)
                    .font(.mediumBody3)
            }
            
            HStack(spacing: 2) {
                Image(ImgName.Button.scrapFill.rawValue)
                    .renderingMode(.template)
                    .resizable()
                    .foregroundStyle(.gray45)
                    .frame(width: 16, height: 16)
                
                Text("KEEP \(store.state.item.keepCount)회")
                    .foregroundStyle(.gray45)
                    .font(.mediumBody3)
            }
        }
    }
    
    // MARK: InfoContainerView
    private func infoContainerView() -> some View {
        let item = store.state.item
        return ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(.white)
                .frame(height: 60)
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(style: StrokeStyle(lineWidth: 1))
                        .foregroundStyle(.gray45)
                }
            HStack(spacing: 32) {
                infoView(.age, item.minAgeString)
                infoView(.height, item.minHeightString)
                infoView(.people, item.maxParticipantString)
            }
            .padding(.horizontal)
        }
    }
    
    // MARK: InfoView
    private func infoView(_ info: Info, _ text: String) -> some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 4)
                .fill(.gray15)
                .frame(width: 32, height: 32)
                .overlay {
                    Image(info.image)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 24, height: 24)
                        .foregroundStyle(.gray60)
                }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(info.title)
                    .foregroundStyle(.gray45)
                    .font(.mediumCaption2)
                
                Text(text)
                    .foregroundStyle(.gray90)
                    .font(.boldBody3)
            }
        }
    }
    
    // MARK: PriceView
    private func priceView() -> some View {
        let item = store.state.item
        
        return VStack(alignment: .leading, spacing: 8) {
            Text(item.previousPrice)
                .font(.subTitle)
                .foregroundColor(.gray45)
                .overlay(alignment: .bottomLeading) {
                    // 화살표 이미지 (위에서 오른쪽으로 뻗고 꺾이는 형태)
                    Image(ImgName.Arrow.rightUnder.rawValue) // 이미지 이름
                        .aspectRatio(contentMode: .fit)
                        .offset(y: 7)
                }
            HStack {
                Text("판매가")
                    .font(.title2)
                    .foregroundStyle(.gray45)
                
                Text(item.currentPrice)
                    .font(.title2)
                    .foregroundStyle(.gray75)
                
                Text(item.rate)
                    .font(.title2)
                    .foregroundStyle(.deepRosy)
            }
        }
    }
    
    // MARK: TitleView
    private func titleView(_ text: String) -> some View {
        Text(text)
            .font(.boldBody2)
            .foregroundColor(.gray45)
    }
    
    // MARK: CurriculumView
    private func curriculumView() -> some View {
        let list = store.state.item.schedule
        
        return ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 12)
                .fill(.white)
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(style: .init(lineWidth: 1))
                        .foregroundStyle(.gray45)
                }
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(0..<store.state.item.schedule.count, id: \.self) { idx in
                    HStack(alignment: .top, spacing: 8) {
                        // 좌측 연결점
                        VStack(spacing: 8) {
                            Circle()
                                .fill(Color.rosyPink.opacity(0.4))
                                .frame(width: 10, height: 10)
                            if idx != list.count - 1 { // 마지막 아이템 아니면 선 이어주기
                                Rectangle()
                                    .fill(Color.rosyPink.opacity(0.4))
                                    .frame(width: 2, height: 40)
                            }
                        }
                        // 일정 설명
                        VStack(alignment: .leading, spacing: 4) {
                            Text(list[idx].duration)
                                .font(.mediumCaption2)
                                .foregroundColor(.gray45)
                            Text(list[idx].description)
                                .font(.boldBody3)
                                .foregroundStyle(.gray75)
                        }
                        .offset(y: -20)
                    }
                }
            }
            .padding(.top, 48)
            .padding(.bottom)
            .padding(.horizontal, 24)
        }
    }
    
    // MARK: ReservationView()
    private func reservationContainerView() -> some View {
        VStack(spacing: 12) {
            dateSelectionView()
            reservationView()
        }
    }
    
    // MARK: DateSelectionView
    private func dateSelectionView() -> some View {
        ScrollView(.horizontal) {
            LazyHStack {
                ForEach(Array(store.state.dateList.enumerated()), id: \.offset) { idx, value in
                    buttonCellView(value: value.formatted, isSelected: idx == store.state.selectedDateIdx) {
                        withAnimation(.easeInOut) {
                            store.send(.selectDate(idx))
                        }
                    }
                    .padding(.trailing, idx == store.state.dateList.count - 1 ? 20 : 0)
                }
            }
        }
        .scrollIndicators(.hidden)
        .padding(.trailing, -20)
        .frame(height: 44)
    }
    
    // MARK: ReservationView
    private func reservationView() -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(.white)
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(style: .init(lineWidth: 1))
                        .foregroundStyle(.gray30)
                }
            
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading) {
                    Text("오전")
                        .font(.mediumBody3)
                        .foregroundStyle(.gray45)
                    if !store.state.dateList.isEmpty {
                        reservationGridView(store.state.amList[store.state.selectedDateIdx])
                    }
                }
                
                VStack(alignment: .leading) {
                    Text("오후")
                        .font(.mediumBody3)
                        .foregroundStyle(.gray45)
                    if !store.state.dateList.isEmpty {
                        reservationGridView(store.state.pmList[store.state.selectedDateIdx])
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: ReservationGridView
    private func reservationGridView(_ list: [ReservationTime]) -> some View {
        LazyVGrid(columns: .init(repeating: GridItem(.flexible()), count: 4)) {
            ForEach(Array(list.enumerated()), id: \.offset) { idx, item in
                buttonCellView(value: item.time,
                               isEnabled: !item.isReserved,
                               isSelected: "\(store.state.selectedDateIdx) \(item.time)" == store.state.selectedTime) {
                    withAnimation(.easeInOut) {
                        store.send(.selectTime(item.time))
                    }
                }
                               .padding(.vertical, 4)
            }
        }
    }
    
    // MARK: DateButtonView
    private func buttonCellView(value: String, isEnabled: Bool = true, isSelected: Bool, _ action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            Text(value)
                .font(.mediumBody3)
                .foregroundStyle(isSelected ? .deepRosy : (isEnabled ? .gray75 : .gray45))
                .padding(.vertical, 8)
                .padding(.horizontal, 14)
                .background(isSelected ? .lightRosy : (isEnabled ? .white : .gray15))
                .clipShape(Capsule())
                .overlay {
                    Capsule()
                        .strokeBorder(style: .init(lineWidth: 1))
                        .foregroundStyle(isSelected ? .deepRosy : .gray30)
                    
                }
        }
        .disabled(!isEnabled)
    }
    
    private func thumbnailVStackView() -> some View {
        ScrollView {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.white)
                
                LazyVStack(spacing: 4) {
                    ForEach(Array(store.state.thumbList.enumerated()), id: \.offset) { idx, item in
                        let isSelected = store.state.selectedThumbIdx == idx
                        
                        ZStack {
                            // 선택된 경우 흰색 테두리 배경
                            if isSelected {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white)
                                    .frame(width: 60, height: 60)
                            }
                            
                            // 이미지 썸네일
                            if store.state.thumbExtList[idx] {
                                ZStack {
                                    CustomVideoView(videoURL: item, isPlaying: .constant(false))
                                        .frame(width: isSelected ? 52 : 36, height: isSelected ? 52 : 36)
                                        .overlay {
                                            isSelected ? Color.clear : Color.black.opacity(0.5)
                                        }
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                        
                                    // 재생 버튼 이미지
                                    Image(ImgName.Button.playButton.rawValue)
                                        .resizable()
                                        .frame(width: isSelected ? 18 : 12, height: isSelected ? 18 : 12)
                                    
                                    
                                    // 투명 버튼 <- CustomVideoView에 탭했을 때 인식이 잘 안먹어서 투명 버튼 올려주기
                                    Button(action: {
                                        store.send(.tapThumb(idx))
                                    }) {
                                        Color.clear
                                    }
                                    .frame(width: isSelected ? 52 : 36, height: isSelected ? 52 : 36)
                                }
                                .padding(4)
                            } else {
                                CustomKFImage(url: item)
                                    .frame(width: isSelected ? 52 : 36, height: isSelected ? 52 : 36)
                                    .overlay {
                                        isSelected ? Color.clear : Color.black.opacity(0.5)
                                    }
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .onTapGesture {
                                        store.send(.tapThumb(idx))
                                    }
                                    .padding(4)
                                    
                            }
                        }
                    }
                }
            }
        }
        .frame(height: 250)
    }
}
