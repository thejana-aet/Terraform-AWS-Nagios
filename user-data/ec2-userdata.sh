#!/bin/bash
# =============================================================================
# Jenkins installation — Amazon Linux 2
# =============================================================================
set -euxo pipefail
exec > >(tee /var/log/jenkins-userdata.log | logger -t jenkins-userdata -s 2>/dev/console) 2>&1

echo "==> Starting Jenkins installation at $(date)"

# ── 1. System update ─────────────────────────────────────────────────────────
yum update -y

# ── 2. Install Java (Jenkins requires Java 11+) ───────────────────────────────
amazon-linux-extras install -y java-openjdk11

# ── 3. Add Jenkins repo & install ────────────────────────────────────────────
wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
yum install -y jenkins

# ── 4. Enable & start Jenkins ────────────────────────────────────────────────
systemctl daemon-reload
systemctl enable jenkins
systemctl start jenkins

echo "==> Jenkins installation complete at $(date)"
echo "==> Web UI: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4):8080"
echo "==> Initial admin password: $(cat /var/lib/jenkins/secrets/initialAdminPassword)"