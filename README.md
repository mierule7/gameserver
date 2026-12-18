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
      D[Demo web app with HPA]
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
| Monitoring | Prometheus 31.3.0, Grafana 15.0.0 (Helm charts) |
| Cluster GUI | Headlamp (desktop app) |

## Layout

| Path | Contents |
|---|---|
| `*.tf`, `modules/vm` | The two VMs |
| `ansible/` | k3s, Argo CD and forwarding playbooks |
| `argocd/` | Argo CD Application definitions |
| `apps/` | Demo app with HPA, game server fleet and autoscaler |
| `app/` | Demo app source |
| `scripts/` | `Check-Homelab.ps1` health check |
| `docs/` | Guide, screenshots and incident notes |

## Rebuild

This is not yet a one-command rebuild, and the order below has not been tested end to end.

1. On the laptop, prepare libvirt and place `ubuntu-jammy-base.qcow2` in `/var/lib/libvirt/images/`.
2. On the PC, set `ssh_public_key` in `terraform.tfvars`, then run `tofu init` and `tofu apply`, followed by `tofu apply -refresh-only` once the VMs have booted.
3. Put the new VM IPs in `ansible/inventory.ini` and your SSH config.
4. On the laptop, run `k3s.yml`, `argocd.yml` and the `expose*.yml` playbooks (use `-K` for the expose ones).
5. Create the secrets, which are deliberately not in Git: the read-only repo deploy key (`argocd` namespace) and `grafana-admin` (`monitoring` namespace).
6. Apply the files in `argocd/` with `kubectl apply`, starting with Agones.

## Daily workflow

Branch, open a pull request, wait for the `validate` check, merge. Argo CD syncs `apps/` from `main`. Changes in `argocd/` must be applied by hand.

Check the whole lab from the PC (read-only):

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Check-Homelab.ps1
```

## Autoscaling

| Workload | Autoscaler | Scales on |
|---|---|---|
| Game servers | Agones FleetAutoscaler (buffer 2, maximum 5) | Ready servers in the buffer |
| Demo web app | HPA (1 to 3 pods, 50% CPU) | CPU usage |

In the HPA load test, replicas went from 1 to 3 within about 15 seconds of the load starting, and returned to 1 about 45 seconds after the load stopped.

![Allocated servers rising in Grafana](docs/grafana-autoscaling.png)

## Failure testing

See [loss of the worker node](docs/incident-worker-loss.md).

## Documentation

Step-by-step chapters are in [docs/guide](docs/guide/README.md). They were written before the HPA, SSH shortcuts, health check and Headlamp were added.

## Known limitations

- One physical machine and one worker, so there is no high availability.
- Monitoring runs on the same worker it watches.
- VM IPs come from DHCP and may change after a rebuild.
- OpenTofu state is local to the developer PC.
- Grafana changes made in the UI are not persisted.
- The health check cannot detect a crash-looping pod that still reads as running.

## Next steps

- [ ] Confirm the `validate` check is green
- [ ] Record the worker recovery time and the autoscaler reaching 5 servers
- [ ] Static VM IPs and a generated inventory
- [ ] App-of-apps, so Argo CD manages `argocd/` too
- [ ] Image scanning with Trivy
- [ ] A small Minecraft server on Agones
