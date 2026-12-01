<div align="center">
  <img src="../images/app-icon.png" width="112" alt="Fuwa 앱 아이콘">
  <h1>Fuwa</h1>
  <p>Mac용 무료 오픈 소스 창 고정 도구입니다.<br><code>⌥⌘P</code>를 눌러 현재 창의 화면을 맨 앞에 고정하세요.</p>
  <p>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/github/v/release/yuxino/fuwa?style=flat&amp;logo=github&amp;logoColor=white" alt="최신 버전"></a>
    <a href="https://github.com/yuxino/fuwa/releases"><img src="https://img.shields.io/github/downloads/yuxino/fuwa/total?style=flat&amp;labelColor=a85f82&amp;color=e889b5" alt="총 다운로드 수"></a>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/badge/macOS-14%2B-555?style=flat&amp;logo=apple&amp;logoColor=white" alt="macOS 14+"></a>
  </p>
  <p>
    <a href="https://github.com/yuxino/fuwa/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://img.shields.io/github/actions/workflow/status/yuxino/fuwa/ci.yml?style=flat&amp;logo=githubactions&amp;logoColor=white&amp;branch=main&amp;event=push&amp;label=CI" alt="main 브랜치 CI 상태"></a>
    <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-green?style=flat&amp;logo=opensourceinitiative&amp;logoColor=white" alt="MIT 라이선스"></a>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><img src="https://img.shields.io/badge/Universal-Apple%20Silicon%20%2F%20Intel-555?style=flat&amp;logo=apple&amp;logoColor=white" alt="유니버설 바이너리: Apple Silicon 및 Intel"></a>
  </p>
  <p>
    <a href="https://github.com/yuxino/fuwa/releases/latest"><strong>Fuwa 다운로드</strong></a>
    · <a href="https://fuwa.yuxino.cn">온라인 데모</a>
    · <a href="../floating-reference.md">사용 안내</a>
  </p>
  <p>
    <a href="../../README.md">简体中文</a>
    · <a href="zh-TW.md">繁體中文</a>
    · <a href="en.md">English</a>
    · <a href="ja.md">日本語</a>
    · <strong>한국어</strong>
    · <a href="fr.md">Français</a>
    · <a href="de.md">Deutsch</a>
  </p>
</div>

![Fuwa 브라우저 데모: 캔버스 위에 참고 이미지 창을 고정한 모습](../images/readme-preview-ko.webp)

## 기능

- **원래 창에 맞추거나 따로 배치**: 기본적으로 고정된 화면은 원래 창의 이동과 크기 변경을 따라갑니다. ‘독립 참고 창’으로 전환하면 직접 옮길 수 있고, 오른쪽 아래 모서리를 드래그해 비율을 유지한 채 크기를 바꾸거나 제어 패널의 ‘크기 조절’ 슬라이더로 40–200%를 지정할 수 있습니다. 새 참고 창은 자동으로 어긋나게 배치되어 완전히 겹치지 않습니다.
- **화면 영역 고정**: `⇧⌘R`를 누른 뒤 아무 디스플레이에서나 사각형을 드래그하면 해당 화면 영역을 실시간 참고 창으로 고정할 수 있습니다. Return으로 확인, Esc로 취소.
- **호버 도구 모음**: 참고 화면 위에 포인터를 올리면 캡슐형 도구 모음이 나타나 재생/일시정지, 프레임 속도, 불투명도, 모서리 둥글기, Space, 항상 위에를 조절할 수 있습니다.
- **영역 선택과 클릭 통과**: 필요한 영역만 표시할 수 있습니다. 고정된 화면은 클릭이 통과하므로 아래 앱을 계속 사용할 수 있습니다.
- **일시적으로 숨기기**: `⌥⇧⌘P`를 눌러 모든 화면을 숨기거나 다시 표시할 수 있습니다. 고정을 해제할 필요가 없습니다.

## 설치 및 사용

1. [Fuwa를 다운로드](https://github.com/yuxino/fuwa/releases/latest)한 뒤 `.dmg` 파일을 열고 Fuwa를 응용 프로그램 폴더로 드래그하세요. macOS 14 이상이 필요합니다.
2. Fuwa를 열고 안내에 따라 ‘화면 기록’을 허용하세요. 창 화면은 이 Mac에서만 처리되며 업로드되지 않습니다.
3. 고정할 창을 맨 앞으로 가져와 `⌥⌘P`를 누르세요. 해제하려면 고정된 화면 위에 포인터를 놓고 같은 단축키를 다시 누르세요.

창 전체가 아니라 화면의 일부만 고정하려면 `⇧⌘R`로 드래그한 뒤 Return을 누르세요. 메뉴 막대의 Fuwa 아이콘을 눌러 고정할 창을 고를 수도 있습니다.

PR과 AI 도구를 활용한 기여를 환영합니다. 자세한 내용은 [기여 가이드](../../.github/CONTRIBUTING.md)를 확인하세요.

---

[개인정보 보호](../privacy.md) · [문제 신고](https://github.com/yuxino/fuwa/issues) · [LINUX DO](https://linux.do)
