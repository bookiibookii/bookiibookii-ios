import SwiftUI

struct LibraryCardListView: View {
    @EnvironmentObject private var container: DIContainer
    @Environment(\.openURL) private var openURL
    @StateObject private var viewModel: LibraryCardListViewModel
    @State private var isAddMenuExpanded = false
    @State private var isBookActionsPresented = false
    @State private var showsDeleteLibraryConfirm = false

    let book: LibraryBook

    init(
        book: LibraryBook,
        libraryService: LibraryService,
        userService: UserService
    ) {
        self.book = book
        _viewModel = StateObject(
            wrappedValue: LibraryCardListViewModel(
                book: book,
                libraryService: libraryService,
                userService: userService
            )
        )
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color("uiBg").ignoresSafeArea()

            VStack(spacing: 0) {
                header

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 16) {
                        groupInfoCard

                        if viewModel.isLoading && viewModel.cards.isEmpty {
                            ProgressView().accessibilityLabel(A11yLabel.loading)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 32)
                        } else if viewModel.cards.isEmpty {
                            emptyCard
                        } else {
                            filterBar

                            if viewModel.sortedCards.isEmpty {
                                filteredEmptyCard
                            } else {
                                cardsGrid
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 220)
                }
                .refreshable {
                    await viewModel.load()
                }
            }

            addCardMenu
                .padding(.trailing, 16)
                .padding(.top, 319)
        }
        .task { await viewModel.load() }
        .onReceive(NotificationCenter.default.publisher(for: .libraryCardEngagementChanged)) { _ in
            Task { await viewModel.load() }
        }
        .sheet(isPresented: $isBookActionsPresented) {
            bookActionsSheet
                .presentationDetents([.height(295)])
                .presentationDragIndicator(.hidden)
                .presentationCornerRadius(20)
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .alert("안내", isPresented: Binding(
            get: { viewModel.toastMessage != nil },
            set: { if !$0 { viewModel.toastMessage = nil } }
        )) {
            Button("확인", role: .cancel) { viewModel.toastMessage = nil }
        } message: {
            Text(viewModel.toastMessage ?? "")
        }
        .alert("서재 삭제", isPresented: $showsDeleteLibraryConfirm) {
            Button("취소", role: .cancel) {}
            Button("삭제", role: .destructive) {
                Task {
                    if await viewModel.deleteLibrary() {
                        container.navigationRouter.pop()
                    }
                }
            }
        } message: {
            Text("이 책을 서재에서 삭제할까요?\n내 서재에서만 보이지 않아요.")
        }
    }

    private var header: some View {
        HStack {
            BookiiBackButton(iconSize: 24) {
                container.navigationRouter.pop()
            }

            Spacer()

            Text(book.title)
                .pretendardText(size: 20, weight: .medium)
                .foregroundColor(Color("grey900"))
                .lineLimit(1)
                .a11yHeader()

            Spacer()

            Button {
                isBookActionsPresented = true
                Task {
                    await viewModel.refreshRepresentativeStatus()
                }
            } label: {
                Image("ic_meetball")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 32, height: 32)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(A11yLabel.moreMenu)
        }
        .padding(.horizontal, 16)
        .frame(height: 68)
        .background(Color("white"))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color("grey200"))
                .frame(height: 1)
        }
    }

    private var groupInfoCard: some View {
        HStack(spacing: 16) {
            BookCoverImage(imageUrl: book.coverImageURL)
                .frame(width: 102, height: 146)
                .background(Color("grey200"))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(book.groupName)
                        .pretendardText(size: 14)
                        .foregroundColor(Color("grey600"))
                        .lineLimit(1)

                    Text(book.title)
                        .pretendardText(size: 15, weight: .semibold)
                        .foregroundColor(Color("grey900"))
                        .lineLimit(1)

                    HStack(spacing: 2) {
                        Text(book.author ?? "-")
                        if let genre = book.genre, !genre.isEmpty {
                            Text("(\(genre))")
                        }
                    }
                    .pretendardText(size: 14)
                    .foregroundColor(Color("grey900"))
                    .lineLimit(1)

                    BookStarRatingView(rating: viewModel.refreshedBookRating ?? book.rating ?? 0, starSize: 20)
                }

                Spacer()

                Text("\(formatDate(book.startDate))~ \(formatDate(book.endDate))")
                    .pretendardText(size: 14)
                    .foregroundColor(Color("grey500"))
                    .lineLimit(1)
            }
            .frame(height: 146)

            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .frame(height: 178)
        .background(Color("white"))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var filterBar: some View {
        HStack {
            Button {
                viewModel.showOnlyMine.toggle()
            } label: {
                HStack(spacing: 8) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 5)
                            .fill(viewModel.showOnlyMine ? Color("sub200") : Color("white"))
                        RoundedRectangle(cornerRadius: 5)
                            .stroke(
                                viewModel.showOnlyMine ? Color("sub200") : Color("grey300"),
                                lineWidth: 1
                            )

                        if viewModel.showOnlyMine {
                            Image("ic_check")
                                .renderingMode(.template)
                                .resizable()
                                .foregroundColor(Color("white"))
                                .frame(width: 16, height: 16)
                                .a11yDecorative()
                        }
                    }
                    .frame(width: 20, height: 20)

                    Text("내 독서카드만 보기")
                        .pretendardText(size: 14, weight: .medium)
                        .foregroundColor(Color("grey500"))
                }
            }
            .buttonStyle(.plain)
            .a11ySelected(viewModel.showOnlyMine)

            Spacer()

            HStack(spacing: 4) {
                sortButton(title: "최신순", type: .latest)
                Text("|")
                    .foregroundColor(Color("grey500"))
                    .a11yDecorative()
                sortButton(title: "페이지순", type: .page)
            }
            .pretendardText(size: 14)
        }
        .frame(height: 20)
    }

    private var cardsGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 16),
                GridItem(.flexible(), spacing: 16)
            ],
            spacing: 16
        ) {
            ForEach(viewModel.sortedCards) { card in
                LibraryReadingCardItem(
                    card: card,
                    onToggleBookmark: {
                        Task { await viewModel.toggleBookmark(cardId: card.id) }
                    },
                    onToggleReaction: { reaction in
                        Task {
                            await viewModel.toggleReaction(
                                cardId: card.id,
                                reaction: reaction
                            )
                        }
                    },
                    onTap: {
                        let cards = viewModel.sortedCards
                        guard let index = cards.firstIndex(where: { $0.id == card.id }) else { return }
                        let sortLabel = viewModel.sortType == .latest ? "최신순" : "페이지순"
                        container.navigationRouter.push(
                            to: .libraryCardDetail(
                                cards: cards,
                                initialIndex: index,
                                sortLabel: sortLabel,
                                showsMoreActions: true
                            )
                        )
                    }
                )
            }
        }
    }

    private var emptyCard: some View {
        LibraryCardEmptyMessage(
            text: "아직 독서카드가 없어요.\n기록하고 싶은 페이지를 남겨주세요."
        )
    }

    private var filteredEmptyCard: some View {
        LibraryCardEmptyMessage(text: "내 독서카드가 아직 없어요.")
    }

    private var addCardMenu: some View {
        VStack(alignment: .trailing, spacing: 12) {
            if isAddMenuExpanded {
                addMenuButton(title: "이미지 카드 추가", icon: "ic_image") {
                    isAddMenuExpanded = false
                    navigateToCardAdd(type: .image)
                }

                addMenuButton(title: "인용구 카드 추가", icon: "ic_text") {
                    isAddMenuExpanded = false
                    navigateToCardAdd(type: .text)
                }
            }

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isAddMenuExpanded.toggle()
                }
            } label: {
                Image(isAddMenuExpanded ? "ic_x" : "ic_plus")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(Color("white"))
                    .frame(width: 28, height: 28)
                    .frame(width: 56, height: 56)
                    .background(Color("grey900"))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isAddMenuExpanded ? A11yLabel.close : A11yLabel.addReadingCard)
        }
    }

    private var bookActionsSheet: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 20) {
                Capsule()
                    .fill(Color("grey200"))
                    .frame(width: 44, height: 4)
                    .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 4) {
                    Text(book.title)
                        .pretendardText(size: 20, weight: .semibold)
                        .foregroundColor(Color("grey900"))
                        .lineLimit(1)

                    Text(bookAuthorDescription)
                        .pretendardText(size: 16)
                        .foregroundColor(Color("grey700"))
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 12)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(Color("grey200"))
                        .frame(height: 1)
                }
            }

            VStack(alignment: .leading, spacing: 16) {
                bookActionButton(title: "교환독서 후기 확인") {
                    isBookActionsPresented = false
                    guard book.status == .completed else {
                        viewModel.toastMessage = "그룹이 종료된 상태에서 리뷰 확인 가능합니다."
                        return
                    }
                    container.navigationRouter.push(to: .libraryGroupReviews(book: book))
                }

                Button {
                    isBookActionsPresented = false
                    Task {
                        await viewModel.toggleRepresentative()
                    }
                } label: {
                    HStack {
                        if viewModel.isRepresentativeMutating || viewModel.isRepresentative == nil {
                            ProgressView().accessibilityLabel(A11yLabel.loading)
                                .controlSize(.small)
                        }
                        Text(
                            viewModel.isRepresentative == true
                                ? "대표 도서 등록 해제"
                                : "대표 도서 등록"
                        )
                    }
                    .pretendardText(size: 18)
                    .foregroundColor(
                        viewModel.isRepresentative == true
                            ? Color("pointRed")
                            : Color("grey800")
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isRepresentativeMutating || viewModel.isRepresentative == nil)

                bookActionButton(title: "알라딘으로 이동") {
                    isBookActionsPresented = false
                    openAladinSearch()
                }

                bookActionButton(title: "서재 삭제", color: Color("pointRed")) {
                    isBookActionsPresented = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        showsDeleteLibraryConfirm = true
                    }
                }
                .disabled(viewModel.isDeletingLibrary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color("white"))
    }

    private var bookAuthorDescription: String {
        let author = book.author ?? "-"
        guard let genre = book.genre, !genre.isEmpty else { return author }
        return "\(author) (\(genre))"
    }

    private func addMenuButton(
        title: String,
        icon: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(icon)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(Color("white"))
                    .frame(width: 24, height: 24)
                    .a11yDecorative()
                Text(title)
                    .pretendardText(size: 14, weight: .medium)
            }
            .foregroundColor(Color("white"))
            .padding(.leading, 12)
            .padding(.trailing, 16)
            .frame(height: 48)
            .background(Color("grey900"))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func bookActionButton(
        title: String,
        color: Color = Color("grey800"),
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .pretendardText(size: 18)
                .foregroundColor(color)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
    }

    private func sortButton(
        title: String,
        type: LibraryCardListViewModel.SortType
    ) -> some View {
        Button {
            viewModel.sortType = type
        } label: {
            Text(title)
                .fontWeight(viewModel.sortType == type ? .semibold : .regular)
                .foregroundColor(
                    viewModel.sortType == type ? Color("grey800") : Color("grey500")
                )
        }
        .buttonStyle(.plain)
        .a11ySelected(viewModel.sortType == type)
    }

    private func navigateToCardAdd(type: LibraryCardType) {
        guard let memberBookId = book.userBookId else {
            viewModel.toastMessage = "독서카드를 추가할 수 없습니다."
            return
        }
        container.navigationRouter.push(
            to: .libraryCardAdd(
                userBookId: memberBookId,
                cardType: type,
                bookTitle: book.title,
                totalPages: book.totalPages
            )
        )
    }

    private func dismissBookActions(with message: String) {
        isBookActionsPresented = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            viewModel.toastMessage = message
        }
    }

    private func openAladinSearch() {
        var components = URLComponents(string: "https://www.aladin.co.kr/search/wsearchresult.aspx")
        components?.queryItems = [
            URLQueryItem(name: "SearchWord", value: book.title)
        ]
        if let url = components?.url {
            openURL(url)
        }
    }

    private func formatDate(_ value: String?) -> String {
        guard let value, !value.isEmpty else { return "-" }
        let dateOnly = String(value.prefix { $0 != "T" && $0 != " " })
        return dateOnly.replacingOccurrences(of: "-", with: ". ") + "."
    }
}

private struct LibraryCardEmptyMessage: View {
    let text: String

    var body: some View {
        Text(text)
            .pretendardText(size: 16)
            .foregroundColor(Color("grey600"))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(Color("white"))
            .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

#Preview {
    LibraryCardListView(
        book: LibraryBook(
            id: 1,
            bookId: 1,
            userBookId: 1,
            groupId: 1,
            groupName: "[헤일리와 함께해요]",
            groupType: nil,
            title: "프로젝트 헤일메리",
            author: "앤디 위어",
            genre: "소설",
            totalPages: 400,
            coverImageURL: nil,
            hostNickname: "헤일리",
            startDate: "2025-12-18",
            endDate: "2026-01-12",
            status: .completed,
            rating: 4,
            isCreatedByMe: true,
            isMyOriginalBook: true,
            progressRate: 100,
            completedAtISO: "2026-01-12T00:00:00Z"
        ),
        libraryService: LibraryService(interceptor: AuthInterceptor(authService: AuthService())),
        userService: UserService(interceptor: AuthInterceptor(authService: AuthService()))
    )
    .environmentObject(DIContainer())
}
