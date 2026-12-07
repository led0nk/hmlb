# images

Dockerfile-per-image container builds, shared path-filtered workflow
(`.github/workflows/images.yaml`) pushing to ghcr.io. Folded in from the old
`led0nk/images` repo; desktop image renamed to `dev-fedora` on 2026-12-06.

| dir | package | what |
| --- | --- | --- |
| `dev-fedora/` | `ghcr.io/led0nk/dev-fedora` | Fedora Silverblue bootc workstation image, cosign-signed, verify with `cosign.pub` |
| `bb-machine/` | `ghcr.io/led0nk/bb-machine` | bb agent machine: node 22, bb-app, codex CLI, Go, uv, git/jq/yq/gh/curl, ruleset at `/opt/bb-machine/AGENTS.md` |

Builds run on pushes to `images/**`, PRs (no push), and a daily noon cron. Cosign
signing needs `COSIGN_PRIVATE_KEY` + `COSIGN_PASSWORD` as repo secrets on this repo.

Version pins live as `ARG` defaults in each Containerfile (`GO_VERSION`,
`BB_APP_VERSION`); the dev-fedora base image is digest-pinned in its FROM and
auto-bumped by Renovate (digest/patch automerge, major review-only).
