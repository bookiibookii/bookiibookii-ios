import SwiftUI

/// 접근성 처리를 짧게 쓰기 위한 도우미. 라벨 문구는 `A11yLabel` 에서 가져온다.
extension View {

    /// `onTapGesture` 로 만든 클릭 요소를 버튼으로 읽게 한다.
    /// - label 이 없으면 자식 요소의 글자를 하나로 묶어 라벨로 쓴다.
    /// - action 을 주면 VoiceOver 두 번 탭이 그 동작을 실행한다.
    func a11yButton(_ label: String? = nil, action: (() -> Void)? = nil) -> some View {
        modifier(A11yButtonModifier(label: label, action: action))
    }

    /// 탭·칩·라디오처럼 고르는 항목의 선택 상태를 시스템이 읽게 한다.
    func a11ySelected(_ isSelected: Bool) -> some View {
        accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// 장식 이미지·기호를 접근성 트리에서 숨긴다.
    func a11yDecorative() -> some View {
        accessibilityHidden(true)
    }

    /// 직접 그린 다이얼로그·시트 본체에 붙인다.
    /// 뒤 화면으로 포커스가 빠지지 않게 하고, 두 손가락 문지르기(Z)로 닫는다.
    func a11yModal(onDismiss: @escaping () -> Void) -> some View {
        accessibilityAddTraits(.isModal)
            .accessibilityAction(.escape, onDismiss)
    }

    /// 화면·섹션 제목.
    func a11yHeader() -> some View {
        accessibilityAddTraits(.isHeader)
    }
}

private struct A11yButtonModifier: ViewModifier {
    let label: String?
    let action: (() -> Void)?

    @ViewBuilder
    func body(content: Content) -> some View {
        let element = Group {
            if let label {
                content
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(label)
            } else {
                content
                    .accessibilityElement(children: .combine)
            }
        }
        .accessibilityAddTraits(.isButton)

        if let action {
            element.accessibilityAction(.default, action)
        } else {
            element
        }
    }
}

/// VoiceOver 로 문구를 읽어 준다. 토스트처럼 잠깐 떴다 사라지는 안내에 쓴다.
enum A11yAnnouncer {
    static func announce(_ text: String) {
        AccessibilityNotification.Announcement(text).post()
    }
}
