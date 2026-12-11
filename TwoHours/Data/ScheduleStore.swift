import Foundation
import Observation

/// 화면이 쓰는 상태: 지금 보고 있는 날짜와, 날짜별 블록 내용.
/// 좌우로 넘길 때 옆 날짜도 미리 그려지니까 여러 날짜 내용을 같이 들고 있어요.
@MainActor
@Observable
final class ScheduleStore {
    private let repository: ScheduleRepository
    private let cloud: CloudSync?

    /// 툴바에 보이는 날짜 (지금 화면 가운데 있는 날)
    private(set) var selectedDate: Date
    /// 날짜별 [시작시간: 내용]. 그 날 페이지가 보일 때 불러와요.
    private(set) var titlesByDay: [String: [Int: String]] = [:]
    private(set) var isSyncing = false
    var errorMessage: String?

    init(repository: ScheduleRepository, cloud: CloudSync? = nil) {
        self.repository = repository
        self.cloud = cloud
        self.selectedDate = Calendar.current.startOfDay(for: .now)
        loadIfNeeded(DayKey.make(from: selectedDate))
    }

    func title(for startHour: Int, on dayKey: String) -> String {
        titlesByDay[dayKey]?[startHour] ?? ""
    }

    /// 글자를 칠 때마다 폰에 바로 저장하고, 잠깐 멈추면 클라우드에도 올려요.
    func setTitle(_ title: String, for startHour: Int, on dayKey: String) {
        titlesByDay[dayKey, default: [:]][startHour] = title
        do {
            let record = try repository.save(title: title, dayKey: dayKey, startHour: startHour)
            cloud?.schedulePush(record)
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

    /// 폰 ↔ 클라우드 전체 맞추기. 칸마다 더 늦게 고친 쪽이 이겨요.
    /// 앱을 열 때(로그인 직후 포함)와 다시 앞으로 올 때 불러요.
    func syncWithCloud() async {
        guard let cloud, !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }
        do {
            let remote = try await cloud.fetchAll()
            var localByKey = Dictionary(try repository.allRecords().map { ($0.key, $0) },
                                        uniquingKeysWith: { a, b in a.editedAt > b.editedAt ? a : b })

            for r in remote {
                let local = localByKey.removeValue(forKey: r.key)
                let diff = r.editedAt.timeIntervalSince(local?.editedAt ?? .distantPast)
                if diff > CloudSync.sameTimeTolerance {
                    // 클라우드가 더 최근 → 폰에 반영
                    try repository.apply(r)
                    if titlesByDay[r.dayKey] != nil {
                        titlesByDay[r.dayKey]?[r.startHour] = r.title.isEmpty ? nil : r.title
                    }
                } else if let local, -diff > CloudSync.sameTimeTolerance {
                    // 폰이 더 최근 → 클라우드에 올리기
                    try await cloud.push(local)
                }
            }
            // 클라우드에 아예 없는 칸 → 올리기 (처음 로그인했을 때 기존 기록이 여기로 와요)
            for local in localByKey.values {
                try await cloud.push(local)
            }
        } catch {
            // 인터넷이 없어도 앱은 그대로 쓸 수 있으니 조용히 넘어가요.
            print("[Sync] 동기화 실패: \(error)")
        }
    }

    func signedOut() {
        cloud?.reset()
    }
}
