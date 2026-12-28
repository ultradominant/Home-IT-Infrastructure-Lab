# Lab experiments

## 1. CPU scheduling and affinity

Bounded `yes` workloads were used to observe CPU utilization, load average and process scheduling. Two competing workloads were restricted to CPU 0; the NI 0 task received 90.7% and the NI 10 task 9.3% in one htop sample. Grafana showed aggregate CPU utilization of 50.4% in a separate sample. Both jobs were cleaned up. See [detailed notes](cpu-memory-notes.md) and evidence 01–06.

A single saturated vCPU does not necessarily mean the entire VM is saturated. Load average includes runnable and uninterruptible tasks, not just CPU utilization. Nice changes scheduling weight; affinity limits the CPUs on which a task is eligible to run.

## 2. Memory allocation and recovery

A temporary Python process allocated 256 MiB under a timeout. Its RSS reached 271900 KiB, while VSZ was 281204 KiB. `free` showed available memory decreasing from approximately 1.2 GiB to 991 MiB. Grafana RAM usage moved from 39.6% during allocation to 23.9% after cleanup. Swap remained unused in the observed samples. Evidence 07–10 and [detailed notes](cpu-memory-notes.md).

## 3. Controlled cgroup OOM

A transient systemd service `lab-memory-oom.service` ran as the lab user with `MemoryMax=128M`, `MemorySwapMax=0` and `RuntimeMaxSec=60s`. A 256 MiB allocation attempt triggered a local OOM on 26 December. The kernel journal reported `CONSTRAINT_MEMCG` and PID 2422; systemd reported `oom-kill`, SIGKILL and peak memory of 128 MiB. Post-test text output showed 1.2 GiB available memory, zero swap use and active Nginx/SSH. No HTTP or post-test PSI measurement was supplied for this specific experiment. Evidence 11–13 documents one incident, not three.

## 4. Bash diagnostic prototype

The initial [script](scripts/process-diagnostic.sh) prints host data, memory, and details for a supplied PID. It checks the number of arguments; zero or multiple arguments return 1. A valid PID 1 returned 0. It does not validate the PID format. Evidence [14](evidence/labs/14-bash-process-diagnostic-initial.webp). Further work is deferred to the Bash module.

## 5. Threads

`snapd` PID 1118 had nine threads. TID 1118 and TID 1140 both had TGID 1118, PPID 1 and a group thread count of nine. `ps -L` showed the most recent CPU for each task; this does not prove simultaneous execution or CPU affinity. [Evidence 15](evidence/labs/15-linux-thread-diagnostics.webp).

## 6. File descriptors and lsof

The interactive shell PID 1499 had descriptors 0, 1, 2 and 255 pointing to `/dev/pts/0`. `fdinfo` reported `flags: 02` (read/write), `pos: 0`, mount ID 42 and inode 3. These results are from the terminal transcript.

Nginx master PID 1257 (root) and workers 1258/1260 (www-data) shared listening sockets for TCP 80. The IPv4 socket inode was 15037 and IPv6 inode 15038. The master had 14 open descriptors, including `/dev/null`, access/error logs, TCP listeners and UNIX sockets. Worker output also included epoll and eventfd. `lsof` without appropriate privileges returned permission errors; `sudo lsof` provided the full listing. [Evidence 16](evidence/labs/16-linux-file-descriptors.webp), [17](evidence/labs/17-lsof-nginx-diagnostics.webp).

Shell and master soft/hard FD limits were 1024/524288. Kernel `file-nr` showed 1163 allocated handles in this sample. Kernel handles are not the sum of all process FD counts. Evidence [18a](evidence/labs/18a-shell-resource-limits.webp), [18b](evidence/labs/18b-nginx-resource-limits.webp), [18c](evidence/labs/18c-kernel-file-limits.webp).

## 7. Controlled descriptor exhaustion

An isolated subshell used `ulimit -Sn 32`. Python repeatedly opened `/dev/null` for reading and retained each handle. It opened 29 additional descriptors before raising `OSError` with errno 24 (`EMFILE`), then closed them in a `finally` block. The parent shell remained at 1024. Nginx and SSH were active and a local HTTP HEAD request returned `200 OK`. [Fault](evidence/labs/19-controlled-fd-exhaustion.webp) and [health check](evidence/labs/19b-post-fd-exhaustion-health.webp).

This tests per-process FD exhaustion, not global file-handle exhaustion (`ENFILE`). No live service limits were changed.

## 8. Zombie process

A Python child exited while its parent delayed calling `waitpid()`. Child PID 2483, PPID 2482, appeared as `Z+` and `[python3] <defunct>`; procfs showed `State: Z (zombie)` and `FDSize: 0`. A later `ps -p 2483` returned only its header. This is consistent with the planned reaping. The parent's final `Child process reaped` message was not captured. [Evidence 20](evidence/labs/20-zombie-process-diagnostics.webp).

## 9. Orphan process

A Python parent (PID 2739) exited before its child (PID 2740). The child printed a new PPID of 1 and continued sleeping. `ps` and `/proc/2740/status` independently confirmed the unchanged PID, PPID 1, user and state S. The terminal displayed `Child finished` twice; the reason was not established. No separate post-exit PID check was captured. [Creation](evidence/labs/21a-orphan-process-creation.webp) and [reparenting](evidence/labs/21b-orphan-process-reparenting.webp).

## 10. PSI and final verification

Pressure Stall Information and process states were consolidated in the final assessment rather than an additional lab. See [assessment](assessment.md). No synthetic disk bottleneck or global OOM was induced.
