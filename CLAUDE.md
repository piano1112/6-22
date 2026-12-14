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
- `Data/ScheduleRepository.swift`: 폰 저장소(SwiftData). 지운 칸은 행을 지우지 않고 title "" + updatedAt 으로 남김 (동기화용 tombstone)
- `Data/CloudSync.swift`: AWS AppSync로 올리기(입력 1초 멈추면)/전체 받기. 클라우드 id = "<Cognito userId>#<dayKey>#<시작시간>"
- `Data/ScheduleStore.swift`: @Observable 화면 상태, 입력 즉시 폰 저장 + 클라우드 예약. 옆 페이지도 그려지니까 `titlesByDay`로 여러 날짜를 캐시. `syncWithCloud()`: 앱 열 때/앞으로 올 때 전체 맞추기, 칸마다 editedAt 늦은 쪽이 이김
- `Views/RootView.swift` / `SignInView.swift`: 로그인 상태 분기, "Apple로 로그인" (Amplify `signInWithWebUI(for: .apple)`, Cognito 호스티드 UI). 로그아웃은 툴바 날짜 길게 누르기
- `AmplifyModels/`: `npx ampx generate graphql-client-code --format modelgen --model-target swift --out TwoHours/AmplifyModels` 로 생성 (스키마 바꾸면 다시)
- `Views/DayView.swift`, `Views/BlockRow.swift`: 아이콘처럼 둥근 막대 8개를 간격 두고 쌓음 (ScrollView, 배경 미색). 막대 높이는 화면 높이에 맞춰 자동(키보드 올라올 땐 고정). 지나간 블록은 하늘색 그라데이션(이 칸 색→다음 칸 색)으로 채움 (지난 날은 전부), 현재 블록은 흰 배경 + 강조색 테두리. 날짜 이동은 iOS 기본 가로 페이징 스크롤(`LazyHStack` + `.scrollTargetBehavior(.paging)` + `scrollPosition(id:)`, 페이지 id = 앱 켠 날 기준 일수 offset). 직접 만든 transition/offset 모션은 끊겨서 버림. 포커스 id는 "dayKey#시작시간"
- `Views/SkyPalette.swift`: 블록별 하늘색 + 글자색. 아이콘 색(`tools/make_icon.swift`)과 같이 맞춰야 함
- 앱 아이콘: 8줄 블록, 위→아래 실제 하늘색(새벽 옅은 하늘 → 한낮 파랑 → 라벤더/보라 → 밤 남색), 배경 #F7F4EE. `tools/make_icon.swift`로 생성. 색 바꾸면 다시 실행:
  `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift tools/make_icon.swift TwoHours/Assets.xcassets/AppIcon.appiconset/AppIcon.png`

## GitHub
- 비공개 레포 `piano1112/6-22` (예전 이름 TwoHours, 이름만 바뀜). README 스크린샷은 `docs/`.

## 빌드 (로컬 Mac)
- 프로젝트 위치: `~/TwoHours` (`~/Downloads/TwoHours`는 빈 껍데기라 무시)
- Mac의 Xcode는 27.2. `xcode-select`가 Command Line Tools를 가리키고 있으면 `DEVELOPER_DIR`을 붙여서 실행한다.
- **기준 기기는 사용자 폰인 iPhone 12 mini (375×812pt).** 레이아웃은 이 화면에 8칸이 스크롤 없이 맞아야 한다.
- 시뮬레이터 이름이 OS 버전별로 겹치니까 device id로 지정한다. 아래 id는 직접 만든 iPhone 12 mini 시뮬레이터 (iOS 26.3).

```
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild -project TwoHours.xcodeproj -scheme TwoHours -destination 'id=6AE1C12C-3878-4B87-BAFD-510CE24E4733' build
```

- 실제 폰 설치 (USB 연결된 iPhone 12 mini): `-destination 'id=00008101-001168290E45001E' -allowProvisioningUpdates`로 빌드한 뒤 `xcrun devicectl device install app --device 00008101-001168290E45001E <...>/Debug-iphoneos/TwoHours.app`

- Amplify Swift 패키지의 빌드 플러그인 때문에 CLI 빌드엔 `-skipPackagePluginValidation -skipMacroValidation` 필요. Xcode 앱에선 처음 한 번 "Trust & Enable".

## TestFlight (Xcode Cloud)
- `main` 푸시 → Xcode Cloud가 Archive → TestFlight 내부 테스트. 워크플로는 Xcode/App Store Connect 쪽에 있고 레포엔 없음.
- `ci_scripts/ci_post_clone.sh`: 플러그인 검증 건너뛰기 + `ci_scripts/amplify_outputs.production.json`을 앱 폴더로 복사. 정식 백엔드 구조가 바뀌면 이 파일을 `ampx generate outputs`로 다시 만들어 커밋.
- 공유 scheme: `TwoHours.xcodeproj/xcshareddata/xcschemes/TwoHours.xcscheme` (Xcode Cloud에 필요). 빌드 번호는 Xcode Cloud가 자동으로 올림.

## AWS (Amplify Gen 2)
- 백엔드 코드: `amplify/` (auth = Cognito + Apple 로그인, data = `CloudBlock` 모델, owner 권한). 서울 리전.
- 환경 2개:
  - 정식(production): Amplify 콘솔이 GitHub `main` 푸시마다 자동 배포 (`amplify.yml`, `ampx pipeline-deploy`). 로그인 도메인 `six22-planner-prod`. 앱용 설정 받기: `npx ampx generate outputs --app-id d3r85fh00gwikg --branch main --out-dir TwoHours --profile six22`. 비밀 값은 `/amplify/shared/d3r85fh00gwikg/SIWA_*` (SSM). **폰 앱은 지금 정식에 붙어 있음.**
  - `six22` 프로필은 이제 루트가 아니라 SSO AdministratorAccess(chehee).
  - 개발용 sandbox: Mac에서 아래 명령으로 직접 배포. 로그인 도메인 `six22-planner`. (도메인 분기는 `amplify/backend.ts`의 `AWS_BRANCH`)
  - 앱은 `TwoHours/amplify_outputs.json`이 가리키는 쪽에 붙어요. 마지막으로 만든 쪽이 이김.
- AWS 프로필: `six22` (`aws login`으로 로그인, 루트 사용자). `ampx`는 `--profile six22`, 배포는 아래처럼 자격 증명을 export 해서:
  `eval "$(aws configure export-credentials --profile six22 --format env)"; export AWS_REGION=ap-northeast-2; npx ampx sandbox --once --outputs-out-dir TwoHours`
- `TwoHours/amplify_outputs.json`은 배포할 때 생성되고 git에는 안 올림 (없으면 앱이 AWS에 연결 못 함).
- Apple 로그인 설정: App ID `com.twohours.planner`(Sign In with Apple), Services ID `com.twohours.planner.signin`, Cognito 도메인 `six22-planner.auth.ap-northeast-2.amazoncognito.com`. 비밀 값 SIWA_CLIENT_ID / SIWA_KEY_ID / SIWA_PRIVATE_KEY / SIWA_TEAM_ID 는 `npx ampx sandbox secret` 에 있음.
  - 여러 줄 .p8 키는 `secret set` 입력창에 붙여넣으면 첫 줄만 들어감 → `aws ssm put-parameter ... --value file://AuthKey_XXX.p8` 로 넣기.
  - 비밀 값 확인은 값을 출력하지 말고 길이/형식만 확인.

## 앞으로 할 것 (사용자와 논의한 후보)
- 홈 화면 위젯: 2시간마다 바뀜 (지나간 블록 색 채우기 또는 해→달). 앱 아이콘은 iOS에서 자동 변경 불가라 위젯으로 대신.
- 알림, 반복 일정, 완료 체크/회고
- AWS: sandbox 말고 정식(production) 배포, 루트 대신 IAM 사용자, 결제 알림
