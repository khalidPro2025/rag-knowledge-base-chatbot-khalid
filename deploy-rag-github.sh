#!/bin/bash
# ============================================================
# Script de déploiement GitHub - RAG Knowledge Base Chatbot
# ============================================================

set -euo pipefail

GIT_USER="khalidPro2025"
REPO_NAME="rag-knowledge-base-chatbot-khalid"
BRANCH="main"

SSH_KEY="$HOME/.ssh/id_ed25519_github"
REMOTE="git@github.com:${GIT_USER}/${REPO_NAME}.git"

echo "============================================================"
echo "🚀 DEPLOY - RAG Knowledge Base Chatbot"
echo "============================================================"


# Vérifier que nous sommes dans le projet
if [ ! -f "docker-compose.yml" ]; then
    echo "❌ Erreur : docker-compose.yml introuvable"
    echo "Lance ce script depuis rag-knowledge-base-chatbot-master"
    exit 1
fi


# ============================================================
# 1. Vérification clé SSH
# ============================================================

echo "[1/7] 🔐 Vérification clé SSH GitHub..."

if [ ! -f "$SSH_KEY" ]; then

    echo "❌ Clé SSH absente"
    echo "Création d'une nouvelle clé..."

    ssh-keygen \
    -t ed25519 \
    -C "${GIT_USER}@github.com" \
    -f "$SSH_KEY" \
    -N ""

    echo ""
    echo "Ajoute cette clé dans GitHub :"
    echo "https://github.com/settings/keys"
    echo ""

    cat "${SSH_KEY}.pub"

    exit 1
fi


eval "$(ssh-agent -s)" >/dev/null

ssh-add "$SSH_KEY" || {
    echo "❌ Impossible de charger la clé SSH"
    exit 1
}
# ============================================================
# 2. Test GitHub
# ============================================================

echo "[2/7] 🔎 Test connexion GitHub..."

SSH_TEST=$(ssh -T git@github.com 2>&1 || true)


if echo "$SSH_TEST" | grep -qi "successfully authenticated\|Hi"; then

    echo "✅ Connexion GitHub OK"

else

    echo "❌ Connexion GitHub échouée"
    echo "$SSH_TEST"

    echo ""
    echo "Clé publique à ajouter :"
    cat "${SSH_KEY}.pub"

    exit 1

fi



# ============================================================
# 3. Initialisation Git
# ============================================================

echo "[3/7] 📦 Initialisation Git..."


if [ ! -d ".git" ]; then

    git init
    git branch -M "$BRANCH"

    echo "✅ Repository Git créé"

else

    echo "✅ Repository Git existant"

fi



# ============================================================
# 4. Configuration remote
# ============================================================

echo "[4/7] 🔗 Configuration remote GitHub..."


if git remote get-url origin >/dev/null 2>&1; then

    CURRENT=$(git remote get-url origin)

    if [ "$CURRENT" != "$REMOTE" ]; then

        git remote set-url origin "$REMOTE"
        echo "✅ Remote changé"

    else

        echo "✅ Remote correct"

    fi

else

    git remote add origin "$REMOTE"
    echo "✅ Remote ajouté"

fi



# ============================================================
# 5. Protection fichiers sensibles
# ============================================================

echo "[5/7] 🔒 Vérification .gitignore"


if ! grep -q ".env" .gitignore 2>/dev/null; then

cat >> .gitignore <<EOF

# Secrets
.env
.env.*
*.key
*.pem

# Python
__pycache__/
*.pyc

# Node
frontend/node_modules/

# Docker volumes
postgres_data/
redis_data/
qdrant_data/
opensearch_data/

EOF

echo "✅ .gitignore mis à jour"

fi



# ============================================================
# 6. Commit
# ============================================================

echo "[6/7] 📝 Commit des fichiers..."


git add .


if git diff --cached --quiet; then

    echo "ℹ️ Aucun changement"

else

    FILES=$(git diff --cached --name-only | wc -l)

    echo "📁 $FILES fichiers ajoutés"

    git commit \
    -m "🚀 Initial deployment RAG chatbot platform $(date '+%Y-%m-%d %H:%M:%S')"

fi



# ============================================================
# 7. Push GitHub
# ============================================================

echo "[7/7] 📤 Push GitHub..."


git push -u origin "$BRANCH" || {

echo "⚠️ Push normal échoué"

echo "Tentative force push..."

git push -u origin "$BRANCH" --force

}



echo ""
echo "============================================================"
echo "✅ DEPLOIEMENT TERMINE"
echo "============================================================"
echo ""
echo "Projet : $REPO_NAME"
echo "Branche : $BRANCH"
echo "URL : https://github.com/${GIT_USER}/${REPO_NAME}"
echo ""
git log -1 --oneline
