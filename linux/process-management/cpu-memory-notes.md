# Linux resource diagnostics: CPU and memory evidence

Host: `srv-web-01` (2 vCPUs). Monitoring: `srv-monitoring-01`.
Dates: 2026-12-25 and 2026-12-26 (local time).

| File | Evidence |
|---|---|
| [01](evidence/labs/01-single-cpu-htop.webp) | Single `yes` workload: 99.3% CPU on the process. |
| [02](evidence/labs/02-single-cpu-grafana.webp) | Single-CPU workload: 54.8% aggregate CPU in Grafana. |
| [03](evidence/labs/03-cpu-affinity-nice-htop.webp) | Two `yes` workloads competing on CPU 0: NI 0 / 10, CPU 90.7% / 9.3%. |
| [04](evidence/labs/04-cpu-affinity-grafana.webp) | Aggregate CPU 50.4%; SSH and Node Exporter UP. |
| [05](evidence/labs/05-process-priorities-and-pids.webp) | Parent/child PIDs and differing nice values; both workloads last ran on CPU 0. |
| [06](evidence/labs/06-load-average.webp) | Load averages 2.13, 1.60, 1.03. |

The terminal transcript confirms cleanup: `jobs -l` and `ps -C yes` showed no remaining test jobs or `yes` processes. The final pair used a 3600-second timeout and was terminated manually. Shorter bounded tests are preferable. Values are snapshots from different sampling windows; no production benchmark is claimed.

## Memory baseline (text transcript, 2026-12-26)

- MemTotal: 1681820 KiB; MemFree: 1024060 KiB; MemAvailable: 1285720 KiB.
- SwapTotal: 2097148 KiB; SwapFree: 2097148 KiB.
- `vmstat 1 10`: all samples show zero swap-in and swap-out; subsequent interval CPU idle 90–100%, blocked tasks 0. This is a baseline, not a memory stress test.


## Controlled memory allocation and recovery (2026-12-26)

| File | Evidence |
|---|---|
| [07](evidence/labs/07-memory-process-identification.webp) | `timeout` PID 1903, Python PID 1905; RSS 271900 KiB, VSZ 281204 KiB, 16.1% MEM, 0.1% CPU, state S. |
| [08](evidence/labs/08-memory-grafana-allocation.webp) | RAM usage 39.6%, CPU 1.3%, SSH and Node Exporter UP. |
| [09](evidence/labs/09-memory-free-vmstat-paths.webp) | `free -h`: used 650 MiB, free 713 MiB, available 991 MiB; swap 0; `vmstat` swap-in/out 0, blocked tasks 0, subsequent CPU idle 93–100%; cwd and executable confirmed. |
| [10](evidence/labs/10-memory-grafana-recovery.webp) | RAM usage recovered to 23.9%; SSH and Node Exporter UP. |

Transcript: Python allocated 256 MiB of bytes and slept for 600 s, guarded by a 660 s timeout. Initial snapshot: used 381 MiB, available 1.2 GiB, no swap. `/proc/1905/status`: VmRSS 271900 KiB = RssAnon 265236 KiB + RssFile 6664 KiB + RssShmem 0; VmSize 281204 KiB; one thread; VmSwap 0. Cwd `/home/darwint`; executable `/usr/bin/python3.14`. The user used sudo for readlink (read-only, generally unnecessary for own process). PID variables were assigned manually, not via command substitution.

Cleanup: `kill 1903` caused job exit 143; jobs empty, subsequent kill checks reported no such process for 1903 and 1905, ps and procfs confirmed absence of 1903. Post-test `free -h`: used 393 MiB, free 970 MiB, available 1.2 GiB, swap 0. Grafana RAM decreased by 15.7 percentage points. No post-test vmstat sample or direct PSI measurement was provided; no claim of induced swap or OOM. Snapshots were not simultaneous. Repeated kill on old PIDs is not recommended as a verification method due to PID reuse.

## Controlled cgroup OOM (2026-12-26)

| File | Evidence |
|---|---|
| [11](evidence/labs/11-cgroup-oom-systemd-run.webp) | Transient systemd service with MemoryMax=128M, MemorySwapMax=0, RuntimeMaxSec=60s, user darwint; result oom-kill, SIGKILL, runtime 207 ms, peak 128M, swap 0. |
| [12](evidence/labs/12-cgroup-oom-kernel-journal.webp) | Service and kernel journals confirm CONSTRAINT_MEMCG and Python PID 2422 killed within /system.slice/lab-memory-oom.service. |
| [13](evidence/labs/13-cgroup-oom-status-and-journal.webp) | Full service status and kernel journal corroborate the same event (not a second experiment). |

At 13:57:43 local time the Python process attempted to allocate 256 MiB within a 128 MiB memory cgroup with swap disabled. CPU time 195 ms. Kernel journal confirms cgroup OOM, not global OOM. Post-test transcript: 397 MiB used, 960 MiB free, 1.2 GiB available, swap 0; nginx and ssh active with start times predating the experiment. No separate HTTP request, post-test PSI sample, or reset-failed confirmation was supplied. Baseline swappiness 60; PSI averages zero; cgroup v2 confirmed. No induced system-wide swap or global OOM claimed.

These notes describe the original CPU/memory evidence set. Later experiments and assessment results are recorded in [labs.md](labs.md) and [assessment.md](assessment.md).
