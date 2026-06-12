-- Esquema de la base de datos para "Sitio Sublimado de Ropa (demo)"
-- Motor: MySQL / MariaDB

CREATE DATABASE IF NOT EXISTS sitio
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE sitio;

DROP TABLE IF EXISTS productos;

CREATE TABLE productos (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    nombre      VARCHAR(255) NOT NULL,
    descripcion TEXT,
    imagen      VARCHAR(255),
    url         VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
