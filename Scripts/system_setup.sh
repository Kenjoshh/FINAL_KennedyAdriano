#!/bin/bash

set -e

LOGFILE="$HOME/FinalProject/Reports/setup.log"

exec > >(tee -a "$LOGFILE") 2>&1

echo "===== SYSTEM SETUP STARTED ====="

mkdir -p "$HOME/FinalProject"/{Website,Documentation,Scripts,Docker,Reports,Backups}

if ! id devopsadmin >/dev/null 2>&1
then
    sudo useradd -m devopsadmin
    echo "User created."
else
    echo "User already exists."
fi

if ! getent group dockerteam >/dev/null
then
    sudo groupadd dockerteam
    echo "Group created."
else
    echo "Group already exists."
fi

sudo usermod -aG dockerteam devopsadmin

sudo chown devopsadmin:dockerteam "$HOME/FinalProject/Documentation"

sudo chmod 750 "$HOME/FinalProject/Documentation"

ln -sf "$HOME/FinalProject/Documentation" "$HOME/DocumentationLink"

cat <<EOF > "$HOME/FinalProject/Reports/system_report.txt"
Hostname:
$(hostname)

Current User:
$(whoami)

Kernel Version:
$(uname -r)

CPU Information:
$(lscpu)

Memory Information:
$(free -h)

Disk Usage:
$(df -h)

Docker Version:
$(docker --version)

IP Address:
$(hostname -I)
EOF

sudo tar -czf \
"$HOME/FinalProject/Backups/documentation_backup.tar.gz" \
"$HOME/FinalProject/Documentation"

echo ""
echo "Docker Status:"
systemctl is-active docker || echo "Docker is not running"

echo ""
echo "setup complete"
