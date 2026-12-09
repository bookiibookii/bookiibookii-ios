import Foundation

/// 안드로이드 MainActivity.dispatchNotificationRedirect 대응.
@MainActor
enum NotificationRedirectDispatcher {
    /// - Parameter fromNotificationList: 앱 안 알림 목록(HOM-02-01)에서 눌렀는지 여부.
    ///   true면 상세 화면을 현재 스택(알림 목록) 위에 쌓아, 뒤로가기 시 알림 목록으로 돌아오게 한다.
    ///   false(푸시 알림 탭)면 기존처럼 해당 탭 루트로 정리한 뒤 이동한다.
    static func dispatch(
        _ redirect: NotificationRedirect,
        router: NavigationRouter,
        fromNotificationList: Bool = false
    ) {
        /// 상세 화면 진입: 알림 목록에서 왔으면 그대로 쌓고, 푸시면 탭 루트로 정리 후 쌓는다.
        func open(_ destination: NavigationDestination, tab: BookiiTabCase? = nil) {
            if !fromNotificationList {
                if let tab { router.selectedTab = tab }
                router.popToRoot()
            }
            router.push(to: destination)
        }

        switch redirect.redirectType {
        case "EXPLORE_HOME":
            router.selectedTab = .home
            router.popToRoot()

        case "TRACKER_HOME":
            router.selectedTab = .tracker
            router.popToRoot()

        case "APPLICATION_MANAGEMENT":
            guard let groupId = redirect.groupId else { return }
            open(.groupDetail(groupId: groupId, openApplicants: true))

        case "GROUP_DETAIL":
            guard let groupId = redirect.groupId else { return }
            open(.groupDetail(groupId: groupId, openApplicants: false))

        case "TRACKER_DETAIL":
            guard let groupId = redirect.groupId else { return }
            open(.trackerDetail(groupId: groupId), tab: .tracker)

        case "TRACKER_COMMENT":
            guard let groupId = redirect.groupId else { return }
            open(.trackerComment(groupId: groupId, title: redirect.title ?? ""), tab: .tracker)

        case "BOOK_CARD_DETAIL":
            guard let cardId = redirect.cardId else { return }
            open(.libraryCardDetailById(cardId: cardId), tab: .library)

        case "NOTICE_DETAIL":
            // 안드로이드도 미구현. 공지 목록으로 안내.
            open(.notice)

        default:
            break
        }
    }
}
