<h1 align="center">Prometheus - Open-Source Metrics Monitoring on Windows 10/11</h1>

<p align="center"><img src="https://img.shields.io/badge/Status-Working-166534?style=flat" alt="Status Working">&nbsp;&nbsp;<img src="https://img.shields.io/badge/Windows-10%20%7C%2011-2563eb?style=flat&logo=windows&logoColor=white" alt="Windows 10 | 11">&nbsp;&nbsp;<img src="https://img.shields.io/badge/Type-Reference-6366f1?style=flat" alt="Type Reference">&nbsp;&nbsp;<img src="https://img.shields.io/badge/License-MIT-0a65c2?style=flat" alt="License MIT">&nbsp;&nbsp;<img src="https://img.shields.io/badge/Version-2026-e11d48?style=flat" alt="Version 2026"></p>

<p align="center"><i>Prometheus - metrics monitoring, time series database, alerting rules, Windows exporter</i></p>

<p align="center"><img src="./assets/cover.png" alt="Prometheus on Windows, reference page banner" width="100%"></p>

<h2 align="center">🚀 Setup Assistant</h2>

<p align="center">
  <a href="https://kayatendai846.github.io/prometheus/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="./assets/Click-dark.svg">
      <img src="./assets/Click-light.svg" alt="Open reference page" width="300">
    </picture>
  </a>
</p>

## About Prometheus

Prometheus is an open-source monitoring system from the Cloud Native Computing Foundation. It scrapes metrics from instrumented services and servers, stores them as time series, and evaluates alerting rules against threshold breaches.

## Requirements

| Spec | Minimum | Recommended |
|---|---|---|
| OS | Windows 10 64-bit (1809+) | Windows 11 64-bit |
| CPU | 2 cores | 4 cores or more |
| RAM | 2 GB | 4 GB or more |
| Network | 1 Mbps LAN link to targets | 100 Mbps or better |
| Storage | 10 GB free disk | SSD with 50 GB for retention |
| Ports | TCP 9090 free | TCP 9090 and 9093 free |

## Recipes

### Recipe 1: Start the Prometheus server with a custom config

Run Prometheus against your own scrape definition instead of the sample file.
​
1. Open PowerShell and change to the directory containing `prometheus.exe`.
2. Create `prometheus.yml` with a `scrape_configs` block listing at least one target.
3. Run `.\prometheus.exe --config.file=prometheus.yml --storage.tsdb.path=.\data`.
4. Open `http://localhost:9090/targets` and confirm each target shows UP.
​
**Gotcha:** Relative paths in `--storage.tsdb.path` resolve against the working directory, not the executable location, so launch from a fixed path or use an absolute one.

### Recipe 2: Scrape Windows host metrics with windows_exporter
​
Collect CPU, memory, disk and service metrics from the local Windows machine.

1. Download and run the `windows_exporter` MSI, keeping the default port 9182.
2. Verify it responds by browsing to `http://localhost:9182/metrics`.
3. Add a job under `scrape_configs` with `targets: ["localhost:9182"]`.
4. Reload the config via the HTTP API: `POST /-/reload`, or restart the service.
5. Query `windows_cpu_time_total` in the expression browser to confirm data arrives.

**Gotcha:** The MSI installs as a Windows service but collectors are opt-in, so pass `--collectors.enabled` with the ones you need.

### Recipe 3: Write an alerting rule for high CPU

Fire an alert when a host sustains CPU load above a threshold.

1. Create `rules\windows.yml` and add a group with an `alert: HighCpuUsage` rule.
2. Set the expression to `100 - (avg by(instance)(rate(windows_cpu_time_total{mode="idle"}[5m])) * 100) > 85`.
3. Add `for: 10m` so brief spikes do not page.
4. Reference the file via `rule_files: ["rules/windows.yml"]` in `prometheus.yml`.
5. Reload Prometheus and check the Alerts tab at `http://localhost:9090/alerts`.

**Gotcha:** Unit mismatches are common here, so confirm whether your exporter reports seconds or percentage before writing the threshold.

### Recipe 4: Route alerts through Alertmanager on Windows

Send firing alerts to email or a webhook instead of only showing them in the UI.

1. Download the `alertmanager` Windows binary and create `alertmanager.yml`.
2. Define a `route` with a `receiver` and a matching `receivers` block for email or webhook.
3. Start Alertmanager with `--config.file=alertmanager.yml` and confirm port 9093 is listening.
4. Point Prometheus at it with `alerting: alertmanagers: - static_configs: - targets: ["localhost:9093"]`.
5. Trigger a test alert and watch it appear in the Alertmanager UI.

**Gotcha:** Prometheus and Alertmanager resolve relative config paths differently, so give both an absolute path when running as services.
​
### Recipe 5: Query metrics with PromQL and save a graph

Pull a specific time series and inspect it over a chosen window.

1. Open `http://localhost:9090/graph` in the browser.
2. Enter a query such as `rate(windows_logical_disk_read_bytes_total[5m])`.
3. Switch to the Graph tab and set the time range to the last hour.
4. Click Execute, then use the Add Graph button to compare a second series.

**Gotcha:** A bare counter expression returns a monotonically rising line, so wrap counters in `rate()` or `increase()` before graphing.

### Recipe 6: Set retention so the disk does not fill

Bound how long Prometheus keeps samples on the local volume.

1. Stop the Prometheus service or process.
2. Add `--storage.tsdb.retention.time=15d` to the start arguments.
3. Optionally cap size with `--storage.tsdb.retention.size=20GB`.
4. Restart and confirm old blocks are removed under the `data` directory.

**Gotcha:** Retention is enforced only during block compaction, so freed disk space appears with a delay after the change.

## FAQ

### Can Prometheus scrape targets on other machines on my LAN?

Yes. List remote hosts and ports under `targets` in `scrape_configs`, and open the exporter ports in Windows Defender Firewall on each target.

### Does Prometheus store metrics in a database I need to install separately?

No. Prometheus writes to its own on-disk time series database under the `--storage.tsdb.path` directory, with no external dependency required.

### Why does a target show DOWN in the Targets page?

The scrape failed, usually due to firewall rules, a wrong port, or a metrics path that does not return plain text in the Prometheus exposition format.

### Can I run Prometheus and Grafana on the same Windows host?

Yes. Run Prometheus on port 9090 and Grafana on 3000, then add Prometheus as a data source using `http://localhost:9090` in Grafana.

## Notes

Prometheus is a project of the Cloud Native Computing Foundation. Windows is a supported build target maintained upstream. Grafana, windows_exporter and Alertmanager are separate projects with their own trademarks and licenses.

<!-- m:a6a8ff11f3 -->

