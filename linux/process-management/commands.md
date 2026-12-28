# Diagnostic command reference

Examples are for the isolated lab VM. `PID` is a placeholder: resolve the current PID before use. PID values can change after service restarts or reboot. Read-only commands are listed first; actions that modify process state are separate.

## Read-only diagnostics

| Command / path | Purpose |
| --- | --- |
| `nproc` | Number of processing units available to the command |
| `uptime` | Uptime and 1/5/15-minute load averages |
| `htop` | Interactive process and CPU/memory view |
| `ps -eo pid,ppid,user,stat,ni,pcpu,rss,vsz,comm --sort=-pcpu` | Sort tasks by CPU usage and inspect identifiers and memory |
| `pgrep -a -x nginx` | Find exact process names with command lines |
| `ps -C nginx -o pid,ppid,user,stat,args` | Identify Nginx master and workers |
| `ps -L -p PID -o pid,tid,ppid,psr,stat,ni,pcpu,comm` | Inspect threads; PSR is the most recently used CPU |
| `taskset -pc PID` | Read allowed CPU list, not current CPU |
| `free -h` | Human-readable physical memory and swap statistics |
| `vmstat 1 10` | Ten samples, one-second interval; first row contains since-boot averages for rate/CPU fields |
| `cat /proc/pressure/cpu` | CPU pressure |
| `cat /proc/pressure/memory` | Memory pressure |
| `cat /proc/pressure/io` | I/O pressure |
| `cat /proc/PID/status` | Process state, identity, memory and thread metadata |
| `ls /proc/PID/task/` | Thread directories |
| `readlink /proc/PID/exe` | Executable path |
| `readlink /proc/PID/cwd` | Working directory |
| `sudo ls -l /proc/PID/fd/` | Inspect descriptor targets without opening the resources |
| `sudo ls /proc/PID/fd/ \| wc -l` | Count descriptor entries at sampling time |
| `cat /proc/PID/fdinfo/0` | Metadata for descriptor 0 |
| `sudo lsof -p PID` | Files, mappings and sockets associated with a process |
| `sudo lsof -nP -iTCP:80 -sTCP:LISTEN` | TCP 80 listeners with numeric addresses and ports |
| `cat /proc/PID/limits` | Actual resource limits of a process |
| `ulimit -Sn` / `ulimit -Hn` | Current shell soft/hard open-file limits |
| `cat /proc/sys/fs/file-nr` | Kernel file-handle counters |
| `cat /proc/sys/fs/file-max` | System file-handle limit |
| `cat /proc/sys/fs/nr_open` | Upper bound on per-process RLIMIT_NOFILE |
| `sudo ss -tulpn` | Listening TCP/UDP sockets and processes |
| `systemctl status nginx --no-pager` | Service state and cgroup summary |
| `systemctl is-active nginx ssh` | Service-manager health check |
| `curl -I http://localhost` | Local HTTP response headers |
| `journalctl -k` | Kernel log, subject to permissions |

State filters:

```bash
ps -eo pid,ppid,stat,comm | awk '$3 ~ /^Z/'
ps -eo pid,ppid,stat,wchan:32,comm | awk '$3 ~ /^D/'
```

The D-state filter and wait-channel field are a reference correction from the assessment, not a separate completed experiment. `wchan` may be hidden by access controls. For follow-up storage study: `iostat -xz 1`, `pidstat -d 1`, `iotop`, and `/proc/PID/io` are planned diagnostic tools, not claimed practical competencies here.

## Controlled process actions

Use only a disposable process owned by the lab user. Do not apply to Nginx, SSH or database processes.

```bash
sleep 600 &
PID=$!
ps -p "$PID" -o pid,ppid,user,stat,ni,comm
renice 10 -p "$PID"
taskset -pc 1 "$PID"  # requires CPU 1 to be available
kill -STOP "$PID"
ps -p "$PID" -o pid,stat,ni
kill -CONT "$PID"
kill -TERM "$PID"
wait "$PID"
ps -p "$PID"
```

This is the recommended sequence, not a verbatim transcript: the actual assessment used SIGKILL at the final step. A nonzero `wait` status after signal termination is expected. SIGKILL should not be the default.

An isolated resource-limit check:

```bash
ulimit -Sn
( ulimit -Sn 64 && ulimit -Sn )
ulimit -Sn
```

The parentheses create a subshell, so the parent shell limit is unchanged. The active service is not a child of that shell.

## Key interpretation rules

- R: running/runnable; S: interruptible sleep; D: uninterruptible sleep; T: stopped; Z: zombie.
- CPU utilization measures execution; load average also counts uninterruptible tasks. PSI measures resource stalls.
- MemAvailable estimates RAM available without swapping. RSS includes shared resident pages; VSZ includes virtual address mappings.
- FD 0/1/2 are conventional stdin/stdout/stderr. A descriptor target need not be a regular file.
- EMFILE: per-process descriptor limit. ENFILE: system-wide open-file table limit. Existing descriptors can still work after a new open fails.
- Service status and HTTP response checks measure different aspects of health.
