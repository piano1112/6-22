import { defineBackend } from '@aws-amplify/backend';
import { CfnUserPoolDomain, UserPoolDomain } from 'aws-cdk-lib/aws-cognito';
import { auth } from './auth/resource';
import { data } from './data/resource';

/**
 * @see https://docs.amplify.aws/react/build-a-backend/ to add storage, functions, and more
 */
const backend = defineBackend({
  auth,
  data,
});

// Cognito 로그인 도메인을 Apple Services ID 에 등록한 이름으로 고정해요.
// (Amplify 기본값은 랜덤 해시라서, 바뀌면 Apple 쪽 설정도 같이 바꿔야 해요.)
// → https://six22-planner.auth.ap-northeast-2.amazoncognito.com
const userPoolDomain = backend.auth.resources.userPool.node.children.find(
  (child) => child instanceof UserPoolDomain,
) as UserPoolDomain | undefined;
(userPoolDomain?.node.defaultChild as CfnUserPoolDomain | undefined)?.addPropertyOverride(
  'Domain',
  'six22-planner',
);
