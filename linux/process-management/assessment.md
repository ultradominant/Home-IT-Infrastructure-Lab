# Internal assessment

Completed on 28 December 2026. This is a self-directed lab assessment reviewed with AI assistance, not an official certification or independent professional examination. Documentation, `man`, `--help` and syntax searches were permitted during practical work. Corrections and feedback were allowed. Scores reflect this learning format.

| Section | Score | Maximum |
| --- | ---: | ---: |
| Theory | 22 | 30 |
| 1. Nginx audit | 13 | 14 |
| 2. Resource diagnostics | 11.5 | 14 |
| 3. Process management | 12.5 | 14 |
| 4. FD and resource limits | 11 | 14 |
| 5. Troubleshooting | 12.5 | 14 |
| **Total** | **82.5** | **100** |

Pass threshold: 80/100. Practical score: 60.5/70. Theory: 22/30.

## 1. Nginx audit (27 December)

Master PID 1257, workers 1258/1260. Master ran as root and workers as www-data. Master had one thread, 14 descriptors, and soft/hard FD limits 1024/524288. Nginx was active and enabled. Listeners included IPv4/IPv6 TCP 80 and loopback TCP 8080. Local HTTP returned the default page; a request from the host to the VM returned the Service Desk HTML. Available RAM was 1.2 GiB and swap use was zero. Evidence: terminal transcript. Initial checks targeted a worker instead of the master and shell limits instead of service limits; both were corrected.

## 2. Resource diagnostics (28 December)

| Metric | Before | During | After |
| --- | --- | --- | --- |
| CPU 0 (htop) | 4.3% | 0.7% | 6.2% |
| CPU 1 (htop) | 2.2% | 100% | 0% |
| Load average (1/5/15 min) | 0.15/0.11/0.06 | 0.62/0.23/0.11 | 0.71/0.66/0.33 |
| Used RAM (`free`) | 396 MiB | 403 MiB | Not sampled with free |
| Available RAM | 1.2 GiB | 1.2 GiB | Not sampled with free |
| Swap used | 0 | 0 | 0 (htop) |

A bounded `timeout 240s yes > /dev/null &` workload produced `yes` PID 2330, PPID 2328, state R, nice 0, and 99.7% CPU in `ps`. The user reported accidentally launching a second instance of `yes`. Its exact duration and overlap were not measured; this was not a strictly controlled single-workload benchmark. The residual load average is also consistent with exponential smoothing. PSI CPU `some` averages were 0.00/0.09/0.13%; memory and I/O averages were zero at sampling time. Nginx remained active in the service status output. CPU affinity, blocked tasks and I/O rates were not explicitly checked. HTTP availability during and after this specific test was not measured. The timeout PID disappeared; absence of the `yes` PID itself was not separately recorded. See [assessment screenshots](evidence/README.md#assessment).

## 3. Process management

A disposable `sleep 600` process (PID 2819, PPID 2154) started in S with NI 0 and affinity mask 3. `renice 10 -p 2819` changed its nice value; `taskset -pc 1 2819` restricted it to CPU 1. State TN confirmed stopping; `kill -CONT` returned it to SN. The user used SIGKILL rather than the requested SIGTERM. Shell output and missing `/proc/2819` confirmed termination. No operational service was targeted. The exact stop command was not captured. See exam03 evidence and terminal transcript.

## 4. File descriptors and limits

Nginx PIDs 1344/1345/1346 had 14/15/14 open descriptors, each with soft/hard limits of 1024/524288. `file-nr` showed 1154 allocated handles. The shell FD links pointed to `/dev/pts/0`. An isolated subshell reduced its soft limit to 64; the outer shell and Nginx retained 1024. `lsof` was attempted without sufficient permissions, so the open logs were not identified in this assessment. Only listening sockets were checked. Reading a terminal through `/proc/PID/fd/1` was interrupted and replaced by inspecting links. No new screenshots were provided; evidence is the terminal transcript.

## 5. Final troubleshooting

The final live check found 2 vCPUs, uptime 27 minutes, load average 0.07/0.08/0.02, 375 MiB used RAM and 1.2 GiB available, with zero swap use. CPU and memory PSI avg10 were zero; I/O `some` and `full` avg10 were 0.02%. `vmstat 1 10` reported b=0, si/so=0 and wa=0–1%; a brief CPU activity spike occurred. No zombie processes were returned by state-filtered `ps`. Nginx PID 1344 and SSH PID 1143 were active, and host HTTP returned the Service Desk page. This is a healthy snapshot, not proof of uninterrupted availability. [Final htop](evidence/assessment/exam05-01-final-health-htop.webp).

A hypothetical scenario with four vCPUs, high load average, low CPU utilization, twelve D-state tasks and high I/O PSI was correctly identified as a likely I/O bottleneck. The proposed response prioritized diagnosis rather than restarting Nginx or blindly adding resources. The scenario was not reproduced on the lab host.

## Improvement areas

- Distinguish load average from CPU utilization, and MemAvailable from swap capacity.
- Understand per-process FD limits, EMFILE vs ENFILE, and numeric descriptors vs memory mappings in `lsof`.
- Verify target PIDs, CPU affinity and actual service-level availability during fault testing.
- Use SIGTERM before SIGKILL unless the situation warrants forced termination.
- Refine `awk` state filters; use disk and process I/O tools to identify bottlenecks and measure latency, not only throughput.
