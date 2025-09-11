# 📊 System Monitoring with Prometheus, Node Exporter & Grafana

This project sets up a **system monitoring stack** using **Prometheus**, **Node Exporter**, and **Grafana** on an AWS EC2 instance.  
It collects metrics (CPU, memory, disk, etc.), stores them in Prometheus, and visualizes them in Grafana dashboards.  

This repo contains:
- `prometheus.yml` — Prometheus configuration
- `prometheus.service` — systemd unit for Prometheus
- `node_exporter.service` — systemd unit for Node Exporter
- `system-monitoring.json` — exported Grafana dashboard (optional)
- `screenshots/` — screenshots (optional)
- `install.sh` — convenience installer script

---

## Quick architecture



Node Exporter -> Prometheus -> Grafana
(9100) (9090) (3000)


## Prerequisites

- Ubuntu 22.04 server (this guide used an AWS EC2 t2.micro)
- SSH access (your `.pem` key if using AWS)
- Ports allowed in Security Group (recommend restrict to your IP):
  - 22 (SSH), 9090 (Prometheus UI), 9100 (Node Exporter), 3000 (Grafana)

---

## Step-by-step installation (commands)

Run these on the Ubuntu server (use `sudo` where noted).

### 1) System update
```bash
sudo apt update && sudo apt upgrade -y


- Step 2: Create a monitoring user (optional)

sudo useradd -m -s /bin/bash monitoring
sudo passwd monitoring    # set a password if you want

### Step 3: Install Prometheus

cd /tmp
wget https://github.com/prometheus/prometheus/releases/download/v2.53.0/prometheus-2.53.0.linux-amd64.tar.gz
tar xvf prometheus-2.53.0.linux-amd64.tar.gz
sudo mv prometheus-2.53.0.linux-amd64 /usr/local/prometheus
sudo useradd --no-create-home --shell /bin/false prometheus
sudo mkdir -p /usr/local/prometheus/data
sudo chown -R prometheus:prometheus /usr/local/prometheus

## Step 4: 
/usr/local/prometheus/prometheus.yml

global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: "prometheus"
    static_configs:
      - targets: ["localhost:9090"]

  - job_name: "node"
    static_configs:
      - targets: ["localhost:9100"]

/etc/systemd/system/prometheus.service

[Unit]
Description=Prometheus
After=network.target

[Service]
User=prometheus
ExecStart=/usr/local/prometheus/prometheus --config.file=/usr/local/prometheus/prometheus.yml --storage.tsdb.path=/usr/local/prometheus/data
Restart=on-failure

[Install]
WantedBy=multi-user.target

Bash:
sudo systemctl daemon-reload
sudo systemctl enable --now prometheus
sudo systemctl status prometheus --no-pager

## Open Prometheus UI: http://<your-server-ip>:9090 (open on your browser with your IP>

Install Node Exporter

cd /tmp
wget https://github.com/prometheus/node_exporter/releases/download/v1.8.1/node_exporter-1.8.1.linux-amd64.tar.gz
tar xvf node_exporter-1.8.1.linux-amd64.tar.gz
sudo mv node_exporter-1.8.1.linux-amd64/node_exporter /usr/local/bin/
sudo chmod +x /usr/local/bin/node_exporter

Create /etc/systemd/system/node_exporter.service:

[Unit]
Description=Node Exporter
After=network.target

[Service]
User=nobody
ExecStart=/usr/local/bin/node_exporter
Restart=on-failure

[Install]
WantedBy=multi-user.target


sudo systemctl daemon-reload
sudo systemctl enable --now node_exporter
sudo systemctl status node_exporter --no-pager


sudo systemctl restart prometheus

Install Grafana

sudo apt-get install -y apt-transport-https software-properties-common wget
sudo mkdir -p /etc/apt/keyrings
wget -q -O - https://packages.grafana.com/gpg.key | sudo apt-key add -
echo "deb https://packages.grafana.com/oss/deb stable main" | sudo tee /etc/apt/sources.list.d/grafana.list
sudo apt update
sudo apt install grafana -y
sudo systemctl enable --now grafana-server
sudo systemctl status grafana-server --no-pager


Open Grafana UI: http://<your-server-ip>:3000
Default login: admin/admin → change password.


Configure Grafana

Add Prometheus as Data Source:

URL: http://localhost:9090

Save & Test.

Create Dashboard → Add Panels with PromQL:
CPU Usage:
100 * (1 - avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])))

Memory Used %
100 * (1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)


Disk use: 100 * (1 - node_filesystem_avail_bytes{fstype!~"tmpfs|overlay"} / node_filesystem_size_bytes{fstype!~"tmpfs|overlay"})



📊 Access Services

Prometheus → http://<EC2_PUBLIC_IP>:9090

Node Exporter → http://<EC2_PUBLIC_IP>:9100/metrics

Grafana → http://<EC2_PUBLIC_IP>:3000 (default login: admin/admin)



## ⚡ Quick Start (Automated Install)

Clone this repo and run the installation script:

```bash
# Clone repo
git clone https://github.com/DastanRohit/monitoring-config.git
cd monitoring-config

# Make script executable
chmod +x install.sh

# Run the script
./install.sh



After a few minutes:

Prometheus → http://<EC2_PUBLIC_IP>:9090

Node Exporter → http://<EC2_PUBLIC_IP>:9100/metrics

Grafana → http://<EC2_PUBLIC_IP>:3000 (default login: admin/admin)


 
