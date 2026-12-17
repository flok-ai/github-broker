---
title: Configuration and access policy
description: Who may request a token, which permissions each role gets, the repository allowlist file and the broker's environment variables.
---

:::caution[Check the repository for the latest]
This page repeats parts of the repository README. The repository is the source of truth, so check [flok-ai/github-broker](https://github.com/flok-ai/github-broker) directly for the latest content.
:::

The broker takes no scope from the caller. The caller's pod identity and the allowlist decide the repository, and the ServiceAccount decides the permissions. The HTTP contract, request validation and error codes are in the [HTTP API reference](../http-api/).

## Caller requirements

A pod can request a token when all of these hold:

| Requirement | Value |
|---|---|
| Namespace | `agents` |
| ServiceAccount | `planner`, `coder`, `reviewer`, `foreman` or `run-reporter`. Other ServiceAccounts are denied. |
| Token | Projected ServiceAccount token with audience `token-broker` |
| Pod annotation | `flok-ai.com/repo: owner/repo`, an exact match for a slug in the allowlist |

The pod's UID and ServiceAccount must also match the token's claims, as returned by the TokenReview.

## Roles

| ServiceAccount | Issued permissions |
|---|---|
| `planner` | `contents: read`, `issues: read` |
| `coder` | `contents: write`, `pull_requests: write`, `issues: read` |
| `reviewer` | `contents: read`, `pull_requests: write`, `issues: read` |
| `foreman` | `contents: read`, `issues: read` |
| `run-reporter` | `pull_requests: read` |

Every token is limited to the one repository from the pod's annotation. Reviewers can post comment reviews on pull requests opened by the same GitHub App. GitHub reserves approvals and requests for changes for reviewers other than the pull request author.

## Repository allowlist

The allowlist is a YAML file, `repos.flok.yaml`, that the broker reads once at startup. On Kubernetes it is mounted from the `github-broker-repos` ConfigMap. It is a nonempty list; each entry has exactly these fields:

| Field | Value |
|---|---|
| `name` | Display name, a nonempty string |
| `slug` | Unique `owner/repo` slug that pods put in the `flok-ai.com/repo` annotation |
| `repositoryId` | Positive integer. Get it with `gh api repos/<owner>/<repo> -q .id`. |
| `installationId` | Positive integer, the end of the GitHub App's installation URL for the repository |

```yaml
- name: Example service
  slug: example-org/example-service
  repositoryId: 123456789
  installationId: 987654321
```

The broker refuses to start when the file is unreadable, is not valid YAML, is empty or not a list, has an entry with missing, extra or malformed fields, or repeats a slug. Its diagnostics are fixed messages that do not include the supplied values. After changing the file, apply the updated ConfigMap and restart the Deployment.

## Environment variables

| Variable | Requirement / default |
|---|---|
| `GH_APP_ID` | Required numeric App ID from the GitHub App's settings page. Not the installation ID and not the Client ID. |
| `GH_APP_PRIVATE_KEY_PATH` | Required path to a readable RSA PEM key file |
| `GH_REPOS_CONFIG_PATH` | Path to the allowlist. Defaults to `./repos.flok.yaml` relative to the working directory. |
| `KUBERNETES_API_URL` | HTTPS origin. Defaults to `https://kubernetes.default.svc`. |
| `KUBERNETES_SERVICE_ACCOUNT_TOKEN_PATH` | Defaults to `/var/run/secrets/kubernetes.io/serviceaccount/token` |
| `NODE_EXTRA_CA_CERTS` | Set before Node starts. In the cluster, `/var/run/secrets/kubernetes.io/serviceaccount/ca.crt`. |
| `HOST` / `PORT` | `127.0.0.1` / `3000`. The container image sets `HOST` to `0.0.0.0`. |

Startup reads the GitHub App key and the allowlist before any GitHub or Kubernetes request. The [issuer](../github-issuer/) and [Kubernetes adapter](../kubernetes-adapters/) pages describe the individual settings in more detail. Deployment steps and cluster prerequisites are in the [repository README](https://github.com/flok-ai/github-broker#configuration-and-deployment).
