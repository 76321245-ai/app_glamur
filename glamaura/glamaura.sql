DROP DATABASE IF EXISTS glamaura;

CREATE DATABASE glamaura
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE glamaura;

CREATE TABLE usuarios (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(120) NOT NULL,
  usuario VARCHAR(60) NOT NULL DEFAULT '',
  email VARCHAR(160) NOT NULL UNIQUE,
  clave VARCHAR(255) NOT NULL,
  rol ENUM('cliente','admin') NOT NULL DEFAULT 'cliente',
  telefono VARCHAR(40) NOT NULL DEFAULT '',
  avatar VARCHAR(255) NOT NULL DEFAULT '',
  metodo_pago_preferido VARCHAR(100) NOT NULL DEFAULT 'Tarjeta de crédito / débito',
  detalle_tarjeta VARCHAR(40) NOT NULL DEFAULT '•••• 1864',
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE sesiones (
  token CHAR(64) PRIMARY KEY,
  usuario_id INT NOT NULL,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  expira_en DATETIME NOT NULL,
  INDEX idx_sesiones_usuario (usuario_id),
  CONSTRAINT fk_sesiones_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE productos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(180) NOT NULL,
  marca VARCHAR(120) NOT NULL DEFAULT 'GlamAura',
  categoria VARCHAR(100) NOT NULL DEFAULT 'Maquillaje',
  precio DECIMAL(10,2) NOT NULL,
  descuento TINYINT UNSIGNED NOT NULL DEFAULT 0,
  rating DECIMAL(2,1) NOT NULL DEFAULT 4.8,
  resenas VARCHAR(60) NOT NULL DEFAULT '0',
  descripcion TEXT,
  imagen VARCHAR(255) NOT NULL DEFAULT '',
  destacado TINYINT(1) NOT NULL DEFAULT 0,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_productos_categoria (categoria),
  INDEX idx_productos_activo (activo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE cupones (
  codigo VARCHAR(40) PRIMARY KEY,
  tipo ENUM('fijo','porcentaje') NOT NULL,
  valor DECIMAL(10,2) NOT NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE direcciones (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  etiqueta VARCHAR(60) NOT NULL,
  direccion VARCHAR(200) NOT NULL,
  ciudad VARCHAR(120) NOT NULL,
  referencia VARCHAR(200) NOT NULL DEFAULT '',
  telefono VARCHAR(40) NOT NULL DEFAULT '',
  principal TINYINT(1) NOT NULL DEFAULT 0,
  INDEX idx_dir_usuario (usuario_id),
  CONSTRAINT fk_dir_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE favoritos (
  usuario_id INT NOT NULL,
  producto_id INT NOT NULL,
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (usuario_id, producto_id),
  CONSTRAINT fk_fav_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
  CONSTRAINT fk_fav_producto FOREIGN KEY (producto_id) REFERENCES productos(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE carrito (
  usuario_id INT NOT NULL,
  producto_id INT NOT NULL,
  variante VARCHAR(80) NOT NULL DEFAULT '',
  cantidad INT NOT NULL DEFAULT 1,
  PRIMARY KEY (usuario_id, producto_id, variante),
  CONSTRAINT fk_cart_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
  CONSTRAINT fk_cart_producto FOREIGN KEY (producto_id) REFERENCES productos(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE pedidos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  fecha DATE NOT NULL,
  fecha_estimada DATE NULL,
  subtotal DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  descuento DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  costo_envio DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  total DECIMAL(10,2) NOT NULL,
  cupon_codigo VARCHAR(40) NULL,
  estado ENUM('En proceso','Enviado','En camino','Entregado','Cancelado') NOT NULL DEFAULT 'En proceso',
  direccion VARCHAR(255) NOT NULL DEFAULT 'Av. Los Ángeles 123, Huancayo, Perú',
  metodo_envio VARCHAR(100) NOT NULL DEFAULT 'Envío estándar (S/ 9.90)',
  metodo_pago VARCHAR(100) NOT NULL DEFAULT 'Tarjeta de crédito / débito',
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_pedidos_usuario (usuario_id),
  CONSTRAINT fk_pedidos_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE RESTRICT,
  CONSTRAINT fk_pedidos_cupon FOREIGN KEY (cupon_codigo) REFERENCES cupones(codigo) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE pedido_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  pedido_id INT NOT NULL,
  producto_id INT NULL,
  nombre_producto VARCHAR(180) NOT NULL,
  imagen_producto VARCHAR(255) NOT NULL DEFAULT '',
  variante VARCHAR(80) NOT NULL DEFAULT '',
  cantidad INT NOT NULL DEFAULT 1,
  precio_unitario DECIMAL(10,2) NOT NULL,
  INDEX idx_pitems_pedido (pedido_id),
  CONSTRAINT fk_pitems_pedido FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE,
  CONSTRAINT fk_pitems_producto FOREIGN KEY (producto_id) REFERENCES productos(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE resenas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  producto_id INT NOT NULL,
  usuario_id INT NULL,
  autor VARCHAR(120) NOT NULL,
  rating DECIMAL(2,1) NOT NULL DEFAULT 5.0,
  comentario TEXT NOT NULL,
  fecha DATE NOT NULL,
  INDEX idx_resenas_producto (producto_id),
  CONSTRAINT fk_resenas_producto FOREIGN KEY (producto_id) REFERENCES productos(id) ON DELETE CASCADE,
  CONSTRAINT fk_resenas_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE codigos_recuperacion (
  email VARCHAR(160) PRIMARY KEY,
  codigo CHAR(6) NOT NULL,
  expira DATETIME NOT NULL,
  CONSTRAINT fk_codigos_email FOREIGN KEY (email) REFERENCES usuarios(email) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Datos iniciales
INSERT INTO usuarios (id, nombre, usuario, email, clave, rol, telefono, avatar, metodo_pago_preferido, detalle_tarjeta) VALUES
  (1, 'Mayori Demo', 'mayori_admin', 'demo@glamaura.com', SHA2('demo123', 256), 'admin', '947 545 629', '', 'Tarjeta de crédito / débito', '•••• 1864'),
  (2, 'Clienta Prueba', 'clienta_glam', 'cliente@glamaura.com', SHA2('cliente123', 256), 'cliente', '987 654 321', '', 'Yape / Plin', '•••• 1864');

INSERT INTO direcciones (id, usuario_id, etiqueta, direccion, ciudad, referencia, telefono, principal) VALUES
  (1, 1, 'Casa', 'Av. Los Ángeles 123', 'Huancayo, Perú', 'Frente al parque principal, puerta blanca', '947 545 629', 1),
  (2, 1, 'Instituto / Trabajo', 'Calle Real 450', 'Huancayo, Perú', 'Recepción 2do piso', '947 545 629', 0);

INSERT INTO cupones (codigo, tipo, valor, activo) VALUES
  ('GLAM20', 'fijo', 20.00, 1),
  ('BIENVENIDA', 'fijo', 15.00, 1),
  ('GLAM10', 'porcentaje', 10.00, 1),
  ('AURA15', 'porcentaje', 15.00, 1);

INSERT INTO productos (id, nombre, marca, categoria, precio, descuento, rating, resenas, descripcion, imagen, destacado, activo) VALUES
  (1, 'Perfume Glamour Pink', 'GlamAura Parfum', 'Fragancias', 79.90, 40, 4.9, '2', 'Fragancia dulce y duradera con notas de pétalos de rosa, vainilla cremosa y frutos rojos para resaltar tu belleza.', 'assets/perfume.jpg', 1, 1),
  (2, 'Labial Matte', 'GlamAura Velvet', 'Maquillaje', 49.90, 30, 5.0, '1', 'Labial de acabado aterciopelado, alta pigmentación y fórmula hidratante con vitamina E hasta por 12 horas.', 'assets/labios.jpg', 1, 1),
  (3, 'Base Fit Me Matte', 'Maybelline NY', 'Maquillaje', 69.90, 20, 4.7, '0', 'Base líquida matificante que afina poros y controla el brillo con cobertura natural uniforme todo el día.', 'assets/base fit.jpg', 1, 1),
  (4, 'Sombras Pro', 'GlamAura Studio', 'Maquillaje', 59.90, 30, 4.9, '0', 'Paleta profesional de 12 tonos entre mates sedosos y shimmers rosas y bronce, fácil de difuminar.', 'assets/sombras.jpg', 1, 1),
  (5, 'Crema Facial Glow', 'Sakura Beauty', 'Cuidado Facial', 59.90, 25, 4.8, '0', 'Rutina luminosa con extracto de flor de cerezo y ácido hialurónico para hidratar profundamente.', 'assets/skincer.jpg', 1, 1),
  (6, 'Sérum Glow Hidratante', 'GlamAura Skin', 'Skincare', 69.90, 35, 4.9, '0', 'Sérum concentrado con vitamina C y niacinamida que devuelve firmeza y brillo natural a tu rostro.', 'assets/skincer.jpg', 1, 1),
  (7, 'Set de Brochas Pro', 'Lamora Rose Gold', 'Accesorios', 69.90, 35, 4.9, '0', 'Set profesional de brochas ultra suaves con mango rose-gold para base, rubor, contorno y difuminado.', 'assets/brochas.jpg', 1, 1),
  (8, 'Polvo Compacto Silk', 'GlamAura Face', 'Cuidado Facial', 54.90, 15, 4.7, '0', 'Polvo compacto sedoso con espejo incluido que sella el maquillaje y aporta un acabado aterciopelado.', 'assets/cat_rostro.jpg', 0, 1),
  (9, 'Set Regalo Glam Box', 'GlamAura Edition', 'Ofertas', 119.90, 50, 5.0, '0', 'Caja de regalo de lujo con lazo satinado que incluye paleta de sombras, labial, vincha spa y accesorios.', 'assets/set.jpg', 1, 1),
  (10, 'Elixir Capilar Rosa', 'GlamAura Hair', 'Cuidado Capilar', 44.90, 40, 4.8, '0', 'Aceite reparador con argán y extracto de rosas que elimina el frizz y deja el cabello sedoso y perfumado.', 'assets/unas.jpg', 1, 1),
  (11, 'Loción Corporal Bloom', 'GlamAura Body', 'Belleza Corporal', 49.90, 30, 4.7, '0', 'Crema corporal perfumada de rápida absorción con manteca de karité y destellos perlados sutiles.', 'assets/labial mate.jpg', 0, 1),
  (12, 'Set Accesorios Gold', 'Amo More', 'Accesorios', 45.90, 20, 4.8, '0', 'Colección de aretes dorados con corazones y perlas para complementar tu look glam en cualquier ocasión.', 'assets/accesorios.jpg', 0, 1);

INSERT INTO resenas (producto_id, usuario_id, autor, rating, comentario, fecha) VALUES
  (1, NULL, 'Valeria M.', 5.0, '¡Huele delicioso! Me dura todo el día y el frasco es precioso.', '2026-11-18'),
  (1, NULL, 'Camila R.', 4.8, 'Envío súper rápido con GlamAura Express y llegó muy bien protegido.', '2026-11-14'),
  (2, NULL, 'Sofía P.', 5.0, 'El tono matte es hermoso y no reseca nada los labios. 10/10.', '2026-11-16');
