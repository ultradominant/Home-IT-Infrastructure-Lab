# Home IT Infrastructure Lab

A hands-on infrastructure engineering project focused on Linux
system administration, virtualization, networking, monitoring,
security and infrastructure automation.

## Project Status

Version: v0.2 - Linux Process Management and Resource Diagnostics

## Key Achievements

- Deployed two Ubuntu Server virtual machines using KVM/QEMU.
- Configured a static web application served by Nginx.
- Implemented centralized infrastructure and service monitoring.
- Configured eight Prometheus scrape targets.
- Built four Grafana dashboards with 44 monitoring panels.
- Configured 13 Grafana alert rules.
- Implemented severity-based Telegram alert routing.
- Tested alert firing and recovery scenarios.
- Automated Grafana alert configuration migration using Bash and REST API.
- Restricted network access using UFW and SSH tunneling.
- Version-controlled infrastructure configurations using Git.
- Investigated Linux processes, threads, CPU scheduling and resource limits.
- Reproduced controlled cgroup OOM and file descriptor exhaustion scenarios.
- Completed service audits and resource troubleshooting with documented practical evidence.

## Technology Stack

| Area | Technologies |
|---|---|
| Operating Systems | Linux Mint, Ubuntu Server |
| Linux Diagnostics | procfs, ps, htop, vmstat, lsof, ss, cgroups, PSI |
| Virtualization | KVM, QEMU, libvirt |
| Networking | TCP/IP, NAT, SSH, UFW |
| Web Server | Nginx |
| Monitoring | Prometheus, Grafana |
| Exporters | Node Exporter, Nginx Exporter, Blackbox Exporter |
| Alerting | Grafana Alerting, Telegram |
| Automation | Bash, curl, jq, REST API |
| Configuration | YAML, JSON |
| Version Control | Git, GitHub |

## Architecture

```mermaid
flowchart TD
    HOST["Linux Mint Host<br/>KVM / QEMU / libvirt"]
    MON["srv-monitoring-01<br/>192.168.122.228"]
    WEB["srv-web-01<br/>192.168.122.85"]

    HOST -->|SSH and port forwarding| MON
    HOST -->|SSH| WEB

    subgraph Monitoring Server
        MON
        PROM[Prometheus]
        GRAF[Grafana]
        BB[Blackbox Exporter]
        NODE1[Node Exporter]
        MON --- PROM
        GRAF -->|PromQL| PROM
        PROM --> NODE1
        PROM --> BB
    end

    subgraph Web Server
        WEB
        NGINX[Nginx]
        NODE2[Node Exporter]
        EXP[Nginx Exporter]
        WEB --- NGINX
        WEB --- NODE2
        EXP -->|Local stub_status| NGINX
    end

    PROM -->|9100/tcp| NODE2
    PROM -->|9113/tcp| EXP
    BB -->|80/tcp| NGINX
    GRAF -->|Alert notifications| TG[Telegram]
```

## Monitoring

| Dashboard | Panels |
|---|---:|
| Linux Monitoring - Monitoring Server | 10 |
| Linux Monitoring - Web Server | 10 |
| Nginx Monitoring | 15 |
| Prometheus Monitoring Health | 9 |
| Total | 44 |

Monitoring covers:

- CPU utilization
- Memory consumption
- Filesystem capacity and inode availability
- Network throughput
- System uptime
- Nginx connections and request rates
- HTTP availability and response time
- Prometheus scrape health
- SSH availability and banner verification

## Alerting

The monitoring stack includes 13 alert rules covering:

- High CPU and memory utilization
- Low and critical disk space
- Low inode availability
- Read-only filesystems
- Node Exporter availability
- Nginx availability
- Website availability and latency
- Exporter failures
- Prometheus configuration reload failures
- SSH availability failures

Alerting uses pending periods, recovery thresholds where configured,
severity labels and centralized notification policies.

## Validation and Testing

| Test | Result |
|---|---|
| Prometheus configuration validation | Passed |
| Nginx configuration validation | Passed |
| Prometheus scrape targets | 6/6 UP after recovery |
| HTTP availability probe | Successful |
| Node Exporter failure simulation | Firing and recovery verified |
| CPU saturation test | Firing and recovery verified |
| Nginx outage simulation | Firing and recovery verified |
| Exporter failure simulation | Failure detected and recovered |
| Grafana migration script | Configuration verified |
| Migration script repeat execution | No further updates required |
| Network access restrictions | Verified |
| SSH public-key authentication | Verified on both servers |
| SSH network failure simulation | Firing and recovery verified |
| Prometheus targets after SSH integration | 8/8 UP |

A local ApacheBench test completed 1,000 HTTP requests with
10 concurrent clients and zero failed requests.

This was a local laboratory test, not a production capacity benchmark.

## Monitoring Screenshots

### Linux Infrastructure Monitoring

![Linux Monitoring](docs/screenshots/01-linux-monitoring.webp)

### Nginx and HTTP Availability

![Nginx Monitoring](docs/screenshots/02-nginx-http-monitoring.webp)

[View all 11 screenshots and testing evidence](docs/screenshots/README.md)

## SSH Administration and Security Hardening

Implemented secure remote administration and SSH availability monitoring across `srv-web-01` and `srv-monitoring-01`.

### Security Configuration

- Dedicated Ed25519 SSH keys for each server.
- Passphrase-protected private keys.
- SSH client configuration with host aliases and dedicated identities.
- Disabled password and keyboard-interactive authentication.
- Disabled direct root login, SSH agent forwarding and X11 forwarding.
- Source-based SSH access restrictions using UFW.
- Secure access to Grafana and Prometheus through SSH local port forwarding.

### SSH Monitoring

Integrated SSH availability checks into the existing monitoring infrastructure using Blackbox Exporter, Prometheus and Grafana.

- SSH banner verification for both Linux servers.
- Remote network probe for `srv-web-01`.
- Local loopback probe for `srv-monitoring-01`.
- SSH availability panels in both Linux dashboards.
- Critical `SSHDown` alert with a 1-minute pending period.
- Telegram notifications for service unavailability and recovery.

### Validation and Incident Recovery

- Verified successful public-key authentication.
- Confirmed rejection of password-based authentication.
- Validated SSH configuration and service reload.
- Investigated SSH agent signing failures and OpenSSH PerSourcePenalties.
- Simulated SSH network unavailability by removing a firewall rule.
- Restored connectivity and verified Grafana alert recovery.
- Confirmed Telegram Firing and Resolved notifications.

[Detailed SSH documentation, configuration and testing evidence](docs/security/ssh-hardening.md)

![SSH Availability Monitoring](docs/screenshots/ssh/09-monitoring-tunnel-browser.webp)

## Linux Processes and Resource Management

Completed a practical Linux administration module on `srv-web-01`, focused
on process lifecycle, resource isolation and service troubleshooting.

- Process and thread inspection using procfs, PID, PPID, TID and TGID.
- Process signals, nice values, CPU affinity and load average analysis.
- Memory diagnostics, swap, RSS, VSZ and controlled cgroup OOM.
- File descriptors, sockets, resource limits and controlled EMFILE testing.
- Zombie and orphan process investigation.
- CPU, memory and I/O pressure analysis using PSI and vmstat.
- Read-only Nginx and SSH service audits and HTTP availability checks.
- Initial Bash script for process diagnostics.

The module includes 25 laboratory screenshots and 15 assessment screenshots,
experiment results, a command reference and an internal learning assessment.

- [Module overview](linux/process-management/README.md)
- [Laboratory experiments](linux/process-management/labs.md)
- [Command reference](linux/process-management/commands.md)
- [Practical assessment](linux/process-management/assessment.md)
- [Screenshots and evidence](linux/process-management/evidence/README.md)

## Repository Structure

    applications/       Nginx configuration and static application
    monitoring/         Prometheus, exporters and Grafana configuration
    networking/         Firewall and network documentation
    scripts/            Infrastructure automation scripts
    docs/               Operational documentation
    security/           SSH client and server security configurations
    linux/              Linux administration and resource diagnostics

## Configuration Files

- [Prometheus](monitoring/prometheus/prometheus.yml)
- [Blackbox Exporter](monitoring/blackbox/blackbox.yml)
- [Grafana Dashboards](monitoring/grafana/dashboards/)
- [Grafana Alert Rules](monitoring/grafana/alerting/alert-rules.yml)
- [Notification Policies](monitoring/grafana/alerting/notification-policies.yml)
- [Nginx](applications/nginx/)
- [Firewall Documentation](networking/firewall/README.md)
- [Grafana Automation Script](scripts/grafana-migrate-alerts.sh)
- [Incident Response Runbook](docs/runbooks/monitoring-incidents.md)

## Security

- Default-deny inbound firewall policies.
- Source-restricted access to web services and exporters.
- SSH local port forwarding for monitoring interfaces.
- Localhost-only Nginx stub_status endpoint.
- Credentials and Telegram tokens excluded from the repository.

## Known Limitations

- This is a single-host laboratory, not a highly available environment.
- IP addresses are currently specific to the lab network.
- Full automated restoration has not yet been tested.
- Telegram contact point credentials must be configured separately.
- Grafana dashboard provisioning requires additional setup.
- Not all alert rules have been tested through failure injection.
- SSH alert notification delivery verified; other alert rules require further testing.
- CI/CD is planned but not yet implemented.
- SSH monitoring verifies banner availability, not successful user authentication.
- Local SSH monitoring cannot detect a complete monitoring server outage.
- The Grafana migration script requires revision for the expanded alert rule set.

## Roadmap

- GitHub Actions CI and automated security scanning.
- Backup and recovery procedures.
- Windows Server and Active Directory.
- Backend application and database integration.
- Ansible and Terraform.
- Docker and Kubernetes.
- Automated application deployment.
- Linux users, groups, permissions and ACLs.
- Bash scripting, storage and advanced Linux administration.

## Author

Daryn Toleubay

Cybersecurity student building practical experience in Linux system
administration, infrastructure engineering, monitoring and automation.
