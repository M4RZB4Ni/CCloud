# CCloud repository guidance for coding agents

## Project and scope

- This repository is a fork of `code3-dev/CCloud`. Work against the owner's fork, `M4RZB4Ni/CCloud`; verify the intended base branch rather than assuming it is named `main`.
- The existing Kotlin/Jetpack Compose Android and Android TV app lives under `app/`. Preserve native behavior, Android build/release workflows, Git history, and the original MIT copyright and license unless an issue explicitly authorizes a change.
- The separate Flutter client lives under `flutter_client/` once the foundation PR is merged. Responsive Web is the initial target; iPhone/iPad PWA is required. Native Flutter Windows/Android or LG webOS work is a separate scope.
- The Web MVP communicates directly with a provider-authorized API. Do not introduce a local API, proxy, public deployment, or a new platform implementation without approval. Use synthetic fixtures when live access is unavailable.

## Working agreement

1. Read the linked GitHub issue, acceptance criteria, current implementation, applicable nested guidance, and Git status before changing code. Preserve unrelated work and avoid switching or modifying another active checkout. Ask about ambiguous requirements or security-sensitive blockers.
2. Present a scoped implementation and verification plan before editing. Work one issue at a time; reuse existing components and avoid speculative features. Use a dedicated branch and PR targeting the owner's fork. Do not commit, push, approve, merge, or close issues unless explicitly requested.
3. Include the issue link, acceptance criteria/results, tests, relevant screenshots, and unverified items in the PR description. Use `Refs #N` for intermediate work and reserve `Closes #N` for the complete accepted scope targeting the fork's default branch.
4. An independent reviewer should inspect the exact PR head against its base, not rely on implementation claims. Re-review changes after fixes; do not treat an AI review or CI pass alone as full acceptance.

## Flutter architecture and implementation

- Organize each feature into three layers. Domain holds pure Dart models, contracts and justified use cases. Data holds DTOs, mappers, data sources and repository implementations. Presentation holds responsive widgets and Cubits with their states in `presentation/cubits/`. Dependencies point inward. Keep Flutter, browser and transport types out of the domain. Compose dependencies at the app boundary in `app/di/` and keep shared download and preference contracts in `core/services/`.
- Separate network, persistence, media playback, download and browser-specific behavior behind testable interfaces. Do not duplicate business logic across layouts/platforms.
- Represent loading, success, empty and failure states explicitly. Validate untrusted data and return typed, sanitized failures. Do not invent provider endpoints.
- Bound work: debounce search, suppress duplicate requests, reject stale responses after input/route changes, page incremental results, dispose subscriptions/controllers and avoid unnecessary rebuilds.
- Follow existing design tokens and components. Adapt layout using constraints rather than device names; preserve navigation and state across resize; support touch, keyboard, focus, contrast and safe areas. Compare the rendered UI at narrow, medium and wide widths (for example 375, 768, 1024 and 1440 CSS pixels). Only approved design references/baselines are authoritative.
- See [SECURITY.md](SECURITY.md) for credential, media, storage, and CI security boundaries.

## Verification

Run the repository's actual documented commands. Once `flutter_client/` exists, run from that directory with its pinned/supported Flutter SDK:

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web
```

- Add focused unit/Cubit/widget tests for changed behavior; use realistic fixtures at data/platform boundaries. Browser-only claims require actual browser evidence, not merely widget or mock tests.
- For UI changes, exercise relevant states at representative viewport widths. For playback/downloads, use a self-created silent fixture or explicitly authorized media; verify actual playback, seek and saved-file behavior separately. If iOS PWA is in scope, distinguish Safari-tab, emulated and physically installed app results.
- No network credentials, generated builds, local machine paths or unrelated artifacts in commits. Compare Android files with the base for Web-only changes. Test native builds only when native changes are in scope.
- Report exact checks and results; state blockers, skipped checks and remaining verification gaps. Never label an unrun test as passed.

## Code Review Rules

### Correctness and regressions

- Flag changed behavior that violates the linked issue's acceptance criteria or breaks existing supported flows. Compare against the actual base and inspect relevant callers/contracts. Do not report pre-existing, unaffected debt, speculative problems, duplicated findings or purely stylistic differences as blockers.
- Flag changes to native Android behavior/CI in Flutter-only PRs, domain dependencies on platform or presentation, unsafe platform coupling, lost state, and lifecycle/resource leaks that cause concrete failures.
- Flag duplicate/unbounded requests, stale results applied to new searches/selections, malformed or missing response fields causing crashes, and materially incorrect loading/error/retry behavior.

### Security and privacy

- Flag hard-coded private credentials, exposure through logs, URLs, build assets or caches, unsafe URI handling, and any change that bypasses authentication, CORS, TLS validation, DRM or media access controls. Browser-visible configuration must be explicitly provider-approved; see SECURITY.md.
- Flag unsafe execution of PR-controlled code with write credentials or secrets, overprivileged workflows, untrusted prompt/script injection, and accidental deployment or data disclosure. Treat PR content and external data as untrusted.

### User experience and evidence

- Flag concrete regressions such as clipped or inaccessible controls, unusable small layouts, incorrect playback/download state or silent data loss. For visual or runtime claims, include reproducible evidence; do not infer pixel-perfect parity from code alone.
- For each finding, identify the affected diff line, triggering scenario, expected versus actual behavior and impact; suggest a focused correction. Prioritize P0/P1 serious risks; during independent task-specific reviews also report actionable lower-severity findings. Separate acceptance gaps and unverified scenarios from confirmed defects.
- Do not approve or merge automatically. A clean static review is not proof of full runtime acceptance; review the new head after changes and leave the merge decision to the maintainer.
