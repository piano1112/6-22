<p align="center">
  <img src="docs/icon.png" width="128" alt="6-22 앱 아이콘">
</p>

<h1 align="center">6-22</h1>

<p align="center">6시부터 22시까지, 하루를 2시간 블록 8개로 나눠서 한 줄씩 적는 iOS 일정 앱</p>

<p align="center">
  <img src="docs/screenshots/today.png" width="240" alt="오늘 화면">
  &nbsp;
  <img src="docs/screenshots/past-day.png" width="240" alt="지난 날 화면">
  &nbsp;
  <img src="docs/screenshots/signin.png" width="240" alt="로그인 화면">
</p>

## 소개

하루를 `06–08`, `08–10`, … `20–22` 여덟 칸으로 나누고, 칸마다 무엇을 할지 한 줄씩 적어요.
앱 이름 **6-22**는 앱을 쓰는 시간대(6시~22시)이자 만든 사람의 생일(6월 22일)이에요.

- **지나간 시간은 하늘색으로 채워져요.** 새벽의 옅은 하늘 → 한낮의 파랑 → 해질녘 보라 → 밤의 남색. 칸마다 다음 칸 색으로 이어지는 그라데이션이라, 하루가 끝나면 하늘 하나가 완성돼요.
- **지금 시간 칸**은 테두리로 강조돼요.
- **좌우로 넘기면** 어제/내일로 이동해요. 날짜를 누르면 오늘로 돌아와요.
- **적는 즉시 저장**돼요. 저장 버튼이 없어요.
- **Apple로 로그인**하면 AWS에 백업되고 다른 기기와 동기화돼요. 인터넷이 없어도 그대로 쓸 수 있어요.

## 기술 스택

| | |
|---|---|
| 앱 | SwiftUI, SwiftData, iOS 17+ |
| 로그인 | Sign in with Apple → Amazon Cognito |
| 동기화 | AWS AppSync (GraphQL) + DynamoDB |
| 백엔드 정의 | AWS Amplify Gen 2 (TypeScript, `amplify/`) |

## 구조

```
TwoHours/
├── TwoHoursApp.swift          앱 시작, Amplify 설정
├── Models/
│   ├── BlockEntry.swift       폰 저장 모델 (SwiftData)
│   └── TimeSlots.swift        블록 시간 계산
├── Data/
│   ├── ScheduleRepository.swift   폰 저장소
│   ├── CloudSync.swift            AWS로 올리기/받기
│   └── ScheduleStore.swift        화면 상태 + 동기화 (칸마다 나중에 고친 쪽이 이김)
├── Views/
│   ├── RootView.swift         로그인 상태 분기
│   ├── SignInView.swift       Apple로 로그인
│   ├── DayView.swift          하루 화면, 좌우 페이지 넘김
│   ├── BlockRow.swift         블록 한 칸
│   └── SkyPalette.swift       시간대별 하늘색
└── AmplifyModels/             스키마에서 생성된 Swift 모델
amplify/                       AWS 백엔드 정의 (인증, 데이터)
tools/make_icon.swift          앱 아이콘 생성 스크립트
```

## 직접 빌드하기

### 필요한 것
- Xcode (iOS 17+ SDK), Node.js
- 애플 개발자 계정 (Sign in with Apple)
- AWS 계정

### 1. AWS 백엔드 배포

```bash
npm install
npx ampx sandbox --once --outputs-out-dir TwoHours --profile <AWS 프로필>
```

배포가 끝나면 `TwoHours/amplify_outputs.json`이 생겨요. 이 파일이 있어야 앱이 AWS에 연결돼요 (git에는 올리지 않아요).

### 2. Sign in with Apple 설정

Apple 개발자 사이트에서:
1. App ID (Sign In with Apple 사용)
2. Services ID — Return URL: `https://<Cognito 도메인>/oauth2/idpresponse`
3. Sign In with Apple 키 (.p8)

그리고 비밀 값을 등록해요:

```bash
npx ampx sandbox secret set SIWA_CLIENT_ID     # Services ID
npx ampx sandbox secret set SIWA_TEAM_ID       # Team ID
npx ampx sandbox secret set SIWA_KEY_ID        # Key ID
# .p8 키는 여러 줄이라 파일에서 바로 넣어요
aws ssm put-parameter --type SecureString --overwrite \
  --name /amplify/<앱>/<sandbox>/SIWA_PRIVATE_KEY --value file://AuthKey_XXXXXXXXXX.p8
```

Cognito 로그인 도메인은 `amplify/backend.ts`에서 고정해요.

### 3. 앱 빌드

Xcode에서 `TwoHours.xcodeproj`를 열고 실행해요. 처음 빌드할 때 Amplify 패키지 플러그인을 신뢰할지 물으면 **Trust & Enable**을 누르세요.

명령줄로 빌드할 때는:

```bash
xcodebuild -project TwoHours.xcodeproj -scheme TwoHours \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -skipPackagePluginValidation -skipMacroValidation build
```

### 앱 아이콘 다시 만들기

`tools/make_icon.swift`의 색을 바꾸고 실행하면 돼요 (`Views/SkyPalette.swift` 색도 같이 맞춰 주세요).

```bash
swift tools/make_icon.swift TwoHours/Assets.xcassets/AppIcon.appiconset/AppIcon.png
```

## 앞으로

- 홈 화면 위젯 (2시간마다 하늘색이 채워지는)
- 블록 시작 알림
- 반복 일정, 완료 체크/회고
