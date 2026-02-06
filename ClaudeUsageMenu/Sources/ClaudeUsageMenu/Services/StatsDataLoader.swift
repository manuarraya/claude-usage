import Foundation
import Combine

@MainActor
final class StatsDataLoader: ObservableObject {
    @Published var data: UsageData?

    private var watcher: StatsFileWatcher?

    private static var filePath: String {
        NSHomeDirectory() + "/.claude/stats-cache.json"
    }

    init() {
        loadData()
        watcher = StatsFileWatcher(filePath: Self.filePath) { [weak self] in
            Task { @MainActor in
                self?.loadData()
            }
        }
    }

    func loadData() {
        let url = URL(fileURLWithPath: Self.filePath)
        guard let jsonData = try? Data(contentsOf: url) else { return }
        let decoder = JSONDecoder()
        data = try? decoder.decode(UsageData.self, from: jsonData)
    }
}
