import SwiftUI
import SwiftData

@main
struct TwoHoursApp: App {
    @State private var store: ScheduleStore

    init() {
        let container: ModelContainer
        do {
            container = try ModelContainer(for: BlockEntry.self)
        } catch {
            fatalError("저장소를 열 수 없어요: \(error)")
        }
        let repository = SwiftDataScheduleRepository(container: container)
        _store = State(initialValue: ScheduleStore(repository: repository))
    }

    var body: some Scene {
        WindowGroup {
            DayView(store: store)
        }
    }
}
