# Home IT Infrastructure Lab

A hands-on infrastructure engineering project focused on Linux
system administration, virtualization, networking, monitoring,
security and infrastructure automation.

## Project Status

Version: v0.1 - Monitoring and Infrastructure Foundation

## Key Achievements

- Deployed two Ubuntu Server virtual machines using KVM/QEMU.
- Configured a static web application served by Nginx.
- Implemented centralized infrastructure and service monitoring.
- Configured six Prometheus scrape targets.
- Built four Grafana dashboards with 42 monitoring panels.
- Configured 12 Grafana alert rules.
- Implemented severity-based Telegram alert routing.
- Tested alert firing and recovery scenarios.
- Automated Grafana alert configuration migration using Bash and REST API.
- Restricted network access using UFW and SSH tunneling.
- Version-controlled infrastructure configurations using Git.

## Technology Stack

| Area | Technologies |
|---|---|
| Operating Systems | Linux Mint, Ubuntu Server |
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
| Linux Monitoring - Monitoring Server | 9 |
| Linux Monitoring - Web Server | 9 |
| Nginx Monitoring | 15 |
| Prometheus Monitoring Health | 9 |
| Total | 42 |

Monitoring covers:

- CPU utilization
- Memory consumption
- Filesystem capacity and inode availability
- Network throughput
- System uptime
- Nginx connections and request rates
- HTTP availability and response time
- Prometheus scrape health

## Alerting

The monitoring stack includes 12 alert rules covering:

- High CPU and memory utilization
- Low and critical disk space
- Low inode availability
- Read-only filesystems
- Node Exporter availability
- Nginx availability
- Website availability and latency
- Exporter failures
- Prometheus configuration reload failures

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

A local ApacheBench test completed 1,000 HTTP requests with
10 concurrent clients and zero failed requests.

This was a local laboratory test, not a production capacity benchmark.

## Monitoring Screenshots

### Linux Infrastructure Monitoring

![Linux Monitoring](docs/screenshots/01-linux-monitoring.webp)

### Nginx and HTTP Availability

![Nginx Monitoring](docs/screenshots/02-nginx-http-monitoring.webp)

[View all 11 screenshots and testing evidence](docs/screenshots/README.md)

## Repository Structure

    applications/       Nginx configuration and static application
    monitoring/         Prometheus, exporters and Grafana configuration
    networking/         Firewall and network documentation
    scripts/            Infrastructure automation scripts
    docs/               Operational documentation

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
- Notification delivery after the final routing migration requires retesting.
- CI/CD is planned but not yet implemented.

## Roadmap

- GitHub Actions CI and automated security scanning.
- Linux administration and SSH hardening.
- Backup and recovery procedures.
- Windows Server and Active Directory.
- Backend application and database integration.
- Ansible and Terraform.
- Docker and Kubernetes.
- Automated application deployment.

## Author

Daryn Toleubay

Cybersecurity student building practical experience in Linux system
administration, infrastructure engineering, monitoring and automation.
