<?php
// ===== API Completa y Segura de GlamAura (PHP + MySQL + SMTP + Uploads) =====
// Ubicación: C:\xampp\htdocs\glamaura\api.php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Auth-Token');
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

$cfg = [
    'host' => getenv('GLAMAURA_DB_HOST') ?: 'localhost',
    'db'   => getenv('GLAMAURA_DB_NAME') ?: 'glamaura',
    'user' => getenv('GLAMAURA_DB_USER') ?: 'root',
    'pass' => getenv('GLAMAURA_DB_PASS') !== false ? getenv('GLAMAURA_DB_PASS') : '',
];

// ===== CONFIGURA AQUÍ TU CORREO GMAIL PARA ENVIAR CÓDIGOS REALES =====
$smtp = [
    'host'      => 'smtp.gmail.com',
    'port'      => 587,
    'user'      => '', // Ej: 'glamaura.soporte@gmail.com'
    'pass'      => '', // Contraseña de aplicación de 16 caracteres
    'from_name' => 'GlamAura',
];

function ok($d = []) {
    echo json_encode(['ok' => true] + $d, JSON_UNESCAPED_UNICODE);
    exit;
}

function fail($m, int $status = 200) {
    if ($status !== 200) {
        http_response_code($status);
    }
    echo json_encode(['ok' => false, 'error' => $m], JSON_UNESCAPED_UNICODE);
    exit;
}

function _smtpLeer($fp) {
    $res = '';
    while ($line = fgets($fp, 515)) {
        $res .= $line;
        if (isset($line[3]) && $line[3] === ' ') break;
    }
    return $res;
}

function _smtpCmd($fp, $cmd, $okPrefix) {
    fwrite($fp, $cmd . "\r\n");
    $res = _smtpLeer($fp);
    if (substr($res, 0, strlen($okPrefix)) !== $okPrefix) {
        throw new Exception("SMTP error ($cmd): " . trim($res));
    }
    return $res;
}

function enviarCorreoSmtp($smtp, $para, $asunto, $html) {
    $ctx = stream_context_create(['ssl' => ['verify_peer' => false, 'verify_peer_name' => false]]);
    $fp = @stream_socket_client("tcp://{$smtp['host']}:{$smtp['port']}", $errno, $errstr, 12, STREAM_CLIENT_CONNECT, $ctx);
    if (!$fp) throw new Exception("No se pudo conectar al servidor SMTP: $errstr");
    stream_set_timeout($fp, 12);

    _smtpLeer($fp);
    _smtpCmd($fp, 'EHLO glamaura.local', '250');
    _smtpCmd($fp, 'STARTTLS', '220');
    if (!stream_socket_enable_crypto($fp, true, STREAM_CRYPTO_METHOD_TLS_CLIENT)) {
        throw new Exception('No se pudo activar cifrado TLS con Gmail');
    }
    _smtpCmd($fp, 'EHLO glamaura.local', '250');
    _smtpCmd($fp, 'AUTH LOGIN', '334');
    _smtpCmd($fp, base64_encode($smtp['user']), '334');
    _smtpCmd($fp, base64_encode(str_replace(' ', '', $smtp['pass'])), '235');

    _smtpCmd($fp, "MAIL FROM:<{$smtp['user']}>", '250');
    _smtpCmd($fp, "RCPT TO:<$para>", '250');
    _smtpCmd($fp, 'DATA', '354');

    $asuntoEnc = '=?UTF-8?B?' . base64_encode($asunto) . '?=';
    $fromName  = '=?UTF-8?B?' . base64_encode($smtp['from_name']) . '?=';
    $msg = "From: $fromName <{$smtp['user']}>\r\n"
         . "To: <$para>\r\n"
         . "Subject: $asuntoEnc\r\n"
         . "MIME-Version: 1.0\r\n"
         . "Content-Type: text/html; charset=UTF-8\r\n\r\n"
         . $html . "\r\n.";
    _smtpCmd($fp, $msg, '250');
    _smtpCmd($fp, 'QUIT', '221');
    fclose($fp);
}

try {
    $pdo = new PDO(
        "mysql:host={$cfg['host']};dbname={$cfg['db']};charset=utf8mb4",
        $cfg['user'],
        $cfg['pass'],
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]
    );
} catch (Exception $e) {
    fail('Sin conexión a la base de datos glamaura', 500);
}

function usuarioPublico(array $u): array {
    return [
        'id' => (int)$u['id'],
        'nombre' => (string)($u['nombre'] ?? ''),
        'usuario' => (string)($u['usuario'] ?? ''),
        'email' => (string)($u['email'] ?? ''),
        'rol' => (string)($u['rol'] ?? 'cliente'),
        'telefono' => (string)($u['telefono'] ?? ''),
        'avatar' => (string)($u['avatar'] ?? ''),
        'metodo_pago_preferido' => (string)($u['metodo_pago_preferido'] ?? 'Tarjeta de crédito / débito'),
        'detalle_tarjeta' => (string)($u['detalle_tarjeta'] ?? '•••• 1864'),
    ];
}

function obtenerToken(array $in): string {
    $candidatos = [
        $_SERVER['HTTP_X_AUTH_TOKEN'] ?? '',
        $_SERVER['HTTP_AUTHORIZATION'] ?? '',
        $_SERVER['REDIRECT_HTTP_AUTHORIZATION'] ?? '',
    ];
    if (function_exists('getallheaders')) {
        foreach (getallheaders() as $k => $v) {
            $lk = strtolower($k);
            if ($lk === 'x-auth-token' || $lk === 'authorization') {
                $candidatos[] = (string)$v;
            }
        }
    }
    $candidatos[] = (string)($in['token'] ?? '');

    foreach ($candidatos as $raw) {
        $t = trim($raw);
        if ($t === '') continue;
        if (stripos($t, 'Bearer ') === 0) {
            $t = trim(substr($t, 7));
        }
        if (preg_match('/^[a-f0-9]{64}$/i', $t)) {
            return $t;
        }
    }
    return '';
}

function crearSesion(PDO $pdo, int $uid): string {
    $token = bin2hex(random_bytes(32));
    $pdo->exec('DELETE FROM sesiones WHERE expira_en < NOW()');
    $pdo->prepare('INSERT INTO sesiones (token, usuario_id, expira_en) VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 30 DAY))')
        ->execute([$token, $uid]);
    return $token;
}

function autenticar(PDO $pdo, array $in, bool $requerirAdmin = false): array {
    $token = obtenerToken($in);
    if ($token === '') {
        fail('Sesión expirada o no autorizada', 401);
    }
    $q = $pdo->prepare(
        'SELECT u.id, u.nombre, u.usuario, u.email, u.rol, u.telefono, u.avatar, u.metodo_pago_preferido, u.detalle_tarjeta
         FROM sesiones s
         JOIN usuarios u ON u.id = s.usuario_id
         WHERE s.token = ? AND s.expira_en > NOW()'
    );
    $q->execute([$token]);
    $u = $q->fetch();
    if (!$u) {
        fail('Sesión expirada o no autorizada', 401);
    }
    if ($requerirAdmin && ($u['rol'] ?? 'cliente') !== 'admin') {
        fail('Permisos de administrador requeridos', 403);
    }
    return $u;
}

function verificarClave(PDO $pdo, array $u, string $plain): bool {
    $hash = (string)($u['clave'] ?? '');
    if ($hash === '') return false;
    if (password_verify($plain, $hash)) {
        if (password_needs_rehash($hash, PASSWORD_DEFAULT)) {
            $pdo->prepare('UPDATE usuarios SET clave = ? WHERE id = ?')
                ->execute([password_hash($plain, PASSWORD_DEFAULT), (int)$u['id']]);
        }
        return true;
    }
    if (strlen($hash) === 64 && hash_equals($hash, hash('sha256', $plain))) {
        $pdo->prepare('UPDATE usuarios SET clave = ? WHERE id = ?')
            ->execute([password_hash($plain, PASSWORD_DEFAULT), (int)$u['id']]);
        return true;
    }
    return false;
}

function actualizarResumenProducto(PDO $pdo, int $pid): void {
    $avg = $pdo->prepare('SELECT ROUND(AVG(rating), 1) AS avg_r, COUNT(*) AS cnt FROM resenas WHERE producto_id = ?');
    $avg->execute([$pid]);
    $st = $avg->fetch();
    if ($st && (int)$st['cnt'] > 0) {
        $pdo->prepare('UPDATE productos SET rating = ?, resenas = ? WHERE id = ?')
            ->execute([(float)$st['avg_r'], (string)$st['cnt'], $pid]);
    }
}

$in     = json_decode(file_get_contents('php://input'), true);
if (!is_array($in)) $in = [];
$accion = $_GET['accion'] ?? '';

try {
    switch ($accion) {

        case 'ping':
            ok(['servidor' => 'GlamAura API v2.1', 'mysql' => true]);

        // ========== USUARIOS Y SESIÓN ==========
        case 'registro':
            $n = trim((string)($in['nombre'] ?? ''));
            $uName = trim((string)($in['usuario'] ?? ''));
            $e = strtolower(trim((string)($in['email'] ?? '')));
            $c = (string)($in['clave'] ?? '');
            if ($n === '' || !filter_var($e, FILTER_VALIDATE_EMAIL) || strlen($c) < 6) {
                fail('Datos no válidos');
            }
            $q = $pdo->prepare('SELECT id FROM usuarios WHERE email = ?');
            $q->execute([$e]);
            if ($q->fetch()) fail('Ese correo ya está registrado');

            $hash = password_hash($c, PASSWORD_DEFAULT);
            $pdo->prepare('INSERT INTO usuarios (nombre, usuario, email, clave, rol) VALUES (?, ?, ?, ?, ?)')
                ->execute([$n, $uName, $e, $hash, 'cliente']);
            $uid = (int)$pdo->lastInsertId();

            $qU = $pdo->prepare('SELECT id, nombre, usuario, email, rol, telefono, avatar, metodo_pago_preferido, detalle_tarjeta FROM usuarios WHERE id = ?');
            $qU->execute([$uid]);
            $u = $qU->fetch();
            $token = crearSesion($pdo, $uid);
            ok(['usuario' => usuarioPublico($u), 'token' => $token]);

        case 'login':
            $e = strtolower(trim((string)($in['email'] ?? '')));
            $c = (string)($in['clave'] ?? '');
            $q = $pdo->prepare('SELECT * FROM usuarios WHERE email = ?');
            $q->execute([$e]);
            $u = $q->fetch();
            if (!$u || !verificarClave($pdo, $u, $c)) {
                fail('Correo o contraseña incorrectos');
            }
            $token = crearSesion($pdo, (int)$u['id']);
            ok(['usuario' => usuarioPublico($u), 'token' => $token]);

        case 'login_social':
            $n = trim((string)($in['nombre'] ?? 'Usuaria GlamAura'));
            $e = strtolower(trim((string)($in['email'] ?? '')));
            if (!filter_var($e, FILTER_VALIDATE_EMAIL)) fail('Correo social no válido');
            $q = $pdo->prepare('SELECT * FROM usuarios WHERE email = ?');
            $q->execute([$e]);
            $u = $q->fetch();
            if (!$u) {
                $hash = password_hash(bin2hex(random_bytes(16)), PASSWORD_DEFAULT);
                $uName = strtolower(preg_replace('/[^a-zA-Z0-9_]/', '', strstr($e, '@', true) ?: 'usuaria'));
                $pdo->prepare('INSERT INTO usuarios (nombre, usuario, email, clave, rol) VALUES (?, ?, ?, ?, ?)')
                    ->execute([$n, $uName, $e, $hash, 'cliente']);
                $uid = (int)$pdo->lastInsertId();
                $q->execute([$e]);
                $u = $q->fetch();
            }
            $token = crearSesion($pdo, (int)$u['id']);
            ok(['usuario' => usuarioPublico($u), 'token' => $token]);

        case 'logout':
            $token = obtenerToken($in);
            if ($token !== '') {
                $pdo->prepare('DELETE FROM sesiones WHERE token = ?')->execute([$token]);
            }
            ok();

        case 'sesion_actual':
            $auth = autenticar($pdo, $in);
            ok(['usuario' => usuarioPublico($auth)]);

        case 'perfil_actualizar':
            $auth = autenticar($pdo, $in);
            $uid = (int)$auth['id'];
            $n   = trim((string)($in['nombre'] ?? ''));
            $tel = trim((string)($in['telefono'] ?? ''));
            $av  = trim((string)($in['avatar'] ?? ''));
            $uName = array_key_exists('usuario', $in)
                ? trim((string)$in['usuario'])
                : (string)$auth['usuario'];
            if (strlen($n) < 3) fail('Datos de perfil no válidos');

            $pdo->prepare('UPDATE usuarios SET nombre = ?, usuario = ?, telefono = ?, avatar = ? WHERE id = ?')
                ->execute([$n, $uName, $tel, $av, $uid]);
            $q = $pdo->prepare('SELECT id, nombre, usuario, email, rol, telefono, avatar, metodo_pago_preferido, detalle_tarjeta FROM usuarios WHERE id = ?');
            $q->execute([$uid]);
            ok(['usuario' => usuarioPublico($q->fetch())]);

        case 'perfil_pago':
            $auth = autenticar($pdo, $in);
            $uid = (int)$auth['id'];
            $metodo = trim((string)($in['metodo_pago_preferido'] ?? ''));
            $tarjeta = trim((string)($in['detalle_tarjeta'] ?? $auth['detalle_tarjeta']));
            if ($metodo === '') fail('Método de pago no válido');
            $pdo->prepare('UPDATE usuarios SET metodo_pago_preferido = ?, detalle_tarjeta = ? WHERE id = ?')
                ->execute([$metodo, $tarjeta, $uid]);
            ok();

        case 'clave_cambiar':
            $auth = autenticar($pdo, $in);
            $uid = (int)$auth['id'];
            $actual = (string)($in['actual'] ?? '');
            $nueva  = (string)($in['nueva'] ?? '');
            if (strlen($nueva) < 6) fail('La nueva contraseña debe tener al menos 6 caracteres');
            $q = $pdo->prepare('SELECT id, clave FROM usuarios WHERE id = ?');
            $q->execute([$uid]);
            $u = $q->fetch();
            if (!$u || !verificarClave($pdo, $u, $actual)) {
                fail('La contraseña actual es incorrecta');
            }
            $pdo->prepare('UPDATE usuarios SET clave = ? WHERE id = ?')
                ->execute([password_hash($nueva, PASSWORD_DEFAULT), $uid]);
            ok();

        case 'enviar_codigo_recuperacion':
            $e = strtolower(trim((string)($in['email'] ?? '')));
            if (!filter_var($e, FILTER_VALIDATE_EMAIL)) fail('Ingresa un correo electrónico válido');
            $q = $pdo->prepare('SELECT id, nombre FROM usuarios WHERE email = ?');
            $q->execute([$e]);
            $u = $q->fetch();
            if (!$u) fail('No encontramos una cuenta registrada con ese correo');

            $codigo = (string)random_int(100000, 999999);
            $pdo->prepare('INSERT INTO codigos_recuperacion (email, codigo, expira)
                           VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 15 MINUTE))
                           ON DUPLICATE KEY UPDATE codigo = VALUES(codigo), expira = VALUES(expira)')
                ->execute([$e, $codigo]);

            if (!empty($smtp['user']) && !empty($smtp['pass'])) {
                $nombreHtml = htmlspecialchars($u['nombre'], ENT_QUOTES, 'UTF-8');
                $html = "<div style='font-family:Arial,sans-serif;background:#fff0f6;padding:28px;border-radius:18px;max-width:460px;margin:auto;'>"
                      . "<h2 style='color:#e61e76;text-align:center;margin-top:0;'>👑 GlamAura</h2>"
                      . "<p style='color:#1f161c;'>Hola <b>$nombreHtml</b>,</p>"
                      . "<p style='color:#555;'>Usa este código para restablecer tu contraseña:</p>"
                      . "<div style='background:#e61e76;color:#fff;font-size:30px;font-weight:bold;letter-spacing:8px;text-align:center;padding:14px;border-radius:14px;margin:18px 0;'>$codigo</div>"
                      . "<p style='color:#777;font-size:12px;'>Expira en 15 minutos.</p></div>";
                try {
                    enviarCorreoSmtp($smtp, $e, "Tu código de recuperación GlamAura: $codigo", $html);
                    ok(['enviado_correo' => true, 'mensaje' => "Enviamos el código de 6 dígitos a $e"]);
                } catch (Exception $mailErr) {
                    fail('No se pudo enviar el correo SMTP: ' . $mailErr->getMessage());
                }
            } else {
                ok(['enviado_correo' => false, 'codigo_demo' => $codigo, 'mensaje' => 'SMTP sin configurar en api.php']);
            }

        case 'recuperar_clave':
            $e      = strtolower(trim((string)($in['email'] ?? '')));
            $codigo = trim((string)($in['codigo'] ?? ''));
            $c      = (string)($in['clave'] ?? '');
            if (!filter_var($e, FILTER_VALIDATE_EMAIL) || strlen($c) < 6) fail('Datos no válidos');
            $q = $pdo->prepare('SELECT codigo, expira FROM codigos_recuperacion WHERE email = ?');
            $q->execute([$e]);
            $row = $q->fetch();
            if (!$row || $row['codigo'] !== $codigo) fail('Código incorrecto. Revisa tu correo.');
            if (strtotime($row['expira']) < time()) fail('El código expiró. Solicita uno nuevo.');
            $pdo->prepare('UPDATE usuarios SET clave = ? WHERE email = ?')
                ->execute([password_hash($c, PASSWORD_DEFAULT), $e]);
            $pdo->prepare('DELETE FROM codigos_recuperacion WHERE email = ?')->execute([$e]);
            ok();

        // ========== SUBIR IMAGEN REAL (GALERÍA / CÁMARA) ==========
        case 'subir_imagen':
            autenticar($pdo, $in);
            $b64 = (string)($in['base64'] ?? '');
            if ($b64 === '') fail('Imagen vacía');
            if (strpos($b64, 'base64,') !== false) {
                $b64 = substr($b64, strpos($b64, 'base64,') + 7);
            }
            $bin = base64_decode($b64, true);
            if ($bin === false) fail('Formato de imagen no válido');
            if (strlen($bin) > 5 * 1024 * 1024) fail('La imagen supera el máximo permitido de 5 MB');

            $info = @getimagesizefromstring($bin);
            $mime = $info['mime'] ?? '';
            $extMap = [
                'image/jpeg' => 'jpg',
                'image/png'  => 'png',
                'image/webp' => 'webp',
                'image/gif'  => 'gif',
            ];
            if (!isset($extMap[$mime])) fail('Solo se permiten imágenes JPG, PNG, WEBP o GIF');

            $dir = __DIR__ . '/uploads';
            if (!is_dir($dir)) mkdir($dir, 0775, true);
            $file = 'img_' . time() . '_' . random_int(1000, 9999) . '.' . $extMap[$mime];
            file_put_contents("$dir/$file", $bin);
            $esHttps = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off')
                || (strtolower($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '') === 'https');
            $scheme = $esHttps ? 'https' : 'http';
            $base = $scheme . '://' . $_SERVER['HTTP_HOST'] . dirname($_SERVER['SCRIPT_NAME']);
            ok(['url' => rtrim($base, '/') . "/uploads/$file"]);

        // ========== PRODUCTOS (CRUD CON BORRADO LÓGICO Y ROL ADMIN) ==========
        case 'productos':
            ok(['datos' => $pdo->query('SELECT * FROM productos WHERE activo = 1 ORDER BY id DESC')->fetchAll()]);

        case 'producto_crear':
            autenticar($pdo, $in, true);
            $nombre      = trim((string)($in['nombre'] ?? ''));
            $marca       = trim((string)($in['marca'] ?? 'GlamAura'));
            $categoria   = trim((string)($in['categoria'] ?? 'Maquillaje'));
            $descripcion = trim((string)($in['descripcion'] ?? ''));
            $imagen      = trim((string)($in['imagen'] ?? ''));
            $precio      = (float)($in['precio'] ?? 0);
            $rating      = max(0, min(5, (float)($in['rating'] ?? 4.8)));
            $descuento   = max(0, min(100, (int)($in['descuento'] ?? 0)));
            $destacado   = !empty($in['destacado']) ? 1 : 0;
            $resenas     = trim((string)($in['resenas'] ?? '0'));
            if ($nombre === '' || $precio <= 0) fail('Nombre y precio válido son obligatorios');
            $pdo->prepare('INSERT INTO productos (nombre, marca, categoria, precio, descuento, rating, resenas, descripcion, imagen, destacado, activo)
                           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)')
                ->execute([$nombre, $marca, $categoria, $precio, $descuento, $rating, $resenas, $descripcion, $imagen, $destacado]);
            ok(['id' => (int)$pdo->lastInsertId()]);

        case 'producto_actualizar':
            autenticar($pdo, $in, true);
            $id          = (int)($in['id'] ?? 0);
            $nombre      = trim((string)($in['nombre'] ?? ''));
            $marca       = trim((string)($in['marca'] ?? 'GlamAura'));
            $categoria   = trim((string)($in['categoria'] ?? 'Maquillaje'));
            $descripcion = trim((string)($in['descripcion'] ?? ''));
            $imagen      = trim((string)($in['imagen'] ?? ''));
            $precio      = (float)($in['precio'] ?? 0);
            $rating      = max(0, min(5, (float)($in['rating'] ?? 4.8)));
            $descuento   = max(0, min(100, (int)($in['descuento'] ?? 0)));
            $destacado   = !empty($in['destacado']) ? 1 : 0;
            if ($id <= 0 || $nombre === '' || $precio <= 0) fail('Datos no válidos para actualizar');
            $pdo->prepare('UPDATE productos
                           SET nombre = ?, marca = ?, categoria = ?, precio = ?, descuento = ?, rating = ?, descripcion = ?, imagen = ?, destacado = ?
                           WHERE id = ? AND activo = 1')
                ->execute([$nombre, $marca, $categoria, $precio, $descuento, $rating, $descripcion, $imagen, $destacado, $id]);
            ok();

        case 'producto_eliminar':
            autenticar($pdo, $in, true);
            $id = (int)($in['id'] ?? 0);
            if ($id <= 0) fail('ID de producto no válido');
            $pdo->beginTransaction();
            $pdo->prepare('UPDATE productos SET activo = 0 WHERE id = ?')->execute([$id]);
            $pdo->prepare('DELETE FROM favoritos WHERE producto_id = ?')->execute([$id]);
            $pdo->prepare('DELETE FROM carrito WHERE producto_id = ?')->execute([$id]);
            $pdo->commit();
            ok();

        // ========== CUPONES ==========
        case 'cupon_validar':
            $codigo = strtoupper(trim((string)($in['codigo'] ?? ($_GET['codigo'] ?? ''))));
            if ($codigo === '') fail('Ingresa un código promocional');
            $q = $pdo->prepare('SELECT codigo, tipo, valor FROM cupones WHERE codigo = ? AND activo = 1');
            $q->execute([$codigo]);
            $cup = $q->fetch();
            if (!$cup) fail('Código no válido. Prueba GLAM20, GLAM10 o AURA15');
            ok(['cupon' => [
                'codigo' => $cup['codigo'],
                'tipo'   => $cup['tipo'],
                'valor'  => (float)$cup['valor'],
            ]]);

        // ========== FAVORITOS EN MYSQL ==========
        case 'favoritos_ver':
            $auth = autenticar($pdo, $in);
            $q = $pdo->prepare('SELECT f.producto_id FROM favoritos f JOIN productos p ON p.id = f.producto_id WHERE f.usuario_id = ? AND p.activo = 1');
            $q->execute([(int)$auth['id']]);
            ok(['datos' => array_map('intval', array_column($q->fetchAll(), 'producto_id'))]);

        case 'favorito_toggle':
            $auth = autenticar($pdo, $in);
            $uid = (int)$auth['id'];
            $pid = (int)($in['producto_id'] ?? 0);
            if ($pid <= 0) fail('Producto no válido');
            $q = $pdo->prepare('SELECT 1 FROM favoritos WHERE usuario_id = ? AND producto_id = ?');
            $q->execute([$uid, $pid]);
            if ($q->fetch()) {
                $pdo->prepare('DELETE FROM favoritos WHERE usuario_id = ? AND producto_id = ?')->execute([$uid, $pid]);
                ok(['activo' => false]);
            } else {
                $pdo->prepare('INSERT IGNORE INTO favoritos (usuario_id, producto_id) VALUES (?, ?)')->execute([$uid, $pid]);
                ok(['activo' => true]);
            }

        // ========== DIRECCIONES EN MYSQL ==========
        case 'direcciones_ver':
            $auth = autenticar($pdo, $in);
            $q = $pdo->prepare('SELECT * FROM direcciones WHERE usuario_id = ? ORDER BY principal DESC, id ASC');
            $q->execute([(int)$auth['id']]);
            ok(['datos' => $q->fetchAll()]);

        case 'direccion_guardar':
            $auth = autenticar($pdo, $in);
            $uid = (int)$auth['id'];
            $id  = (int)($in['id'] ?? 0);
            $et  = trim((string)($in['etiqueta'] ?? 'Casa'));
            $dir = trim((string)($in['direccion'] ?? ''));
            $ciu = trim((string)($in['ciudad'] ?? 'Huancayo, Perú'));
            $ref = trim((string)($in['referencia'] ?? ''));
            $tel = trim((string)($in['telefono'] ?? ''));
            if ($dir === '') fail('Dirección no válida');

            if ($id > 0) {
                $qCheck = $pdo->prepare('SELECT id FROM direcciones WHERE id = ? AND usuario_id = ?');
                $qCheck->execute([$id, $uid]);
                if ($qCheck->fetch()) {
                    $pdo->prepare('UPDATE direcciones SET etiqueta=?, direccion=?, ciudad=?, referencia=?, telefono=? WHERE id=? AND usuario_id=?')
                        ->execute([$et, $dir, $ciu, $ref, $tel, $id, $uid]);
                    ok(['id' => $id]);
                }
            }
            $pdo->prepare('UPDATE direcciones SET principal = 0 WHERE usuario_id = ?')->execute([$uid]);
            $pdo->prepare('INSERT INTO direcciones (usuario_id, etiqueta, direccion, ciudad, referencia, telefono, principal) VALUES (?, ?, ?, ?, ?, ?, 1)')
                ->execute([$uid, $et, $dir, $ciu, $ref, $tel]);
            ok(['id' => (int)$pdo->lastInsertId()]);

        case 'direccion_principal':
            $auth = autenticar($pdo, $in);
            $uid = (int)$auth['id'];
            $id  = (int)($in['id'] ?? 0);
            if ($id <= 0) fail('Dirección no válida');
            $pdo->beginTransaction();
            $pdo->prepare('UPDATE direcciones SET principal = 0 WHERE usuario_id = ?')->execute([$uid]);
            $pdo->prepare('UPDATE direcciones SET principal = 1 WHERE id = ? AND usuario_id = ?')->execute([$id, $uid]);
            $pdo->commit();
            ok();

        case 'direccion_eliminar':
            $auth = autenticar($pdo, $in);
            $uid = (int)$auth['id'];
            $id = (int)($in['id'] ?? 0);
            $pdo->prepare('DELETE FROM direcciones WHERE id = ? AND usuario_id = ?')->execute([$id, $uid]);
            $qRem = $pdo->prepare('SELECT id, principal FROM direcciones WHERE usuario_id = ? ORDER BY principal DESC, id ASC');
            $qRem->execute([$uid]);
            $rem = $qRem->fetchAll();
            if ($rem && empty(array_filter($rem, fn($r) => (int)$r['principal'] === 1))) {
                $pdo->prepare('UPDATE direcciones SET principal = 1 WHERE id = ?')->execute([(int)$rem[0]['id']]);
            }
            ok();

        // ========== RESEÑAS EN MYSQL ==========
        case 'resenas_ver':
            $pid = (int)($in['producto_id'] ?? ($_GET['producto_id'] ?? 0));
            $q = $pdo->prepare('SELECT autor, rating, comentario, fecha FROM resenas WHERE producto_id = ? ORDER BY id DESC');
            $q->execute([$pid]);
            ok(['datos' => $q->fetchAll()]);

        case 'resena_crear':
            $auth = autenticar($pdo, $in);
            $uid = (int)$auth['id'];
            $pid = (int)($in['producto_id'] ?? 0);
            $aut = trim((string)($auth['nombre'] ?? 'Clienta GlamAura'));
            $rat = max(1, min(5, (float)($in['rating'] ?? 5)));
            $com = trim((string)($in['comentario'] ?? ''));
            if ($pid <= 0 || $com === '') fail('Escribe un comentario');
            $pdo->prepare('INSERT INTO resenas (producto_id, usuario_id, autor, rating, comentario, fecha) VALUES (?, ?, ?, ?, ?, CURDATE())')
                ->execute([$pid, $uid, $aut, $rat, $com]);
            actualizarResumenProducto($pdo, $pid);
            ok();

        // ========== CARRITO ==========
        case 'carrito_ver':
            $auth = autenticar($pdo, $in);
            $q = $pdo->prepare(
                'SELECT c.producto_id, c.variante, c.cantidad
                 FROM carrito c
                 JOIN productos p ON p.id = c.producto_id
                 WHERE c.usuario_id = ? AND p.activo = 1'
            );
            $q->execute([(int)$auth['id']]);
            ok(['datos' => $q->fetchAll()]);

        case 'carrito_agregar':
            $auth = autenticar($pdo, $in);
            $uid = (int)$auth['id'];
            $pid = (int)($in['producto_id'] ?? 0);
            $var = trim((string)($in['variante'] ?? ''));
            $qty = max(1, (int)($in['cantidad'] ?? 1));
            $qP = $pdo->prepare('SELECT id FROM productos WHERE id = ? AND activo = 1');
            $qP->execute([$pid]);
            if (!$qP->fetch()) fail('Producto no disponible');

            $pdo->prepare('INSERT INTO carrito (usuario_id, producto_id, variante, cantidad) VALUES (?, ?, ?, ?)
                           ON DUPLICATE KEY UPDATE cantidad = cantidad + VALUES(cantidad)')
                ->execute([$uid, $pid, $var, $qty]);
            ok();

        case 'carrito_cambiar':
            $auth = autenticar($pdo, $in);
            $uid = (int)$auth['id'];
            $pid = (int)($in['producto_id'] ?? 0);
            $var = trim((string)($in['variante'] ?? ''));
            $qty = max(1, (int)($in['cantidad'] ?? 1));
            $pdo->prepare('UPDATE carrito SET cantidad = ? WHERE usuario_id = ? AND producto_id = ? AND variante = ?')
                ->execute([$qty, $uid, $pid, $var]);
            ok();

        case 'carrito_quitar':
            $auth = autenticar($pdo, $in);
            $uid = (int)$auth['id'];
            $pid = (int)($in['producto_id'] ?? 0);
            $var = trim((string)($in['variante'] ?? ''));
            $pdo->prepare('DELETE FROM carrito WHERE usuario_id = ? AND producto_id = ? AND variante = ?')
                ->execute([$uid, $pid, $var]);
            ok();

        case 'carrito_vaciar':
            $auth = autenticar($pdo, $in);
            $pdo->prepare('DELETE FROM carrito WHERE usuario_id = ?')->execute([(int)$auth['id']]);
            ok();

        // ========== PEDIDOS ==========
        case 'pedido_confirmar':
            $auth = autenticar($pdo, $in);
            $uid = (int)$auth['id'];

            $pdo->beginTransaction();
            $q = $pdo->prepare(
                'SELECT c.producto_id, c.variante, c.cantidad, p.nombre, p.imagen, p.precio
                 FROM carrito c
                 JOIN productos p ON p.id = c.producto_id
                 WHERE c.usuario_id = ? AND p.activo = 1'
            );
            $q->execute([$uid]);
            $todosCarrito = $q->fetchAll();

            $itemsSel = isset($in['items_sel']) && is_array($in['items_sel']) ? $in['items_sel'] : [];
            $idsSel = isset($in['producto_ids']) && is_array($in['producto_ids'])
                ? array_values(array_filter(array_map('intval', $in['producto_ids'])))
                : [];

            $items = [];
            if (!empty($itemsSel)) {
                $mapaSel = [];
                foreach ($itemsSel as $sIt) {
                    $spid = (int)($sIt['producto_id'] ?? 0);
                    $svar = trim((string)($sIt['variante'] ?? ''));
                    if ($spid > 0) $mapaSel["$spid|$svar"] = true;
                }
                foreach ($todosCarrito as $cIt) {
                    $key = ((int)$cIt['producto_id']) . '|' . trim((string)$cIt['variante']);
                    if (isset($mapaSel[$key])) $items[] = $cIt;
                }
            } elseif (!empty($idsSel)) {
                $setIds = array_flip($idsSel);
                foreach ($todosCarrito as $cIt) {
                    if (isset($setIds[(int)$cIt['producto_id']])) $items[] = $cIt;
                }
            } else {
                $items = $todosCarrito;
            }

            if (!$items) {
                $pdo->rollBack();
                fail('El carrito está vacío');
            }

            $subtotal = 0.0;
            foreach ($items as $it) {
                $subtotal += ((float)$it['precio']) * ((int)$it['cantidad']);
            }
            $subtotal = round($subtotal, 2);

            $cuponCod = strtoupper(trim((string)($in['cupon_codigo'] ?? '')));
            $cuponValido = null;
            $descuento = 0.0;
            if ($cuponCod !== '') {
                $qCup = $pdo->prepare('SELECT codigo, tipo, valor FROM cupones WHERE codigo = ? AND activo = 1');
                $qCup->execute([$cuponCod]);
                $cup = $qCup->fetch();
                if (!$cup) {
                    $pdo->rollBack();
                    fail('Cupón no válido o inactivo');
                }
                $cuponValido = $cup['codigo'];
                if ($cup['tipo'] === 'fijo') {
                    $descuento = min($subtotal, round((float)$cup['valor'], 2));
                } else {
                    $descuento = round($subtotal * ((float)$cup['valor'] / 100.0), 2);
                }
            }

            $dir   = trim((string)($in['direccion'] ?? ''));
            if ($dir === '') $dir = 'Av. Los Ángeles 123, Huancayo, Perú';
            $envio = trim((string)($in['metodo_envio'] ?? 'Envío estándar (S/ 9.90)'));
            $pago  = trim((string)($in['metodo_pago'] ?? 'Tarjeta de crédito / débito'));

            $esRecojo = (stripos($envio, 'recojo') !== false || stripos($envio, 'gratis') !== false);
            $costoEnvio = $esRecojo ? 0.00 : 9.90;
            $diasEstimados = $esRecojo ? 1 : 3;
            $total = max(0.0, round($subtotal - $descuento + $costoEnvio, 2));

            $pdo->prepare(
                "INSERT INTO pedidos (usuario_id, fecha, fecha_estimada, subtotal, descuento, costo_envio, total, cupon_codigo, estado, direccion, metodo_envio, metodo_pago)
                 VALUES (?, CURDATE(), DATE_ADD(CURDATE(), INTERVAL $diasEstimados DAY), ?, ?, ?, ?, ?, 'En proceso', ?, ?, ?)"
            )->execute([$uid, $subtotal, $descuento, $costoEnvio, $total, $cuponValido, $dir, $envio, $pago]);
            $pid = (int)$pdo->lastInsertId();

            $ins = $pdo->prepare(
                'INSERT INTO pedido_items (pedido_id, producto_id, nombre_producto, imagen_producto, variante, cantidad, precio_unitario)
                 VALUES (?, ?, ?, ?, ?, ?, ?)'
            );
            $delCart = $pdo->prepare('DELETE FROM carrito WHERE usuario_id = ? AND producto_id = ? AND variante = ?');
            foreach ($items as $it) {
                $ins->execute([
                    $pid,
                    (int)$it['producto_id'],
                    (string)$it['nombre'],
                    (string)$it['imagen'],
                    (string)$it['variante'],
                    (int)$it['cantidad'],
                    (float)$it['precio'],
                ]);
                $delCart->execute([$uid, (int)$it['producto_id'], (string)$it['variante']]);
            }

            $pdo->commit();
            ok([
                'id'          => $pid,
                'subtotal'    => $subtotal,
                'descuento'   => $descuento,
                'costo_envio' => $costoEnvio,
                'total'       => $total,
            ]);

        case 'pedidos':
            $auth = autenticar($pdo, $in);
            $q = $pdo->prepare(
                'SELECT id, fecha, fecha_estimada, subtotal, descuento, costo_envio, total, cupon_codigo, estado, direccion, metodo_envio, metodo_pago
                 FROM pedidos WHERE usuario_id = ? ORDER BY id DESC'
            );
            $q->execute([(int)$auth['id']]);
            $lista = $q->fetchAll();
            $qi = $pdo->prepare(
                'SELECT producto_id, nombre_producto, imagen_producto, variante, cantidad, precio_unitario
                 FROM pedido_items WHERE pedido_id = ? ORDER BY id ASC'
            );
            foreach ($lista as &$p) {
                $qi->execute([$p['id']]);
                $p['items'] = $qi->fetchAll();
            }
            unset($p);
            ok(['datos' => $lista]);

        case 'pedidos_todos':
            autenticar($pdo, $in, true);
            $q = $pdo->query(
                'SELECT p.id, p.fecha, p.fecha_estimada, p.subtotal, p.descuento, p.costo_envio, p.total, p.cupon_codigo, p.estado, p.direccion, p.metodo_envio, p.metodo_pago, u.nombre AS cliente
                 FROM pedidos p LEFT JOIN usuarios u ON u.id = p.usuario_id ORDER BY p.id DESC'
            );
            $lista = $q->fetchAll();
            $qi = $pdo->prepare(
                'SELECT producto_id, nombre_producto, imagen_producto, variante, cantidad, precio_unitario
                 FROM pedido_items WHERE pedido_id = ? ORDER BY id ASC'
            );
            foreach ($lista as &$p) {
                $qi->execute([$p['id']]);
                $p['items'] = $qi->fetchAll();
            }
            unset($p);
            ok(['datos' => $lista]);

        case 'pedido_estado':
            $auth = autenticar($pdo, $in);
            $pid = (int)($in['id'] ?? 0);
            $est = trim((string)($in['estado'] ?? ''));
            $validos = ['En proceso', 'Enviado', 'En camino', 'Entregado', 'Cancelado'];
            if ($pid <= 0 || !in_array($est, $validos, true)) {
                fail('Estado de pedido no válido');
            }

            $qCur = $pdo->prepare('SELECT id, usuario_id, estado FROM pedidos WHERE id = ?');
            $qCur->execute([$pid]);
            $cur = $qCur->fetch();
            if (!$cur) fail('Pedido no encontrado');

            if ($auth['rol'] !== 'admin') {
                if ((int)$cur['usuario_id'] !== (int)$auth['id']) {
                    fail('No tienes permisos sobre este pedido', 403);
                }
                $permitidoCliente =
                    ($est === 'Cancelado' && in_array($cur['estado'], ['En proceso', 'Enviado'], true)) ||
                    ($est === 'Entregado' && $cur['estado'] === 'En camino');
                if (!$permitidoCliente) {
                    fail('Transición de estado no permitida', 403);
                }
            }

            $pdo->prepare('UPDATE pedidos SET estado = ? WHERE id = ?')->execute([$est, $pid]);
            ok();

        default:
            fail('Acción no válida');
    }
} catch (Exception $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    fail('Error del servidor: ' . $e->getMessage(), 500);
}
