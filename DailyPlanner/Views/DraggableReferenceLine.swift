import SwiftUI
import UIKit

struct DraggableReferenceLine: View {
    @ObservedObject var referenceLinesManager: ReferenceLinesManager
    let lineType: ReferenceLineType
    let width: CGFloat
    
    @State private var draggingMinutes: Int?
    @GestureState private var dragOffset: CGFloat = 0
    
    enum ReferenceLineType {
        case activityStart
        case bedtime
        
        var title: String {
            switch self {
            case .activityStart:
                return "start_time".embeddedLocalized
            case .bedtime:
                return "bedtime".embeddedLocalized
            }
        }
        
        var color: Color {
            switch self {
            case .activityStart:
                return .blue
            case .bedtime:
                return .purple
            }
        }
        
        func getCurrentTime(from manager: ReferenceLinesManager) -> Int {
            switch self {
            case .activityStart:
                return manager.referenceLines.activityStartTime
            case .bedtime:
                return manager.referenceLines.bedtimeTime
            }
        }
        
        func updateManager(_ manager: ReferenceLinesManager, with minutes: Int) {
            switch self {
            case .activityStart:
                manager.updateActivityStartTime(minutes)
            case .bedtime:
                manager.updateBedtimeTime(minutes)
            }
        }
    }
    
    private var currentTime: Int {
        draggingMinutes ?? lineType.getCurrentTime(from: referenceLinesManager)
    }
    
    private var yPosition: CGFloat {
        AppConfig.y(fromMinutes: currentTime)
    }
    
    var body: some View {
        ZStack {
            // 参考线
            Rectangle()
                .fill(lineType.color.opacity(0.7))
                .frame(width: width, height: 1)
                .position(x: width / 2, y: yPosition)
            
            // 标签（只有标签区域可以拖动）
            HStack {
                Text(lineType.title)
                    .font(.caption)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(lineType.color)
                    .clipShape(Capsule())
                    .contentShape(Rectangle()) // 确保标签区域可以响应手势
                    .gesture(
                        DragGesture(minimumDistance: 5)
                            .onChanged { value in
                                let newY = max(0, min(yPosition + value.translation.height, AppConfig.timelineHeight))
                                var minutes = AppConfig.minutes(fromY: newY)
                                minutes = AppConfig.snap(minutes)
                                draggingMinutes = minutes
                            }
                            .onEnded { value in
                                let newY = max(0, min(yPosition + value.translation.height, AppConfig.timelineHeight))
                                var minutes = AppConfig.minutes(fromY: newY)
                                minutes = AppConfig.snap(minutes)
                                
                                // 更新全局设置
                                lineType.updateManager(referenceLinesManager, with: minutes)
                                
                                draggingMinutes = nil
                                
                                // 触发触觉反馈
                                let generator = UIImpactFeedbackGenerator(style: .light)
                                generator.prepare()
                                generator.impactOccurred(intensity: 1.0)
                            }
                    )
                Spacer()
            }
            .frame(width: width)
            .position(x: width / 2, y: yPosition)
        }
    }
}
