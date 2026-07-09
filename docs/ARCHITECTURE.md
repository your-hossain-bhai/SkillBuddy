# Technical Architecture & System Design: SkillBridge AI (SkillBuddy) 🏛️

## 1. Architectural Philosophy: Clean Architecture + Feature-First Modularization
SkillBridge AI (`https://github.com/your-hossain-bhai/SkillBuddy.git`) is built on **Strict Feature-First Clean Architecture**. Every major domain capability is encapsulated in its own directory under `lib/features/`, completely isolated from other modules and organized into three concentric rings:

```
               [ Presentation Layer (UI, Widgets, Riverpod AsyncNotifiers) ]
                                    │
                                    ▼
               [ Domain Layer (Pure Entities, Repositories Contracts, Enums) ]
                                    ▲
                                    │
               [ Data Layer (DTO Models, Remote Data Sources, Local Hive Cache) ]
```

### Layer Responsibilities
1. **Domain Layer (`lib/features/*/domain/`):**
   * Contains immutable Dart entities (`Freezed`), enums (`MentorMode`, `MessageSender`, `SubscriptionStatus`), and abstract repository interfaces (`AuthRepository`, `BdappsRepository`, `FeedRepository`, `RoadmapRepository`, `MentorRepository`, `ShowcaseRepository`).
   * **Zero External Dependencies:** No Flutter widgets, no Dio HTTP code, and no Hive database calls exist here.
2. **Data Layer (`lib/features/*/data/`):**
   * Implements the domain repository contracts (`*RepositoryImpl`).
   * Converts between raw JSON payloads (`JsonSerializable` DTO Models) and pure domain entities via `.toEntity()` and `.fromEntity()`.
   * Manages remote data sources (`DioClient` interceptors with `S1000` status verification) and local data sources (`Hive` high-speed `<16ms` storage).
3. **Presentation Layer (`lib/features/*/presentation/`):**
   * **State Controllers:** Built using `Riverpod 2.0 AsyncNotifier` (`@riverpod`). Manages reactive UI states (`AsyncLoading`, `AsyncData`, `AsyncError`).
   * **Widgets & Screens:** Pure UI components driven entirely by state providers. Never invokes API endpoints or raw data sources directly!

---

## 2. Navigation Architecture: Responsive Shell (`GoRouter`)
SkillBridge AI utilizes `GoRouter` (`lib/app/router/app_router.dart`) with `StatefulShellRoute.indexedStack`. This provides an instant, state-preserving multi-branch navigation experience across 5 core tabs:
* Branch 0 (`/feed`): Verifiable Check-In Feed (`FeedScreen`)
* Branch 1 (`/roadmaps`): AI Adaptive DAG Roadmaps (`RoadmapScreen`)
* Branch 2 (`/mentor`): 24/7 AI RAG Engineering Mentor (`MentorScreen`)
* Branch 3 (`/showcase`): Verified Project Showcase & AI Matchmaking (`ShowcaseScreen`)
* Action Redirect (`/subscription`): bdapps Paywall & Subscription Settings (`SubscriptionSettingsScreen`)

---

## 3. Data Flow Diagram: RAG & Carrier Billing Lifecycle
```mermaid
sequenceDiagram
    autonumber
    actor Dev as Developer (Fahim Rahman)
    participant UI as Flutter Presentation Layer
    participant Ctrl as Riverpod AsyncNotifier
    participant Repo as Clean Architecture Repository
    participant Cache as Local Hive Vault (<16ms)
    participant bdapps as bdapps Carrier Gateway
    participant AI as Gemini 2.5 Pro (pgvector RAG)

    Dev->>UI: Enter Phone (01812345678) & Click Subscribe (BDT 5/Day)
    UI->>Ctrl: sendOtp(phoneNumber)
    Ctrl->>Repo: requestOtp(phoneNumber)
    Repo->>bdapps: POST /otp/request {applicationId, password, subscriberId}
    bdapps-->>Repo: {statusCode: "S1000", statusDetail: "Success"}
    Repo-->>Ctrl: AsyncData(BdappsSubscriptionEntity)
    Ctrl-->>UI: Display OTP Verification Modal

    Dev->>UI: Submit 6-Digit OTP & Confirm Paywall
    UI->>Ctrl: verifyOtpAndSubscribe(otp, BDT 5/Day)
    Ctrl->>Repo: verifyOtp(otp) -> sendSubscription(action: 1)
    Repo->>bdapps: POST /subscription/send {action: 1, amount: 5.0}
    bdapps-->>Repo: {statusCode: "S1000", statusDetail: "Subscribed successfully"}
    Repo->>Cache: Persist SubscriptionStatus.active
    Repo-->>Ctrl: Updated Subscription State
    Ctrl-->>UI: Unlock 24/7 RAG Mentor & AI Roadmaps!

    Dev->>UI: Ask RAG Mentor: "Explain S1000 carrier status check"
    UI->>Ctrl: sendUserMessage(message, mode: ARCHITECTURE)
    Ctrl->>Repo: sendMessage(message, mode: ARCHITECTURE)
    Repo->>Cache: Optimistic Hydration (Instant UI Bubble)
    Repo->>AI: Query /mentor Edge Function (pgvector cosine search)
    AI-->>Repo: RAG Synthesized Architecture Response
    Repo->>Cache: Save AI Message to Chat History
    Repo-->>Ctrl: AsyncData(List<ChatMessageEntity>)
    Ctrl-->>UI: Render JetBrains Mono Syntax Code Bubble
```

---

## 4. Error Handling & Exception Guard Rails
All network and database operations inside repository implementations are wrapped inside explicit `try / catch` guards that map raw errors to our domain `AppException` hierarchy (`lib/core/errors/app_exceptions.dart`):
* `AppException.api(message, statusCode)`: Mapped whenever `response.data['statusCode'] != 'S1000'` (e.g., `E1000 Internal Error`, `E1351 Insufficient Balance`).
* `AppException.network()`: Mapped on `DioExceptionType.connectionTimeout` or `receiveTimeout`.
* `AppException.unauthorized()`: Mapped on `401 / 403` token expiration.
* `AppException.unknown()`: Catch-all fail-safe to guarantee no application crashes occur during evaluation judging.
