# CESIZen — L'application de votre santé mentale

Projet CDA (Concepteur Développeur d'Applications) — Janvier 2024

## Architecture

```
cesizen/
├── cesizen-infrastructure/   # Docker Compose, Caddy, MySQL
├── cesizen-api/              # API Platform (Symfony 7.1, PHP 8.3)
├── cesizen-frontend/         # Frontend Symfony + Twig
└── cesizen-mobile/           # Application Android Java (à venir)
```

## Stack technique

| Couche | Technologie |
|--------|-------------|
| API | API Platform 3.3, Symfony 7.1, PHP 8.3 |
| Frontend | Symfony 7.1, Twig, PHP 8.3 |
| Base de données | MySQL 8.0 |
| Authentification | JWT (LexikJWTAuthenticationBundle) |
| Reverse proxy | Caddy (HTTPS auto) |
| Mobile | Java Android |
| CI/CD | GitHub Actions |

## Modules fonctionnels implémentés

- ✅ **Comptes utilisateurs** — Inscription, connexion, profil, réinitialisation MDP
- ✅ **Informations** — Pages de contenu, menus configurables
- ✅ **Diagnostics** — Questionnaire Holmes & Rahe, résultats
- ✅ **Exercices de respiration** — Cohérence cardiaque (7-4-8, 5-5, 4-6) avec animation
- ✅ **Activités de détente** — Catalogue, filtres, favoris
- ✅ **Tracker d'émotions** — Journal, CRUD, rapports, référentiel complet

## Démarrage rapide

### Prérequis
- Docker Engine ≥ 24
- Docker Compose ≥ 2.20
- GNU Make

### Installation

```bash
# 1. Cloner les 3 repos dans le même dossier parent
git clone https://github.com/cesizen/cesizen-infrastructure
git clone https://github.com/cesizen/cesizen-api
git clone https://github.com/cesizen/cesizen-frontend

# 2. Se placer dans l'infrastructure
cd cesizen-infrastructure

# 3. Copier le fichier d'environnement et remplir les valeurs
cp .env.example .env
nano .env  # Renseigner les mots de passe et secrets

# 4. Installation complète (build, migrations, fixtures)
make install
```

### URLs de développement

| Service | URL |
|---------|-----|
| Frontend | http://localhost |
| API | http://api.localhost |
| Swagger | http://api.localhost/api/docs |
| Adminer | http://adminer.localhost |

**Identifiants de test :**
- Admin : `admin@cesizen.fr` / `Admin@1234!`
- User : `user@cesizen.fr` / `User@1234!`

## Commandes utiles

```bash
# Voir l'état des services
make ps

# Voir les logs
make logs
make logs-api

# Shell dans les conteneurs
make shell-api
make shell-frontend

# Migrations
make migrate
make migrate-diff

# Tests
make test-all
make test-api
make test-frontend

# Fixtures
make fixtures

# Régénérer les clés JWT
make jwt-keys
```

## CI/CD GitHub Actions

Chaque repository dispose d'un pipeline CI/CD complet :

1. **Lint & Static Analysis** — Syntaxe PHP, YAML, Twig, `composer audit`
2. **Tests PHPUnit** — Tests unitaires et fonctionnels avec coverage
3. **Security Scan** — Trivy CVE scan + rapport SARIF GitHub Security
4. **Docker Build** — Validation des images dev et prod

Les pipelines se déclenchent sur :
- `push` sur `main`, `develop`, `feature/**`, `hotfix/**`
- `pull_request` vers `main` ou `develop`

## Sécurité

- **HTTPS** obligatoire en production (Caddy auto-TLS)
- **JWT** stocké en cookie `HttpOnly; Secure; SameSite=Lax`
- **CSRF** sur tous les formulaires Symfony
- **Rate limiting** sur login/register (5 requêtes/minute)
- **Headers sécurité** : HSTS, CSP, X-Frame-Options, X-Content-Type-Options
- **RBAC** : 3 rôles (`PUBLIC_ACCESS`, `ROLE_USER`, `ROLE_ADMIN`)
- **Isolation des données** : extension Doctrine filtre par utilisateur connecté
- **RGPD** : données personnelles isolées, pas de transfert hors UE

## Structure de la BDD

Entités principales :
- `user` — Utilisateurs (rôles, profil)
- `emotion` — Référentiel hiérarchique (niveau 1 & 2)
- `emotion_log` — Journal de bord du tracker
- `menu` / `information_page` — CMS léger
- `diagnostic` / `diagnostic_element` / `diagnostic_evaluation` — Holmes & Rahe
- `breathing_exercise` — Exercices de respiration
- `activity` / `activity_type` / `activity_favorite` — Activités

## Modules choisis

Conformément au cahier des charges, les modules obligatoires sont implémentés
(Comptes utilisateurs + Informations) et le module **Tracker d'émotions** a été
choisi comme module facultatif.
