import SwiftUI
import Charts

// MARK: - Widget Container

struct WidgetContainer<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.black.opacity(0.82))
                    .shadow(color: .black.opacity(0.4), radius: 24)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.14), Color.white.opacity(0.04), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.5
                    )
            )
    }
}

// MARK: - Plan Usage Desktop Widget

struct PlanUsageDesktopWidget: View {
    @ObservedObject var planUsage: PlanUsageLoader

    var body: some View {
        WidgetContainer {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "gauge.with.dots.needle.33percent")
                        .foregroundStyle(DS.accent)
                        .font(.system(size: 11))
                    Text("Plan Usage")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                    if let org = planUsage.profile?.organization {
                        Text(org.friendlyPlanName)
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(DS.accent)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(DS.accent.opacity(0.12))
                            .clipShape(Capsule())
                    }
                }

                if let usage = planUsage.usage {
                    if let w = usage.fiveHour {
                        WidgetUsageBar(label: "5-Hour", window: w)
                    }
                    if let w = usage.sevenDay {
                        WidgetUsageBar(label: "7-Day", window: w)
                    }
                    if let w = usage.sevenDayOpus {
                        WidgetUsageBar(label: "Opus", window: w, tint: DS.accent)
                    }
                    if let w = usage.sevenDaySonnet {
                        WidgetUsageBar(label: "Sonnet", window: w, tint: DS.blue)
                    }
                } else {
                    HStack(spacing: 6) {
                        ProgressView().scaleEffect(0.5).tint(DS.accent)
                        Text("Loading...").font(.system(size: 10)).foregroundStyle(DS.textTertiary)
                    }
                    .padding(.vertical, 8)
                }
            }
        }
    }
}

// MARK: - Stats Desktop Widget

struct StatsDesktopWidget: View {
    @ObservedObject var dataLoader: StatsDataLoader

    var body: some View {
        WidgetContainer {
            if let data = dataLoader.data {
                let today = data.dailyActivity.first { $0.date == DS.dateFormatter.string(from: Date()) }
                HStack(spacing: 0) {
                    WidgetKPI(value: DS.compactNumber(data.totalSessions), label: "Sessions")
                    WidgetKPI(value: DS.compactNumber(data.totalMessages), label: "Messages")
                    WidgetKPI(value: DS.compactNumber(today?.messageCount ?? 0), label: "Today", highlight: true)
                    WidgetKPI(value: "\(today?.sessionCount ?? 0)", label: "Today Sess", highlight: true)
                }
            } else {
                Text("No data")
                    .font(.system(size: 10))
                    .foregroundStyle(DS.textTertiary)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - Activity Desktop Widget

struct ActivityDesktopWidget: View {
    @ObservedObject var dataLoader: StatsDataLoader

    var body: some View {
        WidgetContainer {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "chart.bar.fill")
                        .foregroundStyle(DS.accent)
                        .font(.system(size: 11))
                    Text("Daily Activity")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                }

                if let data = dataLoader.data {
                    Chart(data.dailyActivity.suffix(14)) { activity in
                        if let date = activity.dateValue {
                            BarMark(
                                x: .value("Date", date, unit: .day),
                                y: .value("Messages", activity.messageCount),
                                width: .ratio(0.6)
                            )
                            .foregroundStyle(
                                .linearGradient(
                                    colors: [DS.accent, DS.accentLight.opacity(0.5)],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                        }
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                            AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                                .font(.system(size: 8))
                                .foregroundStyle(DS.textTertiary)
                        }
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { value in
                            AxisValueLabel {
                                if let v = value.as(Int.self) {
                                    Text(DS.compactNumber(v))
                                        .font(.system(size: 8))
                                        .foregroundStyle(DS.textTertiary)
                                }
                            }
                        }
                    }
                    .chartPlotStyle { plot in
                        plot.background(Color.white.opacity(0.02))
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                    }
                    .frame(height: 130)
                }
            }
        }
    }
}

// MARK: - Shared Widget Components

private struct WidgetUsageBar: View {
    let label: String
    let window: UsageWindow
    var tint: Color? = nil

    private var utilization: Double { window.utilization }

    private var barColor: Color {
        if utilization >= 80 { return DS.red }
        if utilization >= 60 { return DS.yellow }
        return tint ?? DS.accent
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(DS.textSecondary)
                Spacer()
                Text("\(Int(utilization))%")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(utilization >= 80 ? DS.red : .white)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.08))
                    RoundedRectangle(cornerRadius: 3)
                        .fill(barColor)
                        .frame(width: max(geo.size.width * CGFloat(utilization) / 100, 0))
                        .shadow(color: barColor.opacity(0.35), radius: 6)
                }
            }
            .frame(height: 5)
        }
    }
}

private struct WidgetKPI: View {
    let value: String
    let label: String
    var highlight: Bool = false

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(highlight ? DS.accent : .white)
            Text(label)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(DS.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
}
