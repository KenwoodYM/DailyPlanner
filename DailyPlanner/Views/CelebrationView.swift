import SwiftUI

/// 庆祝动画视图 - 当孩子完成活动时显示的趣味动画
struct CelebrationView: View {
    @Binding var isPresented: Bool
    var message: String = "太棒了！"
    var onDismiss: (() -> Void)? = nil
    
    @State private var stars: [Star] = []
    @State private var showMessage = false
    @State private var messageScale: CGFloat = 0.5
    
    var body: some View {
        ZStack {
            // 半透明背景
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture {
                    dismiss()
                }
            
            // 星星动画
            ForEach(stars) { star in
                StarView(star: star)
            }
            
            // 中心庆祝消息
            if showMessage {
                VStack(spacing: 16) {
                    // 奖杯图标
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.yellow)
                        .shadow(color: .orange.opacity(0.5), radius: 10)
                    
                    // 鼓励文字
                    Text(message)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 2)
                    
                    // 点击关闭提示
                    Text("点击任意位置继续")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.top, 20)
                }
                .scaleEffect(messageScale)
                .animation(.spring(response: 0.5, dampingFraction: 0.6), value: messageScale)
            }
        }
        .onAppear {
            startAnimation()
        }
    }
    
    private func startAnimation() {
        // 生成星星
        for i in 0..<20 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.05) {
                let star = Star(
                    id: UUID(),
                    x: CGFloat.random(in: 50...(UIScreen.main.bounds.width - 50)),
                    y: UIScreen.main.bounds.height + 50,
                    targetY: CGFloat.random(in: 100...300),
                    color: [Color.yellow, Color.orange, Color.pink, Color.green, Color.blue].randomElement()!,
                    size: CGFloat.random(in: 15...30),
                    delay: Double(i) * 0.05
                )
                stars.append(star)
            }
        }
        
        // 显示消息
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            showMessage = true
            messageScale = 1.0
        }
        
        // 触觉反馈
        HapticsService.success()
        
        // 自动关闭
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            dismiss()
        }
    }
    
    private func dismiss() {
        withAnimation(.easeOut(duration: 0.3)) {
            isPresented = false
        }
        onDismiss?()
    }
}

// MARK: - 星星数据模型
struct Star: Identifiable {
    let id: UUID
    let x: CGFloat
    let y: CGFloat
    let targetY: CGFloat
    let color: Color
    let size: CGFloat
    let delay: Double
}

// MARK: - 单个星星视图
struct StarView: View {
    let star: Star
    @State private var currentY: CGFloat
    @State private var opacity: Double = 1.0
    @State private var rotation: Double = 0
    
    init(star: Star) {
        self.star = star
        self._currentY = State(initialValue: star.y)
    }
    
    var body: some View {
        Image(systemName: "star.fill")
            .font(.system(size: star.size))
            .foregroundColor(star.color)
            .shadow(color: star.color.opacity(0.5), radius: 3)
            .position(x: star.x, y: currentY)
            .rotationEffect(.degrees(rotation))
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeOut(duration: 1.0).delay(star.delay)) {
                    currentY = star.targetY
                    rotation = Double.random(in: -180...180)
                }
                withAnimation(.easeIn(duration: 0.5).delay(star.delay + 1.5)) {
                    opacity = 0
                }
            }
    }
}

// MARK: - 简单完成动画（单个活动完成时）
struct CompletionBurstView: View {
    @Binding var isAnimating: Bool
    
    var body: some View {
        ZStack {
            ForEach(0..<6, id: \.self) { index in
                Circle()
                    .fill(Color.green.opacity(0.6))
                    .frame(width: 8, height: 8)
                    .offset(x: isAnimating ? 25 : 0)
                    .rotationEffect(.degrees(Double(index) * 60))
                    .scaleEffect(isAnimating ? 1.5 : 0.5)
                    .opacity(isAnimating ? 0 : 1)
            }
        }
        .animation(.easeOut(duration: 0.4), value: isAnimating)
    }
}

// MARK: - Preview
#if DEBUG
struct CelebrationView_Previews: PreviewProvider {
    static var previews: some View {
        CelebrationView(isPresented: .constant(true), message: "你真棒！")
    }
}
#endif
