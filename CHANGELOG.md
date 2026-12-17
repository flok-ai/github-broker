# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- Read-only broker roles for `foreman` (`contents: read`, `issues: read`) and `run-reporter` (`pull_requests: read`). ([#49](https://github.com/flok-ai/github-broker/issues/49))

### Changed

- Pushing a `v*.*.*` tag publishes the release image to ACR, matching `platform-services`. The version tag has no `v` prefix (`0.3.0`). This replaces the manually dispatched Release workflow, which never published an image. ([#46](https://github.com/flok-ai/github-broker/issues/46))

## [0.3.0] - 2026-12-08

Reviewer role, file-based repository allowlist and delivery workflows.

### Added

- `reviewer` role for pod ServiceAccounts, with `contents: read`, `pull_requests: write` and `issues: read`. Reviewers can post comment reviews on pull requests opened by the same GitHub App; GitHub reserves approvals for other users. ([#38](https://github.com/flok-ai/github-broker/pull/38), [#24](https://github.com/flok-ai/github-broker/issues/24))
- `make deploy` renders the manifests, publishes the allowlist ConfigMap and waits for the rollout. It fails early when `manifests/.env` lacks a required value. ([#40](https://github.com/flok-ai/github-broker/pull/40), [#42](https://github.com/flok-ai/github-broker/pull/42))
- Separate CI, deployment and release workflows. The Release workflow re-tags an existing ACR image for a version tag. Qlty checks and coverage run alongside the native checks. ([#37](https://github.com/flok-ai/github-broker/pull/37), [#29](https://github.com/flok-ai/github-broker/pull/29), [#25](https://github.com/flok-ai/github-broker/pull/25), [#30](https://github.com/flok-ai/github-broker/pull/30), [#31](https://github.com/flok-ai/github-broker/pull/31))
- Docs site uses the shared [flok docs theme](https://github.com/flok-ai/docs-theme). ([#43](https://github.com/flok-ai/github-broker/pull/43), refs [#12](https://github.com/flok-ai/github-broker/issues/12))
- Allowlist entries for `flok-ai/infrastructure` and `julie-ng/flok-eval-target`. ([#44](https://github.com/flok-ai/github-broker/pull/44), [#41](https://github.com/flok-ai/github-broker/pull/41))

### Changed

- **Breaking:** the broker reads the pod's repository from the `flok-ai.com/repo` annotation instead of `ai-native-sdlc/repository`. The value is unchanged. A pod that carries only the old key is denied with 403 `assignment_denied`. Deploy together with the workflows that set the new annotation. ([#36](https://github.com/flok-ai/github-broker/pull/36), [#35](https://github.com/flok-ai/github-broker/issues/35))
- **Breaking:** the repository allowlist is a YAML file, `repos.flok.yaml`, mounted from the `github-broker-repos` ConfigMap. The path defaults to `./repos.flok.yaml` and can be set with `GH_REPOS_CONFIG_PATH`. Each entry has `name`, `slug`, `repositoryId` and `installationId`; the broker refuses to start on an invalid file or duplicate slugs. The `GH_REPOSITORIES` environment variable is no longer read. ([#33](https://github.com/flok-ai/github-broker/pull/33), [#23](https://github.com/flok-ai/github-broker/issues/23))
- Docs site moved to the flok-ai GitHub Pages base path. The package is named `github-broker` and the GitHub API user agent is `flok-github-broker`. ([#21](https://github.com/flok-ai/github-broker/pull/21), [#20](https://github.com/flok-ai/github-broker/issues/20))
- README refocused on deployment and use; decisions and live verification moved to `docs/`. ([#34](https://github.com/flok-ai/github-broker/pull/34))
- Runtime image uses the numeric user `1000:1000`. ([#28](https://github.com/flok-ai/github-broker/pull/28))

### Fixed

- Docs-site dependencies patched for Astro and `form-data` advisories; ESLint and typescript-eslint upgraded for a `minimatch` advisory (development only). ([#28](https://github.com/flok-ai/github-broker/pull/28))

### Internal

- Reduced function complexity in the Kubernetes adapters, GitHub token issuer and token route, with new tests for input validation. No behavior change. ([#26](https://github.com/flok-ai/github-broker/pull/26), [#27](https://github.com/flok-ai/github-broker/pull/27))

## [0.2.0] - 2026-11-20

Relicensed for the move to [flok](https://github.com/flok-ai).

### Changed

- License changed from MIT to the GNU Affero General Public License v3.0 only (AGPL-3.0-only). Copies, modified versions and network deployments must keep the attribution in `NOTICE`. Versions up to and including 0.1.0 remain MIT.

### Added

- `NOTICE` with the attribution term, `REUSE.toml` and `CONTRIBUTING.md`.

## [0.1.0] - 2026-11-20

Initial release: just-in-time GitHub tokens for agent pods, scoped to the pod's role and one repository. Deployed and verified live on AKS on 2026-11-18.

### Added

- Fastify service bootstrap with TypeScript on Node 24 ([#1](https://github.com/julie-ng/ai-native-sdlc-github-broker/pull/1)).
- `POST /v1/github-token`: exchanges a pod's projected Kubernetes token for a GitHub installation token. Role comes from the ServiceAccount, repository from a pod annotation checked against an allowlist; callers cannot choose either ([#9](https://github.com/julie-ng/ai-native-sdlc-github-broker/pull/9)).
- Scoped token minting through the GitHub App: planner gets read-only access, coder can push and open pull requests; one repository per token ([#13](https://github.com/julie-ng/ai-native-sdlc-github-broker/pull/13)).
- Kubernetes adapters: TokenReview with a dedicated audience, and lookup of the bound pod ([#15](https://github.com/julie-ng/ai-native-sdlc-github-broker/pull/15)).
- Container image, Kubernetes manifests and CI publishing to the registry ([#16](https://github.com/julie-ng/ai-native-sdlc-github-broker/pull/16)).
- API reference site on GitHub Pages ([#11](https://github.com/julie-ng/ai-native-sdlc-github-broker/pull/11)).
- Live verification record: 9 of 9 checks passed in the cluster ([#17](https://github.com/julie-ng/ai-native-sdlc-github-broker/pull/17)).

### Security

- Upstream errors and tokens are never logged or returned; requests with a body or query string are rejected.

[0.3.0]: https://github.com/flok-ai/github-broker/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/julie-ng/ai-native-sdlc-github-broker/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/julie-ng/ai-native-sdlc-github-broker/releases/tag/v0.1.0
