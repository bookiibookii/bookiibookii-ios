import Foundation

/// 접근성 라벨 단어장. Android `A11yLabels`(bookiibookii-android ui/a11y/A11yLabels.kt)와 키 이름·문구를 맞춘다.
/// - 누를 수 있는 요소의 라벨은 이 상수를 쓴다. 문자열을 직접 쓰지 않는다.
/// - 없는 라벨은 규칙(동작은 동사 앞, 형식 라벨은 Of, 입력칸은 Input, 상태는 형용사)대로 여기에 추가하고,
///   PR 본문에 "Android 에도 같은 키 필요" 를 적는다.
/// - 선택 상태는 trait(.isSelected 등)로 시스템이 읽게 하고 여기 두지 않는다.
/// - 장식 이미지는 accessibilityHidden 으로 숨긴다.
enum A11yLabel {

    // MARK: - 공통 동작

    static let back = "뒤로가기"
    static let close = "닫기"
    static let search = "검색"
    static let clearSearch = "검색어 지우기"
    static let clearText = "입력 지우기"
    static let moreMenu = "더보기"
    static func moreMenuOf(_ target: String) -> String { "\(target) 더보기" }
    static let share = "공유"
    static let edit = "수정"
    static func editOf(_ target: String) -> String { "\(target) 수정" }
    static let delete = "삭제"
    static func deleteOf(_ target: String) -> String { "\(target) 삭제" }
    static let deleteRule = "규칙 삭제"
    static let add = "추가"
    static let replace = "바꾸기"
    static let hide = "숨기기"
    static let settings = "설정"
    static let send = "보내기"
    static let writeComment = "댓글 쓰기"
    static let reply = "답글 달기"
    static let expand = "펼치기"
    static let collapse = "접기"
    static let previousMonth = "이전 달"
    static let nextMonth = "다음 달"
    static let scrollToTop = "맨 위로"
    static let scrollToBottom = "맨 아래로"
    static let viewDetail = "상세 보기"
    static let reorder = "순서 변경"
    static let moveUp = "위로 이동"
    static let moveDown = "아래로 이동"
    static let refresh = "새로고침"
    static let copyLink = "링크 복사"
    static let saveImage = "이미지 저장"
    static let loading = "불러오는 중"

    // MARK: - 상단바 · 탭 · 로그인 · 약관

    static let profile = "내 프로필"
    static let notification = "알림"
    static let bookmarkList = "북마크 목록"
    static let keywordNotificationSettings = "키워드 알림 설정"
    static let tabExplore = "탐색"
    static let tabTracker = "트래커"
    static let tabLibrary = "서재"
    static let loginKakao = "카카오로 로그인"
    static let loginGoogle = "구글로 로그인"
    static let loginApple = "Apple로 로그인"
    static let openTerms = "서비스 약관 보기"
    static let openPrivacyPolicy = "개인정보 처리방침 보기"
    static let appName = "부키부키"

    // MARK: - 기능별 동작

    static let bookmark = "북마크"
    static let unbookmark = "북마크 해제"
    static let viewAsList = "목록형으로 보기"
    static let viewAsAlbum = "앨범형으로 보기"
    static let switchToLightMode = "라이트 모드로 전환"
    static let switchToDarkMode = "다크 모드로 전환"
    static let addReadingCard = "독서카드 추가"
    static let addLifeBook = "인생 책 추가"
    static let addKeyword = "키워드 추가"
    static let changePhoto = "사진 변경"
    static let changeProfilePhoto = "프로필 사진 변경"
    static let selectPhoto = "사진 선택"
    static let selectBirthdate = "생년월일 선택"
    static let selectDeliveryCompany = "택배사 선택"
    static let selectHour = "시 선택"
    static let selectMinute = "분 선택"
    static let searchAddress = "주소 검색"
    static let searchPlace = "장소 검색"
    static let setDefaultAddress = "대표 배송지로 설정"
    static let setDefaultExchangePlace = "대표 희망 교환 장소로 설정"
    static func removeFromListOf(_ target: String) -> String { "\(target) 목록에서 제거" }
    static let shareProfile = "프로필 공유"
    static let shareInstagram = "인스타그램으로 공유"
    static let shareX = "X로 공유"
    static let viewBookshelf = "책장 보기"
    static let representativeBooks = "나를 대표하는 책"
    static let viewReceivedReviews = "받은 후기 전체 보기"
    static let viewWrittenReviews = "작성한 후기 전체 보기"
    static func viewMapOf(_ place: String) -> String { "\(place) 지도에서 보기" }
    static let message = "메시지"
    static let layoutOverlay = "글 겹쳐 보기"
    static let layoutSplit = "글 나눠 보기"
    static let themeLight = "밝은 테마"
    static let themeDark = "진한 테마"
    static func cardStyleOf(_ number: Int) -> String { "카드 디자인 \(number)" }
    static let reactionEmpathy = "공감해요"
    static let reactionLike = "좋아요"
    static let reactionFun = "웃겨요"
    static let reactionSad = "슬퍼요"
    static let reactionAngry = "화나요"
    static let partnerGood = "좋았어요"
    static let partnerBad = "별로였어요"
    static let rating = "별점"
    static let privateComment = "비공개 댓글"
    static let pushNotification = "푸시 알림"
    static let pickerYear = "연도"
    static let pickerMonth = "월"
    static let pickerDay = "일"

    // MARK: - 상태 문구 (accessibilityValue, 시스템에 없는 상태만)

    static let bookmarked = "북마크됨"
    static let unread = "읽지 않음"
    static let hasNewNotification = "새 알림 있음"
    static let required = "필수"
    static let today = "오늘"
    static let disabled = "사용 중지됨"
    static let newPost = "새 글"
    static let expanded = "펼쳐짐"
    static let collapsed = "접힘"
    static let refreshing = "새로고침 중"
    static let originalEndDate = "기존 종료일"

    // MARK: - 형식 라벨

    static func userProfileOf(_ nickname: String) -> String { "\(nickname)님 프로필" }
    /// 형식 라벨에 들어가는 본인 이름
    static let me = "나"
    /// 형식 라벨에 들어가는 다른 사람 이름. 본인이면 `me` 를 쓴다.
    static func personOf(_ nickname: String) -> String { "\(nickname)님" }
    static func acceptRequestOf(_ nickname: String) -> String { "\(nickname)님 요청 수락" }
    static func rejectRequestOf(_ nickname: String) -> String { "\(nickname)님 요청 거절" }
    static func searchGroupByBookOf(_ book: String) -> String { "\(book) 그룹 찾기" }
    static func stepProgressOf(_ current: Int, _ total: Int) -> String { "\(total)단계 중 \(current)단계" }
    static func characterCountOf(_ current: Int, _ max: Int) -> String { "\(max)자 중 \(current)자" }
    /// 0.5 단위 점수. 3.0 → "별점 3점", 3.5 → "별점 3.5점"
    static func ratingOf(_ score: Double) -> String { "별점 \(scoreText(score))점" }
    /// 별점 입력의 별 하나. 묶음 요소 안에 있어 VoiceOver 는 따로 읽지 않는다.
    static func rateStarOf(_ position: Int) -> String { "\(position)번째 별" }
    static func dateOf(month: Int, day: Int) -> String { "\(month)월 \(day)일" }
    static func hourOf(_ hour: Int) -> String { "\(hour)시" }
    static func minuteOf(_ minute: Int) -> String { "\(minute)분" }
    static func dDayOf(_ days: Int) -> String { "\(days)일 남음" }
    static let dDayToday = "오늘 마감"
    static func readingPeriodOf(_ days: Int) -> String { "\(days)일" }
    static func countOf(_ name: String, _ count: Int) -> String { "\(name) \(count)개" }
    static func stepPositionOf(_ current: Int, _ total: Int, _ name: String) -> String { "\(total)단계 중 \(current)단계, \(name)" }
    static func pagePositionOf(_ current: Int, _ total: Int) -> String { "\(total)장 중 \(current)번째" }
    static func memberCountOf(_ current: Int, _ total: Int) -> String { "\(total)명 중 \(current)명" }
    static func bookDetailOf(_ title: String) -> String { "\(title) 상세" }
    static func readingCardOf(_ nickname: String) -> String { "\(nickname)님의 독서카드" }
    static func groupCardOf(_ group: String, _ book: String, _ days: Int) -> String { "\(group), 책 \(book), 예상 독서 기간 \(days)일" }
    static func readingProgressOf(_ person: String, _ book: String, _ progress: String) -> String { "\(person), \(book), 진행률 \(progress)" }
    static func trackerDetailOf(_ name: String) -> String { "\(name) 교환 현황" }
    static func keywordCountOf(_ current: Int, _ max: Int) -> String { "키워드 \(max)개 중 \(current)개" }
    static func bookCountOf(_ current: Int, _ total: Int) -> String { "\(total)권 중 \(current)권" }
    static func bookTotalOf(_ count: Int) -> String { "\(count)권" }
    /// 진행률을 보여 주지 않는 단계의 프로필 열
    static func readingBookOf(_ person: String, _ book: String) -> String { "\(person), \(book)" }
    /// 1초마다 바뀌는 카운트다운을 초 없이 읽는다. "1시간 5분" / "5분"
    static func remainingTimeOf(hours: Int, minutes: Int) -> String { "\(hours)시간 \(minutes)분" }
    static func remainingMinutesOf(_ minutes: Int) -> String { "\(minutes)분" }

    // MARK: - 단계 이름 (stepPositionOf 의 name)

    static let stepMeetingTime = "약속 일시"
    static let stepMeetingPlace = "약속 장소"
    static let stepMeetingConfirm = "약속 확인"

    // MARK: - 입력칸 이름 (명사만, "입력" 을 붙이지 않는다)

    static let nicknameInput = "닉네임"
    static let introductionInput = "한 줄 소개"
    static let birthdateInput = "생년월일"
    static let bookSearchInput = "책 검색"
    static let commentInput = "댓글"
    static let messageInput = "메시지"
    static let quoteInput = "인용구"
    static let memoInput = "메모"
    static let reviewInput = "감상평"
    static let partnerReviewInput = "파트너 후기"
    static let readPageInput = "읽은 페이지"
    static let addressDetailInput = "상세 주소"
    static let trackingNumberInput = "운송장 번호"
    static let withdrawReasonInput = "탈퇴 사유"
    static let applyMessageInput = "신청 한 마디"
    static let groupIntroductionInput = "그룹 소개"
    static let inquiryTitleInput = "문의 제목"
    static let inquiryContentInput = "문의 내용"
    static let pageInput = "페이지"
    static let groupNameInput = "그룹명"
    static let groupRuleInput = "그룹 규칙"
    static let placeSearchInput = "장소 검색"
    static let phoneNumberInput = "전화번호"
    static let groupSearchInput = "그룹 검색"
    static let keywordInput = "알림 받을 키워드"
    static let receiverNameInput = "수령인"
    static let placeNameInput = "별명"
    static let placeDetailInput = "상세 안내"

    private static func scoreText(_ score: Double) -> String {
        score.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(score)) : String(format: "%.1f", score)
    }
}
