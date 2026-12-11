import Foundation
import Amplify

/// AWS(AppSync + DynamoDB)와 블록 내용을 주고받아요.
/// 폰 저장소가 기준이고, 클라우드는 백업 + 다른 기기와 맞추는 용도예요.
@MainActor
final class CloudSync {
    /// 두 시각이 이 정도 차이 이내면 같은 것으로 봐요 (클라우드는 밀리초까지만 저장해서).
    static let sameTimeTolerance: TimeInterval = 0.01

    private var pendingPushes: [String: Task<Void, Never>] = [:]
    private var cachedUserID: String?

    /// 로그아웃하면 다음 사용자 id를 새로 받아야 해요.
    func reset() {
        cachedUserID = nil
        pendingPushes.values.forEach { $0.cancel() }
        pendingPushes = [:]
    }

    /// 글자를 칠 때마다 올리면 너무 많으니까, 입력이 1초 멈추면 올려요.
    func schedulePush(_ record: BlockRecord) {
        pendingPushes[record.key]?.cancel()
        pendingPushes[record.key] = Task { [weak self] in
            try? await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled, let self else { return }
            do {
                try await self.push(record)
            } catch {
                // 실패해도 폰에는 저장돼 있고, 다음 전체 동기화 때 다시 올라가요.
                print("[CloudSync] 올리기 실패: \(error)")
            }
        }
    }

    /// 클라우드에 올려요. 클라우드 쪽이 더 최근이면 덮어쓰지 않아요.
    func push(_ record: BlockRecord) async throws {
        let userID = try await currentUserID()
        let model = CloudBlock(
            id: "\(userID)#\(record.dayKey)#\(record.startHour)",
            dayKey: record.dayKey,
            startHour: record.startHour,
            title: record.title,
            editedAt: Temporal.DateTime(record.editedAt)
        )
        let existing = try await Amplify.API.query(request: .get(CloudBlock.self, byId: model.id)).get()
        if let existing {
            let remoteDate = existing.editedAt.foundationDate
            guard record.editedAt.timeIntervalSince(remoteDate) > Self.sameTimeTolerance else { return }
            _ = try await Amplify.API.mutate(request: .update(model)).get()
        } else {
            _ = try await Amplify.API.mutate(request: .create(model)).get()
        }
    }

    /// 내 클라우드 블록 전부 (본인 것만 보이게 서버에서 막혀 있어요)
    func fetchAll() async throws -> [BlockRecord] {
        var page = try await Amplify.API.query(request: .list(CloudBlock.self, limit: 1000)).get()
        var blocks = Array(page)
        while page.hasNextPage() {
            page = try await page.getNextPage()
            blocks.append(contentsOf: page)
        }
        return blocks.map {
            BlockRecord(dayKey: $0.dayKey, startHour: $0.startHour,
                        title: $0.title, editedAt: $0.editedAt.foundationDate)
        }
    }

    private func currentUserID() async throws -> String {
        if let cachedUserID { return cachedUserID }
        let id = try await Amplify.Auth.getCurrentUser().userId
        cachedUserID = id
        return id
    }
}
