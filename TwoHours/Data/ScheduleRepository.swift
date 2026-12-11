import Foundation
import SwiftData

/// 데이터 저장 방식을 감추는 인터페이스.
/// 지금은 폰 안(SwiftData)에 저장하고, 나중에 AWS 버전을 만들어 이것만 갈아끼우면 돼요.
@MainActor
protocol ScheduleRepository {
    /// 해당 날짜의 [시작시간: 내용]
    func entries(for dayKey: String) throws -> [Int: String]
    /// 내용이 비어 있으면 삭제해요.
    func save(title: String, dayKey: String, startHour: Int) throws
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
            predicate: #Predicate { $0.dayKey == dayKey }
        )
        let results = try context.fetch(descriptor)
        return Dictionary(results.map { ($0.startHour, $0.title) },
                          uniquingKeysWith: { first, _ in first })
    }

    func save(title: String, dayKey: String, startHour: Int) throws {
        let id = BlockEntry.makeID(dayKey: dayKey, startHour: startHour)
        let descriptor = FetchDescriptor<BlockEntry>(
            predicate: #Predicate { $0.id == id }
        )
        let isEmpty = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        if let existing = try context.fetch(descriptor).first {
            if isEmpty {
                context.delete(existing)
            } else {
                existing.title = title
                existing.updatedAt = .now
            }
        } else if !isEmpty {
            context.insert(BlockEntry(dayKey: dayKey, startHour: startHour, title: title))
        }
        try context.save()
    }
}
