# 6-22 (TwoHours)

개인 일정 관리 iOS 앱. 하루를 6시부터 22시까지 2시간 블록 8개로 나눠서(06–08 … 20–22) 블록마다 한 줄씩 적는다.
앱 이름 "6-22"는 사용 시간대이자 사용자 생일(6월 22일).

## 사용자
- 한국어/영어 섞어서 대화. Swift는 거의 처음이라 Xcode 조작은 단계별로 안내.
- 빠르게 만들어서 실제로 쓰면서 발전시키는 스타일. 애플 유료 개발자 계정 있음.

## 구조
- SwiftUI + SwiftData, iOS 17+, synchronized folder 프로젝트 (`TwoHours/` 안에 파일 추가하면 자동 포함)
- `Models/BlockEntry.swift`: id = "yyyy-MM-dd#시작시간"
- `Models/TimeSlots.swift`: 블록 시간, 현재 블록 계산
- `Data/ScheduleRepository.swift`: 저장 인터페이스 + SwiftData 구현. 나중에 AWS 구현으로 교체 예정
- `Data/ScheduleStore.swift`: @Observable 화면 상태, 입력 즉시 저장. 옆 페이지도 그려지니까 `titlesByDay`로 여러 날짜를 캐시
- `Views/DayView.swift`, `Views/BlockRow.swift`: 아이콘처럼 둥근 막대 8개를 간격 두고 쌓음 (ScrollView, 배경 미색). 막대 높이는 화면 높이에 맞춰 자동(키보드 올라올 땐 고정). 지나간 블록은 하늘색 그라데이션(이 칸 색→다음 칸 색)으로 채움 (지난 날은 전부), 현재 블록은 흰 배경 + 강조색 테두리. 날짜 이동은 iOS 기본 가로 페이징 스크롤(`LazyHStack` + `.scrollTargetBehavior(.paging)` + `scrollPosition(id:)`, 페이지 id = 앱 켠 날 기준 일수 offset). 직접 만든 transition/offset 모션은 끊겨서 버림. 포커스 id는 "dayKey#시작시간"
- `Views/SkyPalette.swift`: 블록별 하늘색 + 글자색. 아이콘 색(`tools/make_icon.swift`)과 같이 맞춰야 함
- 앱 아이콘: 8줄 블록, 위→아래 실제 하늘색(새벽 옅은 하늘 → 한낮 파랑 → 라벤더/보라 → 밤 남색), 배경 #F7F4EE. `tools/make_icon.swift`로 생성. 색 바꾸면 다시 실행:
  `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift tools/make_icon.swift TwoHours/Assets.xcassets/AppIcon.appiconset/AppIcon.png`

## 빌드 (로컬 Mac)
- 프로젝트 위치: `~/TwoHours` (`~/Downloads/TwoHours`는 빈 껍데기라 무시)
- Mac의 Xcode는 27.2. `xcode-select`가 Command Line Tools를 가리키고 있으면 `DEVELOPER_DIR`을 붙여서 실행한다.
- **기준 기기는 사용자 폰인 iPhone 12 mini (375×812pt).** 레이아웃은 이 화면에 8칸이 스크롤 없이 맞아야 한다.
- 시뮬레이터 이름이 OS 버전별로 겹치니까 device id로 지정한다. 아래 id는 직접 만든 iPhone 12 mini 시뮬레이터 (iOS 26.3).

```
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild -project TwoHours.xcodeproj -scheme TwoHours -destination 'id=6AE1C12C-3878-4B87-BAFD-510CE24E4733' build
```

- 실제 폰 설치 (USB 연결된 iPhone 12 mini): `-destination 'id=00008101-001168290E45001E' -allowProvisioningUpdates`로 빌드한 뒤 `xcrun devicectl device install app --device 00008101-001168290E45001E <...>/Debug-iphoneos/TwoHours.app`

## 앞으로 할 것 (사용자와 논의한 후보)
- 홈 화면 위젯: 2시간마다 바뀜 (지나간 블록 색 채우기 또는 해→달). 앱 아이콘은 iOS에서 자동 변경 불가라 위젯으로 대신.
- AWS 백업/동기화 (Amplify: Cognito + DynamoDB), 알림, 반복 일정, 완료 체크/회고
