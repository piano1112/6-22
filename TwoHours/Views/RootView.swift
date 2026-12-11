import SwiftUI
import Amplify

/// 로그인 상태에 따라 로그인 화면 / 일정 화면을 보여줘요.
struct RootView: View {
    let store: ScheduleStore

    private enum AuthState { case checking, signedOut, signedIn }
    @State private var authState: AuthState = .checking

    var body: some View {
        Group {
            switch authState {
            case .checking:
                SkyPalette.page.ignoresSafeArea()
            case .signedOut:
                SignInView { await refresh() }
            case .signedIn:
                DayView(store: store) { await signOut() }
            }
        }
        .task { await refresh() }
    }

    private func refresh() async {
        // 한 번 로그인하면 토큰이 폰에 저장돼서, 인터넷이 없어도 로그인 상태로 열려요.
        let session = try? await Amplify.Auth.fetchAuthSession()
        authState = session?.isSignedIn == true ? .signedIn : .signedOut
    }

    private func signOut() async {
        store.signedOut()
        _ = await Amplify.Auth.signOut()
        authState = .signedOut
    }
}
