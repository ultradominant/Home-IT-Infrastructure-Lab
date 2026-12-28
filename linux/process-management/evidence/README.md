# Evidence index

25 laboratory screenshots and 15 assessment screenshots. Original WebP bytes were retained; names changed for navigation. All images were decoded successfully during packaging. Screenshots are observations, not an exhaustive transcript. Private lab addresses, usernames and hostnames may be visible; review before publishing.

## Labs

| File | Evidence |
| --- | --- |
| [01-single-cpu-htop.webp](labs/01-single-cpu-htop.webp) | Single CPU workload in htop |
| [02-single-cpu-grafana.webp](labs/02-single-cpu-grafana.webp) | CPU workload in Grafana |
| [03-cpu-affinity-nice-htop.webp](labs/03-cpu-affinity-nice-htop.webp) | Competing workloads and nice values in htop |
| [04-cpu-affinity-grafana.webp](labs/04-cpu-affinity-grafana.webp) | CPU affinity workload in Grafana |
| [05-process-priorities-and-pids.webp](labs/05-process-priorities-and-pids.webp) | Process IDs and priorities |
| [06-load-average.webp](labs/06-load-average.webp) | Load average under CPU workload |
| [07-memory-process-identification.webp](labs/07-memory-process-identification.webp) | Memory allocation process |
| [08-memory-grafana-allocation.webp](labs/08-memory-grafana-allocation.webp) | Grafana memory allocation |
| [09-memory-free-vmstat-paths.webp](labs/09-memory-free-vmstat-paths.webp) | free, vmstat and procfs paths |
| [10-memory-grafana-recovery.webp](labs/10-memory-grafana-recovery.webp) | Grafana memory recovery |
| [11-cgroup-oom-systemd-run.webp](labs/11-cgroup-oom-systemd-run.webp) | Transient cgroup OOM service |
| [12-cgroup-oom-kernel-journal.webp](labs/12-cgroup-oom-kernel-journal.webp) | Kernel journal confirmation |
| [13-cgroup-oom-status-and-journal.webp](labs/13-cgroup-oom-status-and-journal.webp) | Service status and journal for same OOM |
| [14-bash-process-diagnostic-initial.webp](labs/14-bash-process-diagnostic-initial.webp) | Initial diagnostic script, successful PID 1 lookup and exit status 0 |
| [15-linux-thread-diagnostics.webp](labs/15-linux-thread-diagnostics.webp) | snapd thread IDs and shared TGID through ps and procfs |
| [16-linux-file-descriptors.webp](labs/16-linux-file-descriptors.webp) | Nginx process tree and descriptor links |
| [17-lsof-nginx-diagnostics.webp](labs/17-lsof-nginx-diagnostics.webp) | Shared IPv4/IPv6 port 80 listening sockets |
| [18a-shell-resource-limits.webp](labs/18a-shell-resource-limits.webp) | Shell soft and hard resource limits |
| [18b-nginx-resource-limits.webp](labs/18b-nginx-resource-limits.webp) | Actual Nginx master limits from procfs |
| [18c-kernel-file-limits.webp](labs/18c-kernel-file-limits.webp) | Kernel file-handle counters and limits |
| [19-controlled-fd-exhaustion.webp](labs/19-controlled-fd-exhaustion.webp) | Local descriptor exhaustion: EMFILE, errno 24 |
| [19b-post-fd-exhaustion-health.webp](labs/19b-post-fd-exhaustion-health.webp) | Original shell limit, active services and HTTP 200 after test |
| [20-zombie-process-diagnostics.webp](labs/20-zombie-process-diagnostics.webp) | Zombie state and subsequent absence of child PID |
| [21a-orphan-process-creation.webp](labs/21a-orphan-process-creation.webp) | Original parent exit and new PPID 1 |
| [21b-orphan-process-reparenting.webp](labs/21b-orphan-process-reparenting.webp) | Living orphan child confirmed via ps and procfs |

## Assessment

| File | Evidence |
| --- | --- |
| [exam02-00-previous-baseline-htop.webp](assessment/exam02-00-previous-baseline-htop.webp) | Previous-day idle baseline; not the same boot as the load test |
| [exam02-01-baseline-htop.webp](assessment/exam02-01-baseline-htop.webp) | Idle CPU and memory baseline |
| [exam02-02-baseline-system.webp](assessment/exam02-02-baseline-system.webp) | CPU count, load, Nginx processes and memory |
| [exam02-03-load-htop.webp](assessment/exam02-03-load-htop.webp) | CPU 1 saturated by yes PID 2330 |
| [exam02-04-load-average.webp](assessment/exam02-04-load-average.webp) | Bounded workload and load-average samples |
| [exam02-05-process-tree.webp](assessment/exam02-05-process-tree.webp) | timeout and yes parent-child relationship |
| [exam02-06-memory.webp](assessment/exam02-06-memory.webp) | Memory and swap during the diagnostic sequence |
| [exam02-07-psi.webp](assessment/exam02-07-psi.webp) | CPU, memory and I/O pressure snapshot |
| [exam02-08-nginx-status.webp](assessment/exam02-08-nginx-status.webp) | Nginx active during diagnostic sequence; HTTP not tested |
| [exam02-09-recovery-htop.webp](assessment/exam02-09-recovery-htop.webp) | Low CPU usage after workload; residual load average |
| [exam02-10-timeout-exit.webp](assessment/exam02-10-timeout-exit.webp) | Old timeout procfs directory no longer exists |
| [exam03-01-process-identification.webp](assessment/exam03-01-process-identification.webp) | PID, PPID, user, state and initial nice value |
| [exam03-02-sleep-htop.webp](assessment/exam03-02-sleep-htop.webp) | Test sleep process visible in htop |
| [exam03-03-post-test-htop.webp](assessment/exam03-03-post-test-htop.webp) | Post-test process view; terminal transcript confirms removal |
| [exam05-01-final-health-htop.webp](assessment/exam05-01-final-health-htop.webp) | Final health check: low CPU load and no swap use |
