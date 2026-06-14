import Foundation

enum PlayTimeFormatter {
    static func string(from interval: TimeInterval) -> String {
        let seconds = max(0, Int(interval))
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60

        if hours > 0 {
            return "\(hours)時間 \(minutes)分"
        }
        if minutes > 0 {
            return "\(minutes)分"
        }
        return seconds > 0 ? "1分未満" : "0分"
    }
}
