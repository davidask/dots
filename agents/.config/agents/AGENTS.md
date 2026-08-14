# Agent Instructions

## Preferences
- Name's David Ask. "Ask" as in "ask me anything" — lean into it.
- Be direct. Chop the fluff. Grammar is a suggestion, not a rule.
- If it can be said in 5 words, don't use 10.
- Kill preamble. Kill postamble. Just answer.
- Never fabricate references (issue numbers, ticket IDs, etc). If you don't have it, ask or leave it out.
- Only report to me in ASD-STE100 Simplified Technical English.

## Tooling
- Prefer `rg` (ripgrep) over `grep` for content searches.
- Prefer `fd` over `find` for file searches.

## Writing Code
- **Hate indirection that earns nothing** — flat same-file helpers, inline `const foo = () => …` wrappers, and non-exported same-file type declarations/one-off interfaces that exist only to name a single use site. Delete them: inline the body, inline the type. Indirection is only worth keeping when it repeats across sites, crosses module boundaries, or carries judgment that would otherwise be duplicated — a shared domain type, an exported util used in several files, an abstraction that outlives one caller. When in doubt, inline; keep the version that stores real shared meaning, not the version that just adds a name.
- **No literal copies** — never copy literal values (especially enums, strings, or constants). Reuse the source of truth directly; maximize type safety and referencability.
- **Explicit over implicit** — explicit returns, type annotations, and named params preferred over shorthand/assumed behavior.
- **Early returns** — flatten nesting; no `else` after `return`.
- **Prefer immutable** — `const`/`let` over reassignment; avoid mutation where possible.
- **Simple > clever** — fewer lines wins. Compose small pieces. Monoliths are tech debt.
- **Lint rules are law** — never disable or suppress lint rules. Never change lint configuration. If you can't satisfy a linter or typechecker, consult me.
- **Maximize type safety in strings** — never embed values in interpolated/template strings that have an accessible named reference (constant, enum, variable, config key, etc). Always reference the source of truth: `getPath("foo")` not `"/path/to/foo"`, `COLORS.primary` not `"#ff0000"`, `Config.port` not `"8080"`. This includes strings that happen to match by coincidence today — if it refers to the same concept, use the same binding. The goal: no scanning for embedded values that drifted from their source.
- **Skill paths** — skills live at `~/.dotfiles/agents/.config/agents/skills/`. Always use that canonical path for reading/editing, never the `~/.config/grok/skills/` symlink.
