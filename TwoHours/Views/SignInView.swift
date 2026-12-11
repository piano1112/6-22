import SwiftUI
import Amplify
import AWSCognitoAuthPlugin

/// 로그인 전 화면: 아이콘 느낌의 막대 + "Apple로 로그인" 버튼 하나.
struct SignInView: View {
    /// 로그인에 성공하면 불러요.
    let onSignedIn: () async -> Void

    @State private var isSigningIn = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            // 아이콘처럼 하늘색 막대 8개
            VStack(spacing: 6) {
                ForEach(TimeSlots.startHours, id: \.self) { hour in
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(SkyPalette.gradient(for: hour))
                        .frame(width: 120, height: 14)
                }
            }

            VStack(spacing: 6) {
                Text("6-22")
                    .font(.largeTitle.weight(.semibold))
                Text("6시부터 22시까지 일정 관리")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                Task { await signIn() }
            } label: {
                HStack(spacing: 8) {
                    if isSigningIn {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "apple.logo")
                    }
                    Text("Apple로 로그인")
                }
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Color.black, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .disabled(isSigningIn)

            Text(errorMessage ?? " ")
                .font(.footnote)
                .foregroundStyle(.red)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SkyPalette.page)
    }

    private func signIn() async {
        isSigningIn = true
        errorMessage = nil
        defer { isSigningIn = false }
        do {
            // Cognito를 거쳐 Apple 로그인 창을 띄워요.
            // preferPrivateSession: "amazoncognito.com으로 로그인하려 합니다" 확인창 없이 바로 열려요.
            let result = try await Amplify.Auth.signInWithWebUI(
                for: .apple,
                options: .preferPrivateSession()
            )
            if result.isSignedIn { await onSignedIn() }
        } catch let error as AuthError {
            if case .service(_, _, let underlying) = error,
               (underlying as? AWSCognitoAuthError) == .userCancelled {
                return // 사용자가 창을 닫음
            }
            errorMessage = "로그인 실패: \(error.errorDescription)"
        } catch {
            errorMessage = "로그인 실패: \(error.localizedDescription)"
        }
    }
}
