#!/usr/bin/env bash
#
# harden.sh :m Script de durcissement (hardening) d'un serveur Linux
# Compatible Debian/Ubuntu
# Auteur : Yoma Samtou
#
# Usage : sudo ./harden.sh
#
# Ce script automatise les mesures de sécurité de base recommandées
# pour un serveur Linux exposé : SSH, pare-feu, protection brute-force,
# mises à jour automatiques, réduction de la surface d'attaque, journalisation.

set -euo pipefail

LOG_FILE="/var/log/harden-script.log"
SSH_PORT="2222"   # à adapter selon ton contexte

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

if [[ $EUID -ne 0 ]]; then
    echo "Ce script doit être exécuté en root (sudo ./harden.sh)."
    exit 1
fi

log "=== Début du durcissement du serveur ==="

log "[1/6] Mise à jour du système..."
apt-get update -y && apt-get upgrade -y

log "[2/6] Configuration SSH sécurisée..."
SSHD_CONFIG="/etc/ssh/sshd_config"
cp "$SSHD_CONFIG" "${SSHD_CONFIG}.bak.$(date +%s)"

sed -i "s/^#\?Port .*/Port ${SSH_PORT}/" "$SSHD_CONFIG"
sed -i "s/^#\?PermitRootLogin .*/PermitRootLogin no/" "$SSHD_CONFIG"
sed -i "s/^#\?PasswordAuthentication .*/PasswordAuthentication no/" "$SSHD_CONFIG"
sed -i "s/^#\?X11Forwarding .*/X11Forwarding no/" "$SSHD_CONFIG"
sed -i "s/^#\?MaxAuthTries .*/MaxAuthTries 3/" "$SSHD_CONFIG"

log "  -> Port SSH : ${SSH_PORT} | Root login désactivé | Authentification par clé uniquement"
systemctl restart sshd

log "[3/6] Configuration du pare-feu (UFW)..."
apt-get install -y ufw
ufw default deny incoming
ufw default allow outgoing
ufw allow "${SSH_PORT}/tcp"
ufw --force enable
log "  -> Pare-feu activé : seul le port SSH (${SSH_PORT}) est ouvert en entrée"

log "[4/6] Installation et configuration de Fail2ban..."
apt-get install -y fail2ban
cat > /etc/fail2ban/jail.local <<EOF
[sshd]
enabled  = true
port     = ${SSH_PORT}
filter   = sshd
logpath  = /var/log/auth.log
maxretry = 3
bantime  = 3600
findtime = 600
EOF
systemctl enable fail2ban
systemctl restart fail2ban
log "  -> Fail2ban actif : bannissement après 3 tentatives échouées (1h)"

log "[5/6] Mises à jour de sécurité automatiques..."
apt-get install -y unattended-upgrades
dpkg-reconfigure -f noninteractive unattended-upgrades
log "  -> unattended-upgrades activé"

log "[6/6] Réduction de la surface d'attaque..."
for service in avahi-daemon cups rpcbind; do
    if systemctl list-unit-files | grep -q "^${service}.service"; then
        systemctl disable --now "$service" 2>/dev/null || true
        log "  -> Service désactivé : $service"
    fi
done

log "=== Durcissement terminé avec succès ==="
log "Rappel : connecte-toi désormais avec : ssh -p ${SSH_PORT} user@serveur"