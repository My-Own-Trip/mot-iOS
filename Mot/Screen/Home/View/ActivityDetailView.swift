//
//  ActivityDetailView.swift
//  Mot
//
//  Created by 김정윤 on 8/4/25.
//

import SwiftUI
import MapKit

struct ActivityDetailView: View {
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                ZStack(alignment: .top) {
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
    }
}

extension ActivityDetailView {
    // MARK: TabBarView
    private func tabBarView() -> some View {
        HStack {
            Spacer()
            tabBarButtonView("채팅")
            tabBarButtonView("결제", isEnabled: false)
           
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
            print("tapped")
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
        Image("bg", bundle: .main)
            .resizable()
            .scaledToFill()
            .frame(height: 585)
            .clipped()
            .overlay(
                LinearGradient(
                    gradient: Gradient(colors: [.clear, .gray15]),
                    startPoint: .center,
                    endPoint: .bottom
                )
            )
    }
    // MARK: ActivityContentView
    private func activityContentView() -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("겨울 새싹 스키 원정대")
                .font(.title1)
                .foregroundStyle(.gray90)
            
            HStack(spacing: 12) {
                Text("스위스 융프라우")
                    .foregroundStyle(.gray60)
                    .font(.boldBody1)
                
                HStack(spacing: 2) {
                    Image(ImgName.Icon.point.rawValue)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(.dustGreen)
                    Text("200P")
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
            
            Text("""
                끝없이 펼쳐진 슬로프 위에서, 자유롭게 바람을 가르는 짜릿한 시간. \
                눈부신 설경 속에서 넘어지고, 웃고, 다시 일어서며 \
                당신만의 새싹 스키 리듬을 찾아 떠나보세요. \
                작은 도전들이 쌓여 어느새 자유롭게 슬로프를 누비는 순간을 만날 수 있을 거예요.
                """)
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
                
                Text("누적 구매 135회")
                    .foregroundStyle(.gray45)
                    .font(.mediumBody3)
            }
            
            HStack(spacing: 2) {
                Image(ImgName.Button.scrapFill.rawValue)
                    .renderingMode(.template)
                    .resizable()
                    .foregroundStyle(.gray45)
                    .frame(width: 16, height: 16)
                
                Text("KEEP 378회")
                    .foregroundStyle(.gray45)
                    .font(.mediumBody3)
            }
        }
    }
    
    // MARK: InfoContainerView
    private func infoContainerView() -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(.white)
                .frame(height: 60)
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(style: StrokeStyle(lineWidth: 1))
                        .foregroundStyle(.gray45)
                }
            HStack(spacing: 32) {
                infoView(.age)
                infoView(.height)
                infoView(.people)
            }
            .padding(.horizontal)
        }
    }
    
    // MARK: InfoView
    private func infoView(_ info: Info) -> some View {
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
                
                Text("18세")
                    .foregroundStyle(.gray90)
                    .font(.boldBody3)
            }
        }
    }
    
    // MARK: PriceView
    private func priceView() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("341,000원")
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
                
                Text("123,000원")
                    .font(.title2)
                    .foregroundStyle(.gray75)
                
                Text("63%")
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
        let location = CLLocationCoordinate2D(latitude: 46.5476, longitude: 7.9806)
        let items: [(time: String, title: String)] = [
            ("시작 ~ 10분", "부상 방지를 위한 기본 스트레칭"),
            ("10분 ~ 20분", "장비 착용 및 점검 (강사 동행)"),
            ("20분 ~ 30분", "안전교육 및 기본 자세 설명"),
            ("30분 ~ 60분", "초보자 코스에서 자세 교정과 간단한 주행 연습"),
            ("60분 ~ 90분", "짧은 자유 시간 후, 기념 촬영으로 마무리")
        ]
        
       return ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 12)
                .fill(.white)
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(style: .init(lineWidth: 1))
                        .foregroundStyle(.gray45)
                }
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(0..<items.count, id: \.self) { index in
                    HStack(alignment: .top, spacing: 8) {
                        // 좌측 연결점
                        VStack(spacing: 8) {
                            Circle()
                                .fill(Color.rosyPink.opacity(0.4))
                                .frame(width: 10, height: 10)
                            if index != items.count - 1 { // 마지막 아이템 아니면 선 이어주기
                                Rectangle()
                                    .fill(Color.rosyPink.opacity(0.4))
                                    .frame(width: 2, height: 40)
                            }
                        }
                        // 일정 설명
                        VStack(alignment: .leading, spacing: 4) {
                            Text(items[index].time)
                                .font(.mediumCaption2)
                                .foregroundColor(.gray45)
                            Text(items[index].title)
                                .font(.boldBody3)
                                .foregroundStyle(.gray75)
                        }
                        .offset(y: -24)
                    }
                }
                
                HStack {
                    Map(coordinateRegion: .constant(MKCoordinateRegion(center: location, span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02))), annotationItems: [location]) { _ in
                        MapAnnotation(coordinate: location) {
                            Image(systemName: "mappin")
                                .resizable()
                                .frame(width: 7, height: 14)
                                .foregroundStyle(.deepRosy)
                        }
                    }
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .disabled(true)
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(style: .init(lineWidth: 1))
                            .foregroundStyle(.gray30)
                    }
                    
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("웅프라우, 스위스")
                            .font(.boldBody3)
                            .foregroundStyle(.gray75)
                        Text("3984 GXP7+P2 Fieschertal, Swiss")
                            .font(.regularCaption1)
                            .foregroundColor(.gray45)
                    }
                }
            }
            .padding(.top, 48)
            .padding(.bottom, 24)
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
                    reservationGridView()
                }
                
                VStack(alignment: .leading) {
                    Text("오후")
                        .font(.mediumBody3)
                        .foregroundStyle(.gray45)
                    reservationGridView()
                }
            }
            .padding()
        }
    }
    
    private func reservationGridView() -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 4) {
            ForEach(0..<10) { _ in
                dateButtonView(date: "5월 5일", isEnabled: false, isSelected: false) {
                    print("tapped")
                }
                .padding(.vertical, 4)
            }
        }
    }
    
    // MARK: DateSelectionView
    private func dateSelectionView() -> some View {
        ScrollView(.horizontal) {
            LazyHStack {
                ForEach(0..<5) { idx in
                    dateButtonView(date: "5월 5일", isEnabled: true, isSelected: false) {
                        print("Tapped")
                    }
                    .padding(.trailing, idx == 4 ? 20 : 0)
                }
            }
        }
        .scrollIndicators(.hidden)
        .padding(.trailing, -20)
    }
    
    // MARK: DateButtonView
    private func dateButtonView(date: String, isEnabled: Bool, isSelected: Bool, _ action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            Text(date)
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
}
