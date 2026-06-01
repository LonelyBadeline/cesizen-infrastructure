# CESIZen — Guide de Setup Complet

## Table des matières
1. [Prérequis](#prérequis)
2. [Structure des repos Git](#structure-des-repos-git)
3. [Ports exposés](#ports-exposés)
4. [Installation pas à pas](#installation-pas-à-pas)
5. [Initialiser les repos Git](#initialiser-les-repos-git)
6. [Lancer le projet](#lancer-le-projet)
7. [Vérifications](#vérifications)
8. [Application Android](#application-android)
9. [Workflow Git recommandé](#workflow-git-recommandé)
10. [Secrets GitHub Actions](#secrets-github-actions)
11. [Commandes utiles](#commandes-utiles)
12. [Dépannage](#dépannage)

---

## Prérequis

| Outil | Version minimale | Installation |
|-------|-----------------|--------------|
| Docker Engine | 24.x | https://docs.docker.com/engine/install/ |
| Docker Compose | 2.20+ | Inclus avec Docker Desktop |
| GNU Make | 4.x | `brew install make` / `apt install make` |
| Git | 2.40+ | https://git-scm.com |
| Android Studio | Hedgehog 2023.1+ | https://developer.android.com/studio |
| JDK | 17 | `brew install openjdk@17` / `apt install openjdk-17-jdk` |

---

## Structure des repos Git

```
cesizen/                          <-- Dossier parent (non versionné)
├── cesizen-infrastructure/       <-- Repo 1 : Docker, Caddy, MySQL
├── cesizen-api/                  <-- Repo 2 : API Platform Symfony
├── cesizen-frontend/             <-- Repo 3 : Frontend Symfony/Twig
└── cesizen-mobile/               <-- Repo 4 : Android Java
```

> Les 4 dossiers doivent être au même niveau.
> Le `docker-compose.yml` utilise `../cesizen-api` et `../cesizen-frontend` comme contextes de build.

---

## Ports exposés

| Service | Port local | URL | Quand |
|---------|-----------|-----|-------|
| **Frontend** (HTTP) | 80 | http://localhost | Toujours |
| **API** (HTTP) | 80 via Caddy | http://api.localhost | Toujours |
| **HTTPS** | 443 | https://localhost | Si certs disponibles |
| **Adminer** (DB UI) | via Caddy | http://adminer.localhost | Profile `dev` uniquement |
| **MySQL** | 3306 | localhost:3306 | Toujours (connexion directe) |
| **Swagger / OpenAPI** | via Caddy | http://api.localhost/api/docs | Toujours |

> Pour l'émulateur Android, l'API est accessible via `http://10.0.2.2/api`
> (10.0.2.2 = alias vers localhost de la machine hôte dans l'émulateur Android)

### Ajouter les entrées hosts (dev local)

Sur macOS/Linux :
```bash
sudo sh -c 'echo "127.0.0.1 api.localhost adminer.localhost" >> /etc/hosts'
```

Sur Windows (PowerShell admin) :
```powershell
Add-Content -Path "C:\Windows\System32\drivers\etc\hosts" -Value "127.0.0.1 api.localhost adminer.localhost"
```

---

## Installation pas à pas

### Étape 1 — Cloner les repos

```bash
# Créer le dossier parent
mkdir cesizen && cd cesizen

# Cloner les 4 repos
git clone https://github.com/VOTRE_ORG/cesizen-infrastructure
git clone https://github.com/VOTRE_ORG/cesizen-api
git clone https://github.com/VOTRE_ORG/cesizen-frontend
git clone https://github.com/VOTRE_ORG/cesizen-mobile
```

### Étape 2 — Configurer l'environnement

```bash
cd cesizen-infrastructure

# Copier le fichier d'exemple
cp .env.example .env

# Éditer et renseigner les valeurs (OBLIGATOIRE)
nano .env
```

Valeurs à renseigner dans `.env` :
```env
MYSQL_ROOT_PASSWORD=UnMotDePasseRobuste123!
MYSQL_PASSWORD=AutreMotDePasse456!
API_APP_SECRET=une_chaine_aleatoire_de_32_caracteres_minimum
FRONTEND_APP_SECRET=autre_chaine_aleatoire_de_32_caracteres
JWT_PASSPHRASE=encore_une_phrase_secrete_pour_jwt
```

### Étape 3 — Build et démarrage

```bash
# Depuis cesizen-infrastructure/
docker compose up --build
```

Cette commande fait tout automatiquement :
1. Build les images Docker (API + Frontend)
2. Démarre tous les conteneurs
3. Installe les dépendances Composer
4. Génère les clés JWT (RSA 4096 bits)
5. Lance les migrations Doctrine
6. Charge les fixtures (données initiales)

> Durée estimée : 3–8 minutes selon la connexion internet

---

## Initialiser les repos Git

```bash
# ── cesizen-infrastructure ─────────────────────────────────────────────────────
cd cesizen-infrastructure
git init
git add .
git commit -m "feat: initial infrastructure setup"
git remote add origin https://github.com/LonelyBadeline/cesizen-infrastructure.git
git branch -M main
git push -u origin main

# ── cesizen-api ────────────────────────────────────────────────────────────────
cd ../cesizen-api
git init
git add .
git commit -m "feat: initial API Platform setup"
git remote add origin https://github.com/LonelyBadeline/cesizen-api.git
git branch -M main
git push -u origin main

# ── cesizen-frontend ───────────────────────────────────────────────────────────
cd ../cesizen-frontend
git init
git add .
git commit -m "feat: initial Symfony frontend setup"
git remote add origin https://github.com/LonelyBadeline/cesizen-frontend.git
git branch -M main
git push -u origin main

# ── cesizen-mobile ─────────────────────────────────────────────────────────────
cd ../cesizen-mobile
git init
git add .
git commit -m "feat: initial Android app setup"
git remote add origin https://github.com/LonelyBadeline/cesizen-mobile.git
git branch -M main
git push -u origin main
```

### Configurer la branche develop

```bash
# Faire ça pour chacun des 4 repos
git checkout -b develop
git push -u origin develop
```

---

### Vérifier que tout tourne

```bash
make ps
```

Résultat attendu :
```
NAME                 STATUS          PORTS
cesizen_db           Up (healthy)    0.0.0.0:3306->3306/tcp
cesizen_api          Up              80/tcp
cesizen_frontend     Up              80/tcp
cesizen_caddy        Up              0.0.0.0:80->80/tcp, 0.0.0.0:443->443/tcp
cesizen_adminer      Up              8080/tcp   ← seulement avec --profile dev
```

### Tester les URLs

```bash
# Frontend
curl -I http://localhost
# → HTTP/1.1 200 OK

# API (JSON:API)
curl -H "Accept: application/vnd.api+json" http://api.localhost/api/emotions
# → {"data": [...]}

# Swagger UI
open http://api.localhost/api/docs

# Adminer
open http://adminer.localhost
# Login: serveur=db, user=cesizen, password=<ton_mdp>, base=cesizen
```

### Identifiants de test

| Rôle | Email | Mot de passe |
|------|-------|-------------|
| Admin | admin@cesizen.fr | Admin@1234! |
| Utilisateur | user@cesizen.fr | User@1234! |

---

## Vérifications

### Test de l'API (login + token)

```bash
# 1. Login → récupérer le JWT
TOKEN=$(curl -s -X POST http://api.localhost/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"user@cesizen.fr","password":"User@1234!"}' \
  | grep -o '"token":"[^"]*"' | cut -d'"' -f4)

echo "Token : $TOKEN"

# 2. Appel authentifié
curl -H "Authorization: Bearer $TOKEN" \
     -H "Accept: application/vnd.api+json" \
     http://api.localhost/api/emotion_logs
```

### Vérifier les logs en cas de problème

```bash
make logs          # Tous les services
make logs-api      # API seulement
make logs-frontend # Frontend seulement

# Ou directement Docker
docker logs cesizen_api --tail 50
docker logs cesizen_db --tail 50
```

---

## Application Android

### Configuration de l'URL API

Dans `app/build.gradle`, l'URL est configurée :
```gradle
debug {
    // 10.0.2.2 = localhost de ta machine depuis l'émulateur
    buildConfigField "String", "API_BASE_URL", "\"http://10.0.2.2/api\""
}
release {
    buildConfigField "String", "API_BASE_URL", "\"https://api.cesizen.fr/api\""
}
```.

### Lancer depuis Android Studio

1. Ouvre Android Studio
2. File → Open → sélectionner `cesizen-mobile/`
3. Attendre la synchronisation Gradle (~2 minutes)
4. Sélectionner un émulateur ou connecter un appareil
5. Cliquer Run ▶

### Build depuis la ligne de commande

```bash
cd cesizen-mobile

# APK debug
./gradlew assembleDebug

# Installer sur l'appareil/émulateur connecté
./gradlew installDebug

# Tests unitaires
./gradlew test

# Lint
./gradlew lint
```

L'APK debug se trouve dans : `app/build/outputs/apk/debug/app-debug.apk`

---

## Workflow Git recommandé

### Branches

```
main          <-- production, protégée
develop       <-- intégration, CI/CD actif
feature/xxx   <-- nouvelles fonctionnalités
hotfix/xxx    <-- corrections urgentes en prod
```

### Exemple de workflow feature

```bash
# 1. Partir de develop
git checkout develop
git pull origin develop

# 2. Créer ta branche
git checkout -b feature/emotion-report-chart

# 3. Développer + commits atomiques
git add src/ui/emotion/EmotionReportFragment.java
git commit -m "feat(emotion): add pie chart to emotion report"

# 4. Push et Pull Request
git push origin feature/emotion-report-chart

# Créer la PR sur GitHub : feature/xxx → develop
# La CI se déclenche automatiquement

# 5. Après merge, nettoyer
git checkout develop
git pull
git branch -d feature/emotion-report-chart
```

### Convention de commits (Conventional Commits)

```
feat:     Nouvelle fonctionnalité
fix:      Correction de bug
docs:     Documentation
style:    Formatage (pas de logique)
refactor: Refactoring
test:     Ajout/correction de tests
chore:    Maintenance (deps, config)
ci:       CI/CD

Exemples :
feat(emotion): add emotion log delete with confirmation dialog
fix(api): handle 401 token expiry in OkHttp interceptor
test(auth): add unit tests for TokenManager
ci: add Trivy security scanner to Android pipeline
```

---

## Secrets GitHub Actions

À configurer dans **chaque repo** → Settings → Secrets → Actions :

### cesizen-api & cesizen-frontend
| Secret | Description |
|--------|-------------|
| *(aucun requis pour build/test)* | La CI ne déploie pas |

### cesizen-mobile
| Secret | Description |
|--------|-------------|
| `KEYSTORE_BASE64` | Keystore signé encodé en base64 (pour release) |
| `KEY_ALIAS` | Alias de la clé dans le keystore |
| `KEY_PASSWORD` | Mot de passe de la clé |
| `STORE_PASSWORD` | Mot de passe du keystore |

Générer un keystore de test :
```bash
keytool -genkey -v -keystore cesizen.keystore \
  -alias cesizen -keyalg RSA -keysize 2048 -validity 10000

# Encoder en base64 pour GitHub Secrets
base64 -i cesizen.keystore | pbcopy  # macOS
base64 cesizen.keystore | xclip      # Linux
```

---

## Commandes utiles

```bash
#  Infrastructure 
docker compose up              # Démarrer avec Adminer
docker compose down            # Arrêter
docker compose restart         # Redémarrer
docker compose ps              # Statut
docker compose logs            # Logs en temps réel
docker compose build           # Rebuild les images


# Sauvegarde manuelle de la BDD
docker exec cesizen_db mysqldump \
  -u cesizen -p<ton_mdp> cesizen > backup_$(date +%Y%m%d).sql

# ── Android ──────────────────────────────────────────────────────────────────
cd cesizen-mobile
./gradlew assembleDebug   # Build APK debug
./gradlew installDebug    # Installer sur émulateur
./gradlew test            # Tests unitaires
./gradlew lint            # Lint
```

---

## Dépannage

### La DB ne démarre pas

```bash
docker logs cesizen_db
# Vérifier que le port 3306 n'est pas déjà utilisé
lsof -i :3306
# Si MySQL tourne localement : sudo service mysql stop
```

### L'API retourne 500

```bash
docker compose logs-api
docker compose shell-api
php bin/console debug:container  # Vérifier les services
php bin/console doctrine:schema:validate  # Vérifier le schéma
```

### Les migrations échouent

```bash
docker compose shell-api
php bin/console doctrine:migrations:status
# Si état incohérent :
php bin/console doctrine:migrations:sync-metadata-storage
```

### JWT invalide / 401 partout

```bash
# Régénérer les clés JWT
docker compose jwt-keys
docker compose restart
```

### L'émulateur Android ne se connecte pas à l'API

```bash
# Vérifier que l'API répond depuis la machine hôte
curl http://localhost/api/emotions

# Depuis l'émulateur, 10.0.2.2 = hôte
# Vérifier que le pare-feu n'est pas activé
```

### Adminer ne s'affiche pas

```bash
# Adminer nécessite le profile dev
docker compose up  # (utilise --profile dev)
# Vérifier : http://adminer.localhost
# Serveur : db | User : cesizen | BDD : cesizen
```

### Reset complet (tout effacer)

```bash
docker compose down
docker volume rm cesizen-infrastructure_mysql_data
docker compose up --build
```
