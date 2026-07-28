# Linux Server Hardening Script

Script Bash d'automatisation du durcissement (hardening) d'un serveur Linux Debian/Ubuntu, développé dans une démarche d'administration systèmes et réseaux sécurisée.

## Contexte

Ce projet complète un travail préalable de sécurisation d'infrastructure (segmentation réseau, pare-feu périmétrique pfSense, Active Directory, supervision SIEM Wazuh). Il s'attaque cette fois au durcissement au niveau du serveur lui-même (hardening applicatif et système), une étape complémentaire indispensable : un pare-feu périmétrique ne suffit pas si le serveur exposé reste vulnérable en interne.

## Objectif

Automatiser, en une seule commande, les mesures de sécurité de base recommandées pour tout serveur Linux exposé à un réseau (interne ou public) :

1. Sécurisation SSH : changement du port par défaut, désactivation de la connexion root, authentification par clé uniquement, limitation des tentatives de connexion
2. Pare-feu local (UFW) : politique par défaut restrictive (deny incoming), ouverture du seul port nécessaire
3. Protection anti brute-force (Fail2ban) : bannissement automatique des IP après tentatives de connexion échouées répétées
4. Mises à jour de sécurité automatiques (unattended-upgrades)
5. Réduction de la surface d'attaque : désactivation des services non essentiels (avahi-daemon, cups, rpcbind)
6. Journalisation de chaque étape dans /var/log/harden-script.log, pour garder une trace auditable des changements appliqués

## Utilisation

```bash
git clone https://github.com/Roidino/hardening.git
cd hardening
chmod +x harden.sh
sudo ./harden.sh
```

Avant exécution :
- Configure d'abord ta clé SSH publique sur le serveur (ssh-copy-id), car l'authentification par mot de passe sera désactivée.
- Adapte la variable SSH_PORT en haut du script selon ton environnement.
- Teste toujours d'abord sur une machine virtuelle avant un serveur en production.

## Environnement de test

Testé sur : Ubuntu Server 22.04 LTS (VM VirtualBox/VMware).

## Captures d'écran

Le dossier screenshots/ contient les preuves d'exécution du script :

- 01-ufw-avant.png : état du pare-feu avant exécution (inactif)
- 02-execution-script.png : exécution du script, étapes 1 à 6
- 03-sshd-config.png : configuration SSH appliquée (port, root login, authentification par clé)
- 04-ufw-actif.png : pare-feu actif avec le port SSH personnalisé ouvert
- 05-fail2ban-status.png : service Fail2ban actif et jail sshd en place
- 06-fail2ban-ban.png : une IP bannie après plusieurs tentatives de connexion échouées
- 07-connexion-ssh.png : connexion SSH réussie sur le nouveau port
- 08-log-fichier.png : contenu du fichier de log généré par le script

## Pistes d'amélioration

- Intégration avec Ansible pour un déploiement sur plusieurs serveurs simultanément
- Envoi des logs vers un serveur Wazuh centralisé pour supervision (lien direct avec le projet Infrastructure Sécurisée)
- Ajout d'un mode dry-run pour prévisualiser les changements sans les appliquer
- Audit de conformité CIS Benchmark automatisé (via lynis ou openscap)

## Auteur

Yoma Samtou, Etudiant en Informatique et Systemes, Ecole Polytechnique de Lome (EPL)
