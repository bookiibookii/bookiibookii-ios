import SwiftUI

/// 상단바 왼쪽 뒤로가기 버튼. 라벨은 `A11yLabel.back` 으로 고정.
/// 기본값(ic_back 32 · 원본색 · 탭영역 40)이 가장 많이 쓰는 모양이다.
struct BookiiBackButton: View {
    enum Icon {
        /// 에셋 ic_back
        case back
        /// 에셋 ic_chevron
        case chevron
        /// SF chevron.left (medium)
        case sfChevronLeft
        /// SF chevron.backward (bold)
        case sfChevronBackward
    }

    var icon: Icon = .back
    /// 에셋은 frame 크기, SF Symbol 은 font 크기(pt)
    var iconSize: CGFloat = 32
    /// nil 이면 에셋 원본색
    var tint: Color? = nil
    var tapSize: CGFloat = 40
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            iconView
                .frame(width: tapSize, height: tapSize)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(A11yLabel.back)
    }

    @ViewBuilder
    private var iconView: some View {
        switch icon {
        case .back:
            BookiiNavAssetIcon(name: "ic_back", size: iconSize, tint: tint)
        case .chevron:
            BookiiNavAssetIcon(name: "ic_chevron", size: iconSize, tint: tint)
        case .sfChevronLeft:
            Image(systemName: "chevron.left")
                .font(.system(size: iconSize, weight: .medium))
                .foregroundColor(tint ?? Color("grey900"))
        case .sfChevronBackward:
            Image(systemName: "chevron.backward")
                .font(.system(size: iconSize, weight: .bold))
                .foregroundColor(tint ?? Color("grey700"))
        }
    }
}

/// 다이얼로그·시트 닫기(X) 버튼. 라벨은 `A11yLabel.close` 로 고정.
/// 기본값(ic_x 20 · grey900 · grey100 원 32)이 가장 많이 쓰는 모양이다.
/// 검색어 지우기·입력 지우기·목록 삭제처럼 닫기가 아닌 X 에는 쓰지 않는다.
struct BookiiCloseButton: View {
    enum Style {
        /// grey100 원(32) 위 ic_x. tint 가 nil 이면 원본색.
        case circle(iconSize: CGFloat = 20, tint: Color? = Color("grey900"))
        /// 배경 없는 ic_x. tint 가 nil 이면 원본색.
        case plain(iconSize: CGFloat, tapSize: CGFloat, tint: Color?)
        /// 배경 없는 SF xmark (기본 글자 크기)
        case sfXmark(tapSize: CGFloat, tint: Color)
    }

    var style: Style = .circle()
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            content
        }
        .buttonStyle(.plain)
        .accessibilityLabel(A11yLabel.close)
    }

    @ViewBuilder
    private var content: some View {
        switch style {
        case let .circle(iconSize, tint):
            BookiiNavAssetIcon(name: "ic_x", size: iconSize, tint: tint)
                .frame(width: 32, height: 32)
                .background(Circle().fill(Color("grey100")))
                .contentShape(Circle())
        case let .plain(iconSize, tapSize, tint):
            BookiiNavAssetIcon(name: "ic_x", size: iconSize, tint: tint)
                .frame(width: tapSize, height: tapSize)
                .contentShape(Rectangle())
        case let .sfXmark(tapSize, tint):
            Image(systemName: "xmark")
                .foregroundColor(tint)
                .frame(width: tapSize, height: tapSize)
                .contentShape(Rectangle())
        }
    }
}

private struct BookiiNavAssetIcon: View {
    let name: String
    let size: CGFloat
    let tint: Color?

    var body: some View {
        if let tint {
            Image(name)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .foregroundColor(tint)
        } else {
            Image(name)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        HStack {
            BookiiBackButton {}
            BookiiBackButton(iconSize: 24) {}
            BookiiBackButton(icon: .chevron, iconSize: 28, tint: Color("grey900")) {}
            BookiiBackButton(icon: .sfChevronLeft, iconSize: 18) {}
            BookiiBackButton(icon: .sfChevronBackward, iconSize: 20, tapSize: 44) {}
        }
        HStack {
            BookiiCloseButton {}
            BookiiCloseButton(style: .circle(iconSize: 16, tint: Color("grey700"))) {}
            BookiiCloseButton(style: .circle(iconSize: 24, tint: nil)) {}
            BookiiCloseButton(style: .plain(iconSize: 24, tapSize: 24, tint: nil)) {}
            BookiiCloseButton(style: .sfXmark(tapSize: 40, tint: Color("grey500"))) {}
        }
    }
    .padding()
}
