# @bna-ui/shared

Single source of truth for all content that was previously duplicated across the `cli`, `expo`, and `docs` repos.

## Structure

```
packages/shared/
├── templates/
│   ├── components/
│   │   ├── ui/          # All UI component source templates (accordion, button, etc.)
│   │   └── charts/      # All chart component templates
│   ├── demo/            # All demo variant files (per-component demo folder)
│   ├── hooks/           # Shared hook source files
│   ├── theme/           # colors.ts, globals.ts, theme-provider.tsx
│   ├── registry/        # Registry .ts definitions (per-component)
│   └── docs/            # MDX documentation files
```

## Who uses this?

| Consumer | How |
|---|---|
| `packages/cli` | Reads `templates/` at build time; copies files into user projects via `bna-ui add` |
| `apps/expo` | Symlinks or copies from `templates/` for local component testing |
| `apps/docs` | Reads `templates/demo/` and `templates/docs/` to render the documentation site |

## Adding a new component

1. Add the component template to `templates/components/ui/<name>.tsx`
2. Add chart template to `templates/components/charts/<name>.tsx` (if applicable)
3. Add demo variants to `templates/demo/<name>/`
4. Add registry definition to `templates/registry/<name>.ts`
5. Add MDX docs to `templates/docs/components/<name>.mdx`
6. Update `templates/registry/index.ts`

Everything else (CLI commands, Expo test screen, docs site rendering) picks it up automatically.
