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
    
    var bgColor: Color {
        switch self {
        case .upcoming: return .lightRosy
        case .inProgress: return .dustGreen
        case .ending: return .yellowGold
        case .completed: return .gray
        }
    }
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
                    VStack(alignment: .leading, spacing: 2) {
                        Text(context.attributes.activityTitle)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .lineLimit(2)
                            .minimumScaleFactor(0.8)
                    }
                    .padding(.leading, 6)
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(TimeFormatManager.formatTime(context.state.remainingTime))
                            .font(.title3)
                            .fontWeight(.bold)
                            .monospacedDigit()
                        Text(context.state.status.rawValue)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("예약 시간")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text(context.attributes.reservationTime)
                                .font(.caption)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                        }
                        
                        Spacer(minLength: 8)
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("인원")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text("\(context.attributes.participantCount)명")
                                .font(.caption)
                        }
                    }
                    .padding(.horizontal, 4)
                    .padding(.top, 4)
                }
            } compactLeading: {
                Text("mot.")
                    .foregroundStyle(.deepRosy)
            } compactTrailing: {
                Text(TimeFormatManager.formatTimeCompact(context.state.remainingTime))
                    .font(.caption2)
                    .monospacedDigit()
            } minimal: {
                Text("mot.")
                    .foregroundStyle(.deepRosy)
            }
        }
    }
}

// MARK: Lock Screen View
struct ActivityLockScreenView: View {
    let context: ActivityViewContext<ActivityReservationAttributes>
    
    var body: some View {
        HStack(spacing: 12) {
            if let thumbnailData = context.attributes.thumbnailData,
               let uiImage = UIImage(data: thumbnailData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 56, height: 56)
                    .cornerRadius(8)
            } else {
                Image("MotIcon")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 56, height: 56)
                    .cornerRadius(8)
            }
            // 아이콘
            VStack(alignment: .leading, spacing: 8) {
                Text(context.attributes.activityTitle)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                
                HStack(spacing: 8) {
                    Text(context.state.status.rawValue)
                        .font(.semiboldCaption1)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(context.state.status.bgColor)
                        .foregroundColor(.black)
                        .cornerRadius(4)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(TimeFormatManager.formatTime(context.state.remainingTime))
                    .font(.title1)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                    .monospacedDigit()
            }
        }
        .padding()
        .activityBackgroundTint(Color.white.opacity(0.5))
        .activitySystemActionForegroundColor(.black)
    }
}
