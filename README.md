# GlamAura — Tienda Virtual de Maquillaje y Belleza

Aplicación móvil y web desarrollada con **Flutter**, conectada mediante una **API REST en PHP** a una base de datos relacional **MySQL / MariaDB**.

## Acceso en vivo (Oracle Cloud VPS)
- **Aplicación Web**: https://glamaura.168-138-225-185.sslip.io/glamaura/app/
- **API Productos (JSON)**: https://glamaura.168-138-225-185.sslip.io/glamaura/api.php?accion=productos

## Cuentas de prueba
- **Clienta**: `cliente@glamaura.com` / `cliente123`
- **Administradora**: `demo@glamaura.com` / `demo123`
- **Cupones activos**: `GLAM20` (-S/ 20), `BIENVENIDA` (-S/ 15), `GLAM10` (-10%), `AURA15` (-15%)

## Estructura clave del código
- `glamaura_app/lib/main.dart` — Arranque de la app y tema claro/oscuro.
- `glamaura_app/lib/config/api.dart` — Detección automática de la URL de la API.
- `glamaura_app/lib/providers/app_state.dart` — Estado global, sesión con token, carrito, cupones y pedidos.
- `glamaura_app/lib/widgets/comunes.dart` — Controles reutilizables (`Boton`, `Campo`, `ImagenRed`, `Fondo`, gráficos `CustomPaint`).
- `glamaura_app/lib/screens/tienda_screens.dart` — Navegación principal (`Shell` con barra inferior y `NavigationRail`), inicio, categorías y detalle.
- `glamaura_app/lib/screens/compra_screens.dart` — Carrito, checkout, boleta electrónica, pedidos y seguimiento.
- `glamaura_app/lib/screens/productos_admin_screen.dart` — Panel de administración (productos y gestión de pedidos).
- `glamaura/api.php` — API PHP (autenticación, roles, PDO, transacciones y validación en servidor).
- `glamaura/glamaura.sql` — Esquema relacional completo de 11 tablas en MySQL.
- `Guion_Exposicion_GlamAura_Completo.pdf` — Guion ilustrado para exposición.

> **Tip para mostrar el código en vivo desde GitHub**: abre este repositorio en el navegador y presiona la tecla **`.`** (punto) para abrir **VS Code en la web (`github.dev`)** sin instalar nada.
