# SwiftAttach 🚀

> [English](../README.md) | [한국어](README.ko.md) | [日本語](README.ja.md)

`SwiftAttach` 是一个轻量级依赖注入（DI）框架，通过 **Swift Macros** 在编译时提供类型安全和声明式的依赖注入。

通过基于注解的语法定义依赖关系，借助编译时代码生成，无需样板代码即可构建安全且灵活的 DI 系统。

---

## 安装

### Swift Package Manager

在 Xcode 中选择 `File > Add Package Dependencies...`，然后输入以下 URL：

```
https://github.com/lips9943/swift-attach.git
```

或在 `Package.swift` 中直接添加：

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

## 环境要求

- **Swift** 6.2+
- **Platforms**: macOS 11+, iOS 13+, tvOS 13+, watchOS 6+, macCatalyst 13+

---

## 快速开始

### 1. 定义协议和实现

```swift
import SwiftAttach

protocol Repository {
    var text: String { get }
}

class RepositoryImpl: Repository {
    var text: String { "Hello, SwiftAttach!" }
}
```

### 2. 编写配置类

```swift
@AttachConfig
class DIConfig {
    func getRepository() -> Repository {
        RepositoryImpl()
    }
}
```

### 3. 初始化应用

```swift
// 在应用启动时执行一次
DIConfig()
```

### 4. 使用依赖

```swift
@Service
class ServiceImpl {
    var repo: Repository! // RepositoryImpl 会自动注入
}
```

---

## 宏

### `@Service`

声明在需要依赖注入的 `class`、`struct` 或 `actor` 上（不支持 `protocol` 和 `enum`）。它会自动分析类型名中包含 DI 约定关键字（`Service`、`Repository`、`UseCase`、`Usecase`、`Util`、`ViewModel`、`Context`、`DataSource`）或带有 `@Named`、`@NonImplement`、`@Singleton` 的属性，应用 `@PropertyInjection` 并生成从 `Container` 获取实例的私有属性。同样支持 `(any Repository)?` 等 existential `any` 类型。

### `@AttachConfig`

声明在将对象注册到 DI 容器的配置类型上。分析内部方法，自动生成将各工厂方法注册到 `Container` 的 `@discardableResult public init()`。方法上可配合使用 `@Singleton`、`@Weak`、`@NonImplement` 和 `@Named("key")`。

### `@DeinitResource` / `@DeinitResource(onlyShared: Bool)`

声明在 `class` 上，自动生成 `deinit`，在实例释放时从容器中注销带有 `@Singleton` 标记的依赖。

- `@DeinitResource`（默认 `onlyShared: false`）：从容器中完全移除该依赖的注册。
- `@DeinitResource(onlyShared: true)`：保留工厂注册，仅清除已缓存的单例实例，以便后续解析时重新创建实例。

### `@PropertyInjection`

附加到变量声明上，将实际的 getter 连接到私有宏扩展属性。注入目标变量必须是可选（`?`）或隐式解包可选（`!`）类型。

### 标记宏

| 标记 | 说明 |
|------|------|
| `@Singleton` | 以 `.shared` 作用域（单例）注册或注入依赖 |
| `@Weak` | 以 `.weak` 作用域（适用于类/`AnyObject` 类型的弱引用）注册或注入依赖 |
| `@NonImplement` | 不使用标准的 `[Type]Impl` 命名规范或协议映射，直接按具体类型注册和解析 |
| `@Named("key")` | 使用指定的自定义键注册或解析依赖，而不是使用标准的 `[Type]Impl` 命名规范 |
| `@Ignore` | 将特定变量从 DI 注入和 `@DeinitResource` 清理中排除 |

---

## 作用域 (Scopes)

`Scope` 用于控制已注册实例的生命周期：

| 作用域 | 说明 |
|--------|------|
| `.transient` | 默认作用域。每次解析都会创建一个新实例。 |
| `.shared` | 在整个容器中创建并缓存单一共享实例。 |
| `.weak` | 以弱引用（仅限 `AnyObject` / 类类型）保存，当没有强引用时允许被释放。 |

---

## Container API

### 注册 (Register)

```swift
let container = Container()

// 按具体类型注册（闭包工厂）
container.register(impl: { RepositoryImpl() })

// 按协议映射注册
container.register(protocol: Repository.self, impl: { RepositoryImpl() })

// 使用自定义键和作用域注册
container.register(customKey: "customRepo", protocol: Repository.self, impl: { RepositoryImpl() }, scope: .shared)
```

### 解析 (Resolve)

```swift
// 按具体类型解析
let repo = try container.resolve(RepositoryImpl.self)

// 按协议解析
let repo = try container.resolve(RepositoryImpl.self, protocol: Repository.self)

// 可选解析（失败时返回 nil）
let repo = container.resolveOptional(RepositoryImpl.self)
let protocolRepo = container.resolveOptional(RepositoryImpl.self, protocol: Repository.self)

// 按自定义键解析（返回可选值）
let customRepo = container.resolve(impl: "customRepo", protocol: Repository.self, scope: .shared)
```

### 注销 (Unregister)

```swift
container.unregister(type: RepositoryImpl.self, protocol: Repository.self)
container.unregister(customKey: "customRepo", protocol: Repository.self, onlyShared: true)
container.clearAll()
```

---

## 许可证

MIT
