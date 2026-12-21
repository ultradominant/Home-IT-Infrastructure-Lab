# Infrastructure Monitoring — Screenshot Evidence

Selected screenshots from the Home IT Infrastructure Lab, 18–20 December 2026. These are historical lab observations, not live monitoring results.

[Back to project README](../../README.md)

## Monitoring dashboards and target health

### Linux infrastructure monitoring

CPU, RAM, disk usage, network traffic, exporter health and uptime. Monitoring-server dashboard, 18 Dec.

![Linux infrastructure monitoring](01-linux-monitoring.webp)

### Nginx and HTTP availability

15-panel dashboard combining Nginx metrics and Blackbox probes. HTTP 200 and a 2.84 ms response time in this snapshot, 19 Dec.

![Nginx and HTTP availability](02-nginx-http-monitoring.webp)

### Prometheus self-monitoring

Six healthy targets, zero failed targets, successful config reload, ingestion and memory metrics, 19 Dec.

![Prometheus self-monitoring](03-prometheus-health.webp)

### Scrape targets after recovery

All six scrape targets UP after restoring the Nginx exporter, 20 Dec. Scrape health is distinct from probe success.

![Scrape targets after recovery](04-prometheus-targets.webp)

## Alerting and failure testing

### Grafana alert rules

12 alert rules with a 10-second evaluation interval, shown in their normal state after service recovery, 20 Dec.

![Grafana alert rules](05-alert-rules.webp)

### CPU saturation and alert isolation

Controlled CPU saturation on srv-web-01: 100% CPU, one alerting instance and one normal instance, 20 Dec.

![CPU saturation and alert isolation](06-cpu-alert-test.webp)

### Telegram firing notifications

WebsiteDown and NginxDown notifications during a controlled Nginx outage, 20 Dec.

![Telegram firing notifications](07-telegram-firing.webp)

### Telegram recovery notifications

Resolved messages for WebsiteDown and NginxDown following service restoration, 20 Dec.

![Telegram recovery notifications](08-telegram-resolved.webp)

### Local HTTP load test

ApacheBench: 1,000 requests, 10 concurrent clients, zero failed requests. Short local static-page test; not a production capacity benchmark, 19 Dec.

![Local HTTP load test](09-apachebench-test.webp)

## Infrastructure automation

### Bash and REST API migration

Migration updates remaining rules and validates the resulting configuration, 20 Dec.

![Bash and REST API migration](10-grafana-migration.webp)

### Repeat migration verification

A repeated execution reports success without additional rule updates, 20 Dec.

![Repeat migration verification](11-grafana-migration-repeat.webp)

## Scope and limitations

- Telegram screenshots were captured before the final bulk migration. They demonstrate notification delivery during the earlier test, not a post-migration delivery test.
- Older screenshots may show the original `enviroment` label spelling; the exported configuration uses `environment`.
- Dashboard figures are point-in-time observations. The availability panel is based on observed probes, not a production SLO.
- Only selected screenshots are published; raw logs, credentials, contact-point setup and intermediate troubleshooting captures are excluded.
