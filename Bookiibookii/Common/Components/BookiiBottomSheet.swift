import SwiftUI

// MARK: - 화면 하단에 붙는 커스텀 바텀시트

/// 화면 좌우·하단에 딱 붙는 바텀시트 (피그마 공통 바텀시트 레이아웃).
/// 시스템 `.sheet`는 OS 버전에 따라 부분 높이에서 좌우·하단이 떠 있는 카드 형태로 그려져
/// 피그마와 달라지므로, 메뉴형 시트는 이 오버레이를 사용한다.
/// 높이는 콘텐츠 크기에 맞춰 가변.
private struct BookiiBottomSheetModifier<SheetContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let sheetContent: () -> SheetContent

    func body(content: Content) -> some View {
        content
            .overlay {
                ZStack(alignment: .bottom) {
                    if isPresented {
                        Color.black.opacity(0.4)
                            .ignoresSafeArea()
                            .onTapGesture { isPresented = false }
                            .transition(.opacity)

                        sheetContent()
                            .frame(maxWidth: .infinity)
                            .background(
                                UnevenRoundedRectangle(topLeadingRadius: 20, topTrailingRadius: 20)
                                    .fill(Color("white"))
                                    .ignoresSafeArea(edges: .bottom)
                            )
                            .transition(.move(edge: .bottom))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .animation(.easeInOut(duration: 0.25), value: isPresented)
            }
    }
}

extension View {
    /// 화면 하단에 붙는 콘텐츠 높이 바텀시트. 딤 영역을 탭하면 닫힌다.
    func bookiiBottomSheet<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(BookiiBottomSheetModifier(isPresented: isPresented, sheetContent: content))
    }
}

// MARK: - 시스템 시트 높이를 콘텐츠에 맞춤

/// 시스템 `.sheet` 안의 콘텐츠 높이를 측정해 detent를 그 높이로 맞춘다.
/// 콘텐츠가 화면보다 길면 `.large`까지만 커진다.
private struct FitContentDetentModifier: ViewModifier {
    @State private var contentHeight: CGFloat = 0

    func body(content: Content) -> some View {
        // 콘텐츠를 이상적 높이(내부 ScrollView 포함 전체 펼침)로 측정하고,
        // 화면보다 길어지는 경우에만 바깥 스크롤로 넘친 부분을 볼 수 있게 한다.
        ScrollView(showsIndicators: false) {
            content
                .fixedSize(horizontal: false, vertical: true)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents(contentHeight > 0 ? [.height(contentHeight)] : [.medium])
    }
}

extension View {
    /// 시트 높이를 콘텐츠 높이에 맞춘다 (`.presentationDetents` 대신 사용).
    func presentationFitContentHeight() -> some View {
        modifier(FitContentDetentModifier())
    }
}
