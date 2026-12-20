# Monitoring Incident Response Runbook

## Initial Triage

1. Identify the affected host and alert severity.
2. Review Grafana dashboards and alert history.
3. Check Prometheus target health.
4. Determine whether the problem affects a service or its exporter.
5. Investigate logs and system metrics before making changes.

## High CPU Usage

Diagnostic commands:

```bash
uptime
top
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -15
```

Identify the process responsible for sustained CPU utilization.
Review application logs before stopping or restarting services.

## High Memory Usage

```bash
free -h
vmstat 1 5
ps -eo pid,comm,%mem --sort=-%mem | head -15
```

Investigate memory-intensive processes and possible memory leaks.

## Low Disk Space

```bash
df -h
df -i
sudo du -xhd1 /var | sort -h
journalctl --disk-usage
```

Identify the cause of disk consumption. Do not delete application
data or logs without reviewing retention and recovery requirements.

## Nginx or Website Down

```bash
sudo systemctl status nginx
sudo nginx -t
sudo journalctl -u nginx -n 50
sudo ss -lntp
```

From the monitoring server:

```bash
curl -I http://192.168.122.85/
```

Investigate the root cause before restarting the service.

## Exporter Down

Check the affected exporter service and its listening port.

```bash
systemctl status prometheus-node-exporter
systemctl status prometheus-nginx-exporter
ss -lntp
```

From the monitoring server:

```bash
curl -fsS http://192.168.122.85:9100/metrics | head
curl -fsS http://192.168.122.85:9113/metrics | head
```

An exporter failure does not necessarily indicate an application outage.
Compare exporter health with the Blackbox HTTP probe.

## Recovery Verification

- Confirm service health.
- Confirm Prometheus targets are UP.
- Confirm metrics are available.
- Check Grafana alert recovery.
- Verify Telegram recovery notifications when applicable.
- Record the incident cause, actions and outcome.
