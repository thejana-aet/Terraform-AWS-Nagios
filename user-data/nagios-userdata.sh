#!/bin/bash
# =============================================================================
# Nagios Core installation — Ubuntu 24.04
# =============================================================================
set -euxo pipefail
exec > >(tee /var/log/nagios-userdata.log | logger -t nagios-userdata -s 2>/dev/console) 2>&1

echo "==> Starting Nagios installation at $(date)"

# ── 1. System update & dependencies ──────────────────────────────────────────
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y \
  gcc make libgd-dev \
  libssl-dev \
  wget unzip apache2 php \
  libapache2-mod-php \
  libperl-dev \
  autoconf libc6 \
  libgd3 \
  snmpd snmp \
  nagios-nrpe-plugin

# ── 2. Nagios user/group ──────────────────────────────────────────────────────
id nagios &>/dev/null || useradd --system --no-create-home --shell /sbin/nologin nagios
groupadd -f nagcmd
usermod -aG nagcmd nagios
usermod -aG nagcmd www-data

# ── 3. Compile Nagios Core ────────────────────────────────────────────────────
cd /tmp
wget -q "https://github.com/NagiosEnterprises/nagioscore/releases/download/nagios-${nagios_version}/nagios-${nagios_version}.tar.gz"
tar -xzf "nagios-${nagios_version}.tar.gz"
cd "nagios-${nagios_version}"

./configure \
  --with-command-group=nagcmd \
  --with-httpd-conf=/etc/apache2/sites-enabled

make all
make install
make install-init
make install-commandmode
make install-config
make install-webconf

# ── 4. Enable Apache modules & site ──────────────────────────────────────────
a2enmod rewrite cgi
a2ensite nagios

# ── 5. Web admin password ─────────────────────────────────────────────────────
htpasswd -bc /usr/local/nagios/etc/htpasswd.users nagiosadmin "${nagios_admin_password}"

# ── 6. Compile Nagios plugins ─────────────────────────────────────────────────
cd /tmp
wget -q "https://github.com/nagios-plugins/nagios-plugins/releases/download/release-${plugins_version}/nagios-plugins-${plugins_version}.tar.gz"
tar -xzf "nagios-plugins-${plugins_version}.tar.gz"
cd "nagios-plugins-${plugins_version}"

./configure --with-nagios-user=nagios --with-nagios-group=nagios
make
make install

# ── 7. NRPE check command definitions ────────────────────────────────────────
cat > /usr/local/nagios/etc/objects/nrpe_commands.cfg <<'EOF'
define command {
  command_name  check_nrpe
  command_line  $USER1$/check_nrpe -H $HOSTADDRESS$ -c $ARG1$
}

define command {
  command_name  check_nrpe_args
  command_line  $USER1$/check_nrpe -H $HOSTADDRESS$ -c $ARG1$ -a $ARG2$
}
EOF

# ── 8. Register configs in nagios.cfg ─────────────────────────────────────────
NAGIOS_CFG="/usr/local/nagios/etc/nagios.cfg"

grep -q "nrpe_commands.cfg" "$NAGIOS_CFG" || \
  echo "cfg_file=/usr/local/nagios/etc/objects/nrpe_commands.cfg" >> "$NAGIOS_CFG"

# ── 9. Permissions ────────────────────────────────────────────────────────────
chown -R nagios:nagios /usr/local/nagios
chown -R nagios:nagcmd /usr/local/nagios/var/rw
chmod g+x /usr/local/nagios/var/rw

# ── 10. Start services ────────────────────────────────────────────────────────
systemctl daemon-reload
systemctl enable apache2 nagios
systemctl restart apache2
/usr/local/nagios/bin/nagios -v /usr/local/nagios/etc/nagios.cfg
systemctl start nagios

echo "==> Nagios installation complete at $(date)"
echo "==> Web UI: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)/nagios"