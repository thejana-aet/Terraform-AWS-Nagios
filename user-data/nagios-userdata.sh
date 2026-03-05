#!/bin/bash
# =============================================================================
# Nagios Core installation — Amazon Linux 2
# =============================================================================
set -euxo pipefail
exec > >(tee /var/log/nagios-userdata.log | logger -t nagios-userdata -s 2>/dev/console) 2>&1

echo "==> Starting Nagios installation at $(date)"

# ── 1. System update & dependencies ──────────────────────────────────────────
yum update -y
amazon-linux-extras install -y epel
yum install -y \
  gcc glibc glibc-common make gd gd-devel \
  perl wget unzip httpd php \
  openssl-devel net-snmp net-snmp-utils \
  nagios-plugins-all nrpe nagios-plugins-nrpe

# ── 2. Nagios user/group ──────────────────────────────────────────────────────
id nagios &>/dev/null || useradd --system --no-create-home --shell /sbin/nologin nagios
groupadd -f nagcmd
usermod -aG nagcmd nagios
usermod -aG nagcmd apache

# ── 3. Compile Nagios Core ────────────────────────────────────────────────────
cd /tmp
wget -q "https://github.com/NagiosEnterprises/nagioscore/releases/download/nagios-${nagios_version}/nagios-${nagios_version}.tar.gz"
tar -xzf "nagios-${nagios_version}.tar.gz"
cd "nagios-${nagios_version}"

./configure \
  --with-command-group=nagcmd \
  --with-httpd-conf=/etc/httpd/conf.d

make all
make install
make install-init
make install-commandmode
make install-config
make install-webconf

# ── 4. Web admin password ─────────────────────────────────────────────────────
htpasswd -bc /usr/local/nagios/etc/htpasswd.users nagiosadmin "${nagios_admin_password}"

# ── 5. Compile Nagios plugins ─────────────────────────────────────────────────
cd /tmp
wget -q "https://github.com/nagios-plugins/nagios-plugins/releases/download/release-${plugins_version}/nagios-plugins-${plugins_version}.tar.gz"
tar -xzf "nagios-plugins-${plugins_version}.tar.gz"
cd "nagios-plugins-${plugins_version}"

./configure --with-nagios-user=nagios --with-nagios-group=nagios
make
make install

# ── 6. Permissions ────────────────────────────────────────────────────────────
chown -R nagios:nagios /usr/local/nagios
chown -R nagios:nagcmd /usr/local/nagios/var/rw
chmod g+x /usr/local/nagios/var/rw

# ── 7. Start services ─────────────────────────────────────────────────────────
systemctl daemon-reload
systemctl enable httpd nagios
systemctl restart httpd
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl start nagios

echo "==> Nagios installation complete at $(date)"
echo "==> Web UI: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)/nagios"