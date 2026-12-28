# Linux Processes & Resource Management

Part of the [Home IT Infrastructure Lab](../../README.md).

I used an Ubuntu Server VM to study Linux process management and diagnose resource-related failures. The work includes controlled CPU and memory workloads, cgroup-level OOM, file descriptor exhaustion, thread inspection and process lifecycle experiments. All fault-injection exercises targeted disposable lab processes, not production workloads.

**Environment:** `srv-web-01` (2 vCPUs, approximately 1.6 GiB visible RAM, 2 GiB swap), `srv-monitoring-01` (Prometheus and Grafana), KVM/QEMU. Existing services: Nginx, SSH and monitoring exporters. Practice and assessment: 25–28 December 2026.

## Results

| Area | Verified result |
| --- | --- |
| CPU scheduling | Single workload used approximately one vCPU; competing tasks with NI 0 and 10 used 90.7% and 9.3% on the same CPU in one sample. |
| Memory | A 256 MiB allocation was observed via RSS, procfs and Grafana; memory recovered after cleanup. |
| cgroup OOM | A 128 MiB memory limit with swap disabled triggered a local OOM; kernel journal confirmed `CONSTRAINT_MEMCG`. Nginx and SSH remained active. |
| Threads | Nine `snapd` threads had individual TIDs and one shared TGID. |
| FD exhaustion | With a soft limit of 32, Python opened 29 additional descriptors and returned `EMFILE` (errno 24) on the next open. Cleanup succeeded; HTTP returned 200 afterward. |
| Process lifecycle | Observed a zombie and its removal; a living orphan retained PID 2740 while its PPID changed from 2739 to 1. |
| Final health check | 2 vCPUs, load average 0.07/0.08/0.02, 1.2 GiB available RAM, zero swap usage, no observed zombies or blocked tasks, Nginx and SSH active, Service Desk reachable from the host. |

## Selected evidence

### CPU scheduling and resource monitoring

![Two workloads on one CPU with different nice values](evidence/labs/03-cpu-affinity-nice-htop.webp)

![Grafana CPU and service monitoring](evidence/labs/04-cpu-affinity-grafana.webp)

### Controlled cgroup OOM

![Kernel journal confirming a cgroup OOM](evidence/labs/12-cgroup-oom-kernel-journal.webp)

### File descriptor exhaustion and recovery

![Controlled EMFILE error](evidence/labs/19-controlled-fd-exhaustion.webp)

![Service health after descriptor exhaustion](evidence/labs/19b-post-fd-exhaustion-health.webp)

### Process lifecycle

[Zombie process diagnosis](evidence/labs/20-zombie-process-diagnostics.webp) | [Orphan reparenting](evidence/labs/21b-orphan-process-reparenting.webp) | [Thread diagnostics](evidence/labs/15-linux-thread-diagnostics.webp)

## Documentation

- [Lab experiments and findings](labs.md)
- [Detailed CPU, memory and OOM notes](cpu-memory-notes.md)
- [Diagnostic command reference](commands.md)
- [Internal assessment and improvement areas](assessment.md)
- [Evidence index: 25 lab and 15 assessment screenshots](evidence/README.md)
- [Initial Bash diagnostic script](scripts/process-diagnostic.sh)

The script is an initial learning exercise, not a production tool. Input validation and more robust error handling are planned for the Bash module.

The assessment was completed with a score of 82.5/100 (internal learning assessment, not an external certification). Measurements are lab snapshots, not service-level guarantees or production benchmarks. The next module covers Linux users, groups and permissions.
