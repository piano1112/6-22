#!/bin/sh
# Xcode Cloud 가 레포를 받은 직후 실행해요.
set -e

# 1. Amplify Swift 패키지의 빌드 플러그인/매크로를 "신뢰" 확인 없이 쓰게 해요.
#    (Mac 에서 xcodebuild 에 -skipPackagePluginValidation 붙이는 것과 같은 효과)
defaults write com.apple.dt.Xcode IDESkipPackagePluginFingerprintValidatation -bool YES
defaults write com.apple.dt.Xcode IDESkipMacroFingerprintValidation -bool YES

# 2. 앱이 붙을 AWS 정식(production) 백엔드 주소록을 넣어요.
#    TwoHours/amplify_outputs.json 은 sandbox 실행 때마다 바뀌어서 git 에 안 올리고,
#    정식 값만 ci_scripts/ 에 따로 둬요.
cp "$CI_PRIMARY_REPOSITORY_PATH/ci_scripts/amplify_outputs.production.json" \
   "$CI_PRIMARY_REPOSITORY_PATH/TwoHours/amplify_outputs.json"
echo "amplify_outputs.json → production"
