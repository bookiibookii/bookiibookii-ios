import Foundation

enum TrackerStepStatus: Equatable {
    case completed
    case inProgress(chipText: String)
    /// 진행 중 단계 바로 다음 단계. 사용자가 다음에 할 일을 미리 알 수 있도록 노출한다.
    case upcoming
}

struct TrackerStep: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let status: TrackerStepStatus
}
