import SwiftUI

struct WithdrawPopupView: View {
    let onCancel: () -> Void
    let onConfirm: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .center) {
                Text("회원 탈퇴")
                    .pretendardText(size: 20, weight: .semibold)
                    .foregroundColor(Color("grey900"))
                    .a11yHeader()

                Spacer()

                BookiiCloseButton(action: onCancel)
            }

            Text("회원 탈퇴 시 부키부키에 저장된 모든 정보가 삭제되며, 되돌릴 수 없습니다. 그래도 탈퇴하시겠습니까?")
                .pretendardText(size: 16, weight: .regular)
                .foregroundColor(Color("grey700"))

            HStack(spacing: 12) {
                BottomSheetTwoBtnShort(text: "취소", style: .white, action: onCancel)
                BottomSheetTwoBtnShort(text: "회원탈퇴", style: .red, action: onConfirm)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color("white"))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: -3)
        .a11yModal(onDismiss: onCancel)
    }
}

#Preview {
    ZStack {
        Color.black.opacity(0.45).ignoresSafeArea()
        WithdrawPopupView(onCancel: {}, onConfirm: {})
            .padding(.horizontal, 20)
    }
}
