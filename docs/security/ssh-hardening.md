# SSH Administration and Hardening

Implemented 21–25 December 2026 on two Ubuntu Server virtual machines in the Home IT Infrastructure Lab. The administrative client is Linux Mint. SSH is used for remote administration and access to the monitoring stack through local port forwarding.

## Hosts and configuration

| Host | Address | Account | Client alias | Deployed drop-in |
| --- | --- | --- | --- | --- |
| srv-web-01 | 192.168.122.85 | darwint | web | 00-lab-hardening.conf |
| srv-monitoring-01 | 192.168.122.228 | darmoni | monitoring | 00-lab-hardmoni.conf |

Both servers use a separate Ed25519 user key pair. Private keys remain on the administrative client, and public keys are installed in the relevant account's `~/.ssh/authorized_keys`. The GitHub key is separate. Passphrases protect the private keys; basic agent lifetime behavior was tested; desktop integration was not fully audited. Server host keys remain on the servers.

The shared [server configuration](../../security/ssh/sshd_config.d/00-lab-hardening.conf) represents the seven deployed directives. The monitoring server currently uses a different filename, with equivalent settings. The [client configuration example](../../security/ssh/ssh_config.example) contains aliases, not key material. Local key filenames are references only.

| Directive | Value | Purpose |
| --- | --- | --- |
| PasswordAuthentication | no | Disable SSH password authentication |
| PubkeyAuthentication | yes | Enable public-key authentication |
| KbdInteractiveAuthentication | no | Disable keyboard-interactive authentication |
| PermitRootLogin | no | Disallow direct root SSH login |
| AllowAgentForwarding | no | Disallow forwarding the client's authentication agent |
| AllowTcpForwarding | yes | Preserve monitoring access using SSH tunnels |
| X11Forwarding | no | Disable unused X11 forwarding |

The drop-in sorts before `50-cloud-init.conf` in the server's `Include /etc/ssh/sshd_config.d/*.conf` configuration. The original cloud-init file was left unchanged. Both custom files are owned by root with mode 0600. `UsePAM yes` is retained for account/session processing; local login and sudo passwords are not removed. TCP forwarding remains broadly permitted in this lab baseline; it has not been restricted to specific destinations.

## Deployment and rollback runbook

The following is the recommended repeatable procedure, not a claim that each step was performed before both historical deployments. Use an existing SSH session and verify local KVM console access before changes. Confirm public-key login in a separate session first. Review `Include` ordering and any `Match` blocks. Back up the original main file and drop-in directory outside the included directory; for example:

```bash
backup=$(sudo mktemp -d /var/backups/ssh.XXXXXX)
sudo cp -a /etc/ssh/sshd_config /etc/ssh/sshd_config.d "$backup/"
```

Create the new root-owned drop-in (do not overwrite an existing file without reviewing it). Set mode 0600, validate syntax and inspect effective settings before applying:

```bash
sudo sshd -t
sudo sshd -T | grep -E '^(passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|permitrootlogin|allowagentforwarding|allowtcpforwarding|x11forwarding) '
sudo systemctl reload ssh
sudo systemctl status ssh --no-pager
```

Only reload if validation succeeded and settings are as expected. If conditional `Match` settings are present, also evaluate the intended connection with `sshd -T -C` and suitable connection attributes. Test fresh connections from the client while keeping the original session open. The Ubuntu service can be activated by `ssh.socket`; the web server also has `ssh.service` enabled, while the monitoring server shows the service disabled but active and socket-triggered.

Positive and negative tests from Linux Mint (repeat with `web` and `monitoring`):

```bash
ssh -o ControlPath=none -o PreferredAuthentications=publickey monitoring 'hostname; whoami'
ssh -o ControlPath=none -o PubkeyAuthentication=no -o PreferredAuthentications=password monitoring
```

Expected results: the correct remote hostname and account, followed by `Permission denied (publickey)` for the negative test. Inspect `sudo journalctl -b -u ssh --no-pager -n 20` on the server.

If a newly added drop-in causes a problem and original files are unchanged, move only that drop-in outside the included directory, validate and reload. Use the deployed filename for that host (see table above); the following example is for the monitoring server:

```bash
sudo mv /etc/ssh/sshd_config.d/00-lab-hardmoni.conf /root/00-lab-hardmoni.conf.rollback
sudo sshd -t && sudo systemctl reload ssh
```

Use an existing administrative session or local console for recovery. This restores the prior SSH policy (which allowed passwords), so restore secure access promptly. If existing files were edited, restore the appropriate backed-up originals instead. Rollback was planned retrospectively, not executed or tested. A complete pre-change backup was not performed on both servers. On the monitoring server, the explicit manual syntax check was done after reload; systemd's `ExecReload` did run its own successful `sshd -t` before SIGHUP.

## Local port forwarding

Recommended command from Linux Mint, with explicit loopback binding and forwarding setup failure handling:

```bash
ssh -N -o ExitOnForwardFailure=yes \
  -L 127.0.0.1:8081:127.0.0.1:3000 \
  -L 127.0.0.1:8082:127.0.0.1:9090 monitoring
```

Grafana: `http://localhost:8081`; Prometheus: `http://localhost:8082`. No additional inbound application ports are required for this SSH access path. `ExitOnForwardFailure` verifies forwarding setup, not application health. To verify from a separate terminal:

```bash
ss -lntp '( sport = :8081 or sport = :8082 )'
curl -fsS http://127.0.0.1:8081/api/health
curl -fsS http://127.0.0.1:8082/-/ready
```

The captured tunnel command used implicit loopback binding and omitted `ExitOnForwardFailure`. The screenshots show both application UIs; the above health endpoints are recommended follow-up checks, not recorded results of this session.

## Validation evidence — 25 December 2026

### Web server

Effective settings, including X11 forwarding disabled:

![Web effective SSH configuration](../screenshots/ssh/01-web-effective-config.webp)

HTTP content returned by Nginx and password-only SSH test rejected:

![Web HTTP and negative SSH test](../screenshots/ssh/02-web-password-denied-nginx.webp)

SSH service running following boot and successful public-key authentications. The Nginx page still contains an outdated monitoring status line; it is static content, not the actual monitoring state.

![Web service and authentication logs](../screenshots/ssh/03-web-post-reboot-service.webp)

### Monitoring server

Syntax validation and the seven effective security directives:

![Monitoring configuration validation](../screenshots/ssh/04-monitoring-config-validation.webp)

Successful reload and running service:

![Monitoring SSH service](../screenshots/ssh/05-monitoring-service.webp)

Positive and negative authentication tests:

![Monitoring SSH tests](../screenshots/ssh/06-monitoring-auth-tests.webp)

Journal records reload at 11:18:59 and accepted public-key authentication at 11:21:51. The pre-authentication connection closure is consistent with the negative test; the client's explicit rejection is shown separately above.

![Monitoring authentication journal](../screenshots/ssh/07-monitoring-auth-journal.webp)

Local tunnel command and application UIs:

![Tunnel command](../screenshots/ssh/08-monitoring-tunnel-command.webp)

![Prometheus and Grafana](../screenshots/ssh/09-monitoring-tunnel-browser.webp)

## SSH availability monitoring — 25 December 2026

Blackbox Exporter uses its existing `ssh_banner` TCP module. It receives the SSH identification string and sends a client identification string; no user credentials or private keys are required. Prometheus job `blackbox_ssh` uses `/probe`, a 30-second scrape interval and a 5-second scrape timeout. The remote target is `192.168.122.85:22` (`srv-web-01`) and the local target is `127.0.0.1:22` (`srv-monitoring-01`). The exporter is bound to `127.0.0.1:9115`.

The web server UFW policy allows TCP 22 from the administrative host `192.168.122.1` and the monitoring server `192.168.122.228` only, subject to the default incoming deny policy. Other application rules were unchanged. The monitoring server's observed SSH rule permits the lab subnet `192.168.122.0/24`; this was not narrowed in this change. The probe requires network access, not login rights. A TCP 22 connectivity test succeeded and TCP 23 timed out; the timeout alone does not identify the cause of filtering.

![Firewall connectivity tests](../screenshots/ssh/10-firewall-connectivity.webp)

`promtool check config` succeeded and the Prometheus journal recorded a successful reload at 13:28:22. Eight scrape targets were UP and both SSH probes returned `probe_success=1`. `up` measures scrape success; `probe_success` measures the probe outcome.

![Prometheus scrape targets](../screenshots/ssh/11-prometheus-targets.webp)

![SSH probe results](../screenshots/ssh/12-prometheus-ssh-probes.webp)

The two existing Linux dashboards now include an SSH Availability stat. The `SSHDown` Grafana-managed rule evaluates `probe_success{job="blackbox_ssh"}` with a threshold below 1, a one-minute pending period, a ten-second evaluation interval and labels `environment=lab`, `service=ssh`, `severity=critical`. NoData and Error retain their distinct states. The existing Telegram receiver delivered the tested notifications.

### Controlled network fault and recovery

The permitted monitoring-to-web TCP 22 rule was temporarily removed. The administrative SSH path from Linux Mint remained available. The web probe failed while the local monitoring probe stayed healthy. Node Exporter remained UP on both hosts. The SSH daemon itself was not stopped.

![Web SSH probe failure and alert](../screenshots/ssh/13-ssh-alert-firing.webp)

![Monitoring host remained available](../screenshots/ssh/14-monitoring-ssh-up.webp)

![Web SSH unavailable during the network test](../screenshots/ssh/15-web-ssh-down.webp)

The missing firewall rule was restored with `sudo ufw allow from 192.168.122.228 to any port 22 proto tcp`. The final firewall listing confirmed the rule, and `nc -vz -w 3 192.168.122.85 22` from the monitoring host succeeded.

| Observed event (UTC+05) | Time |
| --- | --- |
| Pending | 14:59:02 |
| Alerting | 15:00:02 |
| Normal | 15:04:22 |
| Telegram Firing / Resolved | 15:00 / 15:05 |

![Alert delivery and recovery](../screenshots/ssh/16-telegram-firing-resolved.webp)

![Web SSH recovered](../screenshots/ssh/17-web-ssh-recovered.webp)

![Alert state history](../screenshots/ssh/18-ssh-alert-history.webp)

The screenshots reflect the actual test configuration: annotations were empty and the failed stat displayed a numeric zero. The final 25 December exports confirm that both panels map 0 to DOWN and 1 to UP, SSHDown now has summary and description annotations, and ExporterDown includes `blackbox_ssh`. Both panel queries are instant and use host-specific labels. These presentation and alert configuration changes were made after the recorded fault test; the notification cycle was not repeated afterward.

![Final monitoring SSH panel settings](../screenshots/ssh/19-monitoring-final-panel.webp)

![Final web SSH panel settings](../screenshots/ssh/20-web-final-panel.webp)

The final exports contain six scrape jobs with eight targets, two Linux dashboards with ten panels each, and thirteen unique Grafana-managed alert rules. With the two unchanged dashboards, the lab has 44 panels across four dashboards. The exported configurations are stored in [Prometheus](../../monitoring/prometheus/prometheus.yml), [Blackbox Exporter](../../monitoring/blackbox/blackbox.yml), [monitoring dashboard](../../monitoring/grafana/dashboards/linux-monitoring.json), [web dashboard](../../monitoring/grafana/dashboards/linux-web.json) and [alert rules](../../monitoring/grafana/alerting/alert-rules.yml). The previous notification-policy export is not replaced; no new policy export was supplied. The historical Grafana migration script was designed for twelve rules and must be reviewed before reuse with thirteen rules. The new rule uses an instant query and a direct threshold on query A; no separate Reduce expression is required for this query.

## SSH agent troubleshooting — 25 December 2026

Linux Mint exposed `/run/user/1000/keyring/ssh` to clients; the OpenSSH agent process used `/run/user/1000/keyring/.ssh`. A direct-agent experiment using `ssh-add -t 60` confirmed that the web key disappeared from that agent after its lifetime expired. Subsequent ordinary SSH connections reported `agent refused operation`. The suspected cause is inconsistent key availability across the keyring interface and underlying agent; the exact internal mechanism was not established. Bypassing the agent with `ssh -o IdentityAgent=none web` had previously confirmed that the passphrase-protected on-disk key worked.

Repeated failures triggered OpenSSH PerSourcePenalties, confirmed by the server journal at 12:15:21 (17-second IPv4 penalty for failed authentication), followed by dropped connections. The key was reloaded directly without the experimental lifetime and the user reported successful access afterward. The protection was not disabled. Avoid repeatedly retrying authentication and avoid altering the desktop-managed internal agent during routine work. Inspect `ssh-add -l`, `$SSH_AUTH_SOCK`, `ssh -v` and `journalctl -u ssh`; use a separate experimental agent for future lifetime tests. Agent forwarding was absent in the tested web session. Advanced agent administration remains out of scope.

## Scope and limitations

- Both hosts passed public-key and password-only negative tests. Direct root login was disabled in the effective configuration but not independently tested.
- Web server post-reboot verification passed. Monitoring server post-hardening reboot verification remains outstanding.
- The network fault and Telegram recovery were verified for the web host. A daemon-stop test was not performed. The monitoring host loopback probe does not verify remote access or detect loss of the entire monitoring VM. Banner checks do not prove user authentication.
- Advanced SSH agent administration and other lab VMs remain subsequent tasks. The five current configuration exports are included; a full provisioning restore and post-hardening reboot of the monitoring host were not tested. The SSH module uses the existing identification-string pattern and does not perform user authentication. Notification policies and contact points were not re-exported.
- The screenshots are selected from actual terminal and browser captures. Public-key fingerprints, private lab IP addresses and account names are visible; passwords, private key contents and API tokens are not visible. Exported images have no EXIF, XMP or ICC metadata blocks. This is not a comprehensive secret audit of the entire Git repository.
