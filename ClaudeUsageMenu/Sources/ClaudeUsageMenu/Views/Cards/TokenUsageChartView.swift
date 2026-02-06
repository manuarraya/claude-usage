import SwiftUI
import Charts

struct TokenUsageChartView: View {
    let dailyModelTokens: [DailyModelTokens]

    private struct TokenEntry: Identifiable {
        let date: Date
        let model: String
        let modelId: String
        let tokens: Int
        var id: String { "\(date.timeIntervalSince1970)-\(model)" }
    }

    private var entries: [TokenEntry] {
        dailyModelTokens.suffix(21).flatMap { day in
            day.tokensByModel.compactMap { (modelId, tokens) in
                guard let date = day.dateValue else { return nil }
                return TokenEntry(
                    date: date,
                    model: DS.friendlyModelName(modelId),
                    modelId: modelId,
                    tokens: tokens
                )
            }
        }
    }

    var body: some View {
        CardContainer(title: "TOKENS BY MODEL") {
            Chart(entries) { entry in
                BarMark(
                    x: .value("Date", entry.date, unit: .day),
                    y: .value("Tokens", entry.tokens),
                    width: .ratio(0.65)
                )
                .foregroundStyle(by: .value("Model", entry.model))
            }
            .chartForegroundStyleScale([
                "Opus 4.5": DS.accent,
                "Opus 4.6": DS.accentLight,
                "Sonnet 4.5": DS.blue,
                "Haiku 4.5": DS.teal,
            ])
            .chartLegend(position: .top, alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    ForEach(legendModels, id: \.self) { name in
                        HStack(spacing: 4) {
                            Circle()
                                .fill(colorForName(name))
                                .frame(width: 5, height: 5)
                            Text(name)
                                .font(.system(size: 9, weight: .medium))
                                .foregroundStyle(DS.textSecondary)
                        }
                    }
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

    private var legendModels: [String] {
        Array(Set(entries.map(\.model))).sorted()
    }

    private func colorForName(_ name: String) -> Color {
        if name.contains("Opus") && name.contains("4.6") { return DS.accentLight }
        if name.contains("Opus") { return DS.accent }
        if name.contains("Sonnet") { return DS.blue }
        if name.contains("Haiku") { return DS.teal }
        return DS.yellow
    }
}
