# Incident: loss of the worker node (chaos test)

## What I did
Powered off the k3s-worker VM with virsh destroy, then started it again.

## Impact
Game servers, Grafana, Prometheus and most of Argo CD were on the worker,
so games, monitoring and deployments stopped. Metrics have a gap.

## Recovery
Pods came back after the VM was started. No Kubernetes fixes were needed.
Recovery time: TODO

## Limitations and improvements
- One worker is a single point of failure.
- Monitoring fails together with the workload it watches.
- With more RAM: a second worker, and monitoring kept apart.
