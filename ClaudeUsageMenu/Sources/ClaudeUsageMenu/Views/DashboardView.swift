import SwiftUI

struct DashboardView: View {
    @ObservedObject var dataLoader: StatsDataLoader
    @ObservedObject var planUsage: PlanUsageLoader
    @ObservedObject var widgetManager: DesktopWidgetManager

    var body: some View {
        Group {
            if let data = dataLoader.data {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: DS.cardSpacing) {
                        headerRow(data: data)
                        PlanUsageCardView(
                            usage: planUsage.usage,
                            profile: planUsage.profile,
                            error: planUsage.error,
                            isLoading: planUsage.isLoading,
                            onRefresh: { await planUsage.refresh() }
                        )
                        SummaryCardView(data: data)
                        DailyActivityChartView(activities: data.dailyActivity)
                        TokenUsageChartView(dailyModelTokens: data.dailyModelTokens)
                        HourHeatmapView(hourCounts: data.hourCounts)
                        ModelBreakdownView(modelUsage: data.modelUsage)
                        if let session = data.longestSession {
                            LongestSessionView(session: session)
                        }
                        WidgetToggleSection(widgetManager: widgetManager)
                        Spacer(minLength: 4)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 8)
                }
            } else {
                emptyState
            }
        }
        .frame(width: 420, height: 680)
        .background {
            ZStack {
                DS.panelBg
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [DS.accent.opacity(0.07), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 160
                        )
                    )
                    .frame(width: 320, height: 160)
                    .offset(y: -300)
                    .blur(radius: 40)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func headerRow(data: UsageData) -> some View {
        HStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(DS.accent.opacity(0.15))
                    .frame(width: 28, height: 28)
                    .blur(radius: 6)
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(DS.accent)
            }
            Text("Claude Usage")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
            Spacer()
            Text(data.lastComputedDate)
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundStyle(DS.textTertiary)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Color.white.opacity(0.04))
                .clipShape(Capsule())
        }
        .padding(.horizontal, 2)
        .padding(.bottom, 4)
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 36))
                .foregroundStyle(DS.textTertiary)
            Text("No usage data found")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(DS.textSecondary)
            Text("~/.claude/stats-cache.json")
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(DS.textTertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Settings Section

private struct WidgetToggleSection: View {
    @ObservedObject var widgetManager: DesktopWidgetManager
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        CardContainer(title: "SETTINGS") {
            VStack(spacing: 6) {
                // Launch at login
                HStack(spacing: 8) {
                    Image(systemName: "power")
                        .font(.system(size: 10))
                        .foregroundStyle(DS.accent.opacity(0.6))
                        .frame(width: 16)
                    Text("Launch at Login")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(DS.textSecondary)
                    Spacer()
                    Toggle("", isOn: $launchAtLogin)
                        .toggleStyle(.switch)
                        .tint(DS.accent)
                        .scaleEffect(0.65)
                        .frame(width: 40)
                        .onChange(of: launchAtLogin) { _, newValue in
                            toggleLaunchAtLogin(newValue)
                        }
                }
                .padding(.vertical, 2)

                Rectangle()
                    .fill(Color.white.opacity(0.04))
                    .frame(height: 0.5)
                    .padding(.vertical, 4)

                // Desktop widgets
                ForEach(WidgetType.allCases, id: \.self) { type in
                    HStack(spacing: 8) {
                        Image(systemName: type.icon)
                            .font(.system(size: 10))
                            .foregroundStyle(DS.accent.opacity(0.6))
                            .frame(width: 16)
                        Text(type.displayName)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(DS.textSecondary)
                        Spacer()
                        Toggle("", isOn: Binding(
                            get: { widgetManager.isVisible(type) },
                            set: { _ in widgetManager.toggle(type) }
                        ))
                        .toggleStyle(.switch)
                        .tint(DS.accent)
                        .scaleEffect(0.65)
                        .frame(width: 40)
                    }
                    .padding(.vertical, 2)
                }
            }

            if !widgetManager.visibleWidgets.isEmpty {
                Text("Drag widgets to reposition")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(DS.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 2)
            }
        }
    }

    private func toggleLaunchAtLogin(_ enable: Bool) {
        do {
            if enable {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }
}

import ServiceManagement
