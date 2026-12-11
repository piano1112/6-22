import Foundation
import Observation

/// 화면이 쓰는 상태: 지금 보고 있는 날짜와, 날짜별 블록 내용.
/// 좌우로 넘길 때 옆 날짜도 미리 그려지니까 여러 날짜 내용을 같이 들고 있어요.
@MainActor
@Observable
final class ScheduleStore {
    private let repository: ScheduleRepository

    /// 툴바에 보이는 날짜 (지금 화면 가운데 있는 날)
    private(set) var selectedDate: Date
    /// 날짜별 [시작시간: 내용]. 그 날 페이지가 보일 때 불러와요.
    private(set) var titlesByDay: [String: [Int: String]] = [:]
    var errorMessage: String?

    init(repository: ScheduleRepository) {
        self.repository = repository
        self.selectedDate = Calendar.current.startOfDay(for: .now)
        loadIfNeeded(DayKey.make(from: selectedDate))
    }

    func title(for startHour: Int, on dayKey: String) -> String {
        titlesByDay[dayKey]?[startHour] ?? ""
    }

    /// 글자를 칠 때마다 바로 저장해요 (저장 버튼 없음).
    func setTitle(_ title: String, for startHour: Int, on dayKey: String) {
        titlesByDay[dayKey, default: [:]][startHour] = title
        do {
            try repository.save(title: title, dayKey: dayKey, startHour: startHour)
        } catch {
            errorMessage = "저장 실패: \(error.localizedDescription)"
        }
    }

    func select(_ date: Date) {
        selectedDate = Calendar.current.startOfDay(for: date)
        loadIfNeeded(DayKey.make(from: selectedDate))
    }

    func loadIfNeeded(_ dayKey: String) {
        guard titlesByDay[dayKey] == nil else { return }
        do {
            titlesByDay[dayKey] = try repository.entries(for: dayKey)
        } catch {
            titlesByDay[dayKey] = [:]
            errorMessage = "불러오기 실패: \(error.localizedDescription)"
        }
    }
}
