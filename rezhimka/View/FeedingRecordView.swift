import SwiftUI

struct FeedingRecordView: View {
    let record: FeedingRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(record.type.displayName)
                    .font(.headline)
                Spacer()
                Text(formatTime(record.startTime))
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            if let side = record.breastSide {
                Text("Грудь: \(side)")
                    .font(.subheadline)
            }
            if let amount = record.amountMl {
                Text("Бутылочка: \(amount) мл")
                    .font(.subheadline)
            }
            if let notes = record.notes, !notes.isEmpty {
                Text(notes)
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            if let end = record.endTime {
                Text("Длительность: \(formatDuration(Int(end.timeIntervalSince(record.startTime)/60)))")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
        .padding(8)
    }
    
    func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    func formatDuration(_ duration: Int) -> String {
        let hours = duration / 60
        let minutes = duration % 60
        return hours > 0 ? "\(hours)ч \(minutes)м" : "\(minutes)м"
    }
}
