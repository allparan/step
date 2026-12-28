# 오픈소스 제공 자료 (LGPL 2.1)
STEP 뷰어의 변환 엔진은 Open CASCADE Technology 7.9.3(LGPL 2.1 + 예외)을 정적으로 링크합니다.
이 폴더로 라이브러리를 수정해 다시 링크할 수 있습니다.

| 파일 | 내용 |
|---|---|
| `occt-7.9.3-modified.tar.xz` | 실제로 사용한 OCCT 소스 (수정 포함) |
| `occt-changes.patch` | 원본에서 바꾼 부분 |
| `build-occt.sh`, `build-occt-wasm.sh` | 라이브러리 빌드 스크립트 (Android NDK 27.3 / Emscripten 4.0.23) |
| `objects-*` | 이 프로그램 쪽 목적 파일 (`-pureobom`: STEP뷰어 어드벤스드 안드로이드 앱) |
| `relink-android.sh`, `relink-wasm.sh` | 다시 링크하는 명령 |

1. 작업 폴더를 만들고 압축을 푼 뒤 폴더 이름을 `src`로 바꿉니다.
2. 빌드 스크립트를 실행합니다: `build-occt.sh arm64-v8a <작업 폴더>` 또는 `build-occt-wasm.sh <작업 폴더>`
3. 재링크 스크립트를 실행하고, APK의 `lib/arm64-v8a/libstepconv.so`를 바꿔 본인 키로 다시 서명하거나
   웹 폴더의 `stepconv.js`, `stepconv.wasm`을 바꿉니다.

라이선스 전문: [`licenses.txt`](../licenses.txt)

STEP뷰어 어드벤스드 웹앱은 엔진을 페이지 안에 담고 있습니다. `index.html`의 `asset-stepconv.wasm`,
`asset-stepconv.js` 항목은 해당 파일을 gzip으로 압축해 base64로 적은 것이므로, 새로 링크한 파일을 같은 방법으로 바꿔 넣으면 됩니다.
