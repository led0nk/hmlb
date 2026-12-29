# Manual ad-hoc k8up backups

Not part of any Flux kustomization - Flux never applies this directory.

| File | Backend |
| --- | --- |
| `backup-jellyfin-r2.yaml` / `-local` | R2 `hmlb-arr` / local rest `.../jellyfin` |
| `backup-vaultwarden-r2.yaml` / `-local` | R2 `hmlb-vaultwarden` / local rest `.../vaultwarden` |
| `backup-paperless-r2.yaml` / `-local` | R2 `hmlb-paperless` / local rest `.../paperless` |

Trigger:

```sh
kubectl apply -f homelab/core/backup/manual/backup-vaultwarden-local.yaml
kubectl -n vaultwarden get backups.k8up.io -w
```

The job backs up every PVC labeled `k8up.io/backup: "true"` in that namespace.
Delete the finished Backup object afterwards:
`kubectl -n <ns> delete backup <name>`.
