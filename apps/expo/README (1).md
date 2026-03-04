# @bna-ui/expo

Expo test app used to visually verify all bna-ui components during development.

## What lives here (Expo-specific only)

```
apps/expo/
├── app/                  # Expo Router screens and layouts
│   ├── _layout.tsx
│   ├── (tabs)/
│   │   ├── index.tsx     # Component browser / demo launcher
│   │   ├── charts.tsx
│   │   ├── maps.tsx
│   │   └── ...
│   └── +not-found.tsx
├── components/           # Expo-only wrapper components (not shared)
│   └── ...
├── hooks/                # Runtime hooks (not templates)
│   └── ...
├── theme/                # Runtime theme config (not templates)
│   └── ...
└── assets/
```

## What comes from @bna-ui/shared

All component templates, demo files, hooks templates, theme templates, registry
definitions, and MDX docs are located in `packages/shared/templates/` and
referenced from there. **Do not duplicate them here.**

## Running

```bash
# From monorepo root
pnpm dev:expo

# Or from this directory
pnpm dev
```
