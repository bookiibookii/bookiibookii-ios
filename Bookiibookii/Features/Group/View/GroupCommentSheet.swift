import SwiftUI
import UIKit
import Kingfisher

// "댓글 N" 헤더 — N>0이면 main, else grey500
struct CommentSheetHeader: View {
    let count: Int
    var body: some View {
        HStack(spacing: 8) {
            Text("댓글")
                .pretendardText(size: 20, weight: .semibold)
                .foregroundColor(Color("grey900"))
            Text("\(count)")
                .pretendardText(size: 16)
                .foregroundColor(count > 0 ? Color("main200") : Color("grey500"))
            Spacer()
        }
        .accessibilityElement(children: .combine)
        .a11yHeader()
        .padding(.bottom, 12)
    }
}

// 최상위 댓글 + 답글들 (2단 트리 고정)
struct CommentRow: View {
    let comment: CommentItem
    let currentUserId: Int?
    let onStartReply: (_ parentId: Int, _ nickname: String) -> Void
    let onDelete: (_ commentId: Int) -> Void
    /// nil 이면 프로필을 눌러도 이동하지 않는 화면(트래커). 접근성에서 버튼으로 읽지 않는다.
    let onProfileTap: ((_ nickname: String) -> Void)?
    let openDeleteId: Int?
    let onLongPress: (_ commentId: Int) -> Void
    let onDismissDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CommentItemRow(
                comment: comment,
                isMine: isMine(currentUserId, comment.writer.userId),
                profileSize: 36,
                indentStart: 0,
                isDeleteOpen: openDeleteId == comment.id,
                onTap: { onStartReply(comment.id, comment.writer.name) },
                onProfileTap: onProfileTap.map { tap in { tap(comment.writer.name) } },
                onDelete: { onDelete(comment.id) },
                onLongPress: { onLongPress(comment.id) },
                onDismissDelete: onDismissDelete
            )
            // 팝오버는 행 밖으로 넘치므로, 열린 행을 뒤 형제(답글들) 위로 올린다
            .zIndex(openDeleteId == comment.id ? 1 : 0)
            ForEach(comment.children ?? []) { reply in
                CommentItemRow(
                    comment: reply,
                    isMine: isMine(currentUserId, reply.writer.userId),
                    profileSize: 28,
                    indentStart: 52,
                    isDeleteOpen: openDeleteId == reply.id,
                    // 답글 탭도 부모에 답글 (멘션은 탭한 대상 닉네임)
                    onTap: { onStartReply(comment.id, reply.writer.name) },
                    onProfileTap: onProfileTap.map { tap in { tap(reply.writer.name) } },
                    onDelete: { onDelete(reply.id) },
                    onLongPress: { onLongPress(reply.id) },
                    onDismissDelete: onDismissDelete
                )
                .zIndex(openDeleteId == reply.id ? 1 : 0)
            }
        }
    }

    private func isMine(_ currentUserId: Int?, _ writerId: Int) -> Bool {
        currentUserId != nil && writerId == currentUserId
    }
}

// 댓글 한 줄 — 프로필 + 메타/본문, 본인만 롱프레스 삭제 팝오버
struct CommentItemRow: View {
    let comment: CommentItem
    let isMine: Bool
    let profileSize: CGFloat
    let indentStart: CGFloat
    let isDeleteOpen: Bool
    let onTap: () -> Void
    let onProfileTap: (() -> Void)?
    let onDelete: () -> Void
    let onLongPress: () -> Void
    let onDismissDelete: () -> Void

    // 누르고 있는 동안 grey100 하이라이트 
    @State private var isPressed = false

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: { onProfileTap?() }) {
                ProfilePlaceholder(imageUrl: comment.writer.profileImage, size: profileSize)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(A11yLabel.userProfileOf(comment.writer.name))
            .accessibilityRemoveTraits(onProfileTap == nil ? .isButton : [])
            .accessibilityAddTraits(onProfileTap == nil ? .isImage : [])

            CommentMetaAndBody(
                nickname: comment.writer.name,
                nicknameColor: comment.writer.role == "HOST" ? Color("main200") : Color("grey900"),
                createdAt: comment.createdAt,
                secret: comment.secret,
                content: comment.content,
                onNicknameTap: onProfileTap,
                onReply: {
                    onDismissDelete()
                    if !isDeleteOpen { onTap() }
                },
                onDelete: isMine ? { onDismissDelete(); onDelete() } : nil
            )
            Spacer(minLength: 0)
        }
        .padding(4)
        .background(isPressed ? Color("grey100") : Color.clear)
        .padding(.leading, indentStart)
        .contentShape(Rectangle())
        .onTapGesture {
            // 팝오버가 열려 있으면 어느 행을 탭하든 먼저 닫는다 (바깥 탭 dismiss)
            onDismissDelete()
            if !isDeleteOpen { onTap() }
        }
        .onLongPressGesture(
            perform: { if isMine { onLongPress() } },
            onPressingChanged: { isPressed = $0 }
        )
        // 팝오버 상단이 행 하단에 붙고, 우측은 행 끝에서 살짝 안쪽
        // (안드는 20pt 안쪽이지만 iOS는 조금 더 오른쪽으로 배치)
        .overlay(alignment: .bottomTrailing) {
            if isDeleteOpen {
                DeletePopover(onDelete: {
                    onDismissDelete()
                    onDelete()
                })
                .alignmentGuide(.bottom) { _ in 0 }
                .offset(x: -8)
            }
        }
        .accessibilityElement(children: .contain)
    }
}

// 닉네임 + 시간 + (secret) 잠금 + 본문
struct CommentMetaAndBody: View {
    let nickname: String
    let nicknameColor: Color
    let createdAt: String
    let secret: Bool
    let content: String
    var onNicknameTap: (() -> Void)?
    // 접근성: 시간·본문을 묶은 요소의 기본 동작(답글)과 삭제 동작
    var onReply: (() -> Void)? = nil
    var onDelete: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                if let onNicknameTap {
                    Button(action: onNicknameTap) {
                        Text(nickname)
                            .pretendardText(size: 14)
                            .foregroundColor(nicknameColor)
                    }
                    .buttonStyle(.plain)
                } else {
                    Text(nickname)
                        .pretendardText(size: 14)
                        .foregroundColor(nicknameColor)
                }
                HStack(spacing: 2) {
                    Text(TimeAgoFormatter.format(createdAt))
                        .pretendardText(size: 12)
                        .foregroundColor(Color("grey500"))
                    if secret {
                        Image("ic_lock")
                            .renderingMode(.template)
                            .resizable()
                            .frame(width: 16, height: 16)
                            .foregroundColor(Color("grey500"))
                    }
                }
                .accessibilityHidden(true)
            }
            Text(content)
                .pretendardText(size: 15)
                .foregroundColor(Color("grey700"))
                .a11yButton(infoLabel, action: onReply)
                .accessibilityActions {
                    if let onReply {
                        Button(A11yLabel.reply, action: onReply)
                    }
                    if let onDelete {
                        Button(A11yLabel.delete, action: onDelete)
                    }
                }
        }
    }

    // 시간 · 비공개 여부 · 본문을 한 번에 읽는다
    private var infoLabel: String {
        [TimeAgoFormatter.format(createdAt), secret ? A11yLabel.privateComment : nil, content]
            .compactMap { $0 }
            .joined(separator: ", ")
    }
}

// 입력 필드 좌측 잠금 칩 — secret 토글
struct CommentLockChip: View {
    let active: Bool
    let onClick: () -> Void
    var body: some View {
        Button(action: onClick) {
            Image("ic_lock")
                .renderingMode(.template)
                .resizable()
                .frame(width: 24, height: 24)
                .foregroundColor(active ? Color("sub200") : Color("grey500"))
                .frame(width: 40, height: 40)
                .background(RoundedRectangle(cornerRadius: 16).fill(active ? Color("sub100") : Color("grey200")))
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(A11yLabel.privateComment, isOn: Binding(get: { active }, set: { _ in onClick() }))
        }
    }
}

// 입력 필드 우측 업로드 칩 — 제출 가능 시 main
struct CommentUploadChip: View {
    let enabled: Bool
    let onClick: () -> Void
    var body: some View {
        Button(action: onClick) {
            Image("ic_up")
                .renderingMode(.template)
                .resizable()
                .frame(width: 24, height: 24)
                .foregroundColor(Color("white"))
                .frame(width: 40, height: 40)
                .background(Circle().fill(enabled ? Color("main200") : Color("grey400")))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .accessibilityLabel(A11yLabel.send)
    }
}

// MARK: - 최상위 시트

struct GroupCommentSheet: View {
    @ObservedObject var viewModel: GroupCommentViewModel
    @Binding var peekHeight: CGFloat
    var onProfileTap: ((String) -> Void)?
    var onInputFocus: (() -> Void)?

    @State private var openDeleteId: Int? = nil
    // peek 높이 계산용 측정값
    @State private var headerHeight: CGFloat = 0
    @State private var inputHeight: CGFloat = 0

    var body: some View {
        VStack(spacing: 10) {
            CommentSheetHeader(count: viewModel.state.totalCount)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { headerHeight = $0; recomputePeek() }
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 10) {
                        ForEach(viewModel.state.comments) { comment in
                            CommentRow(
                                comment: comment,
                                currentUserId: viewModel.currentUserId,
                                onStartReply: viewModel.startReply,
                                onDelete: viewModel.delete,
                                onProfileTap: { nickname in onProfileTap?(nickname) },
                                openDeleteId: openDeleteId,
                                onLongPress: { openDeleteId = $0 },
                                onDismissDelete: { openDeleteId = nil }
                            )
                            .id(comment.id)
                            // 삭제 팝오버가 뒤 형제 댓글에 가려지지 않도록 열린 행을 올린다
                            .zIndex(hasOpenPopover(comment) ? 1 : 0)
                        }
                    }
                }
                // 댓글 리스트를 끌어내리면 키보드가 내려감 (Messages 스타일)
                .scrollDismissesKeyboard(.interactively)
                // 답글 진입 시 대상 부모 댓글로 스크롤
                .onChange(of: viewModel.state.replyRequestId) { _, _ in
                    if let target = viewModel.state.replyTargetId {
                        withAnimation { proxy.scrollTo(target, anchor: .center) }
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        // 입력 필드는 안전영역 인셋으로 배치 — 키보드 회피는 SwiftUI가 처리
        .safeAreaInset(edge: .bottom, spacing: 0) {
            CommentInputField(viewModel: viewModel, onInputFocus: onInputFocus)
                .keyboardDismissExcluded()
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 16)
                .background(Color("white"))
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { inputHeight = $0; recomputePeek() }
        }
    }

    // 해당 댓글(또는 그 답글)에 삭제 팝오버가 열려 있는지
    private func hasOpenPopover(_ comment: CommentItem) -> Bool {
        guard let openDeleteId else { return false }
        return comment.id == openDeleteId
            || (comment.children?.contains { $0.id == openDeleteId } ?? false)
    }

    // 헤더+입력창+패딩 = 댓글이 없을 때의 시트 높이.
    // 홈 인디케이터 몫은 safeAreaInset이 입력창 아래로 따로 확보하므로 더하지 않는다
    // (더하면 그만큼이 헤더-입력창 사이 빈 공간으로 남는다).
    private var chromeHeight: CGFloat {
        24 + headerHeight + 10 + inputHeight
    }

    // 진입 시 항상 댓글 0개와 동일한 크기(헤더+입력창)로 고정. 댓글은 시트를 펼쳐서 본다.
    private func recomputePeek() {
        guard headerHeight > 0, inputHeight > 0 else { return }
        let target = chromeHeight
        if abs(peekHeight - target) > 0.5 { peekHeight = target }
    }
}

// 입력 필드 — 멘션 UITextView + 잠금/업로드 칩. peek 모드면 탭 시 expand만.
private struct CommentInputField: View {
    @ObservedObject var viewModel: GroupCommentViewModel
    var onInputFocus: (() -> Void)?

    @State private var contentHeight: CGFloat = 48

    private var effectiveContent: String {
        let draft = viewModel.state.draft
        if let nickname = viewModel.state.mentionNickname {
            return draft
                .replacingOccurrences(of: "@\(nickname) ", with: "", options: [.anchored])
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return draft.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSubmit: Bool {
        !effectiveContent.isEmpty && !viewModel.state.submitting
    }

    var body: some View {
        HStack(spacing: 8) {
            CommentLockChip(active: viewModel.state.draftSecret, onClick: viewModel.toggleSecret)
            CommentInputTextView(
                text: viewModel.state.draft,
                mentionNickname: viewModel.state.mentionNickname,
                focusTrigger: viewModel.state.replyRequestId,
                onChange: viewModel.onDraftChange,
                onSubmit: { if canSubmit { viewModel.submit(); dismissKeyboard() } },
                onFocus: onInputFocus,
                contentHeight: $contentHeight
            )
            .frame(height: max(40, contentHeight))
            CommentUploadChip(enabled: canSubmit, onClick: { if canSubmit { viewModel.submit(); dismissKeyboard() } })
        }
        .padding(4)
        .frame(minHeight: 48)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color("white"))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color("grey300"), lineWidth: 1))
        )
    }

    // 제출 시 키보드 즉시 내림
    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
