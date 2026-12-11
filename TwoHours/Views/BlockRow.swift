import SwiftUI

/// 블록 하나 = 아이콘의 막대 하나. 둥근 막대가 간격을 두고 쌓여요.
struct BlockRow: View {
    let startHour: Int
    @Binding var title: String
    let isCurrent: Bool
    /// 이미 지나간 블록이면 아이콘과 같은 하늘색 그라데이션으로 채워요.
    let isPast: Bool
    /// 좌우 페이지에 같은 시간 칸이 여러 개 있으니까 날짜까지 넣은 id로 포커스를 구분해요.
    let focusID: String
    var focusedField: FocusState<String?>.Binding
    /// 막대 높이. 화면 높이에 맞춰 DayView가 정해줘요.
    var height: CGFloat = 60

    static let cornerRadius: CGFloat = 18

    private var textColor: Color {
        isPast ? SkyPalette.text(for: startHour) : .primary
    }

    private var labelColor: Color {
        if isPast { return SkyPalette.text(for: startHour) }
        return isCurrent ? Color.accentColor : .secondary
    }

    private var fill: AnyShapeStyle {
        isPast ? AnyShapeStyle(SkyPalette.gradient(for: startHour)) : AnyShapeStyle(SkyPalette.emptyBlock)
    }

    var body: some View {
        HStack(spacing: 14) {
            Text(TimeSlots.label(for: startHour))
                .font(.subheadline.monospacedDigit().weight(isCurrent ? .semibold : .regular))
                .foregroundStyle(labelColor)
                .frame(width: 64, alignment: .leading)

            TextField("", text: $title, prompt: placeholder)
                .foregroundStyle(textColor)
                .focused(focusedField, equals: focusID)
                .submitLabel(.done)
                .onSubmit { focusedField.wrappedValue = nil }
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .background(
            RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous).fill(fill)
        )
        .overlay {
            // 현재 블록: 흰 배경 그대로 + 강조색 테두리
            if isCurrent {
                RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous)
                    .strokeBorder(Color.accentColor, lineWidth: 2)
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous))
        .onTapGesture { focusedField.wrappedValue = focusID }
    }

    private var placeholder: Text {
        isPast
            ? Text("—").foregroundStyle(SkyPalette.text(for: startHour).opacity(0.5))
            : Text("—").foregroundStyle(.tertiary)
    }
}
