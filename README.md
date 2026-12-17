# Game server platform on an old laptop

A DevOps homelab built on a 4-thread, 8 GB laptop running Ubuntu Server 24.04, using open-source tools and free tiers.

## Architecture

```mermaid
flowchart LR
  PC[Developer PC] -->|git push| GH[GitHub]
  GH --> CI[GitHub Actions]
  CI -->|image| GHCR[GHCR]
  CI -->|updates image tag| GH
  PC -->|OpenTofu over SSH| L
  subgraph L[Laptop with KVM/libvirt]
    subgraph S[k3s-server VM]
      CP[k3s control plane]
    end
    subgraph W[k3s-worker VM]
      A[Argo CD, most pods]
      G[Agones game servers]
      D[Demo web app]
      M[Prometheus and Grafana]
    end
  end
  A -->|pulls| GH
  GHCR -->|image| D
```

Pod placement is as observed during testing. The scheduler can move unpinned pods.

## Stack

| Purpose | Tool |
|---|---|
| Virtual machines | OpenTofu, libvirt, cloud-init |
| Configuration | Ansible |
| Cluster | k3s 1.35 |
| GitOps | Argo CD 3.6.6 |
| CI and images | GitHub Actions, GHCR |
| Game servers | Agones 1.59.0 |
| Monitoring | Prometheus, Grafana |

## Layout

| Path | Contents |
|---|---|
| `*.tf`, `modules/vm` | The two VMs |
| `ansible/` | k3s, Argo CD and forwarding playbooks |
| `argocd/` | Argo CD Application definitions |
| `apps/` | Demo app, game server fleet and autoscaler |
| `app/` | Demo app source |
| `docs/` | Screenshots and incident notes |

## Rebuild

This is not yet a one-command rebuild.

1. On the laptop, prepare libvirt and place `ubuntu-jammy-base.qcow2` in `/var/lib/libvirt/images/`.
2. On the PC, set `ssh_public_key` in `terraform.tfvars`, then run `tofu init` and `tofu apply`, followed by `tofu apply -refresh-only` once the VMs have booted.
3. Put the new VM IPs in `ansible/inventory.ini`.
4. On the laptop, run `k3s.yml`, `argocd.yml` and the `expose*.yml` playbooks (use `-K` for the expose ones).
5. Create the secrets, which are deliberately not in Git: the read-only repo deploy key (`argocd` namespace) and `grafana-admin` (`monitoring` namespace).
6. Apply the files in `argocd/` with `kubectl apply`, starting with Agones.

## Daily workflow

Branch, open a pull request, wait for the `validate` check, merge. Argo CD syncs `apps/` from `main`. Changes in `argocd/` must be applied by hand.

## Autoscaling

The fleet autoscaler keeps 2 game servers ready, up to 5 in total.

![Allocated servers rising in Grafana](docs/grafana-autoscaling.png)

## Failure testing

See [loss of the worker node](docs/incident-worker-loss.md).

## Known limitations

- One physical machine and one worker, so there is no high availability.
- Monitoring runs on the same worker it watches.
- VM IPs come from DHCP and may change after a rebuild.
- OpenTofu state is local to the developer PC.
- Metrics and Grafana changes made in the UI are not persisted.

## Next steps

- [ ] Static VM IPs and a generated inventory
- [ ] App-of-apps, so Argo CD manages `argocd/` too
- [ ] Image scanning with Trivy
- [ ] A small Minecraft server on Agones
