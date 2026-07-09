# Product Requirements Document (PRD): SkillBridge AI (SkillBuddy) 🚀

## 1. Vision & Executive Problem Statement
Millions of aspiring software engineers and solo learners spend months watching passive video tutorials without ever building verifiable, production-ready applications or joining real-world software teams. Meanwhile, startup founders and software consultancies struggle to identify self-motivated developers with genuine clean coding habits and accountability.

**SkillBridge AI (SkillBuddy)** (`https://github.com/your-hossain-bhai/SkillBuddy.git`) solves this two-sided market failure by creating a **Carrier-Verified Engineering Ecosystem**. By integrating **bdapps Telco Carrier Billing (`BDT 5/Day`)**, verifiable daily check-in accountability feeds, Gemini 2.5 Pro adaptive Directed Acyclic Graph (DAG) roadmaps, 24/7 pgvector RAG mentorship, and cosine similarity team matchmaking, we transform solo learners into verified co-founders and senior software engineers.

---

## 2. Core Target Personas
1. **The Solo Bangladeshi Developer (`Fahim Rahman`):** Needs structured engineering habits, instant OTP onboarding, and affordable daily micro-billing (`BDT 5/Day`) via Robi/Airtel without requiring international credit cards.
2. **The Senior Clean Architect (`Nafisa Kamal`):** Seeks verifiable proof of code quality (`AI Portfolio Score 0–100`) and wants to connect with startup co-founders who understand Riverpod and SOLID boundaries.
3. **The National App Evaluation Panel / CTO Judge:** Requires instant zero-config evaluation (`<16ms` local hydration), rigorous status code `S1000` validation checks, and mandatory 1-click unsubscription compliance (`action: 0`).

---

## 3. Detailed Feature Epics Specification

### Epic 1: Dual Onboarding & bdapps Carrier Billing Paywall (`lib/features/auth/` & `subscription/`)
* **Requirements:**
  * Support Dual Onboarding: SaaS Web platform (`https://skillbridge.ai`) and native Android Mobile application (`Fahim Rahman`).
  * Integrate bdapps carrier billing (`developer.bdapps.com`) offering a **BDT 5/Day (+ VAT)** subscription tier.
  * Provide explicit SMS OTP verification endpoints (`/otp/request` and `/otp/verify`) with phone number regex validation (`^01[3-9]\d{8}$`).
  * Enforce strict `S1000` status code verification across all API payloads.
  * Provide a 1-click **"Cancel Subscription (Unsubscribe)"** button (`action: 0`) in settings to guarantee zero subscriber lock-in.

### Epic 2: Verifiable Daily Check-In Feed & Streak Engine (`lib/features/feed/`)
* **Requirements:**
  * Public engineering feed where developers log daily check-in posts (`CheckInPostEntity`).
  * Support rich tags (`#CleanArchitecture`, `#Flutter`, `#bdapps`, `#Riverpod`, `#pgvector`).
  * Require concrete engineering summaries and optional `JetBrains Mono` code diff snippets or verified GitHub PR links (`CheckInPostCard`).
  * Auto-calculate consecutive check-in streaks (`🔥 18d Streak`). Missing a check-in for >24 hours resets the streak.

### Epic 3: AI Adaptive DAG Roadmaps (`lib/features/roadmap/`)
* **Requirements:**
  * Synthesize dynamic learning roadmaps (`RoadmapEntity`) using **Google Gemini 2.5 Pro** via Supabase Edge Functions.
  * Structure roadmaps as Directed Acyclic Graphs (DAGs) with explicit node dependencies (`RoadmapMilestoneNode`).
  * Track completion percentages (`0% to 100%`) with local `Hive` optimistic sync.
  * Include a pre-seeded flagship path: **`Senior Android & Flutter Clean Architect Roadmap (bdapps Special)`**.

### Epic 4: 24/7 AI Engineering Mentor with pgvector RAG (`lib/features/mentor/`)
* **Requirements:**
  * Interactive engineering chat interface (`ChatMessageEntity`) powered by Gemini 2.5 Pro and PostgreSQL `pgvector ivfflat` vector indexing.
  * Support 4 modes: `General`, `Code Review` (SOLID checks), `Debug` (Stack trace parsing), and `Architecture RAG` (bdapps compliance rules).
  * Render copyable `JetBrains Mono` syntax code bubbles (`ChatBubbleWidget`) with quick suggestion prompt chips (`Explain bdapps S1000 response`, etc.).

### Epic 5: Verified Project Showcase & Cosine AI Matchmaking (`lib/features/showcase/`)
* **Requirements:**
  * Allow developers to publish verified GitHub startup projects (`ProjectShowcaseEntity`) with `aiPortfolioScore` rankings (`0–100`).
  * Toggle `🤝 Seeking Co-Founders` and specify needed open roles (`Senior Mobile Lead`, `RAG Specialist`).
  * Execute cosine similarity matching when clicking `🎯 AI Matchmaking with My Profile`, displaying exact percentage scores (`96% AI Match`) and natural language rationale.

---

## 4. Non-Functional Requirements (NFRs)
* **Performance:** Optimistic UI state updates must complete in `<16ms` (60 FPS rendering) via `Hive` local cache hydration.
* **Resilience:** All network failures or timeouts must be caught by `AppException` error boundary interceptors without crashing or showing blank screens.
* **Design Excellence:** Glassmorphic modern dark theme (`obsidianBackground: #0A0D14`, `surfaceCard: #131824`, `bdappsEmerald: #10B981`, `accentIndigo: #6366F1`) tailored to wow evaluation judges at first glance.
