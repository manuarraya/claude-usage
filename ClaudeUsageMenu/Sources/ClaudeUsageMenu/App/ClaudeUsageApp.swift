import SwiftUI

@main
struct ClaudeUsageApp: App {
    @StateObject private var dataLoader = StatsDataLoader()
    @StateObject private var planUsage = PlanUsageLoader()

    var body: some Scene {
        MenuBarExtra {
            DashboardView(
                dataLoader: dataLoader,
                planUsage: planUsage,
                widgetManager: DesktopWidgetManager.shared
            )
            .task {
                DesktopWidgetManager.shared.configure(
                    dataLoader: dataLoader,
                    planUsage: planUsage
                )
            }
        } label: {
            Image(systemName: "chart.bar.fill")
        }
        .menuBarExtraStyle(.window)
    }
}
