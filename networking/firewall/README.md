# Firewall Configuration

Both Ubuntu servers use UFW within the KVM/libvirt NAT network.

Network: 192.168.122.0/24

## Default Policies

- Incoming: Deny
- Outgoing: Allow
- Routed: Disabled
- Logging: Low

## srv-web-01

IP: 192.168.122.85

| Source | Port | Purpose |
|---|---|---|
| 192.168.122.1 | 22/tcp | SSH administration |
| 192.168.122.228 | 80/tcp | HTTP monitoring |
| 192.168.122.228 | 9100/tcp | Node Exporter |
| 192.168.122.228 | 9113/tcp | Nginx Exporter |
| 192.168.122.1 | 80/tcp | Administrative HTTP access |
| 192.168.122.228 | 22/tcp | SSH availability monitoring |

Configured rules:

    ufw allow from 192.168.122.1 to any port 22 proto tcp
    ufw allow from 192.168.122.228 to any port 9100 proto tcp
    ufw allow from 192.168.122.228 to any port 9113 proto tcp
    ufw allow from 192.168.122.228 to any port 80 proto tcp
    ufw allow from 192.168.122.1 to any port 80 proto tcp
    sudo ufw allow from 192.168.122.228 to any port 22 proto tcp

The Nginx stub_status endpoint is restricted to 127.0.0.1:8080.

## srv-monitoring-01

IP: 192.168.122.228

| Source | Port | Purpose |
|---|---|---|
| 192.168.122.0/24 | 22/tcp | SSH administration |

Configured rule:

    ufw allow from 192.168.122.0/24 to any port 22 proto tcp

Grafana and Prometheus are accessed through SSH local port forwarding.

## Verification

    sudo ufw status verbose
    sudo ufw status numbered
    sudo ufw show added
    sudo ss -lntp

## Planned Improvements

- Restrict SSH access to the administrative host.
- Configure persistent IP assignments.
- Implement SSH key-based authentication.
- Automate firewall configuration management.

Last verified: 2026-12-25.
