import SwiftUI

/// 앱 아이콘과 같은 하늘색. 06–08 블록부터 20–22 블록까지 순서대로.
/// 색을 바꿀 땐 tools/make_icon.swift 의 bars 도 같이 바꿔요.
enum SkyPalette {
    private static let hexes: [UInt32] = [
        0xD2E8F5, // 06–08 새벽
        0xA8D8F4, // 08–10
        0x6FBDEE, // 10–12
        0x3F9FE4, // 12–14 한낮
        0x4F8FD0, // 14–16
        0x7C78BE, // 16–18
        0x9A5A93, // 18–20 해질녘
        0x1F2A5C, // 20–22 밤
    ]

    /// 화면 배경: 라이트 모드는 아이콘 배경과 같은 미색(#F7F4EE), 다크 모드는 시스템 배경.
    static let page = Color(UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? .systemGroupedBackground
            : UIColor(red: 0xF7 / 255, green: 0xF4 / 255, blue: 0xEE / 255, alpha: 1)
    })

    /// 아직 안 지난 블록의 막대 색 (라이트: 흰색, 다크: 짙은 회색)
    static let emptyBlock = Color(.secondarySystemGroupedBackground)

    static func fill(for startHour: Int) -> Color {
        color(hexes[index(startHour)])
    }

    /// 칸 안 그라데이션: 위는 이 칸 색, 아래는 다음 칸 색으로 이어져요.
    /// 마지막(20–22)은 더 깊은 밤색으로 끝나요.
    static func gradient(for startHour: Int) -> LinearGradient {
        let i = index(startHour)
        let next = i + 1 < hexes.count ? hexes[i + 1] : 0x121838
        return LinearGradient(colors: [color(hexes[i]), color(next)],
                              startPoint: .top, endPoint: .bottom)
    }

    /// 밝은 칸(06–14)은 검은 글자, 어두운 칸(14–22)은 흰 글자.
    static func text(for startHour: Int) -> Color {
        index(startHour) < 4 ? Color.black.opacity(0.85) : .white
    }

    private static func index(_ startHour: Int) -> Int {
        min(max((startHour - 6) / 2, 0), hexes.count - 1)
    }

    private static func color(_ hex: UInt32) -> Color {
        Color(red: Double((hex >> 16) & 0xFF) / 255,
              green: Double((hex >> 8) & 0xFF) / 255,
              blue: Double(hex & 0xFF) / 255)
    }
}
