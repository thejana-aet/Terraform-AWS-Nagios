#!/bin/bash
# =============================================================================
# Jenkins + NRPE agent installation — Ubuntu 24.04
# =============================================================================
set -euxo pipefail
exec > >(tee /var/log/jenkins-userdata.log | logger -t jenkins-userdata -s 2>/dev/console) 2>&1

echo "==> Starting Jenkins and NRPE installation at $(date)"

export DEBIAN_FRONTEND=noninteractive

# ── 1. System update ──────────────────────────────────────────────────────────
apt-get update -y
apt-get upgrade -y

# ── 2. Install Java ───────────────────────────────────────────────────────────
apt-get install -y openjdk-17-jdk

# ── 3. Add Jenkins repo & install ────────────────────────────────────────────
wget -O /usr/share/keyrings/jenkins-keyring.asc \
  https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key

echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
  > /etc/apt/sources.list.d/jenkins.list

apt-get update -y
apt-get install -y jenkins

# ── 4. Enable & start Jenkins ────────────────────────────────────────────────
systemctl daemon-reload
systemctl enable jenkins
systemctl start jenkins

# ── 5. Install NRPE agent & plugins ──────────────────────────────────────────
apt-get install -y \
  nagios-nrpe-server \
  monitoring-plugins \
  monitoring-plugins-basic \
  monitoring-plugins-standard

# ── 6. Configure NRPE allowed hosts ──────────────────────────────────────────
NRPE_CFG="/etc/nagios/nrpe.cfg"
NAGIOS_SERVER_IP="${nagios_server_ip}"

sed -i "s|^allowed_hosts=.*|allowed_hosts=127.0.0.1,$NAGIOS_SERVER_IP|" "$NRPE_CFG"
sed -i 's/^dont_blame_nrpe=.*/dont_blame_nrpe=0/' "$NRPE_CFG"

# ── 7. Add check commands ─────────────────────────────────────────────────────
tee -a "$NRPE_CFG" > /dev/null << 'NRPE_EOF'
command[check_disk]=/usr/lib/nagios/plugins/check_disk -w 20% -c 10% -p /
command[check_load]=/usr/lib/nagios/plugins/check_load -w 15,10,5 -c 30,25,20
command[check_mem]=/usr/lib/nagios/plugins/check_memory -u -w 80% -c 90%
command[check_total_procs]=/usr/lib/nagios/plugins/check_procs -w 150 -c 200
command[check_zombie_procs]=/usr/lib/nagios/plugins/check_procs -w 5 -c 10 -s Z
command[check_swap]=/usr/lib/nagios/plugins/check_swap -w 20% -c 10%
NRPE_EOF

# ── 8. Install check_memory plugin ───────────────────────────────────────────
tee /usr/lib/nagios/plugins/check_memory > /dev/null << 'PLUGIN_EOF'
#!/bin/bash
WARN=80; CRIT=90
while getopts "w:c:u" opt; do
  case $opt in w) WARN=$OPTARG ;; c) CRIT=$OPTARG ;; esac
done
TOTAL=$(grep MemTotal /proc/meminfo | awk '{print $2}')
FREE=$(grep MemAvailable /proc/meminfo | awk '{print $2}')
USED=$((TOTAL - FREE))
PCT=$((USED * 100 / TOTAL))
USED_MB=$((USED / 1024)); TOTAL_MB=$((TOTAL / 1024))
WARN_I=${WARN//%/}; CRIT_I=${CRIT//%/}
if   [ "$PCT" -ge "$CRIT_I" ]; then echo "CRITICAL - Memory: ${PCT}% (${USED_MB}MB/${TOTAL_MB}MB)|memory=${PCT}%;${WARN_I};${CRIT_I};0;100"; exit 2
elif [ "$PCT" -ge "$WARN_I" ]; then echo "WARNING  - Memory: ${PCT}% (${USED_MB}MB/${TOTAL_MB}MB)|memory=${PCT}%;${WARN_I};${CRIT_I};0;100"; exit 1
else                                 echo "OK       - Memory: ${PCT}% (${USED_MB}MB/${TOTAL_MB}MB)|memory=${PCT}%;${WARN_I};${CRIT_I};0;100"; exit 0
fi
PLUGIN_EOF
chmod +x /usr/lib/nagios/plugins/check_memory

# ── 9. Enable & start NRPE ───────────────────────────────────────────────────
systemctl enable nagios-nrpe-server
systemctl restart nagios-nrpe-server

echo "==> Jenkins and NRPE installation complete at $(date)"
echo "==> Jenkins UI: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4):8080"
echo "==> Jenkins initial admin password: $(cat /var/lib/jenkins/secrets/initialAdminPassword)"