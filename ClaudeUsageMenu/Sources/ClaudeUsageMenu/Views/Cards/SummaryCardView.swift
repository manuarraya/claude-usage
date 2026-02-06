import SwiftUI

struct SummaryCardView: View {
    let data: UsageData

    private var todayActivity: DailyActivity? {
        let today = DS.dateFormatter.string(from: Date())
        return data.dailyActivity.first { $0.date == today }
    }

    var body: some View {
        CardContainer {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                KPICell(value: DS.compactNumber(data.totalSessions), label: "Sessions", highlight: false)
                KPICell(value: DS.compactNumber(data.totalMessages), label: "Messages", highlight: false)
                KPICell(value: DS.compactNumber(todayActivity?.messageCount ?? 0), label: "Today Msgs", highlight: true)
                KPICell(value: "\(todayActivity?.sessionCount ?? 0)", label: "Today Sessions", highlight: true)
            }
        }
    }
}

private struct KPICell: View {
    let value: String
    let label: String
    let highlight: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(highlight ? DS.accent : .white)
            Text(label)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(DS.textTertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(DS.cellBg)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.white.opacity(0.04), lineWidth: 0.5)
        )
    }
}
