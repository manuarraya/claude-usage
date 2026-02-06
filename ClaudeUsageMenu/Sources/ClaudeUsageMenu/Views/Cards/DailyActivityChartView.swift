import SwiftUI
import Charts

struct DailyActivityChartView: View {
    let activities: [DailyActivity]

    private var recentActivities: [DailyActivity] {
        Array(activities.suffix(21))
    }

    var body: some View {
        CardContainer(title: "DAILY ACTIVITY") {
            Chart(recentActivities) { activity in
                if let date = activity.dateValue {
                    BarMark(
                        x: .value("Date", date, unit: .day),
                        y: .value("Messages", activity.messageCount),
                        width: .ratio(0.65)
                    )
                    .foregroundStyle(
                        .linearGradient(
                            colors: [DS.accent, DS.accentLight.opacity(0.6)],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Color.white.opacity(0.04))
                    AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                        .font(.system(size: 8))
                        .foregroundStyle(DS.textTertiary)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Color.white.opacity(0.04))
                    AxisValueLabel {
                        if let intValue = value.as(Int.self) {
                            Text(DS.compactNumber(intValue))
                                .font(.system(size: 8))
                                .foregroundStyle(DS.textTertiary)
                        }
                    }
                }
            }
            .chartPlotStyle { plot in
                plot.background(Color.white.opacity(0.02))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            .frame(height: 140)
        }
    }
}
