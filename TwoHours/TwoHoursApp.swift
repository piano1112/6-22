import SwiftUI
import SwiftData
import Amplify
import AWSAPIPlugin
import AWSCognitoAuthPlugin

@main
struct TwoHoursApp: App {
    @State private var store: ScheduleStore

    init() {
        // AWS 연결 설정 (amplify_outputs.json 을 읽어요)
        do {
            try Amplify.add(plugin: AWSCognitoAuthPlugin())
            try Amplify.add(plugin: AWSAPIPlugin(modelRegistration: AmplifyModels()))
            try Amplify.configure(with: .amplifyOutputs)
        } catch {
            print("Amplify 설정 실패: \(error)")
        }

        let container: ModelContainer
        do {
            container = try ModelContainer(for: BlockEntry.self)
        } catch {
            fatalError("저장소를 열 수 없어요: \(error)")
        }
        let repository = SwiftDataScheduleRepository(container: container)
        _store = State(initialValue: ScheduleStore(repository: repository, cloud: CloudSync()))
    }

    var body: some Scene {
        WindowGroup {
            // 로그인 전에는 "Apple로 로그인" 화면, 로그인하면 일정 화면
            RootView(store: store)
        }
    }
}
