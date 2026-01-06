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
    @ObservedObject private var persistence = PersistenceController.shared
    @State private var didBootstrap = false
    @StateObject private var store = TimePlannerStore()

    var body: some View {
        Group {
            if let error = persistence.loadError {
                // 显示友好的错误提示
                DataLoadErrorView(error: error)
            } else {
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
    }
}

// 数据加载失败时的友好错误提示视图
struct DataLoadErrorView: View {
    let error: Error
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            
            Text("哎呀，出了点问题")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("数据加载失败了，请重新打开应用试试。")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            #if DEBUG
            Text(error.localizedDescription)
                .font(.caption)
                .foregroundColor(.gray)
                .padding(.horizontal, 20)
            #endif
        }
        .padding()
    }
}

// CoreData 持久化控制器
class PersistenceController: ObservableObject {
    static let shared = PersistenceController()

    let container: NSPersistentContainer
    @Published var loadError: Error?
    @Published var isLoaded: Bool = false

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "DailyPlanner")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { [weak self] (storeDescription, error) in
            DispatchQueue.main.async {
                if let error = error {
                    // 记录错误而不是崩溃，让 UI 层可以显示友好提示
                    print("CoreData 加载失败: \(error.localizedDescription)")
                    self?.loadError = error
                } else {
                    self?.isLoaded = true
                }
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}