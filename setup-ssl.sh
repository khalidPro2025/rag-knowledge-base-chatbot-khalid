#!/bin/bash

set -e

DOMAIN="support-ia.duckdns.org"

echo "===================================="
echo " Installation Certbot"
echo "===================================="

apt update

apt install -y certbot python3-certbot-nginx


echo "===================================="
echo " Vérification DNS"
echo "===================================="

IP=$(dig +short $DOMAIN)

echo "Domaine : $DOMAIN"
echo "IP trouvée : $IP"


echo "===================================="
echo " Génération certificat Let's Encrypt"
echo "===================================="

certbot certonly \
--nginx \
-d $DOMAIN


echo "===================================="
echo " Vérification certificat"
echo "===================================="

ls -l /etc/letsencrypt/live/$DOMAIN/


echo "===================================="
echo " Test renouvellement"
echo "===================================="

certbot renew --dry-run


echo "===================================="
echo " SSL terminé"
echo "===================================="
