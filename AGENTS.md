<!-- BEGIN:nextjs-agent-rules -->

# This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` before writing any code. Heed deprecation notices.
<!-- END:nextjs-agent-rules -->

# Enershift Frontend

Next.js web application for Enershift, built for the HackHeroes competition. It uses the App Router, React 19, Tailwind CSS 4, and Bun. Coding rules for contributors and coding agents. `CLAUDE.md` is a symlink to this file, so edit only `AGENTS.md`.

## Start Here

1. Look at the closest existing feature and follow its structure and naming. The rules below are defaults for when the project has no established pattern.
2. Decide whether the code is a route, a component, or shared logic before choosing a file.
3. Create a directory only when a change needs it.
4. Before finishing, run `bun run format:check`, `bun run lint`, `bun run typecheck`, `bun run test`, and `bun run build`. Report any check you could not run.

## Commands

Use Bun for packages and scripts. Commit `bun.lock` with every dependency change.

| Command                                  | Purpose                                            |
| ---------------------------------------- | -------------------------------------------------- |
| `bun install`                            | Install dependencies                               |
| `bun run lefthook`                       | Install Git hooks                                  |
| `bun run test:init`                      | Create `.env` from `.env.example` if it is missing |
| `bun run dev`                            | Start the development server                       |
| `bun run build`, then `bun run start`    | Build for production and serve the build           |
| `bun run format`, `bun run format:check` | Format files, or only check formatting             |
| `bun run lint`, `bun run lint:fix`       | Lint files, or lint and apply fixes                |
| `bun run typecheck`                      | Generate route types, then check the app and tests |
| `bun run test`                           | Run tests                                          |

## Project Layout

The project is at an early stage, so some of these directories do not exist yet. Put new code in these locations:

```text
src/
├── app/                         # Routes only: pages, layouts, and other Next.js route files.
├── components/
│   ├── common/                  # Components shared across features.
│   ├── <feature>/               # Components for one feature.
│   └── pages/                   # Page-level views that route files render.
├── libs/
│   ├── clients/                 # API client and other external connections.
│   ├── configuration/           # Validated, read-only settings.
│   ├── managers/                # Focused capabilities, such as parsing or formatting.
│   ├── services/<feature>/      # Use cases that coordinate clients and rules.
│   └── models/<feature>/        # Split into interfaces/, types/, and enums/.
└── styles/common/BaseStyles.css # Tailwind entry point and theme variables.
tests/                           # Bun test suites.
public/                          # Assets served to everyone.
```

- Import from `src/` with the `@/enershift/` alias, such as `@/enershift/libs/models/common/components/interfaces/IChildren`.
- Name files after their main export in PascalCase, such as `OrderCard.tsx` or `IChildren.ts`. Files in `src/app/` use the names Next.js requires.

## Boundaries

| Part       | Owns                                                                         |
| ---------- | ---------------------------------------------------------------------------- |
| Route file | The URL, metadata, reading `params` and `searchParams`, and rendering a view |
| Component  | Rendering and interaction for its props                                      |
| Service    | One use case: coordinating clients and applying rules                        |
| Client     | The connection or protocol of the API or a provider                          |
| Model      | The shape of data and the rules that keep it valid                           |

- **Dependencies:** components do not call `fetch` directly. They receive data as props or use a service.
- **Validation:** check form input for fast feedback, but rely on the API to enforce rules and permissions. Validate API responses before using them.
- **Errors:** services turn failed requests into application errors, and components turn those into messages for the user.

## Components and Next.js

- Use Server Components by default. Add `"use client"` only for state, effects, event handlers, or browser APIs, and keep it as deep in the tree as possible.
- Write components as named functions with an explicit `JSX.Element` return type. Declare reusable props as `readonly` interfaces.
- React Compiler is enabled, so do not add `useMemo` or `useCallback` unless a measured problem needs them.
- `params` and `searchParams` are promises. Await them in Server Components.
- Use `next/link` for internal navigation. Typed routes are enabled, so do not cast invalid paths to silence type errors.
- Only variables prefixed with `NEXT_PUBLIC_` reach the browser. Their values are fixed at build time and visible to everyone, so never put secrets in them. Reference them by their full name, because dynamic lookups are not replaced.
- Style with Tailwind utilities. Define shared colors as variables in `BaseStyles.css`, with values for both the light and dark themes.
- Use semantic HTML, label every form control, and keep all interactions usable from the keyboard.

```tsx
import type { IChildren } from "@/enershift/libs/models/common/components/interfaces/IChildren"
import type { JSX } from "react"

/**
 * @summary Groups related content in a bordered card.
 * @param props - The card's content.
 * @returns The card element.
 */
function Card({ children }: IChildren): JSX.Element {
    return <section className="rounded-lg border p-4">{children}</section>
}

export { Card }
```

## Code Design

- Put operations outside components in classes. Components and hooks are functions, and other standalone functions are only for utilities used across the codebase.
- Use static methods when no instance state or injected dependency is needed, and default to a `private constructor`.
- Write an access modifier on every constructor, field, method, and accessor, including `public`.
- Prefer composition over inheritance.
- Keep one reusable model per file, and mark its fields `readonly`.
- Declare first and export at the end of the file, with any default export last. Use default exports only where Next.js or a tool requires them. Tool configuration files may export inline.

## JSDoc

Document new and changed declarations and members.

- Start with `@summary`, and always use the multiline form, even for a single tag.
- Add `@description` only for behavior, constraints, or lifecycle that the summary does not cover.
- Document every parameter as `@param name - Description.`
- Use `@template` for generics, `@returns` for meaningful results, and `@throws` for failures callers should handle.

```typescript
/**
 * @summary The default number of orders per page.
 */
const DEFAULT_PAGE_SIZE = 25
```

## Testing

- Write automated tests only when they are explicitly requested. Always run the existing tests that cover your change.
- Use the smallest scope that can catch the failure: unit, then integration, contract, and end-to-end.
- Put suites in `tests/` as `*.test.ts` or `*.test.tsx`, and import the test API from `bun:test`.
- Assert observable results. Use fixed inputs for time and randomness, and disposable resources for real integrations.
- Each test must pass on its own and as part of the suite.

## Commits and Secrets

- Use [Conventional Commits](https://www.conventionalcommits.org/), such as `feat(app): add settings page`. Commitlint checks every message.
- Never commit credentials. Commit only `.env.example` and `.env.*.example` files with placeholder values, and add every new variable to `.env.example`.
