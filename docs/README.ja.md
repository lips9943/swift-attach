# SwiftAttach 🚀

> [English](../README.md) | [한국어](README.ko.md) | [中文](README.zh.md)

`SwiftAttach`は、**Swift Macros**を活用してコンパイルタイムに型安全かつ宣言的な**依存性注入(Dependency Injection)**を提供する軽量DIフレームワークです。

アノテーションベースの構文で依存関係を定義し、コンパイル時のコード生成によってボイラープレートコードなしで安全かつ柔軟なDIシステムを構築できます。

---

## インストール

### Swift Package Manager

Xcodeで `File > Add Package Dependencies...` を選択し、以下のURLを入力してください：

```
https://github.com/lips9943/swift-attach.git
```

または `Package.swift` に直接追加：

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

## 要件

- **Swift** 6.2+
- **Platforms**: macOS 11+, iOS 13+, tvOS 13+, watchOS 6+, macCatalyst 13+

---

## クイックスタート

### 1. プロトコルと実装を定義

```swift
import SwiftAttach

protocol Repository {
    var text: String { get }
}

class RepositoryImpl: Repository {
    var text: String { "Hello, SwiftAttach!" }
}
```

### 2. 設定クラスを書く

```swift
@AttachConfig
class DIConfig {
    func getRepository() -> Repository {
        RepositoryImpl()
    }
}
```

### 3. アプリケーションを初期化

```swift
// アプリ起動時に1回だけ実行
DIConfig()
```

### 4. 依存性を使用

```swift
@Service
class ServiceImpl {
    var repo: Repository! // RepositoryImplが自動的に注入される
}
```

---

## マクロ

### `@Service`

依存性注入が必要な `class`、`struct`、`actor` に宣言します（`protocol` および `enum` はサポートされていません）。型名にDI規約キーワード（`Service`、`Repository`、`UseCase`、`Usecase`、`Util`、`ViewModel`、`Context`、`DataSource`）を含むプロパティ、または `@Named`、`@NonImplement`、`@Singleton` が付いたプロパティを解析して `@PropertyInjection` を適用し、`Container` からインスタンスを取得するプライベートプロパティを生成します。`(any Repository)?` のような existential `any` 型もサポートされています。

### `@AttachConfig`

DIコンテナにオブジェクトを登録する設定型に宣言します。内部メソッドを解析し、各ファクトリメソッドを `Container` に自動登録する `@discardableResult public init()` を生成します。メソッドには `@Singleton`、`@Weak`、`@NonImplement`、`@Named("key")` を併用できます。

### `@DeinitResource` / `@DeinitResource(onlyShared: Bool)`

`class` に宣言し、インスタンスの解放時に `@Singleton` が付いた依存性をコンテナから自動解除する `deinit` を生成します。

- `@DeinitResource`（デフォルト `onlyShared: false`）：コンテナから該当の依存性登録を完全に削除します。
- `@DeinitResource(onlyShared: true)`：ファクトリ登録は保持したまま、キャッシュされたシングルトンインスタンスのみを削除し、以降の解決時に新しいインスタンスを生成できるようにします。

### `@PropertyInjection`

変数宣言に付加して、実際のgetterをプライベートマクロ拡張プロパティに接続します。注入対象変数はオプション（`?`）または暗黙的アンラップオプション（`!`）型である必要があります。

### マーカーマクロ

| マーカー | 説明 |
|----------|------|
| `@Singleton` | 依存性を `.shared` スコープ（シングルトン）として登録または注入 |
| `@Weak` | 依存性を `.weak` スコープ（クラス/`AnyObject` 型向けの弱参照）として登録または注入 |
| `@NonImplement` | 標準の `[Type]Impl` 命名規則やプロトコルマッピングを使わず、具象型で直接登録・検索 |
| `@Named("key")` | 標準の `[Type]Impl` 命名規則の代わりに指定したカスタムキーを使用して、依存性を登録または検索 |
| `@Ignore` | 特定の変数をDI注入および `@DeinitResource` クリーンアップ対象から除外 |

---

## スコープ (Scopes)

`Scope` は登録されたインスタンスのライフサイクルを制御します：

| スコープ | 説明 |
|----------|------|
| `.transient` | デフォルトのスコープ。解決のたびに新しいインスタンスを生成します。 |
| `.shared` | コンテナ全体で共有される単一のインスタンスを生成・キャッシュします。 |
| `.weak` | 弱参照（`AnyObject` / クラス型専用）として保持し、強参照がなくなると解放されるようにします。 |

---

## Container API

### 登録 (Register)

```swift
let container = Container()

// 具象型で登録（クロージャファクトリ）
container.register(impl: { RepositoryImpl() })

// プロトコルマッピングで登録
container.register(protocol: Repository.self, impl: { RepositoryImpl() })

// カスタムキーとスコープを指定して登録
container.register(customKey: "customRepo", protocol: Repository.self, impl: { RepositoryImpl() }, scope: .shared)
```

### 解決 (Resolve)

```swift
// 具象型で解決
let repo = try container.resolve(RepositoryImpl.self)

// プロトコルで解決
let repo = try container.resolve(RepositoryImpl.self, protocol: Repository.self)

// オプション解決（失敗時はnilを返す）
let repo = container.resolveOptional(RepositoryImpl.self)
let protocolRepo = container.resolveOptional(RepositoryImpl.self, protocol: Repository.self)

// カスタムキーで解決（オプショナルを返す）
let customRepo = container.resolve(impl: "customRepo", protocol: Repository.self, scope: .shared)
```

### 解除 (Unregister)

```swift
container.unregister(type: RepositoryImpl.self, protocol: Repository.self)
container.unregister(customKey: "customRepo", protocol: Repository.self, onlyShared: true)
container.clearAll()
```

---

## ライセンス

MIT
