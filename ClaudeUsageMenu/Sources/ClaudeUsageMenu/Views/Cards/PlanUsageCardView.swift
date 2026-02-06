import SwiftUI

struct PlanUsageCardView: View {
    let usage: PlanUsageResponse?
    let profile: ProfileResponse?
    let error: String?
    let isLoading: Bool
    let onRefresh: () async -> Void

    var body: some View {
        CardContainer(glow: true) {
            VStack(alignment: .leading, spacing: 14) {
                headerRow

                if let error {
                    errorView(error)
                } else if let usage {
                    usageBars(usage)
                } else if isLoading {
                    loadingView
                }
            }
        }
    }

    // MARK: - Header

    private var headerRow: some View {
        HStack(spacing: 6) {
            Text("PLAN USAGE")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(DS.textTertiary)
                .tracking(1.5)
            Spacer()
            if let org = profile?.organization {
                HStack(spacing: 5) {
                    Text(org.friendlyPlanName)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(DS.accent)
                    if org.subscriptionStatus == "active" {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(DS.green)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(DS.accent.opacity(0.1))
                .clipShape(Capsule())
            }
            Button {
                Task { await onRefresh() }
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(DS.textTertiary)
                    .rotationEffect(.degrees(isLoading ? 360 : 0))
                    .animation(
                        isLoading
                            ? .linear(duration: 0.8).repeatForever(autoreverses: false)
                            : .default,
                        value: isLoading
                    )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Usage Bars

    @ViewBuilder
    private func usageBars(_ usage: PlanUsageResponse) -> some View {
        if let w = usage.fiveHour {
            UsageBarView(label: "5-Hour Window", window: w)
        }
        if let w = usage.sevenDay {
            UsageBarView(label: "7-Day Overall", window: w)
        }
        if let w = usage.sevenDayOpus {
            UsageBarView(label: "Opus 7-Day", window: w, tint: DS.accent)
        }
        if let w = usage.sevenDaySonnet {
            UsageBarView(label: "Sonnet 7-Day", window: w, tint: DS.blue)
        }
    }

    // MARK: - States

    private func errorView(_ msg: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(DS.yellow)
                .font(.system(size: 11))
            Text(msg)
                .font(.system(size: 10))
                .foregroundStyle(DS.textSecondary)
                .lineLimit(2)
        }
        .padding(.vertical, 6)
    }

    private var loadingView: some View {
        HStack(spacing: 8) {
            ProgressView()
                .scaleEffect(0.5)
                .tint(DS.accent)
            Text("Loading...")
                .font(.system(size: 10))
                .foregroundStyle(DS.textTertiary)
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Usage Bar

private struct UsageBarView: View {
    let label: String
    let window: UsageWindow
    var tint: Color? = nil

    private var utilization: Double { window.utilization }

    private var barColor: Color {
        if utilization >= 80 { return DS.red }
        if utilization >= 60 { return DS.yellow }
        return tint ?? DS.accent
    }

    private var barGradient: LinearGradient {
        if utilization >= 80 {
            return LinearGradient(colors: [DS.red, Color(hex: "FF6B6B")], startPoint: .leading, endPoint: .trailing)
        }
        if utilization >= 60 {
            return LinearGradient(colors: [DS.yellow, Color(hex: "FFD666")], startPoint: .leading, endPoint: .trailing)
        }
        let c = tint ?? DS.accent
        return LinearGradient(colors: [c, c.opacity(0.7)], startPoint: .leading, endPoint: .trailing)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline) {
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(DS.textSecondary)
                Spacer()
                Text("\(Int(utilization))%")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(utilization >= 80 ? DS.red : .white)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.white.opacity(0.06))
                    RoundedRectangle(cornerRadius: 5)
                        .fill(barGradient)
                        .frame(width: max(geo.size.width * CGFloat(utilization) / 100, 0))
                        .shadow(color: barColor.opacity(0.4), radius: 10, x: 0, y: 0)
                }
            }
            .frame(height: 6)

            Text(formatResetTime(window.resetsAt))
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(DS.textTertiary)
        }
    }

    private func formatResetTime(_ isoString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = formatter.date(from: isoString) else { return "" }
        let interval = date.timeIntervalSinceNow
        guard interval > 0 else { return "Resetting..." }
        let totalMinutes = Int(interval) / 60
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours >= 24 {
            return "Resets in \(hours / 24)d \(hours % 24)h"
        }
        return "Resets in \(hours)h \(minutes)m"
    }
}
