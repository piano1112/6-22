import SwiftUI
import SwiftData
import Combine

/// 하루 = 한 페이지. 좌우로 넘기면 iOS 기본 페이지 스크롤로 부드럽게 다음/이전 날로 가요.
struct DayView: View {
    let store: ScheduleStore
    /// 날짜를 길게 누르면 나오는 메뉴의 "로그아웃"
    var onSignOut: (() async -> Void)? = nil

    @State private var now = Date()
    @State private var wasOnTodayWhenLeft = true
    @State private var viewportHeight: CGFloat = 0
    /// 기준 날짜(앱을 켠 날)에서 며칠 떨어진 페이지인지. 0 = 기준 날짜.
    @State private var pageOffset: Int? = 0
    @State private var anchorDate = Calendar.current.startOfDay(for: .now)
    /// 어느 날짜의 어느 칸을 편집 중인지: "yyyy-MM-dd#시작시간"
    @FocusState private var focusedField: String?
    @Environment(\.scenePhase) private var scenePhase

    private let clock = Timer.publish(every: 30, on: .main, in: .common).autoconnect()
    private static let korean = Locale(identifier: "ko_KR")
    /// 앞뒤로 넘길 수 있는 범위 (약 ±4년)
    private static let pageRange = -1500...1500

    private var isToday: Bool {
        Calendar.current.isDate(store.selectedDate, inSameDayAs: now)
    }

    var body: some View {
        NavigationStack {
            ScrollView(.horizontal) {
                LazyHStack(spacing: 0) {
                    ForEach(Self.pageRange, id: \.self) { offset in
                        DayPage(
                            store: store,
                            date: date(at: offset),
                            now: now,
                            rowHeight: rowHeight,
                            focusedField: $focusedField
                        )
                        .containerRelativeFrame(.horizontal)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $pageOffset)
            .scrollIndicators(.hidden)
            .background {
                // 보이는 화면 높이를 재서 8칸이 딱 맞게 나눠요.
                GeometryReader { geo in
                    Color.clear
                        .onAppear { updateViewport(geo.size.height) }
                        .onChange(of: geo.size.height) { _, h in updateViewport(h) }
                }
            }
            .background(SkyPalette.page)
            .onChange(of: pageOffset) { _, offset in
                guard let offset else { return }
                focusedField = nil
                store.select(date(at: offset))
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .alert("문제가 생겼어요", isPresented: errorBinding) {
                Button("확인", role: .cancel) {}
            } message: {
                Text(store.errorMessage ?? "")
            }
        }
        .onReceive(clock) { now = $0 }
        // 화면이 뜰 때(로그인 직후 포함) 클라우드와 맞춰요.
        .task { await store.syncWithCloud() }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .background:
                wasOnTodayWhenLeft = isToday
            case .active:
                now = Date()
                Task { await store.syncWithCloud() }
                // 어제 '오늘'을 보다가 다음 날 앱을 열면 자동으로 오늘로
                if wasOnTodayWhenLeft && !isToday { goToToday(animated: false) }
            default:
                break
            }
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button { changeDay(-1) } label: { Image(systemName: "chevron.left") }
        }
        ToolbarItem(placement: .principal) {
            Button {
                goToToday(animated: true)
            } label: {
                VStack(spacing: 0) {
                    Text(store.selectedDate.formatted(
                        .dateTime.month().day().weekday(.abbreviated).locale(Self.korean)
                    ))
                    .font(.headline)
                    Text(isToday ? "오늘" : "탭하면 오늘로")
                        .font(.caption2)
                        .foregroundStyle(isToday ? Color.accentColor : .secondary)
                }
            }
            .buttonStyle(.plain)
            .contextMenu {
                if let onSignOut {
                    Button("로그아웃", systemImage: "rectangle.portrait.and.arrow.right", role: .destructive) {
                        Task { await onSignOut() }
                    }
                }
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button { changeDay(1) } label: { Image(systemName: "chevron.right") }
        }
        ToolbarItemGroup(placement: .keyboard) {
            Spacer()
            Button("완료") { focusedField = nil }
        }
    }

    // MARK: - Layout

    fileprivate static let gap: CGFloat = 10
    fileprivate static let verticalPadding: CGFloat = 12
    private static let minRowHeight: CGFloat = 52

    /// 8칸이 한 화면을 채우는 높이. 화면이 너무 작으면 최소 높이로 두고 스크롤돼요.
    private var rowHeight: CGFloat {
        let count = CGFloat(TimeSlots.startHours.count)
        let available = viewportHeight - Self.verticalPadding * 2 - Self.gap * (count - 1)
        return max(Self.minRowHeight, (available / count).rounded(.down))
    }

    private func updateViewport(_ height: CGFloat) {
        // 키보드가 올라와서 화면이 줄어든 건 무시해요 (막대가 찌그러지지 않게).
        guard focusedField == nil, height > 0 else { return }
        viewportHeight = height
    }

    // MARK: - Paging

    private func date(at offset: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: offset, to: anchorDate) ?? anchorDate
    }

    private func changeDay(_ days: Int) {
        focusedField = nil
        withAnimation(.smooth(duration: 0.35)) {
            pageOffset = (pageOffset ?? 0) + days
        }
    }

    private func goToToday(animated: Bool) {
        focusedField = nil
        let today = Calendar.current.startOfDay(for: .now)
        let target = Calendar.current.dateComponents([.day], from: anchorDate, to: today).day ?? 0
        guard pageOffset != target else { return }
        if animated {
            withAnimation(.smooth(duration: 0.35)) { pageOffset = target }
        } else {
            pageOffset = target
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { store.errorMessage != nil },
            set: { if !$0 { store.errorMessage = nil } }
        )
    }
}

/// 하루치 화면: 둥근 막대 8개를 간격 두고 세로로 쌓아요 (아이콘 모양).
private struct DayPage: View {
    let store: ScheduleStore
    let date: Date
    let now: Date
    let rowHeight: CGFloat
    var focusedField: FocusState<String?>.Binding

    private var dayKey: String { DayKey.make(from: date) }

    private var currentHour: Int? {
        Calendar.current.isDate(date, inSameDayAs: now) ? TimeSlots.currentStartHour(at: now) : nil
    }

    var body: some View {
        ScrollView {
            VStack(spacing: DayView.gap) {
                ForEach(TimeSlots.startHours, id: \.self) { hour in
                    BlockRow(
                        startHour: hour,
                        title: Binding(
                            get: { store.title(for: hour, on: dayKey) },
                            set: { store.setTitle($0, for: hour, on: dayKey) }
                        ),
                        isCurrent: hour == currentHour,
                        isPast: TimeSlots.isPast(startHour: hour, on: date, now: now),
                        focusID: "\(dayKey)#\(hour)",
                        focusedField: focusedField,
                        height: rowHeight
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, DayView.verticalPadding)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .onAppear { store.loadIfNeeded(dayKey) }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: BlockEntry.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let store = ScheduleStore(repository: SwiftDataScheduleRepository(container: container))
    let today = DayKey.make(from: .now)
    store.setTitle("운동", for: 6, on: today)
    store.setTitle("회사 업무 – 기획서", for: 10, on: today)
    return DayView(store: store)
}
