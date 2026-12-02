# SwiftAttach 🚀

> [한국어](docs/README.ko.md) | [日本語](docs/README.ja.md) | [中文](docs/README.zh.md)

`SwiftAttach` is a lightweight Dependency Injection (DI) framework that provides type-safe, declarative DI through **Swift Macros** at compile time.

Define dependency relationships with annotation-based syntax and build a safe, flexible DI system without boilerplate code via compile-time code generation.

---

## Installation

### Swift Package Manager

In Xcode, go to `File > Add Package Dependencies...` and enter the following URL:

```
https://github.com/lips9943/swift-attach.git
```

Or add it directly to `Package.swift`:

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

### 1. Define Protocol and Implementation

```swift
import SwiftAttach

protocol Repository {
    var text: String { get }
}

class RepositoryImpl: Repository {
    var text: String { "Hello, SwiftAttach!" }
}
```

### 2. Write Configuration Class

```swift
@AttachConfig
class DIConfig {
    func getRepository() -> Repository {
        RepositoryImpl()
    }
}
```

### 3. Initialize Application

```swift
// Run once at app launch
DIConfig()
```

### 4. Use Dependencies

```swift
@Service
class ServiceImpl {
    var repo: Repository! // RepositoryImpl is injected automatically
}
```

---

## Macros

### `@Service`

Declare on `class`, `struct`, or `actor` types that need dependency injection (`protocol` and `enum` are not supported). It analyzes stored properties whose type name contains a DI convention keyword (`Service`, `Repository`, `UseCase`, `Usecase`, `Util`, `ViewModel`, `Context`, `DataSource`) or that carry `@Named`, `@NonImplement`, or `@Singleton`, attaches `@PropertyInjection`, and generates private backing properties that resolve instances from `Container`. Existential `any` types (e.g., `(any Repository)?`) are also supported.

### `@AttachConfig`

Declare on configuration types that register objects with the DI container. It analyzes internal methods and automatically generates a `@discardableResult public init()` that registers each factory method with `Container`. Supports `@Singleton`, `@Weak`, `@NonImplement`, and `@Named("key")` on methods.

### `@DeinitResource` / `@DeinitResource(onlyShared: Bool)`

Declare on a `class` to automatically generate a `deinit` that unregisters `@Singleton`-marked dependencies when the instance is deallocated.

- `@DeinitResource` (default `onlyShared: false`): Removes the dependency registration completely from the container.
- `@DeinitResource(onlyShared: true)`: Clears only the cached singleton instance while preserving the factory registration so subsequent resolutions can create a new instance.

### `@PropertyInjection`

Attaches to variable declarations to connect the getter to the private macro-generated backing property. The injection target must be an optional (`?`) or implicitly unwrapped optional (`!`) type.

### Marker Macros

| Marker | Description |
|--------|-------------|
| `@Singleton` | Register or inject the dependency with `.shared` scope (singleton) |
| `@Weak` | Register or inject the dependency with `.weak` scope (weak reference for class/`AnyObject` types) |
| `@NonImplement` | Register or resolve directly by concrete type without the `[Type]Impl` naming convention or protocol mapping |
| `@Named("key")` | Register or resolve the dependency with a custom key instead of the standard `[Type]Impl` naming convention |
| `@Ignore` | Exclude a specific property from DI injection and `@DeinitResource` cleanup |

---

## Scopes

`Scope` controls the lifecycle of registered instances:

| Scope | Description |
|-------|-------------|
| `.transient` | Default scope. Creates a new instance on every resolution. |
| `.shared` | Creates and caches a single shared instance across the container. |
| `.weak` | Stores a weak reference (`AnyObject` / class types only), allowing deallocation when no strong references remain. |

---

## Container API

### Register

```swift
let container = Container()

// Register by concrete type (closure factory)
container.register(impl: { RepositoryImpl() })

// Register with protocol mapping
container.register(protocol: Repository.self, impl: { RepositoryImpl() })

// Register with custom key and scope
container.register(customKey: "customRepo", protocol: Repository.self, impl: { RepositoryImpl() }, scope: .shared)
```

### Resolve

```swift
// Resolve by concrete type
let repo = try container.resolve(RepositoryImpl.self)

// Resolve by protocol
let repo = try container.resolve(RepositoryImpl.self, protocol: Repository.self)

// Optional resolve (returns nil on failure)
let repo = container.resolveOptional(RepositoryImpl.self)
let protocolRepo = container.resolveOptional(RepositoryImpl.self, protocol: Repository.self)

// Resolve by custom key (returns optional)
let customRepo = container.resolve(impl: "customRepo", protocol: Repository.self, scope: .shared)
```

### Unregister

```swift
container.unregister(type: RepositoryImpl.self, protocol: Repository.self)
container.unregister(customKey: "customRepo", protocol: Repository.self, onlyShared: true)
container.clearAll()
```

---

## License

MIT
