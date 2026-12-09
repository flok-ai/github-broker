import starlight from '@astrojs/starlight'
import docsTheme from '@flok-ai/docs-theme'
import { defineConfig } from 'astro/config'
import starlightOpenAPI, { openAPISidebarGroups } from 'starlight-openapi'

export default defineConfig({
  site: 'https://flok-ai.github.io',
  base: '/github-broker',
  server: { port: 4000 },
  integrations: [
    starlight({
      title: 'GitHub token broker',
      lastUpdated: true,
      social: [
        {
          icon: 'github',
          label: 'GitHub',
          href: 'https://github.com/flok-ai/github-broker',
        },
      ],
      plugins: [
        // Shared flok styles, flat sidebar and HTTP API component overrides.
        docsTheme(),
        starlightOpenAPI([
          {
            base: 'http-api',
            schema: './openapi.json',
            sidebar: {
              label: 'HTTP API',
              collapsed: false,
              operations: { badges: true },
            },
          },
        ]),
      ],
      sidebar: [
        { slug: 'index' },
        { slug: 'configuration' },
        { slug: 'github-issuer' },
        { slug: 'kubernetes-adapters' },
        ...openAPISidebarGroups,
      ],
    }),
  ],
})
