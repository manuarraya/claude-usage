import SwiftUI

struct LongestSessionView: View {
    let session: LongestSession

    var body: some View {
        CardContainer(title: "LONGEST SESSION") {
            HStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(DS.formatDuration(ms: session.duration))
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(DS.accent)
                    Text("duration")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(DS.textTertiary)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("\(session.messageCount)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("messages")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(DS.textTertiary)
                }

                Spacer()

                if let date = parseTimestamp(session.timestamp) {
                    Text(date, style: .date)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(DS.textTertiary)
                }
            }
        }
    }

    private func parseTimestamp(_ ts: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: ts)
    }
}
