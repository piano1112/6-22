import { type ClientSchema, a, defineData } from '@aws-amplify/backend';

/**
 * 2시간 블록 하나의 클라우드 사본.
 * - id = "<사용자 id>#<yyyy-MM-dd>#<시작시간>" 을 앱이 직접 정해요 (사용자끼리 안 겹치게).
 * - title 이 빈 문자열이면 "지운 칸" 표시예요. 지운 것도 동기화돼야 해서 행을 남겨둬요.
 * - editedAt 은 앱에서 마지막으로 고친 시각. 두 기기에서 고쳤으면 더 늦은 쪽이 이겨요.
 * - 본인(owner) 데이터만 읽고 쓸 수 있어요.
 */
const schema = a.schema({
  CloudBlock: a
    .model({
      dayKey: a.string().required(),
      startHour: a.integer().required(),
      title: a.string().required(),
      editedAt: a.datetime().required(),
    })
    .authorization((allow) => [allow.owner()]),
});

export type Schema = ClientSchema<typeof schema>;

export const data = defineData({
  schema,
  authorizationModes: {
    defaultAuthorizationMode: 'userPool',
  },
});
