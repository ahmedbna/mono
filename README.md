# bna-ui

A component library for React Native and Expo, inspired by shadcn/ui.

## Monorepo structure

```
bna-ui/
├── packages/
│   ├── cli/          # npm package — "bna-ui" CLI (add components, init, convex)
│   └── shared/       # Single source of truth — templates, demo, hooks, theme, registry, docs
├── apps/
│   ├── expo/         # Expo test app — visually verify components during development
│   └── docs/         # Next.js docs site — bna-ui.com
├── turbo.json
├── pnpm-workspace.yaml
└── package.json
```

## Getting started

```bash
# Install dependencies for all packages
pnpm install

# Run the Expo test app
pnpm dev:expo

# Run the docs site
pnpm dev:docs

# Build the CLI
pnpm cli:build
```

## Adding a new component

All shared content lives in **`packages/shared/templates/`**. To add a new component:

1. `packages/shared/templates/components/ui/<name>.tsx` — component source
2. `packages/shared/templates/demo/<name>/` — demo variants
3. `packages/shared/templates/registry/<name>.ts` — registry definition
4. `packages/shared/templates/docs/components/<name>.mdx` — documentation

The CLI, Expo app, and docs site all consume from `packages/shared`. No duplication needed.

## Publishing the CLI

```bash
pnpm changeset          # describe the change
pnpm changeset version  # bump versions
pnpm release            # build + publish to npm
```

## License

MIT
