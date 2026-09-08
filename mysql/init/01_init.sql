-- CESIZen — Init MySQL
-- Exécuté automatiquement au premier démarrage du container

SET NAMES utf8mb4;
SET time_zone = '+00:00';

-- Base principale
ALTER DATABASE cesizen CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Base de test (PHPUnit)
CREATE DATABASE IF NOT EXISTS cesizen_test
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

GRANT ALL PRIVILEGES ON cesizen_test.* TO 'cesizen'@'%';
FLUSH PRIVILEGES;
