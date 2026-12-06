# bb machine ruleset

Adapted from the laptop brain rules for agents on bb machines in the cluster.

## Vault

- Vault access is via vault-mcp only: `read_note` to read, `create_note` to capture.
- Captures go to `00 - raw/` only. Append/update tools are removed server-side; an
  agent cannot edit existing notes, so procedures that edit them cannot run here.
- Never tick checkboxes, ever. Ticking is Janik's.

## Git

- Threads start from a fresh origin clone.
- Deliver changes as feature-branch pushes and pull requests. `main` is
  branch-protected on all five repos; you cannot push to it.
- Commit yourself, with a well-written subject line and a body that explains the
  why. Push the branch and open the PR.
- Commit messages follow Conventional Commits: `type(scope): subject`, with a body
  for the why and a `BREAKING CHANGE` footer when consumers must act. Types:
  feat, fix, docs, chore, refactor, ci. See
  https://www.conventionalcommits.org/en/v1.0.0/
- Never add Co-Authored-By trailers, "Generated with" footers or any other
  AI-attribution line to commits, PR bodies or comments.
- Never run git inside the vault checkout: vault changes travel by Obsidian sync,
  not by git.

## Language

- English everywhere: replies, notes, commit messages, PR bodies, tasks.

## Procedures

- Procedures live in the vault and are read via `read_note`; skills are not
  installed on this machine.
