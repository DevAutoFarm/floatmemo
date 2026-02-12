---
type: project
status: planned
category: macOS App
tags:
  - swift
  - swiftui
  - appkit
  - floating-window
  - markdown
  - open-source
created: 2026-02-12
next_action: Phase 1 MVP 구현 시작
github_url: ""
---

## 개요

macOS용 경량 네이티브 플로팅 메모 앱. 전체화면 앱 위에서도 항상 최상위로 떠 있으며, 기존 스티키노트 앱들의 10대 불만사항을 해결한다. **무료 오픈소스 (MIT)**.

> [!info] 기획 상태
> Ralplan (Planner-Architect-Critic) 2회 반복 후 **승인 완료**
> 상세 기획서: `.omc/plans/floating-memo-app.md` (1,237줄)

---

## 핵심 목표

| # | 목표 | 측정 기준 |
|---|------|----------|
| G1 | 전체화면에서도 작동하는 플로팅 메모 | NSPanel + `.fullScreenAuxiliary` |
| G2 | 100ms 이내 실행 | 핫키 누름 → 윈도우 표시 |
| G3 | Markdown 원본 보존 | Edit/Preview 토글, 원본 절대 파괴 안 함 |
| G4 | 메모리 25MB 이하 | 메모 10개 열린 상태 기준 |
| G5 | 멀티 디스플레이 지원 | 디스플레이별 위치 기억 |
| G6 | 데이터 무손실 | 500ms 디바운스 자동저장 |
| G7 | 개발자 + 일반 사용자 친화 | 코드 구문 강조 + 심플 UI |

---

## 경쟁 분석

### 기존 앱과 차별점

| 기존 앱 | 우리가 배울 점 | 우리가 이길 약점 |
|---------|--------------|-----------------|
| Tot | 7색 노트, 깔끔한 UI | 7개 제한, 코드블록 없음 |
| Unclutter | 제스처 접근 | $19.99, 3-in-1 비대 |
| Glassnote | 투명 배경, 빠름 | Markdown 없음, 동기화 없음 |
| Quick Note | Markdown, 핫키 | 무료 4개 제한 |
| Apple Stickies | 내장, Float on Top | 전체화면 불가, 구식 UI |
| md-sticky (OSS) | Tauri, GFM Markdown | 20stars, macOS 투명도 버그 |

### 사용자 10대 불만 → 해결 방안

| # | 불만 | FloatMemo 해결책 |
|---|------|-----------------|
| 1 | 전체화면 미지원 | NSPanel + `.fullScreenAuxiliary` |
| 2 | Markdown 원본 파괴 | Edit/Preview 분리, 원본 항상 보존 |
| 3 | 구독 강요 | 무료 + 오픈소스 |
| 4 | 멀티 디스플레이 불안정 | `CGDirectDisplayID` 기반 화면 추적 |
| 5 | 메모 생성 느림 | 글로벌 핫키 + 메뉴바, <100ms |
| 6 | 정리 기능 없음 | 폴더 + 색상 태그 + 고정 |
| 7 | 검색 없음 | 전문 검색 (라이브 필터링) |
| 8 | 커스터마이징 제한 | 투명도, 폰트, 테마, 윈도우 크기 |
| 9 | 종료 시 메모 사라짐 | 키스트로크마다 자동저장 (SwiftData) |
| 10 | 코드 강조 없음 | Highlightr로 50+ 언어 지원 |

---

## 기술 스택

```
Framework:    SwiftUI + AppKit (NSPanel)
Editor:       NSTextView (NSViewRepresentable)
Markdown:     MarkdownUI (gonzalezreal)
Highlighting: Highlightr
Hotkeys:      KeyboardShortcuts (sindresorhus)
Data:         SwiftData (CloudKit 마이그레이션 대비)
Target:       macOS 14.0+ (Sonoma)
License:      MIT
```

### 핵심 설계 결정

| 결정 | 선택 | 이유 |
|------|------|------|
| 윈도우 타입 | NSPanel (AppKit) | 전체화면 + floating 레벨 유일한 방법 |
| 텍스트 에디터 | NSTextView | Highlightr 통합, 줄번호, Undo/Redo, Find Bar |
| Markdown 렌더링 | MarkdownUI 라이브러리 | SwiftUI 네이티브, 자체 구현 대비 시간 절감 |
| 데이터 모델 | Non-optional + defaults | CloudKit Phase 3 전환 시 마이그레이션 불필요 |
| 독 아이콘 | `.accessory` 정책 (런타임 토글) | LSUIElement보다 유연 |
| Space 동작 | `.canJoinAllSpaces` (기본) | Stickies.app 전례, `.transient` 제거 |

### NSPanel 핵심 코드

```swift
class MemoPanel: NSPanel {
    init(contentRect: NSRect) {
        super.init(contentRect: contentRect,
            styleMask: [.titled, .closable, .resizable,
                        .nonactivatingPanel, .utilityWindow],
            backing: .buffered, defer: false)

        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        isFloatingPanel = true
        hidesOnDeactivate = false
        isMovableByWindowBackground = true
        isOpaque = false
        backgroundColor = .clear
    }

    // 키보드 입력 활성화 (필수!)
    override var canBecomeKey: Bool { true }
    // 호스트 앱 메뉴바 유지
    override var canBecomeMain: Bool { false }
}
```

---

## 기능 분류

### Phase 1: MVP (~10 person-days)

> [!tip] 목표: 플로팅 메모 기본 기능 + 핫키 + 메뉴바

- [F01] 플로팅 윈도우 (전체화면 포함)
- [F02] 메모 생성/수정/삭제
- [F03] 자동저장 (500ms 디바운스)
- [F04] 글로벌 핫키 (Cmd+Shift+N / Cmd+Shift+M)
- [F05] 메뉴바 아이콘 + 팝오버
- [F06] Markdown 편집 (NSTextView)
- [F07] Markdown 미리보기 (MarkdownUI)
- [F08] 투명도 조절 (20%~100%)
- [F09] 윈도우 위치/크기 기억
- [F10] 다중 메모 동시 표시
- [F11] 8색 라벨
- [F12] 라이트/다크/시스템 테마
- [F12a] 에이전트 앱 (독 아이콘 숨김)

### Phase 2: Enhanced (~10 person-days)

> [!tip] 목표: 검색, 폴더, 코드 강조, 멀티 디스플레이

- [F13] 전문 검색
- [F14] 폴더/그룹 정리
- [F15] 코드 구문 강조 (Highlightr)
- [F16] 멀티 디스플레이 지원
- [F17] 드래그 앤 드롭 (이미지/파일)
- [F18] 메모 고정 (Pin)
- [F19] 컴팩트 모드 (제목바만 표시)
- [F20] 내보내기 (.md, .txt, .pdf)
- [F21] 윈도우 크기 프리셋 (S/M/L)

### Phase 3: Premium (~10 person-days)

> [!tip] 목표: iCloud 동기화, 키보드 단축키, 템플릿, Spotlight

- [F22] iCloud 동기화 (CloudKit)
- [F23] 편집기 단축키 (Cmd+B, Cmd+I 등)
- [F24] 메모 템플릿
- [F25] macOS 위젯
- [F26] URL 스킴 (`floatmemo://new`)
- [F27] 시스템 공유 시트
- [F28] URL 자동 링크
- [F29] 체크리스트 (`- [ ]`)
- [F30] Spotlight 통합

---

## 데이터 모델

### Memo

```swift
@Model
final class Memo {
    @Attribute(.unique) var id: UUID = UUID()
    var title: String = ""
    var content: String = ""
    var color: String = "yellow"       // MemoColor.rawValue
    var positionX: Double = 100.0
    var positionY: Double = 100.0
    var width: Double = 300.0
    var height: Double = 400.0
    var screenID: String = ""
    var isPinned: Bool = false
    var isCompact: Bool = false
    var opacity: Double = 0.95
    var fontSize: Int = 14
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    @Relationship(deleteRule: .nullify)
    var folder: Folder?
}
```

### Folder

```swift
@Model
final class Folder {
    @Attribute(.unique) var id: UUID = UUID()
    var name: String = "Untitled"
    var color: String = "gray"
    var sortOrder: Int = 0
    var createdAt: Date = Date()

    @Relationship(deleteRule: .nullify, inverse: \Memo.folder)
    var memos: [Memo] = []
}
```

> [!note] CloudKit 호환
> 모든 프로퍼티가 non-optional + default value → Phase 3 iCloud 전환 시 마이그레이션 불필요

---

## UI/UX 설계

### 메모 윈도우 레이아웃

```
+------------------------------------------+
| [색상] [제목...]    [_] [투명도] [Pin] [X] |  ← 호버 시 표시
+------------------------------------------+
|                                          |
|  # 회의 메모                              |
|                                          |
|  - Q3 로드맵 논의                         |
|  - [ ] 예산 검토                          |
|  - [x] 인원 확정                          |
|                                          |
|  ```python                               |
|  def main():                             |
|      print("hello")                      |
|  ```                                     |
|                                          |
+------------------------------------------+
| [Edit/Preview] [S M L]          [Search]  |  ← 호버 시 표시
+------------------------------------------+
```

### 색상 팔레트

| 색상 | Light Mode | Dark Mode (15% 오버레이) | 용도 |
|------|-----------|-------------------------|------|
| Yellow | #FFF9C4 | #F9A825 | 기본 |
| Blue | #BBDEFB | #1565C0 | 업무/기술 |
| Green | #C8E6C9 | #2E7D32 | TODO |
| Pink | #F8BBD0 | #AD1457 | 개인 |
| Purple | #E1BEE7 | #6A1B9A | 창작 |
| Orange | #FFE0B2 | #E65100 | 긴급 |
| Gray | #F5F5F5 | #424242 | 중립 |
| White | #FFFFFF | #303030 | 미니멀 |

### 디자인 원칙

1. **필요할 때만 보임** - 메뉴바만 (독 아이콘 없음), 핫키로 호출
2. **최소 크롬** - 투명 타이틀바, 콘텐츠 우선, 호버 시 컨트롤 표시
3. **macOS 일관성** - 시스템 색상, SF Symbols, 네이티브 블러
4. **비방해** - 떠 있지만 막지 않음, 쉬운 이동/리사이즈
5. **키보드 우선** - 모든 액션에 단축키
6. **접근성** - VoiceOver, 키보드 내비게이션, Reduce Motion

---

## 리스크 관리

| 리스크 | 가능성 | 영향 | 완화 방안 |
|--------|-------|------|----------|
| 일부 전체화면 앱에서 NSPanel 미작동 | 중 | 높음 | 10+앱 테스트, `.statusBar` 레벨 폴백 |
| SwiftData + CloudKit 동기화 충돌 | 중 | 중 | Last-write-wins, Phase 3로 연기 |
| 글로벌 핫키 충돌 | 높음 | 낮음 | 사용자 커스텀 핫키, 메뉴바 폴백 |
| 100+ 메모 시 메모리 증가 | 낮음 | 중 | 지연 로딩, SwiftData 페이징 |
| NSTextView 통합 복잡도 | 중 | 중 | NSViewRepresentable 패턴, 전용 모듈 분리 |
| First Responder 이슈 | 중 | 중 | canBecomeKey=true, canBecomeMain=false |
| MarkdownUI 라이브러리 한계 | 낮음 | 낮음 | swift-markdown + AttributedString 폴백 |

### 에러 처리 전략

| 계층 | 전략 |
|------|------|
| SwiftData 저장 실패 | catch → 1초 후 재시도 → 실패 시 "파일로 내보내기" 알림 |
| NSPanel 생성 실패 | 알림 표시, 메뉴바에서 재시도 |
| Markdown 렌더링 실패 | 원본 텍스트 표시 (콘텐츠 절대 손실 없음) |
| Highlightr 실패 | 일반 모노스페이스로 표시 |
| 핫키 충돌 | "설정에서 다른 핫키를 선택하세요" 알림 |
| 디스플레이 추적 실패 | 기본 디스플레이에 배치 |

---

## 프로젝트 구조

```
FloatMemo/
├── App/                    # 앱 진입점, 설정
├── Models/                 # SwiftData 모델 (Memo, Folder, MemoColor)
├── ViewModels/             # MVVM 뷰모델
├── Views/                  # SwiftUI 뷰
│   └── Components/         # 재사용 컴포넌트
├── Panels/                 # NSPanel 관련 (MemoPanel, Controller)
├── Services/               # WindowManager, AutoSave, Search 등
├── TextEditor/             # NSTextView 래퍼, 줄번호 등
├── Extensions/             # 유틸리티 확장
└── Resources/              # 에셋, 로컬라이제이션
```

---

## 수용 기준 (주요)

### Phase 1

- [ ] 전체화면 Safari, Terminal, Xcode 위에서 메모 플로팅 확인
- [ ] 메모 10개 열린 상태에서 메모리 25MB 이하
- [ ] 핫키 → 새 메모 100ms 이내
- [ ] Markdown 원본이 Preview 렌더링 후에도 동일 (round-trip)
- [ ] kill -9 후 재실행: 500ms 이내 데이터 손실
- [ ] 키보드 입력 작동 (canBecomeKey 검증)
- [ ] 독 아이콘 없음 (기본), 설정에서 토글 가능
- [ ] 폴더 삭제 시 메모가 "미분류"로 이동 (nullify)
- [ ] 유닛 테스트 커버리지 70% 이상

### Phase 2

- [ ] 100개 메모 검색 100ms 이내
- [ ] Swift, Python, JS, Go, Rust 코드 블록 구문 강조
- [ ] 외부 모니터 분리/재연결 시 메모 위치 복원

### Phase 3

- [ ] iCloud 동기화 30초 이내
- [ ] 체크리스트 토글 → 소스 업데이트
- [ ] 공증된 DMG 설치 시 Gatekeeper 경고 없음

---

## 의존성

| 패키지 | 용도 | SPM |
|--------|------|-----|
| MarkdownUI | Markdown 렌더링 | `github.com/gonzalezreal/swift-markdown-ui` |
| KeyboardShortcuts | 글로벌 핫키 | `github.com/sindresorhus/KeyboardShortcuts` |
| Highlightr | 코드 구문 강조 | `github.com/raspu/Highlightr` |
| CloudKit (Phase 3) | iCloud 동기화 | 시스템 프레임워크 |

---

## 참고 자료

- [[floating-memo-app|상세 기획서 (영문, 1,237줄)]]
- [Cindori: Floating Panel Tutorial](https://cindori.com/developer/floating-panel)
- [Apple: NSVisualEffectView](https://developer.apple.com/documentation/appkit/nsvisualeffectview)
- [sindresorhus/KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts)
- [gonzalezreal/MarkdownUI](https://github.com/gonzalezreal/swift-markdown-ui)
