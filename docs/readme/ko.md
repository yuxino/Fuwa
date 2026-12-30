<div align="center">
  <a href="../../Resources/FuwaPortrait.png"><img src="https://cdn.jsdelivr.net/gh/yuxino/Fuwa@a1ad1ba75fcf94772ac55286f7b2316b5d2eb201/docs/brand/product-icon.png" width="96" alt="Fuwa"></a>
  <h1>Fuwa</h1>
  <p>Mac에서 창을 맨 위에 고정하는 무료 오픈 소스 앱입니다.</p>
  <p>
    <a href="https://fuwa.yuxino.cn/ko.html#playground"><strong>브라우저에서 참고 이미지를 고정하고 그려 보기</strong></a>
    · <a href="https://github.com/yuxino/fuwa/releases/latest">Mac용 다운로드</a>
    · <a href="../floating-reference.md#english">사용 안내(영어·중국어)</a>
  </p>
  <p>
    <a href="../../README.md">English</a>
    · <a href="zh-CN.md">简体中文</a>
    · <a href="zh-TW.md">繁體中文</a>
    · <a href="ja.md">日本語</a>
    · <strong>한국어</strong>
    · <a href="fr.md">Français</a>
    · <a href="de.md">Deutsch</a>
  </p>
</div>

[![Fuwa 웹 데모에서 맨 위에 고정한 창](../images/readme-preview-ko.webp)](https://fuwa.yuxino.cn/ko.html#playground)

터미널에서 `⌥⌘P`를 누르면 코드를 작성하면서 실행 결과를 볼 수 있습니다. 설명 영상을 필요한 장면에서 멈추거나 참고 이미지를 캔버스 옆에 두고 그려 보세요.

## 설치 및 사용

1. [GitHub Releases](https://github.com/yuxino/fuwa/releases/latest)에서 DMG를 다운로드해 열고 Fuwa를 응용 프로그램 폴더로 드래그하세요. Fuwa를 열고 **사용 안내**에서 **화면 기록**을 허용하세요. 오른쪽 위의 물음표를 클릭하면 사용 안내를 다시 볼 수 있습니다. 화면은 Mac에서만 처리하며 손쉬운 사용 권한은 필요 없습니다.
2. 터미널을 맨 앞으로 가져와 `⌥⌘P`를 누르세요. 메뉴 막대의 **Fuwa → 창 선택**에서 앱 이름이나 창 제목으로 검색한 뒤 ↑와 ↓로 창을 선택하고 Return을 눌러 고정할 수도 있습니다.
3. 기본 설정에서는 원래 창을 따라가며 아래 창을 클릭할 수 있습니다. Fuwa 목록의 터미널 항목에서 화면 속 화면 아이콘이 있는 **독립 참고 창** 버튼을 누르세요. 창 제목을 클릭한 다음 **화면 자르기**로 로그의 마지막 몇 줄만 남기고 편집기 옆으로 옮기세요.
4. 목록의 자물쇠를 누르면 참고 창 아래에 있는 창을 클릭할 수 있습니다. 목록이나 메뉴 막대에서 잠금을 해제하면 이동하거나 크기를 바꾸고, 이중 클릭해 터미널로 돌아갈 수 있습니다.

**원래 창을 최소화하거나 닫은 경우** 최소화한 창을 복원하면 앱에서 새 화면을 보내는 대로 고정한 화면도 대개 자동으로 갱신됩니다. 창을 닫으면 마지막 화면이 남습니다. 제목이 같은 다른 창으로 자동 전환되지는 않습니다.

문서를 다시 열고 Fuwa 목록에서 **원본 창 변경**을 누르세요. 원하는 창을 선택하고 Return을 누르면 참고 창의 위치와 잘라낸 영역의 비율이 유지됩니다. 따라가기 모드에서는 새 창을 따라갑니다. 숨긴 창은 먼저 표시하세요. 화면 영역을 고정한 경우에는 원본을 변경할 수 없습니다.

## 기본 단축키

| 단축키 | 동작 |
| --- | --- |
| `⌥⌘P` | 사용 중인 창을 고정하거나 해제합니다. 포인터가 고정된 화면 위에 있으면 해당 화면의 고정을 해제합니다. |
| `⇧⌘R` | 드래그해 영역을 선택하고 방향키로 위치를 조정합니다. `⌘A`로 포인터가 있는 디스플레이 전체를 선택할 수도 있습니다. Return으로 확정하거나 Esc로 취소합니다. |
| `⌥⇧⌘P` | 모든 화면을 숨기거나 다시 표시합니다. 일시 정지 상태는 유지됩니다. |
| `⌥⌘G` | 현재 참고 창을 자석처럼 붙는 보드로 묶습니다. |

오른쪽 위 톱니바퀴를 클릭해 **설정**을 열면 고정, 영역 선택, 숨기기 단축키를 변경할 수 있습니다. 창과 화면 영역을 합쳐 최대 8개까지 고정할 수 있습니다. 참고 창을 다른 참고 창 가까이로 드래그하면 보드에 붙고, 사이 간격을 드래그하면 이웃한 화면을 함께 조절할 수 있습니다. 묶인 참고 창을 드래그하면 보드 전체가 움직입니다. Option을 누른 채 한 장을 끌어내면 그 창만 분리됩니다. 선택한 영역 위로 다른 창이 이동하면 그 창도 보입니다. 고정한 화면을 일시 정지해도 원래 앱은 계속 실행됩니다. 보호된 동영상은 표시되지 않을 수 있습니다.

## 다운로드 및 업데이트

macOS 14 이상이 설치된 Apple Silicon 및 Intel Mac에서 사용할 수 있습니다. Fuwa는 로컬 인증서로 서명했으며 Apple Developer ID 서명이나 Apple 공증을 받지 않았습니다. macOS가 실행을 차단하면 먼저 다운로드 출처와 해당 버전의 SHA-256 체크섬을 확인하세요.

**설정 → 업데이트 확인**에서 다운로드를 승인한 뒤 안내에 따라 Fuwa를 다시 시작하세요. 이전 버전으로 돌아가려면 Fuwa를 종료하고 [릴리스 목록](https://github.com/yuxino/fuwa/releases)에서 원하는 Mac용 DMG를 다운로드하세요. 체크섬을 확인한 뒤 응용 프로그램 폴더의 Fuwa를 교체하세요.

---

[개인정보 처리방침](../privacy.md#english) · [문제 신고](https://github.com/yuxino/fuwa/issues) · [기여하기](../../.github/CONTRIBUTING.md) · [MIT 라이선스](../../LICENSE) · [CI](https://github.com/yuxino/fuwa/actions/workflows/ci.yml)
