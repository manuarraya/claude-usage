import SwiftUI

struct HourHeatmapView: View {
    let hourCounts: [String: Int]

    private var maxCount: Int {
        hourCounts.values.max() ?? 1
    }

    var body: some View {
        CardContainer(title: "ACTIVITY BY HOUR") {
            VStack(spacing: 3) {
                HStack(spacing: 3) {
                    ForEach(0..<12, id: \.self) { hour in
                        heatCell(hour: hour)
                    }
                }
                HStack(spacing: 3) {
                    ForEach(12..<24, id: \.self) { hour in
                        heatCell(hour: hour)
                    }
                }
                HStack {
                    Text("12a")
                    Spacer()
                    Text("6a")
                    Spacer()
                    Text("12p")
                    Spacer()
                    Text("6p")
                    Spacer()
                    Text("12a")
                }
                .font(.system(size: 8, weight: .medium))
                .foregroundStyle(DS.textTertiary)
                .padding(.top, 3)
            }
        }
    }

    private func heatCell(hour: Int) -> some View {
        let count = hourCounts["\(hour)"] ?? 0
        let intensity = maxCount > 0 ? Double(count) / Double(maxCount) : 0

        return RoundedRectangle(cornerRadius: 4)
            .fill(
                intensity > 0
                    ? DS.accent.opacity(0.1 + intensity * 0.8)
                    : Color.white.opacity(0.03)
            )
            .frame(height: 26)
            .shadow(
                color: intensity > 0.5 ? DS.accent.opacity(intensity * 0.2) : .clear,
                radius: 6, x: 0, y: 0
            )
            .overlay(
                Group {
                    if count > 0 {
                        Text("\(count)")
                            .font(.system(size: 7, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                intensity > 0.5
                                    ? .white
                                    : .white.opacity(0.4)
                            )
                    }
                }
            )
    }
}
