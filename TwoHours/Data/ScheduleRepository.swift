import Foundation
import SwiftData

/// 블록 하나의 내용 + 마지막으로 고친 시각. 동기화할 때 더 늦게 고친 쪽이 이겨요.
struct BlockRecord {
    let dayKey: String
    let startHour: Int
    /// 빈 문자열 = 지운 칸. 지운 것도 동기화돼야 해서 행을 남겨둬요.
    let title: String
    let editedAt: Date

    var key: String { BlockEntry.makeID(dayKey: dayKey, startHour: startHour) }
}

/// 폰 안 저장소 인터페이스. 클라우드 동기화는 CloudSync가 따로 맡아요.
@MainActor
protocol ScheduleRepository {
    /// 해당 날짜의 [시작시간: 내용] (빈 칸 제외)
    func entries(for dayKey: String) throws -> [Int: String]
    /// 지금 시각으로 저장하고, 저장한 내용을 돌려줘요. 빈 내용은 "지운 칸"으로 남아요.
    @discardableResult
    func save(title: String, dayKey: String, startHour: Int) throws -> BlockRecord
    /// 다른 기기(클라우드)에서 온 내용을 그 시각 그대로 저장해요.
    func apply(_ record: BlockRecord) throws
    /// 동기화용: 지운 칸까지 포함한 전부
    func allRecords() throws -> [BlockRecord]
}

@MainActor
final class SwiftDataScheduleRepository: ScheduleRepository {
    private let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    init(container: ModelContainer) {
        self.container = container
    }

    func entries(for dayKey: String) throws -> [Int: String] {
        let descriptor = FetchDescriptor<BlockEntry>(
            predicate: #Predicate { $0.dayKey == dayKey && $0.title != "" }
        )
        let results = try context.fetch(descriptor)
        return Dictionary(results.map { ($0.startHour, $0.title) },
                          uniquingKeysWith: { first, _ in first })
    }

    @discardableResult
    func save(title: String, dayKey: String, startHour: Int) throws -> BlockRecord {
        let isEmpty = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let record = BlockRecord(dayKey: dayKey, startHour: startHour,
                                 title: isEmpty ? "" : title, editedAt: .now)
        try apply(record)
        return record
    }

    func apply(_ record: BlockRecord) throws {
        let id = record.key
        let descriptor = FetchDescriptor<BlockEntry>(predicate: #Predicate { $0.id == id })
        if let existing = try context.fetch(descriptor).first {
            existing.title = record.title
            existing.updatedAt = record.editedAt
        } else {
            let entry = BlockEntry(dayKey: record.dayKey, startHour: record.startHour, title: record.title)
            entry.updatedAt = record.editedAt
            context.insert(entry)
        }
        try context.save()
    }

    func allRecords() throws -> [BlockRecord] {
        try context.fetch(FetchDescriptor<BlockEntry>()).map {
            BlockRecord(dayKey: $0.dayKey, startHour: $0.startHour, title: $0.title, editedAt: $0.updatedAt)
        }
    }
}
