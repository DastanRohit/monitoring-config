#!/bin/bash
# install.sh - Automated setup for Prometheus, Node Exporter & Grafana on Ubuntu
# Author: Rohit (DastanRohit)

set -e

echo "🚀 Starting System Monitoring Stack Installation..."

# Update system
sudo apt-get update -y && sudo apt-get upgrade -y

# ==========================
# 1. Install Prometheus
# ==========================
echo "📦 Installing Prometheus..."
PROM_VERSION="2.53.0"
wget -q https://github.com/prometheus/prometheus/releases/download/v${PROM_VERSION}/prometheus-${PROM_VERSION}.linux-amd64.tar.gz
tar -xvf prometheus-${PROM_VERSION}.linux-amd64.tar.gz
sudo mv prometheus-${PROM_VERSION}.linux-amd64 /usr/local/prometheus
rm prometheus-${PROM_VERSION}.linux-amd64.tar.gz

# Add Prometheus service
sudo cp prometheus.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable prometheus
sudo systemctl start prometheus

# ==========================
# 2. Install Node Exporter
# ==========================
echo "📦 Installing Node Exporter..."
NODE_VERSION="1.8.2"
wget -q https://github.com/prometheus/node_exporter/releases/download/v${NODE_VERSION}/node_exporter-${NODE_VERSION}.linux-amd64.tar.gz
tar -xvf node_exporter-${NODE_VERSION}.linux-amd64.tar.gz
sudo mv node_exporter-${NODE_VERSION}.linux-amd64 /usr/local/node_exporter
rm node_exporter-${NODE_VERSION}.linux-amd64.tar.gz

# Add Node Exporter service
sudo cp node_exporter.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable node_exporter
sudo systemctl start node_exporter

# ==========================
# 3. Install Grafana
# ==========================
echo "📦 Installing Grafana..."
sudo apt-get install -y apt-transport-https software-properties-common
sudo add-apt-repository "deb https://packages.grafana.com/oss/deb stable main" -y
wget -q -O - https://packages.grafana.com/gpg.key | sudo apt-key add -
sudo apt-get update
sudo apt-get install -y grafana
sudo systemctl enable grafana-server
sudo systemctl start grafana-server

# ==========================
# 4. Final Status
# ==========================
echo "✅ Installation completed!"
echo "-----------------------------------"
echo "Prometheus:   http://<EC2_PUBLIC_IP>:9090"
echo "Node Exporter: http://<EC2_PUBLIC_IP>:9100/metrics"
echo "Grafana:      http://<EC2_PUBLIC_IP>:3000 (default login: admin / admin)"
echo "-----------------------------------"
