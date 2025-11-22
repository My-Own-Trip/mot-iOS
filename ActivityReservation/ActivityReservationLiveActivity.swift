//
//  ActivityReservationLiveActivity.swift
//  ActivityReservation
//
//  Created by 김정윤 on 11/21/25.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct ActivityReservationAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var status: ReservationStatus
        var remainingTime: TimeInterval
        var currentTime: Date
    }
    
    // 고정 데이터
    var activityTitle: String
    var reservationTime: String
    var thumbnailData: Data?
    var participantCount: Int
}

enum ReservationStatus: String, Codable {
    case upcoming = "곧 시작"
    case inProgress = "진행 중"
    case ending = "곧 종료"
    case completed = "완료"
}

struct ActivityReservationLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ActivityReservationAttributes.self) { context in
            // 잠금화면 UI
            ActivityLockScreenView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading) {
                        Text("🎯")
                            .font(.title)
                        Text(context.attributes.activityTitle)
                            .font(.caption)
                            .lineLimit(1)
                    }
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing) {
                        Text(formatTime(context.state.remainingTime))
                            .font(.title2)
                            .fontWeight(.bold)
                            .monospacedDigit()
                        Text(context.state.status.rawValue)
                            .font(.caption)
                    }
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("예약 시간")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text(context.attributes.reservationTime)
                                .font(.caption)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("인원")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text("\(context.attributes.participantCount)명")
                                .font(.caption)
                        }
                    }
                    .padding(.top, 8)
                }
            } compactLeading: {
                Text("🎯")
            } compactTrailing: {
                Text(formatTimeCompact(context.state.remainingTime))
                    .font(.caption2)
                    .monospacedDigit()
            } minimal: {
                Text("🎯")
            }
        }
    }
}

// MARK: - Lock Screen View
struct ActivityLockScreenView: View {
    let context: ActivityViewContext<ActivityReservationAttributes>
    
    var body: some View {
        ZStack {
            Color.lightRosy

            // 콘텐츠
            HStack(spacing: 12) {
                if let thumbnailData = context.attributes.thumbnailData,
                   let uiImage = UIImage(data: thumbnailData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 56, height: 56)
                        .cornerRadius(8)
                }
                // 아이콘
                VStack(alignment: .leading, spacing: 8) {
                    Text(context.attributes.activityTitle)
                        .font(.boldBody1)
                        .fontWeight(.bold)
                        .foregroundColor(.gray90)
                        .lineLimit(1)
                    
                    HStack(spacing: 8) {
                        Text(context.state.status.rawValue)
                            .font(.semiboldCaption1)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(statusColor(context.state.status))
                            .foregroundColor(.black)
                            .cornerRadius(4)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formatTime(context.state.remainingTime))
                        .font(.title1)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .monospacedDigit()
                    
                    
                }
            }
            .padding()
        }
    }
    
    func statusColor(_ status: ReservationStatus) -> Color {
        switch status {
        case .upcoming: return .blue
        case .inProgress: return .green
        case .ending: return .orange
        case .completed: return .gray
        }
    }
}

// MARK: - Helper Functions
func formatTime(_ seconds: TimeInterval) -> String {
    let hours = Int(seconds) / 3600
    let minutes = (Int(seconds) % 3600) / 60
    let secs = Int(seconds) % 60
    
    if hours > 0 {
        return String(format: "%02d:%02d:%02d", hours, minutes, secs)
    } else {
        return String(format: "%02d:%02d", minutes, secs)
    }
}

func formatTimeCompact(_ seconds: TimeInterval) -> String {
    let hours = Int(seconds) / 3600
    let minutes = (Int(seconds) % 3600) / 60
    
    if hours > 0 {
        return "\(hours)h \(minutes)m"
    } else {
        return "\(minutes)m"
    }
}

@available(iOS 18.0, *)
#Preview("In Progress", as: .content, using: ActivityReservationAttributes(
    activityTitle: "제주 스쿠버 다이빙",
    reservationTime: "2024년 11월 23일 오전 10:00",
    thumbnailData: UIImage(systemName: "star")?.jpegData(compressionQuality: 0.5),
    participantCount: 2
)) {
    ActivityReservationLiveActivity()
} contentStates: {
    ActivityReservationAttributes.ContentState(
        status: .inProgress,
        remainingTime: 7200,
        currentTime: Date()
    )
}

@available(iOS 18.0, *)
#Preview("Ending Soon", as: .content, using: ActivityReservationAttributes(
    activityTitle: "부산 서핑 레슨",
    reservationTime: "2024년 11월 22일 오후 3:00",
    thumbnailData: nil,
    participantCount: 4
)) {
    ActivityReservationLiveActivity()
} contentStates: {
    ActivityReservationAttributes.ContentState(
        status: .ending,
        remainingTime: 900,
        currentTime: Date()
    )
}

@available(iOS 18.0, *)
#Preview("Dynamic Island", as: .dynamicIsland(.expanded), using: ActivityReservationAttributes(
    activityTitle: "강원도 래프팅 투어",
    reservationTime: "2024년 11월 22일 오후 1:00",
    thumbnailData: nil,
    participantCount: 6
)) {
    ActivityReservationLiveActivity()
} contentStates: {
    ActivityReservationAttributes.ContentState(
        status: .inProgress,
        remainingTime: 3600,
        currentTime: Date()
    )
}
