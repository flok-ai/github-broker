# Broker API reference

[Starlight](https://starlight.astro.build/) with [starlight-openapi](https://starlight-openapi.vercel.app/getting-started/), styled by the shared [flok docs theme](https://github.com/flok-ai/docs-theme) so it matches the [Platform Services docs](https://flok-ai.github.io/platform-services/). Astro `7.4.13`, Starlight `0.42.8` and starlight-openapi `0.27.0` match the [platform-services reference package](https://github.com/flok-ai/platform-services/blob/main/docs-site/package.json). This is an independent npm package and lockfile; it has no TypeDoc or route middleware.

The theme is a Starlight plugin (`docsTheme()` in `astro.config.mjs`), installed from GitHub rather than a registry. It brings Tailwind, the design tokens, the flat sidebar and the starlight-openapi component overrides; this site adds no styles of its own. Change the look in the theme repository, not here. starlight-openapi must stay at the exact version the theme pins as a peer dependency, because the overrides depend on its internals. Site-specific settings stay in `astro.config.mjs`: title, GitHub link, sidebar items and the HTTP API method badges.

From the repository root on Node 24:

```sh
npm ci
npm ci --prefix docs-site
npm run docs:build
npm run docs:dev
```

- `docs:build` runs `scripts/generate-openapi.ts` and then Astro, producing `docs-site/dist/`.
- `docs:dev` regenerates the spec and starts Astro at <http://localhost:4000/github-broker/>. Restart after route-schema changes.
- `npm run preview --prefix docs-site` serves the built site for inspection.

The generator registers `@fastify/swagger` 9 before calling the same `registerAppRoutes` function as `buildApp`. Swagger's [compatibility table](https://github.com/fastify/fastify-swagger#compatibility) lists Fastify 5 support for version 9. Stub adapters throw if invoked; generation reads schemas without opening a socket or contacting Kubernetes/GitHub. It calls `ready()`, writes `app.swagger()` to ignored `docs-site/openapi.json`, and closes the app. Neither the spec nor build output is committed. No Swagger plugin or docs route is added to the running broker.

The token route's existing `preValidation` remains authoritative. Its documentation body schema describes `{}`, while its route-level validator compiler avoids AJV's mandatory-body behavior and preserves the existing absent-body contract. Swagger 9 also assumes body schemas are mandatory, so the generation script corrects that single OpenAPI `requestBody.required` flag. Response examples include every stable error code. Edit the actual route schemas, not the generated JSON; schemas must include `summary` and `description`. Run the root lint, typecheck, tests and `docs:build` before a PR.

The [docs workflow](../.github/workflows/docs.yaml) builds on PRs without deploying. Pushes to `main` and manual dispatch on `main` build and deploy to <https://flok-ai.github.io/github-broker/>. The human developer must enable **Settings → Pages → Source: GitHub Actions** once, and check the live site after merge; local builds do not verify publication. `site` and `base` in `astro.config.mjs` match that URL.

Starlight may report an empty `i18n` collection or missing custom `404` entry during a successful build. This site uses no translations or custom 404 page.
