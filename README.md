# led0nk Homelab

A GitOps-managed Kubernetes homelab built on Talos Linux, running smart-home,
media and self-hosting workloads on immutable, encrypted nodes.

## Overview

This repository holds the infrastructure-as-code for a Kubernetes cluster built
from immutable Talos Linux nodes, managed end-to-end by Flux CD. Everything from
the node configuration down to individual application manifests lives here and
is applied automatically after every push.

## Architecture Stack

- **OS**: Talos Linux with LUKS2 disk encryption and Secure Boot images from the Talos image factory.
- **Kubernetes**: declarative cluster config via talhelper, kept in `infra/`.
- **GitOps**: Flux CD reconciles this repository and decrypts SOPS-encrypted secrets on the way in.
- **Networking**: Cilium CNI, MetalLB load balancing and a Tailscale mesh across all nodes.
- **Storage**: OpenEBS Mayastor on dedicated storage nodes, k8up for workload backups.
- **Observability**: Prometheus with the OpenTelemetry operator.

### Cluster Topology

- Control-plane nodes: run the API server, built like every other node.
- Worker nodes: general workloads.
- Storage nodes: tainted for storage workloads only, carry the Mayastor engine.

## Quick Start

### Prerequisites

- A running Talos cluster
- `kubectl` access to the cluster
- An SOPS age key at `~/.config/sops/age/keys.txt`

### Bootstrap Cluster

```bash
make install-tools
make flux
```

`make install-tools` pulls the pinned tool set (talosctl, talhelper, kubeconform,
yamllint, trivy) into `.tools/`. `make flux` applies the Flux bootstrap in
`homelab/flux/` and creates the sops-age secrets Flux and the workloads decrypt
with. From there Flux reconciles everything else in this repository automatically.

## Repository Structure

### Infrastructure (`infra/`)

- `talconfig.yaml`: cluster and node definitions, Talos patches, disk encryption
- `talenv.yaml`: environment variables for the templates in `talconfig.yaml`
- `talsecret.sops.yaml`: SOPS-encrypted machine secrets

### Cluster Configuration (`homelab/`)

**GitOps bootstrap** (`flux/`): Flux installation, Git repository source and the
root kustomization pointing at everything below.

**Core Infrastructure** (`core/`): networking (Cilium, MetalLB, Tailscale,
external-dns), gateway (Envoy Gateway, nginx-ingress, Let's Encrypt),
storage (OpenEBS Mayastor, k8up), security (cert-manager, SOPS), observability
(Prometheus, OpenTelemetry operator) and GPU support (Node Feature Discovery,
Intel GPU plugin).

**Applications** (`apps/`): one directory per application, each with its
manifests and kustomization.

### Container Images (`images/`)

Dockerfile-per-image container builds, pushed to ghcr.io by a shared
path-filtered workflow and cosign-signed. See [`images/README.md →`](images/README.md)

### Panels and Scripts

- `panels/`: dashboard definition
- `scripts/`: debugging and migration helpers

## Key Applications

### Smart Home

- **Home Assistant** (`apps/homeassistant/`): the smarthome hub

### Media Stack

- **Jellyfin** (`apps/jellyfin/`): media server with the full *arr pipeline —
  Jellyseerr for requests, Prowlarr/Radarr/Sonarr for automation,
  SabNZBD for downloads, Configarr for configuration sync

### Self-hosting

- **Paperless** (`apps/paperless/`): document archive with k8up backups
- **Vaultwarden** (`apps/vaultwarden/`): password manager with backups
- **Ollama + OpenWebUI** (`apps/ollama/`): local LLM with chat interface and a
  companion Obsidian sync service

### Tools

- **Atuin** (`apps/atuin/`): shell history sync
- **Shelly energy collector** (`apps/energy/`): OpenTelemetry collector scraping
  power metrics from Shelly devices
- **bb agent** (`apps/bb/`): the bb coding agent, running from the
  `bb-machine` image built in `images/`

…and everything else under [`homelab/apps/ →`](homelab/apps)

## Security Features

- **Disk Encryption**: LUKS2 on every node, state partition TPM-sealed
- **Secret Management**: SOPS + age, encrypted secrets committed, decrypted by Flux
- **Secure Boot**: nodes boot secure-boot installers from the Talos image factory
- **Network Security**: Tailscale mesh between nodes, no exposed node API
- **Image Signing**: container images from `images/` are cosign-signed, the
  public key lives in `images/cosign.pub`

## Development Workflow

### Making Changes

1. Edit manifests under `homelab/`.
2. Commit and push to main.
3. Flux auto-applies the change.
4. Monitor with `kubectl get kustomizations -A`.

### Validating Locally

```bash
make smoke   # kubeconform on every manifest
make lint    # yamllint
make scan-images   # trivy
```

### Dependency Updates

Renovate opens pull requests for manifests, Helm charts, container images and
Flux components. Automerge for digest and patch bumps, major bumps review-only.

## Documentation Structure

Per-area documentation lives next to the manifests it describes:

- [`images/README.md →`](images/README.md): container image builds and signing
