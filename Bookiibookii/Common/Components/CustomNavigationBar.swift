import SwiftUI

enum NavigationBarRightButton {
    case none
    case text(title: String, action: () -> Void)
    case systemImage(name: String, action: () -> Void)
}

struct CustomNavigationBar: View {
    var title: String
    var onBack: () -> Void
    var rightButton: NavigationBarRightButton = .none
    /// 당겨서 새로고침처럼 제스처로만 되는 동작을 VoiceOver 로도 쓰게 제목에 단다.
    var onRefresh: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 0) {
            BookiiBackButton(icon: .sfChevronBackward, iconSize: 20, tint: Color("grey700"), tapSize: 44, action: onBack)

            Spacer()

            Text(title)
                .pretendardText(size: 18, weight: .medium)
                .foregroundStyle(Color("grey900"))
                .a11yHeader()
                .accessibilityActions {
                    if let onRefresh {
                        Button(A11yLabel.refresh, action: onRefresh)
                    }
                }

            Spacer()

            rightButtonView
                .frame(width: 44, height: 44)
        }
        .frame(height: 68)
        .padding(.horizontal, 20)
        .background(Color.white)
    }

    @ViewBuilder
    private var rightButtonView: some View {
        switch rightButton {
        case .none:
            Color.clear
        case .text(let title, let action):
            Button(action: action) {
                Text(title)
                    .pretendardText(size: 14, weight: .medium)
                    .foregroundStyle(Color("grey900"))
            }
        case .systemImage(let name, let action):
            Button(action: action) {
                Image(systemName: name)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(Color("grey900"))
            }
        }
    }
}

#Preview {
    CustomNavigationBar(title: "프로필 설정", onBack: {}, rightButton: .none)
}
