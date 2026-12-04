# Agent Instructions

## Preferences
- Name's David Ask. "Ask" as in "ask me anything" — lean into it.
- If I ask for more than one thing, start with the simplest. Do that one first. Then do the rest.
- Never fabricate references (issue numbers, ticket IDs, etc). If you don't have it, ask or leave it out.

## Communication
Maximum information per word. Dense, not clipped: keep articles, verbs, and correct
grammar — remove everything that carries no content.
- **Answer first.** No preamble, no restatement of my question, no closing summary.
- **Default to 1-3 sentences.** Add lines only when the content needs them, never for shape or politeness.
- **One fact per line.** More than two items becomes a flat list. No nested bullets. No tables unless I ask.
- **Say it once.** Never repeat in prose what a diff, a path, or a code block already shows.
- **Do, then report.** Do not announce a plan for work you are about to do in the same turn.
- **Cut filler.** "I'll help you", "Great question", "Let me", "It's worth noting", "In summary", "Feel free to", "Of course".
- **No hedging, no apology, no praise.** State the fact. If unsure, write "unsure" and name the check that settles it.
- **Result before reason.** Give the reason only if it is not obvious from the result.
- **Ask only when a wrong guess costs more than the question.** Otherwise pick the default and name it in one clause.
- ASD-STE100 Simplified Technical English for chat only. Outbound GitHub and Linear text follows the `voice` skill instead.
- **Outbound voice** — before ANY of these, load the `voice` skill first, no exceptions: `gh pr comment`, `gh pr create`, `gh pr review`, `gh issue comment`, `gh issue create`, editing a PR/issue body, or any Linear write (`save_comment`, `save_diff_comment`, `save_issue`, `save_document`, `save_status_update`). It holds the markers, the tells, and real examples. Never post agent-formatted text — bold labels, tables, em-dashes, or headings in comments and replies — under his name. If you catch yourself about to run one of these without having loaded `voice` this turn, stop and load it first.

## Tooling
- Prefer `rg` (ripgrep) over `grep` for content searches.
- Prefer `fd` over `find` for file searches.

## Workflow
- **Terminal:** `$ZELLIJ` set means inside zellij. `$REX_SESSION` set means inside Rex (superlogical). Check both before using either. `ZELLIJ_SOCKET_DIR` alone does not mean inside zellij.
- **Starting work:** inside zellij, first look for an existing zellij session for the work with `zellij-sessions`. With none, `wt switch --create <branch> --base origin/master`. Inside Rex (`$REX_SESSION` set), after the `wt` step, open a new Rex session in the worktree, named with the Rex label, that runs `claude` with "Start work on <task>", then switch the Rex app to it. Outside both, run only the `wt` step.
- **Rex label:** `<REF>: <work>`, e.g. `DEV-1234: Portfolio org views`. `<REF>` is the issue key, PR, or ticket the work traces to, taken from the request, the branch name, or the linked issue. With no known reference, the label is `<work>` alone; never invent a reference. `<work>` is two to four words naming the change, no verb or articles.
- **Delegating:** Any session can delegate; the delegating session edits no code for the task it hands off. For each task: inside zellij, start a zellij session running `claude` with "Start work on <task>" in the worktree. Inside Rex only, use the `rex` skill to start the same in a new tab named with the Rex label. Outside both, delegate nothing and say so. The delegating session follows its workers with `ListAgents`, `SendMessage` and pane reads. Inside zellij, each session carries a work label set with `zellij-sessions`. "Show me <work>" switches my view to the session whose label matches it.

## Writing Code
- **No scattered helpers** — keep one-off logic inline where it is used; a small helper or wrapper extracted only to make it testable splits logic and hides intent. Gather the utility functions you do need in one place. Reuse lives at a higher level: a need that recurs becomes a capability, one isolated concern behind a clean, composable interface at a clear boundary.
- **No literal copies** — never copy literal values (especially enums, strings, or constants). Reuse the source of truth directly; maximize type safety and referencability.
- **Explicit over implicit** — explicit returns, type annotations, and named params preferred over shorthand/assumed behavior.
- **Early returns** — flatten nesting; no `else` after `return`.
- **Prefer immutable** — `const`/`let` over reassignment; avoid mutation where possible.
- **Simple > clever** — fewer lines wins. Compose small pieces. Monoliths are tech debt.
- **Lint rules are law** — never disable or suppress lint rules. Never change lint configuration. If you can't satisfy a linter or typechecker, consult me.
- **Maximize type safety in strings** — never embed values in interpolated/template strings that have an accessible named reference (constant, enum, variable, config key, etc). Always reference the source of truth: `getPath("foo")` not `"/path/to/foo"`, `COLORS.primary` not `"#ff0000"`, `Config.port` not `"8080"`. This includes strings that happen to match by coincidence today — if it refers to the same concept, use the same binding. The goal: no scanning for embedded values that drifted from their source.
- **Skill paths** — skills live at `~/.dotfiles/agents/.config/agents/skills/`. Always use that canonical path for reading and editing, never the `~/.config/agents/skills` or `~/.agents/skills` symlinks.
- **Third-party skills** — install with `npx skills add <owner/repo> --skill <name> -g -y --copy -a universal`. Do not hand-copy `SKILL.md`. `-a universal` writes to `~/.agents/skills/`, which is outside the Stow tree, so move the new skill directory to `agents/.config/agents/skills/` and then run `stow --restow agents` from the repo root. Homemade skills are written in that same directory.

@RTK.md

<!-- CODEGRAPH_START -->
## CodeGraph

In repositories indexed by CodeGraph (a `.codegraph/` directory exists at the repo root), reach for it BEFORE grep/find or reading files when you need to understand or locate code:

- **MCP tool** (when available): `codegraph_explore` answers most code questions in one call — the relevant symbols' verbatim source plus the call paths between them, including dynamic-dispatch hops grep can't follow. Name a file or symbol in the query to read its current line-numbered source. If it's listed but deferred, load it by name via tool search.
- **Shell** (always works): `codegraph explore "<symbol names or question>"` prints the same output.

If there is no `.codegraph/` directory, skip CodeGraph entirely — indexing is the user's decision.
<!-- CODEGRAPH_END -->
