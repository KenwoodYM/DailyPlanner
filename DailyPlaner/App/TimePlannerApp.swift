import SwiftUI
import CoreData
import Foundation

@main
struct TimePlannerApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            TimePlannerRootBootstrapView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}

// 负责从环境拿到ManagedObjectContext，完成首启注入与 Store 挂载
struct TimePlannerRootBootstrapView: View {
    @Environment(\.managedObjectContext) private var context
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
            .landscapeSupport() // 自动处理小屏幕设备的横屏显示
    }
}

// CoreData 持久化控制器
struct PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "DailyPlanner")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // 替换为适当的错误处理
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}