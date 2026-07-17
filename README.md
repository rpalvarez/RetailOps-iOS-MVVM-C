# RetailOps iOS — MVVM + Coordinator

RetailOps is a non-commercial, mock-first portfolio application that demonstrates how I organize a production-style iOS codebase. Its domain is a small independent retailer: staff can authenticate, inspect inventory, receive live orders, progress fulfilment, and configure operational alerts. No proprietary code or data is included.

The app runs without credentials or a backend. Use the prefilled demo login; the password only needs four characters. Mock services deliberately include short delays so loading states are visible.

## Architecture

```mermaid
flowchart TD
    A[SwiftUI Views] --> VM[Observable View Models]
    VM --> C[Coordinator / NavigationPath]
    VM --> RP[Repository Protocols]
    C --> DI[AppContainer / Composition Root]
    DI --> RP
    RP --> API[REST API Service]
    RP --> WS[WebSocket Order Stream]
    RP --> CD[Core Data Cache]
    API -. production adapter .-> URL[URLSession]
    WS -. AsyncStream .-> URL
    VM -. search debounce .-> CB[Combine]
    A -. haptic bridge .-> UI[UIKit]
```

The dependency direction points inward: features know domain protocols and models, while concrete infrastructure is assembled once in `AppContainer`. The default composition is mock-first; switch to `URLSessionRetailAPIService` and `URLSessionOrderSocketService` in the composition root when endpoints are available.

## Folder responsibilities

| Folder | Responsibility |
| --- | --- |
| `RetailOps/App` | Application entry point, dependency composition, and coordinator |
| `RetailOps/Domain` | Framework-light models, errors, and dependency contracts |
| `RetailOps/Data` | REST/WebSocket adapters, repositories, Core Data, preferences, and mocks |
| `RetailOps/Features` | Feature views and view models for authentication, inventory, orders, and settings |
| `RetailOps/UI` | Shared presentation helpers and UIKit interoperability |
| `RetailOpsTests` | View-model, repository/service, and coordinator tests |
| `RetailOpsUITests` | Critical-path UI test for authentication and dashboard presentation |
| `Scripts` | Deterministic Xcode project generation for maintainers |

## Navigation strategy

`AppCoordinator` owns authentication state and a `NavigationPath`. Typed `AppRoute` values represent product details, order management, and settings. Views emit intent through closures instead of pushing destinations themselves. This keeps routing testable, prevents view models from importing SwiftUI navigation types, and leaves room for deep-link parsing at the coordinator boundary.

Tabs contain the two primary operational flows. Detail screens share the coordinator's navigation stack. Signing out resets both the session state and path, avoiding stale protected screens.

## Dependency injection

Constructor injection is used throughout. `AppContainer` is the composition root and supplies protocol-typed repositories and preferences. Repositories receive their service and persistence dependencies the same way. Tests inject small spies/stubs without a third-party DI framework.

This is intentionally explicit: a service locator or annotation-based container would reduce initializer plumbing but hide dependencies and add machinery before the project needs scoped lifetimes or a much larger object graph.

## Data, concurrency, and failure behavior

- `URLSessionRetailAPIService` uses `async/await`, typed decoding, HTTP validation, and maps transport failures to domain errors.
- `URLSessionOrderSocketService` converts WebSocket messages to `AsyncStream<Order>` and cancels the socket with its consumer.
- `DefaultProductRepository` is an actor. It reads cached inventory first, refreshes on demand, persists successful responses, and falls back to Core Data after network failure.
- Combine is used only where its operators add value: debouncing and composing inventory search input with the latest product collection.
- View models expose explicit loading and error state; screens provide retry actions where recovery is useful.

## Testing strategy

- View-model tests cover success and user-facing errors without timing-dependent networking.
- Repository/service tests verify persistence behavior and mock authentication validation.
- Coordinator tests verify typed route mutation and secure reset on sign-out.
- The UI test exercises the highest-value launch/login/dashboard path through accessibility identifiers.
- GitHub Actions builds and runs tests on an iOS Simulator for pushes and pull requests.

For a larger product I would add deterministic image snapshot tests (for Dynamic Type, dark mode, and error/loading variants) using `swift-snapshot-testing`. This sample uses a dependency-free UI test to keep first-run setup small.

## Trade-offs and alternatives

- **Single application target:** folders provide clear boundaries without slowing exploration. As teams and build times grow, Domain, Data, and Features can become Swift packages with the same dependency direction.
- **Core Data, programmatic model:** avoids binary/model-version noise in a compact sample and remains easy to test in memory. SwiftData is terser, but Core Data shows explicit repository isolation and supports older migration strategies.
- **Mock-first runtime:** makes evaluation reliable and offline. Production adapters are included but authentication/token refresh, certificate policy, and actual endpoint schemas require a real backend contract.
- **Lightweight coordinator:** `NavigationPath` is sufficient for current flows. A state-machine coordinator would be preferable for complex deep links, restoration, or multi-window navigation.
- **AsyncStream for sockets:** naturally models a stream with structured cancellation. Combine publishers could be useful if multiple independent subscribers needed replay, buffering, or richer operator chains.
- **UserDefaults preferences:** appropriate for non-sensitive booleans. Tokens would belong in Keychain, not this store.

## Run locally

Requirements: macOS with Xcode 16 or newer and an iOS 17+ simulator.

1. Clone `https://github.com/rpalvarez/RetailOps-iOS-MVVM-C.git`.
2. Open `RetailOps.xcodeproj`.
3. Select the `RetailOps` scheme and an iOS simulator.
4. Press **Run** (`⌘R`).
5. Use the prefilled email and password, then select **Sign In**.

No packages, API keys, or code generation are needed to run the committed project. If source files are added, regenerate the project with `ruby Scripts/generate_project.rb` (the `xcodeproj` Ruby gem is required only for regeneration).

Run tests from Xcode with `⌘U`, or from Terminal:

```sh
xcodebuild test \
  -project RetailOps.xcodeproj \
  -scheme RetailOps \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  CODE_SIGNING_ALLOWED=NO
```
