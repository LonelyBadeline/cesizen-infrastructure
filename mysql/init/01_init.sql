-- CESIZen — Init MySQL
-- Ce fichier est exécuté au premier démarrage du conteneur

SET NAMES utf8mb4;
SET time_zone = '+00:00';

-- La base est créée par docker-compose via MYSQL_DATABASE
-- Ce script initialise les paramètres de sécurité

-- Forcer UTF8MB4 pour les emojis et caractères spéciaux
ALTER DATABASE cesizen CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
