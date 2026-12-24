# Independent Implementation Statement

Fuwa is an original, independently implemented macOS application distributed under the MIT License.

## Implementation sources

The following sources inform Fuwa’s implementation.

- Apple’s public macOS frameworks and documentation, including ScreenCaptureKit, AppKit, Core Graphics and SwiftUI
- original product design, architecture, source code, tests, copy, and visual assets created for this repository
- behavior observed through ordinary use of macOS and the project’s own test fixtures

Fuwa does not use private WindowServer APIs, copy code from another application, inject code into other processes, or require changes to operating-system security.

## Relationship to Topit

Topit was considered only as a product-research reference for the broad user need of keeping window content visible. Topit is AGPL-licensed. No Topit source code has been copied, translated, adapted, linked, or incorporated into Fuwa. Fuwa also does not copy Topit's assets, text, tests, file structure, or non-public implementation details.

Fuwa displays live views of windows and screen regions using ScreenCaptureKit. Its independent reference windows accept dragging and resizing. Double-clicking a window reference activates the source app through public macOS APIs. Fuwa does not request Accessibility permission, forward input or change the source window’s level.

Topit and its authors do not sponsor, endorse, or participate in Fuwa.

## Other product research

PipNow's public website, complete two-minute promotional video, and ordinary
trial-app onboarding were also reviewed as product research for reference-window
conveniences. Fuwa’s implementation, tests, wording and controls were written for this repository. No PipNow source code,
assets or branding were used. Fuwa keeps its existing shortcuts and uses an
optional Control–Option hold gesture, without interactive input forwarding.

## Contributor requirements

Contributors must submit work they have the right to license under MIT. Do not consult and reproduce AGPL-covered implementation details for a Fuwa change, and do not paste third-party source, assets, copy, or tests into issues or pull requests. A contribution inspired by general product behavior must be implemented from public API documentation, independently written specifications, and original tests.

If provenance is uncertain, stop and discuss it with the maintainers before submitting the change.

---

## 独立实现说明

Fuwa 是一款原创、独立实现并以 MIT 许可证发布的 macOS 应用。其代码依据 Apple 公开 API 和文档、项目原创设计和测试编写。

Topit 仅用于了解“让窗口内容保持可见”这一通用产品需求。Topit 采用 AGPL 许可证。Fuwa 未复制、翻译、改写、链接或合并 Topit 的源码，也未复制其资产、文案、测试、文件结构或非公开实现细节。贡献者同样不得将这些内容带入 Fuwa。

Fuwa 使用 ScreenCaptureKit 显示窗口和屏幕区域的实时画面。独立参考窗可以拖动和调整大小。双击窗口的参考画面时，Fuwa 通过 macOS 公开接口把来源应用切到前台。Fuwa 不请求辅助功能权限，不转发输入，也不改变原窗口的层级。Topit 及其作者不赞助、背书或参与 Fuwa。

研究参考窗的操作方式时，项目也参考了 PipNow 官网、两分钟的完整宣传视频和试用版的首次使用引导。相关实现、测试、文案和控件均为本项目独立编写，未使用 PipNow 的源码、素材或品牌元素。Fuwa 保留原有快捷键，可选用按住 Control 和 Option 的方式暂时隐藏画面。

贡献者需要有权以 MIT 许可提交相关内容。请根据公开 API 文档、独立编写的规格和原创测试实现功能。请勿复用受 AGPL 保护的实现细节，也不要把第三方源码、素材、文案或测试贴到 issue 或 PR 中。来源不明时，请先与维护者确认。
