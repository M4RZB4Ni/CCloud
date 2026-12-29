# Security Policy

## Scope and supported versions

This policy covers the `M4RZB4Ni/CCloud` fork: the original native Android client and the separate Flutter Web/PWA client as it develops. Security fixes are considered for the current default branch and any explicitly maintained releases; historical upstream versions and third-party services are not represented as supported by this fork. No release or response-time commitment is implied.

## Reporting a vulnerability

Please report suspected vulnerabilities privately using GitHub's [Security tab](https://github.com/M4RZB4Ni/CCloud/security), via **Report a vulnerability** if the repository offers private vulnerability reporting. If unavailable, contact the fork maintainer through an independently verified private channel. Do not disclose exploit details, credentials, personal data or affected media URLs in a public issue or PR.

Include the affected component/version or commit, a concise description, impact, safe reproduction steps using synthetic data, and relevant sanitized evidence. Share only information needed to reproduce the problem. Avoid accessing other users' data, testing systems without permission, or causing disruption. Coordinate disclosure with the maintainer; reports concerning an upstream service should be directed privately to that service's authorized security contact.

## Security and privacy requirements

### API, authentication and media

- Treat provider APIs, responses, URLs, metadata and user input as untrusted. Validate schemas, lengths and allowed URL schemes/origins; do not execute returned markup or scripts. Keep user-supplied media URLs separate from trusted configuration.
- Communicate using HTTPS and valid certificates in production. Do not disable TLS validation, weaken authentication, bypass CORS, DRM or access controls, or add an intermediary to circumvent provider restrictions.
- Never embed private upstream app keys, access tokens, service credentials or signing secrets in Dart, JavaScript, assets, manifests, build flags, URLs, source history, screenshots, logs or CI artifacts. A browser application is not a trusted secret store: only provider-approved public client configuration may be shipped. Do not expose resolved or credential-bearing URLs in errors.
- Use only authorized API access and media for browsing, playback and downloads. The MIT software license does not grant rights to third-party services or media. Use synthetic fixtures and a self-created silent test clip when possible.

### Browser/PWA and local data

- Keep personal favorites and watch history local by default, collect only necessary data and provide clear/delete controls. Do not retain private credentials or sensitive media URLs indiscriminately.
- Restrict service-worker caching to versioned, intended app-shell/static assets. Avoid caching authenticated responses, tokens or media indiscriminately; handle update, offline/reconnect and cache migration safely. Do not weaken certificate trust for device testing.
- Validate external navigation and download destinations; avoid open redirects, unsafe schemes, untrusted file paths and misleading download success. Browser permissions and save prompts must be respected. No hidden file indexing or background transfer service.

### Dependencies, build and GitHub Actions

- Keep Flutter/Dart, Gradle and dependency versions reproducible; review dependency changes and security advisories. Maintain lockfiles as appropriate, and scope CI changes to the affected client.
- Use least-privilege workflow permissions and trusted, pinned actions. Run untrusted PR builds/tests with read-only tokens and no sensitive secrets. Never execute PR-controlled code via a privileged `pull_request_target` workflow. Treat PR titles, comments, code and external data as untrusted; do not interpolate them into privileged shell commands or disclose credentials to review agents.
- Store necessary CI credentials in approved secret management, not in source, and rotate exposed credentials. Avoid printing secrets in logs. Prefer deterministic local fixtures and restricted test environments; no unauthorized provider calls or public deployment in PR workflows.
- Do not commit sensitive configuration, private keys, local paths, personal data or generated artifacts. Review the diff, tests and relevant security risks before merge.

## Review checklist

For changes affecting trust boundaries, reviewers should verify input validation, authentication/authorization, transport, data retention, error/log redaction, resource usage, dependency/update safety and least-privilege workflow behavior. Report findings with an exact code reference and reproducible, non-sensitive evidence. Do not claim security or runtime checks passed unless actually performed.
