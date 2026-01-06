import SwiftUI

/// 空状态引导视图 - 当没有活动时显示友好的新手引导
struct EmptyStateGuideView: View {
    @State private var handOffset: CGFloat = 0
    @State private var showHand = true
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // 引导图标
            ZStack {
                // 卡片示意
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.blue.opacity(0.3))
                    .frame(width: 80, height: 50)
                    .offset(x: -60)
                
                // 箭头
                Image(systemName: "arrow.right")
                    .font(.system(size: 30, weight: .medium))
                    .foregroundColor(.gray)
                
                // 时间轴示意
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 100, height: 120)
                    .offset(x: 70)
                    .overlay(
                        VStack(spacing: 8) {
                            ForEach(0..<4, id: \.self) { _ in
                                Rectangle()
                                    .fill(Color.gray.opacity(0.3))
                                    .frame(width: 80, height: 1)
                            }
                        }
                        .offset(x: 70)
                    )
                
                // 动画手势
                if showHand {
                    Image(systemName: "hand.point.up.fill")
                        .font(.system(size: 35))
                        .foregroundColor(.orange)
                        .offset(x: handOffset, y: 20)
                        .onAppear {
                            startHandAnimation()
                        }
                }
            }
            .frame(height: 150)
            
            // 引导文字
            VStack(spacing: 12) {
                Text("开始规划你的时间！")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                Text("把左边的活动卡片拖到这里\n就可以安排你的活动啦")
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            
            // 小提示
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                Text("小提示：长按卡片可以移动位置哦")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.yellow.opacity(0.1))
            .cornerRadius(20)
            
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 40)
    }
    
    private func startHandAnimation() {
        withAnimation(Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            handOffset = 80
        }
    }
}

// MARK: - Preview
#if DEBUG
struct EmptyStateGuideView_Previews: PreviewProvider {
    static var previews: some View {
        EmptyStateGuideView()
    }
}
#endif
