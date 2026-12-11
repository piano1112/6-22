import Foundation
import SwiftData

/// 하루 중 2시간 블록 하나에 적은 내용.
/// id = "yyyy-MM-dd#시작시간" 형태라서 나중에 AWS(DynamoDB)로 옮길 때 그대로 키로 쓸 수 있어요.
@Model
final class BlockEntry {
    @Attribute(.unique) var id: String
    var dayKey: String      // "2026-12-11"
    var startHour: Int      // 6, 8, 10, ... 20
    var title: String
    var updatedAt: Date

    init(dayKey: String, startHour: Int, title: String) {
        self.id = BlockEntry.makeID(dayKey: dayKey, startHour: startHour)
        self.dayKey = dayKey
        self.startHour = startHour
        self.title = title
        self.updatedAt = .now
    }

    static func makeID(dayKey: String, startHour: Int) -> String {
        "\(dayKey)#\(startHour)"
    }
}
