import SwiftUI

// 그룹 참여 신청 다이얼로그. 안드 ui/joinrequest/GroupApplyDialog.kt 대응.
// 활성화: 책 선택(bookSelected) && applyMsg 비어있지 않음 → canSubmit
struct GroupApplyDialog: View {
    @Binding var query: String
    let results: [BookItem]
    let bookSelected: Bool
    @Binding var applyMsg: String
    let loading: Bool
    let submitting: Bool
    let searchError: String?
    var noResult: Bool = false
    let canSubmit: Bool
    let onSearch: () -> Void
    let onClear: () -> Void
    let onSelect: (BookItem) -> Void
    let onSubmit: () -> Void
    let onDismiss: () -> Void

    private let applyMsgMax = 50

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            header
                .disabled(submitting)
            bookSearchField
                .disabled(submitting)
            applyMessageField
                .disabled(submitting)
            footerButton
        }
        .padding(20)
        .background(Color("white"))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .a11yModal { if !submitting { onDismiss() } }
    }

    // MARK: - 헤더

    private var header: some View {
        HStack(alignment: .center) {
            Text("그룹 참여 신청")
                .pretendardText(size: 24, weight: .bold)
                .foregroundColor(Color("grey900"))
                .a11yHeader()
            Spacer()
            BookiiCloseButton(action: onDismiss)
        }
    }

    // MARK: - 책 검색 입력 + 결과 드롭다운

    private var bookSearchField: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Button(action: onSearch) {
                    Image("ic_search")
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 24, height: 24)
                        .foregroundColor(Color("grey500"))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(A11yLabel.search)

                TextField("", text: $query, prompt: Text("어떤 책을 읽어볼까요?").foregroundColor(Color("grey500")))
                    .pretendardText(size: 16)
                    .foregroundColor(Color("grey900"))
                    .tint(Color("main200"))
                    .disabled(bookSelected)
                    // 책 선택 후에는 텍스트 필드 탭-편집을 완전히 차단(X로만 초기화)
                    .allowsHitTesting(!bookSelected)
                    .submitLabel(.search)
                    .onSubmit(onSearch)
                    .accessibilityLabel(A11yLabel.bookSearchInput)

                Button(action: onClear) {
                    Image("ic_x")
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: 20, height: 20)
                        .foregroundColor(Color("black"))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(A11yLabel.clearSearch)
            }
            .padding(.horizontal, 12)
            .frame(height: 48)
            .background(RoundedRectangle(cornerRadius: 20).fill(Color("white")))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color("grey200"), lineWidth: 1))

            if loading {
                ProgressView().accessibilityLabel(A11yLabel.loading).padding(.top, 8)
            } else if let searchError {
                Text(searchError)
                    .pretendardText(size: 14)
                    .foregroundColor(Color("pointRed"))
                Button("다시 검색", action: onSearch)
                    .pretendardText(size: 14)
                    .foregroundColor(Color("main200"))
            } else if noResult, results.isEmpty, !bookSelected {
                Text("검색 결과가 없어요. 제목을 다시 확인해 주세요")
                    .pretendardText(size: 14)
                    .foregroundColor(Color("grey600"))
                    .padding(.top, 8)
            } else if !results.isEmpty {
                BookSearchResultDropdown(books: results, onSelect: onSelect)
                    .padding(.top, 8)
            }
        }
    }

    // MARK: - 신청 한 마디

    private var applyMessageField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("신청 한 마디")
                .pretendardText(size: 16, weight: .medium)
                .foregroundColor(Color("grey900"))

            VStack(spacing: 0) {
                ZStack(alignment: .topLeading) {
                    if applyMsg.isEmpty {
                        Text("한 마디를 입력해주세요")
                            .pretendardText(size: 16, weight: .medium)
                            .foregroundColor(Color("grey300"))
                            .padding(.top, 8)
                            .allowsHitTesting(false)
                            .a11yDecorative()
                    }
                    TextEditor(text: $applyMsg)
                        .pretendardText(size: 16, weight: .medium)
                        .foregroundColor(Color("grey900"))
                        .scrollContentBackground(.hidden)
                        .accessibilityLabel(A11yLabel.applyMessageInput)
                        .onChange(of: applyMsg) { value in
                            if value.count > applyMsgMax {
                                applyMsg = String(value.prefix(applyMsgMax))
                            }
                        }
                }
                .frame(maxHeight: .infinity)

                Text("\(applyMsg.count)/\(applyMsgMax)")
                    .pretendardText(size: 16, weight: .medium)
                    .foregroundColor(Color("grey300"))
                    .accessibilityLabel(A11yLabel.characterCountOf(applyMsg.count, applyMsgMax))
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(.leading, 16)
            .padding(.trailing, 12)
            .padding(.top, 12)
            .padding(.bottom, 12)
            .frame(height: 100)
            .background(Color("white"))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color("grey200"), lineWidth: 1))
        }
    }

    // MARK: - 풋터 버튼

    private var footerButton: some View {
        Button(action: onSubmit) {
            ZStack {
                if submitting {
                    ProgressView().tint(Color("white"))
                } else {
                    Text("완료")
                        .pretendardText(size: 15)
                        .foregroundColor(canSubmit ? Color("white") : Color("grey500"))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(canSubmit || submitting ? Color("main200") : Color("grey200"))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .disabled(!canSubmit || loading || submitting)
    }
}

// 도서 검색 결과 드롭다운 (안드 BookSearchDropdown 대응)
private struct BookSearchResultDropdown: View {
    let books: [BookItem]
    let onSelect: (BookItem) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                ForEach(books) { book in
                    BookSearchResultRow(book: book, onTap: { onSelect(book) })
                }
            }
            .padding(8)
        }
        .frame(maxHeight: 240)
        .background(Color("white"))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color("grey200"), lineWidth: 1))
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// 안드 BookSearchDropdown.BookCard 대응
private struct BookSearchResultRow: View {
    let book: BookItem
    let onTap: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            BookCover(imageUrl: book.image)
                .frame(width: 48, height: 60)

            VStack(alignment: .leading, spacing: 2) {
                Text(book.title.stripBookSubtitle())
                    .pretendardText(size: 16, weight: .medium)
                    .foregroundColor(Color("grey800"))
                    .lineLimit(1)
                    .truncationMode(.tail)
                Text("\(book.author) (\(book.categoryLabel))")
                    .pretendardText(size: 14)
                    .foregroundColor(Color("grey600"))
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .a11yButton(action: onTap)
    }
}
