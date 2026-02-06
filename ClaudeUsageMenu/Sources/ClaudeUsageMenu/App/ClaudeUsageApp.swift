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
            MenuBarLabel(usage: planUsage.usage)
        }
        .menuBarExtraStyle(.window)
    }
}

private struct MenuBarLabel: View {
    let usage: PlanUsageResponse?

    var body: some View {
        if let usage,
           let fh = usage.fiveHour?.utilization,
           let sd = usage.sevenDay?.utilization
        {
            HStack(spacing: 6) {
                Image(systemName: iconName(fh))
                    .imageScale(.medium)

                HStack(spacing: 2) {
                    Text("\(Int(fh))%")
                        .font(.system(size: 11, weight: .semibold))
                    Text("/")
                        .font(.system(size: 9, weight: .light))
                        .opacity(0.5)
                    Text("\(Int(sd))%")
                        .font(.system(size: 11, weight: .semibold))
                }
            }
        } else {
            Image(systemName: "chart.bar.fill")
                .imageScale(.medium)
        }
    }

    private func iconName(_ fiveHour: Double) -> String {
        if fiveHour >= 80 { return "exclamationmark.circle.fill" }
        if fiveHour >= 50 { return "chart.bar.fill" }
        return "chart.bar.fill"
    }
}
