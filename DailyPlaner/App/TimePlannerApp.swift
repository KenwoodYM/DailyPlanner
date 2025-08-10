import SwiftUI
import SwiftData
import Foundation

@main
struct TimePlannerApp: App {
    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: ActivityPreset.self, ScheduledActivity.self)
        } catch {
            // 迁移失败时尝试清理旧库并重建（仅限本地开发环境/模拟器）
            let fm = FileManager.default
            let appSupport = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            let store = appSupport.appendingPathComponent("default.store")
            let shm = appSupport.appendingPathComponent("default.store-shm")
            let wal = appSupport.appendingPathComponent("default.store-wal")
            try? fm.removeItem(at: store)
            try? fm.removeItem(at: shm)
            try? fm.removeItem(at: wal)
            try? fm.createDirectory(at: appSupport, withIntermediateDirectories: true)
            container = try! ModelContainer(for: ActivityPreset.self, ScheduledActivity.self)
        }
    }

    var body: some Scene {
        WindowGroup {
            TimePlannerRootBootstrapView()
                .environment(\.modelContext, container.mainContext)
        }
    }
}

// 负责从环境拿到 ModelContext，完成首启注入与 Store 挂载
struct TimePlannerRootBootstrapView: View {
    @Environment(\.modelContext) private var context
    @State private var didBootstrap = false
    @StateObject private var store = TimePlannerStore()

    var body: some View {
        TimePlannerRootView(store: store)
            .onAppear {
                guard !didBootstrap else { return }
                didBootstrap = true
                // 首启预设注入
                BootstrapService.bootstrapIfNeeded(context: context)
                // 连接 Store
                store.attach(context: context)
                store.reloadAll()
            }
    }
}