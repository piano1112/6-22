import { defineAuth, secret } from '@aws-amplify/backend';

/**
 * 로그인: Apple로 로그인 (Cognito 호스티드 UI를 거쳐요).
 * - email 은 Cognito가 사용자 풀을 만들 때 필요해서 켜 두지만, 앱 화면에는 Apple 버튼만 있어요.
 * - SIWA_* 값은 `npx ampx sandbox secret set <이름>` 으로 등록해요 (코드/깃허브에 안 올라가요).
 * - Apple 개발자 사이트 Services ID 의 Return URL:
 *   https://six22-planner.auth.ap-northeast-2.amazoncognito.com/oauth2/idpresponse
 */
export const auth = defineAuth({
  loginWith: {
    email: true,
    externalProviders: {
      signInWithApple: {
        clientId: secret('SIWA_CLIENT_ID'),   // Services ID (예: com.twohours.planner.signin)
        keyId: secret('SIWA_KEY_ID'),         // Sign in with Apple 키의 Key ID
        privateKey: secret('SIWA_PRIVATE_KEY'), // .p8 파일 내용
        teamId: secret('SIWA_TEAM_ID'),       // 애플 개발자 Team ID
        scopes: ['email'],
      },
      // 로그인 도메인(six22-planner)은 backend.ts 에서 고정해요.
      callbackUrls: ['six22://auth/'],
      logoutUrls: ['six22://signout/'],
    },
  },
});
