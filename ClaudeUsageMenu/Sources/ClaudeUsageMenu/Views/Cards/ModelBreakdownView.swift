import SwiftUI

struct ModelBreakdownView: View {
    let modelUsage: [String: ModelUsageEntry]

    var body: some View {
        CardContainer(title: "MODEL BREAKDOWN") {
            VStack(spacing: 16) {
                ForEach(Array(modelUsage.keys.sorted()), id: \.self) { modelId in
                    if let usage = modelUsage[modelId] {
                        ModelRow(modelId: modelId, usage: usage)
                    }
                }
            }
        }
    }
}

private struct ModelRow: View {
    let modelId: String
    let usage: ModelUsageEntry

    private let segments: [(String, Color, KeyPath<ModelUsageEntry, Int>)] = [
        ("Cache Read", DS.accent, \.cacheReadInputTokens),
        ("Cache Write", DS.accentLight, \.cacheCreationInputTokens),
        ("Input", DS.blue, \.inputTokens),
        ("Output", DS.teal, \.outputTokens),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Circle()
                    .fill(DS.modelColor(modelId))
                    .frame(width: 7, height: 7)
                    .shadow(color: DS.modelColor(modelId).opacity(0.4), radius: 4)
                Text(DS.friendlyModelName(modelId))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                Text(DS.compactNumber(usage.totalTokens))
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(DS.textSecondary)
            }

            GeometryReader { geo in
                let total = max(Double(usage.totalTokens), 1)
                HStack(spacing: 1) {
                    ForEach(segments, id: \.0) { (_, color, keyPath) in
                        let value = usage[keyPath: keyPath]
                        if value > 0 {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(color)
                                .frame(width: max(geo.size.width * Double(value) / total, 1))
                        }
                    }
                }
            }
            .frame(height: 6)

            HStack(spacing: 6) {
                ForEach(segments, id: \.0) { (label, color, keyPath) in
                    let value = usage[keyPath: keyPath]
                    if value > 0 {
                        HStack(spacing: 3) {
                            Circle().fill(color).frame(width: 4, height: 4)
                            Text("\(label) \(DS.compactNumber(value))")
                                .foregroundStyle(DS.textTertiary)
                        }
                    }
                }
            }
            .font(.system(size: 8, weight: .medium))
        }
    }
}
