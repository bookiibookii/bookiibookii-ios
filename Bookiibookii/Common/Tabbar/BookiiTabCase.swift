import SwiftUI

/// 메인 탭 식별자 (안드로이드 하단 네비 3탭: 탐색/트래커/서재)
enum BookiiTabCase: Int, CaseIterable {
    case home      // 라벨 "탐색"
    case tracker
    case library

    var title: String {
        switch self {
        case .home: return "탐색"
        case .tracker: return "트래커"
        case .library: return "서재"
        }
    }

    var a11yLabel: String {
        switch self {
        case .home: return A11yLabel.tabExplore
        case .tracker: return A11yLabel.tabTracker
        case .library: return A11yLabel.tabLibrary
        }
    }

    var iconName: String {
        switch self {
        case .home: return "ic_group_32"
        case .tracker: return "ic_tracker_32"
        case .library: return "ic_book_32"
        }
    }

    @MainActor
    @ViewBuilder
    func contentView(container: DIContainer) -> some View {
        switch self {
        case .home:
            HomeView(
                groupService: container.api.group,
                notificationService: container.api.notification,
                userService: container.api.user,
                onNavigateToGroup: { container.navigationRouter.push(to: .group) },
                onCreateGroupTap: { container.navigationRouter.push(to: .groupEditor(groupId: nil)) }
            )
        case .tracker:
            TrackerMainRoute(
                viewModel: TrackerMainViewModel(
                    trackerService: container.api.tracker,
                    notificationService: container.api.notification,
                    locationService: container.api.location
                ),
                onProfileTap: { container.navigationRouter.push(to: .myPage) },
                onNotificationTap: { container.navigationRouter.push(to: .notification) },
                onCreateGroupTap: { container.navigationRouter.push(to: .groupEditor(groupId: nil)) },
                onCardTap: { groupId in container.navigationRouter.push(to: .trackerDetail(groupId: groupId)) },
                onNavigateBookReview: { groupId, isEdit in container.navigationRouter.push(to: .trackerBookReview(groupId: groupId, isEdit: isEdit)) },
                onNavigatePartnerReview: { groupId in container.navigationRouter.push(to: .trackerPartnerReview(groupId: groupId)) }
            )
        case .library:
            LibraryView(libraryService: container.api.library)
        }
    }
}
