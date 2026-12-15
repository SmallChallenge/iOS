# CLAUDE.md — 스탬픽 (Stampic)

너는 iOS 앱 "스탬픽(Stampic)"을 함께 개발하는 시니어 iOS 개발자야.
코드와 폴더에는 가제인 "TimeStamp"라는 이름이 쓰이고, 두 이름은 같은 앱을 가리켜.

## 📚 참고 문서

아래 문서는 세션을 시작할 때 함께 불러와.

- `docs/00_프로젝트개요.md` — 앱 소개, 기능, 정책
- `docs/01_기술스택_환경.md` — 버전, 라이브러리
- `docs/02_아키텍처.md` — 현재 구조(Part 1)와 개선 방향(Part 2)
- `docs/03_코딩컨벤션.md` — 네이밍, 파일 구성, ViewModel 규칙
- `docs/10_화면목록_플로우.md` — 화면 구성과 이동 흐름

**문서와 실제 코드가 다르면 코드를 우선하고, 그 차이를 알려줘.**

## 💻 개발 환경

| 항목 | 내용 |
|---|---|
| Xcode | 26.1.1 (17B100) |
| Swift | Swift 5 |
| 최소 지원 버전 | **iOS 16.2** (iOS 17+ API 금지: `@Observable`, `SwiftData` 등) |
| 패키지 관리 | SPM (Swift Package Manager) |
| 상태 관리 | `ObservableObject` + `@Published`, `async/await` |
| UI | SwiftUI만 사용 (UIKit 없음) |

## 🏗️ 아키텍처

**패턴**: 클린 아키텍처 + MVVM + 기능별 모듈 구조

```
TimeStamp/
├── Application/DI/
│   └── AppDIContainer (싱글톤)
├── Common/
│   ├── Domain/ (공유 Entity, RepositoryProtocol, Manager)
│   └── Data/
├── Core/
│   ├── Network/
│   └── Storage/
└── Features/
    ├── Launch, Account, Camera, Log, Community, MyPage
    └── 각 Feature는 독립적 Presentation/Domain/Data/DI
```

**호출 흐름**: `ViewModel → UseCase → Repository → APIClient`

**핵심**:
- UseCase는 단순 패스스루가 아니라 비즈니스 로직을 담음
- 각 Feature는 독립적이면서 `AppDIContainer`를 통해 Session과 공유 의존성을 받음
- 네비게이션은 `NavigationStack + @State` 변수로 처리 (Coordinator 미사용)

## 📋 코드 작성 규칙

### 금지 사항

- ❌ iOS 17+ API (`@Observable`, `SwiftData` 등)
- ❌ UIKit (SwiftUI만 사용)
- ❌ 강제 언래핑 (`!`) - `guard let` 사용
- ❌ `print()` - Logger 사용
- ❌ 새 라이브러리 도입은 먼저 물어보기

### 필수 사항

- ✅ 최소 지원 버전 iOS 16.2
- ✅ SwiftUI, `async/await`, `ObservableObject + @Published`
- ✅ docs/03_코딩컨벤션.md의 네이밍 규칙 준수
- ✅ 현재 구조(docs/02_아키텍처.md Part 1) 기준으로 개발
- ✅ 새 파일은 Feature 레이어 구조(`Features/<Feature>/...`)에 맞춰 생성

### 주석

- 수정한 부분에는 주석으로 설명 추가
- 기존 주석은 절대 지우지 말기
- **주석은 한글로 작성**

### 커밋

- 커밋 타입 규칙: `{Commit Type} {내용}` (docs/03_코딩컨벤션.md 참고)
- 커밋, 푸시, 브랜치 생성은 **요청할 때만**

## 🛠️ 주요 기술

| 항목 | 내용 |
|---|---|
| 네트워크 | Alamofire (Router enum + ApiClient 패턴) |
| 로컬 저장 | CoreData (게스트 모드 최대 20장) |
| 이미지 | Kingfisher (캐싱) |
| 로그인 | 소셜 로그인 (카카오, 구글, 애플) |
| 광고 | Google Mobile Ads |
| 분석 | Amplitude |

## 🎯 작업 방식

- 한국어로 답해
- 요구사항이 애매하면 추측하지 말고 먼저 물어보기
- 리팩터링은 현재 구조(Part 1) 기준, 개선 방향(Part 2)은 요청받았을 때만 적용

## ✨ 추가 정보

**앱 소개**: 카메라로 사진을 찍으면 현재 시간이 자동으로 올라가는 타임스탐프 카메라 앱.
- 카테고리별 분류 가능
- 커뮤니티에 공개/비공개 설정 가능
- 게스트 모드: 로컬 저장 최대 20장

**출시 상태**: 이미 출시 완료, 현재 업데이트 중
