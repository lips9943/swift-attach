# SwiftAttach 🚀

> [English](../README.md) | [日本語](README.ja.md) | [中文](README.zh.md)

`SwiftAttach`는 **Swift Macros**를 활용하여 컴파일 타임에 타입 안전하고 선언적인 **의존성 주입(Dependency Injection)**을 제공하는 경량 DI 프레임워크입니다.

어노테이션 기반 문법으로 의존성 관계를 정의하고, 컴파일 타임 코드 생성을 통해 보일러플레이트 코드 없이 안전하고 유연한 DI 시스템을 구축할 수 있습니다.

---

## Installation

### Swift Package Manager

`Xcode`에서 `File > Add Package Dependencies...` 후 다음 URL을 입력하세요:

```
https://github.com/lips9943/swift-attach.git
```

또는 `Package.swift`에 직접 추가:

```swift
dependencies: [
    .package(url: "https://github.com/lips9943/swift-attach.git", from: "1.0.0")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            .product(name: "SwiftAttach", package: "swift-attach")
        ]
    ),
]
```

---

## Requirements

- **Swift** 6.2+
- **Platforms**: macOS 11+, iOS 13+, tvOS 13+, watchOS 6+, macCatalyst 13+

---

## Quick Start

### 1. 프로토콜 및 구현체 정의

```swift
import SwiftAttach

protocol Repository {
    var text: String { get }
}

class RepositoryImpl: Repository {
    var text: String { "Hello, SwiftAttach!" }
}
```

### 2. 설정 클래스 작성

```swift
@AttachConfig
class DIConfig {
    func getRepository() -> Repository {
        RepositoryImpl()
    }
}
```

### 3. 애플리케이션 초기화

```swift
// 앱 시작 시 한 번만 실행
DIConfig()
```

### 4. 의존성 사용

```swift
@Service
class ServiceImpl {
    var repo: Repository! // RepositoryImpl이 자동 주입됨
}
```

---

## Macros

### `@Service`

의존성 주입이 필요한 `class`, `struct`, `actor`에 선언합니다 (`protocol` 및 `enum`은 지원하지 않습니다). 타입 이름에 DI 컨벤션 키워드(`Service`, `Repository`, `UseCase`, `Usecase`, `Util`, `ViewModel`, `Context`, `DataSource`)가 포함되거나 `@Named`, `@NonImplement`, `@Singleton`이 붙은 프로퍼티를 분석하여 `@PropertyInjection`을 부여하고, `Container`에서 인스턴스를 가져오는 비공개 프로퍼티를 생성합니다. `(any Repository)?`와 같은 existential `any` 타입도 지원합니다.

### `@AttachConfig`

DI 컨테이너에 객체를 등록하는 구성 타입에 선언합니다. 내부 메서드를 분석하여 각 팩토리 메서드를 `Container`에 등록하는 `@discardableResult public init()`을 자동으로 생성합니다. 메서드에 `@Singleton`, `@Weak`, `@NonImplement`, `@Named("key")`를 함께 사용할 수 있습니다.

### `@DeinitResource` / `@DeinitResource(onlyShared: Bool)`

`class`에 선언하여 인스턴스가 메모리에서 해제될 때 `@Singleton`으로 표시된 의존성을 컨테이너에서 자동으로 해제하는 `deinit`을 생성합니다.

- `@DeinitResource` (기본값 `onlyShared: false`): 컨테이너에서 해당 의존성 등록을 완전히 제거합니다.
- `@DeinitResource(onlyShared: true)`: 팩토리 등록은 유지한 채 캐시된 싱글톤 인스턴스만 제거하여, 이후 다시 resolve할 때 새 인스턴스를 생성할 수 있도록 합니다.

### `@PropertyInjection`

변수 선언에 부착하여 실제 getter를 비공개 매크로 확장 프로퍼티와 연결합니다. 주입 대상 변수는 옵셔널(`?`) 또는 암시적 언래핑 옵셔널(`!`) 타입이어야 합니다.

### 마커 매크로

| 마크 | 설명 |
|------|------|
| `@Singleton` | 해당 의존성을 `.shared` 스코프(싱글톤)로 등록하거나 주입 |
| `@Weak` | 해당 의존성을 `.weak` 스코프(클래스/`AnyObject` 타입 대상 약한 참조)로 등록하거나 주입 |
| `@NonImplement` | 표준 `[Type]Impl` 규칙이나 프로토콜 매핑 없이 구체 타입으로 직접 등록 및 검색 |
| `@Named("key")` | 표준 `[Type]Impl` 규칙 대신 지정한 커스텀 키를 사용하여 의존성을 등록하거나 검색 |
| `@Ignore` | 특정 변수를 DI 주입 및 `@DeinitResource` 정리 대상에서 제외 |

---

## Scopes

`Scope`는 등록된 인스턴스의 생명주기를 제어합니다:

| 스코프 | 설명 |
|--------|------|
| `.transient` | 기본 스코프. resolve할 때마다 매번 새 인스턴스를 생성합니다. |
| `.shared` | 컨테이너 전체에서 공유되는 단일 인스턴스를 생성하고 캐시합니다. |
| `.weak` | 약한 참조(`AnyObject` / 클래스 타입 전용)로 보관하여 강한 참조가 사라지면 메모리에서 해제되도록 합니다. |

---

## Container API

### 등록 (Register)

```swift
let container = Container()

// 구체 타입으로 등록 (클로저 팩토리)
container.register(impl: { RepositoryImpl() })

// 프로토콜 매핑으로 등록
container.register(protocol: Repository.self, impl: { RepositoryImpl() })

// 커스텀 키 및 스코프 지정
container.register(customKey: "customRepo", protocol: Repository.self, impl: { RepositoryImpl() }, scope: .shared)
```

### 해결 (Resolve)

```swift
// 구체 타입으로 해결
let repo = try container.resolve(RepositoryImpl.self)

// 프로토콜로 해결
let repo = try container.resolve(RepositoryImpl.self, protocol: Repository.self)

// 옵셔널 해결 (실패 시 nil)
let repo = container.resolveOptional(RepositoryImpl.self)
let protocolRepo = container.resolveOptional(RepositoryImpl.self, protocol: Repository.self)

// 커스텀 키로 해결 (옵셔널 반환)
let customRepo = container.resolve(impl: "customRepo", protocol: Repository.self, scope: .shared)
```

### 해제 (Unregister)

```swift
container.unregister(type: RepositoryImpl.self, protocol: Repository.self)
container.unregister(customKey: "customRepo", protocol: Repository.self, onlyShared: true)
container.clearAll()
```

---

## License

MIT
