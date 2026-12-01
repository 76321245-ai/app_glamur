import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api.dart';
import '../config/imagenes.dart';

double _d(Object? v) => double.tryParse('$v') ?? 0.0;
int _i(Object? v) => int.tryParse('$v') ?? 0;

class Producto {
  final int id;
  final String nombre;
  final String marca;
  final String categoria;
  final String resenas;
  final String descripcion;
  final String imagen;
  final double precio;
  final double rating;
  final int descuento;
  final bool destacado;

  Producto({
    required this.id,
    required this.nombre,
    required this.marca,
    required this.categoria,
    required this.resenas,
    required this.descripcion,
    required this.imagen,
    required this.precio,
    required this.rating,
    required this.descuento,
    required this.destacado,
  });

  Producto.fromMap(Map<String, dynamic> m)
      : id = _i(m['id']),
        nombre = '${m['nombre'] ?? ''}',
        marca = '${m['marca'] ?? 'GlamAura'}',
        categoria = '${m['categoria'] ?? 'Maquillaje'}',
        resenas = '${m['resenas'] ?? '0'}',
        descripcion = '${m['descripcion'] ?? ''}',
        imagen = '${m['imagen'] ?? ''}',
        precio = _d(m['precio']),
        rating = _d(m['rating']) == 0 ? 4.8 : _d(m['rating']),
        descuento = _i(m['descuento']),
        destacado = _i(m['destacado']) == 1 || m['destacado'] == true;

  Map<String, dynamic> toMap() => {
        'id': id,
        'nombre': nombre,
        'marca': marca,
        'categoria': categoria,
        'resenas': resenas,
        'descripcion': descripcion,
        'imagen': imagen,
        'precio': precio,
        'rating': rating,
        'descuento': descuento,
        'destacado': destacado ? 1 : 0,
      };

  double get precioOriginal {
    if (descuento <= 0 || descuento >= 95) return precio;
    final raw = precio / (1 - descuento / 100.0);
    return (raw * 10).roundToDouble() / 10;
  }
}

class ItemCarrito {
  final Producto p;
  final int cantidad;
  final String variante;

  ItemCarrito(this.p, this.cantidad, {this.variante = ''});

  String get clave => '${p.id}|$variante';
}

class ItemPedido {
  final int productoId;
  final String nombre;
  final String imagen;
  final String variante;
  final int cantidad;
  final double precioUnitario;

  const ItemPedido({
    required this.productoId,
    required this.nombre,
    required this.imagen,
    this.variante = '',
    this.cantidad = 1,
    required this.precioUnitario,
  });

  double get subtotal => precioUnitario * cantidad;

  factory ItemPedido.fromMap(Map<String, dynamic> m) => ItemPedido(
        productoId: _i(m['producto_id']),
        nombre: '${m['nombre_producto'] ?? m['nombre'] ?? 'Producto GlamAura'}',
        imagen: '${m['imagen_producto'] ?? m['imagen'] ?? ''}',
        variante: '${m['variante'] ?? ''}',
        cantidad: _i(m['cantidad']) > 0 ? _i(m['cantidad']) : 1,
        precioUnitario: _d(m['precio_unitario'] ?? m['precio']),
      );

  Map<String, dynamic> toMap() => {
        'producto_id': productoId,
        'nombre_producto': nombre,
        'imagen_producto': imagen,
        'variante': variante,
        'cantidad': cantidad,
        'precio_unitario': precioUnitario,
      };
}

class Pedido {
  final int id;
  final String fecha;
  final String estado;
  final double total;
  final List<ItemPedido> items;
  final String cliente;
  final String direccion;
  final String metodoEnvio;
  final String metodoPago;
  final String courier;
  final String fechaEstimada;
  final double subtotal;
  final double descuento;
  final double costoEnvio;
  final String? cuponCodigo;

  Pedido(
    this.id,
    this.fecha,
    this.estado,
    this.total,
    this.items, {
    this.cliente = 'Clienta GlamAura',
    this.direccion = 'Av. Los Ángeles 123, Huancayo, Perú',
    this.metodoEnvio = 'Envío estándar (S/ 9.90)',
    this.metodoPago = 'Tarjeta de crédito / débito',
    this.courier = 'GlamAura Express',
    this.fechaEstimada = '',
    this.subtotal = 0,
    this.descuento = 0,
    this.costoEnvio = 0,
    this.cuponCodigo,
  });

  /// Paso de seguimiento: -1=Cancelado, 0=Pedido, 1=Enviado, 2=En reparto, 3=Entregado
  int get pasoTracking => switch (estado) {
        'Cancelado' => -1,
        'Entregado' => 3,
        'En camino' || 'En reparto' => 2,
        'Enviado' => 1,
        _ => 0,
      };

  Map<String, dynamic> toMap() => {
        'id': id,
        'fecha': fecha,
        'estado': estado,
        'total': total,
        'items': items.map((e) => e.toMap()).toList(),
        'cliente': cliente,
        'direccion': direccion,
        'metodoEnvio': metodoEnvio,
        'metodoPago': metodoPago,
        'courier': courier,
        'fechaEstimada': fechaEstimada,
        'subtotal': subtotal,
        'descuento': descuento,
        'costoEnvio': costoEnvio,
        'cuponCodigo': cuponCodigo,
      };
}

class Direccion {
  final String id;
  final String etiqueta;
  final String direccion;
  final String ciudad;
  final String referencia;
  final String telefono;
  final bool principal;

  const Direccion({
    required this.id,
    required this.etiqueta,
    required this.direccion,
    required this.ciudad,
    this.referencia = '',
    this.telefono = '',
    this.principal = false,
  });

  String get completa => '$direccion, $ciudad';

  factory Direccion.fromMap(Map<String, dynamic> m) => Direccion(
        id: '${m['id']}',
        etiqueta: '${m['etiqueta'] ?? 'Casa'}',
        direccion: '${m['direccion'] ?? ''}',
        ciudad: '${m['ciudad'] ?? 'Huancayo, Perú'}',
        referencia: '${m['referencia'] ?? ''}',
        telefono: '${m['telefono'] ?? ''}',
        principal: _i(m['principal']) == 1 || m['principal'] == true,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'etiqueta': etiqueta,
        'direccion': direccion,
        'ciudad': ciudad,
        'referencia': referencia,
        'telefono': telefono,
        'principal': principal ? 1 : 0,
      };
}

class Resena {
  final String autor;
  final double rating;
  final String fecha;
  final String comentario;

  const Resena({
    required this.autor,
    required this.rating,
    required this.fecha,
    required this.comentario,
  });
}

class NotificacionItem {
  final String titulo;
  final String mensaje;
  final String tiempo;
  final IconData icono;
  final String? cupon;
  bool leida;

  NotificacionItem({
    required this.titulo,
    required this.mensaje,
    required this.tiempo,
    required this.icono,
    this.cupon,
    this.leida = false,
  });
}

class MensajeChat {
  final String texto;
  final bool esUsuario;
  final String hora;

  const MensajeChat({
    required this.texto,
    required this.esUsuario,
    required this.hora,
  });
}

class AppState extends ChangeNotifier {
  Map<String, Object?>? usuario;
  String? token;

  List<Producto> productos = [];
  List<ItemCarrito> carrito = [];
  Set<String> seleccionadosCarrito = {};
  List<Pedido> pedidos = [];
  List<Pedido> pedidosAdmin = [];
  Set<int> favoritosIds = {};
  List<Direccion> direcciones = [];
  int direccionActivaIdx = 0;

  // Cupón aplicado
  String? cuponCodigo;
  double _cuponMontoFijo = 0;
  double _cuponPorcentaje = 0;

  // Preferencias de app / Configuración
  bool modoOscuro = false;
  String idioma = 'Español';
  bool autenticacionBiometrica = false;
  bool notificaciones = true;
  bool modoOffline = false;
  String servidorUrl = '';
  String avatarPersonalizado = '';
  String metodoPagoPreferido = 'Tarjeta de crédito / débito';
  String detalleTarjeta = '•••• 1864';
  int avatarIdx = 0;
  int tab = 0; // 0=Inicio, 1=Categorías, 2=Carrito, 3=Pedidos, 4=Perfil

  /// Traductor instantáneo Español / English
  String t(String es, String en) => idioma == 'English' ? en : es;

  bool get esAdmin => usuario?['rol'] == 'admin';
  String get telefonoUsuario => '${usuario?['telefono'] ?? ''}';

  List<NotificacionItem> listaNotificaciones = _notificacionesIniciales();

  static List<NotificacionItem> _notificacionesIniciales() => [
        NotificacionItem(
          titulo: '¡Cupón exclusivo S/ 20 OFF! 🎀',
          mensaje: 'Usa el código GLAM20 en tu carrito y ahorra S/ 20.00 en tu compra.',
          tiempo: 'Hace 15 min',
          icono: Icons.local_offer_rounded,
          cupon: 'GLAM20',
        ),
        NotificacionItem(
          titulo: '¡Hasta -50% en toda la tienda! 💖',
          mensaje: 'Descubre Perfume Glamour Pink, Labial Matte y Skincare Glow con oferta especial.',
          tiempo: 'Hoy',
          icono: Icons.auto_awesome_rounded,
          cupon: 'GLAM10',
          leida: true,
        ),
      ];

  final List<MensajeChat> chatMensajes = [
    const MensajeChat(
      texto: '¡Hola! Soy Aura, tu asistente virtual de GlamAura ♡ ¿En qué te puedo ayudar hoy?',
      esUsuario: false,
      hora: 'Ahora',
    ),
  ];

  final Map<int, List<Resena>> resenasPorProducto = {};

  int? get uid => usuario?['id'] as int?;

  String get primerNombre {
    final full = (usuario?['nombre'] ?? 'Invitada') as String;
    final clean = full.trim();
    if (clean.isEmpty) return 'Invitada';
    return clean.split(' ').first;
  }

  Direccion get direccionActiva => direcciones.isNotEmpty
      ? direcciones[direccionActivaIdx.clamp(0, direcciones.length - 1)]
      : const Direccion(
          id: 'default',
          etiqueta: 'Casa',
          direccion: 'Av. Los Ángeles 123',
          ciudad: 'Huancayo, Perú',
        );

  int get notificacionesSinLeer => listaNotificaciones.where((n) => !n.leida).length;

  static List<Producto> get _catalogoDemo => [
        Producto(
          id: 1,
          nombre: 'Perfume Glamour Pink',
          marca: 'GlamAura Parfum',
          categoria: 'Fragancias',
          resenas: '2',
          descripcion:
              'Fragancia dulce y duradera con notas de pétalos de rosa, vainilla cremosa y frutos rojos para resaltar tu belleza.',
          imagen: Imagenes.perfume,
          precio: 79.90,
          rating: 4.9,
          descuento: 40,
          destacado: true,
        ),
        Producto(
          id: 2,
          nombre: 'Labial Matte',
          marca: 'GlamAura Velvet',
          categoria: 'Maquillaje',
          resenas: '1',
          descripcion:
              'Labial de acabado aterciopelado, alta pigmentación y fórmula hidratante con vitamina E hasta por 12 horas.',
          imagen: Imagenes.labial,
          precio: 49.90,
          rating: 5.0,
          descuento: 30,
          destacado: true,
        ),
        Producto(
          id: 3,
          nombre: 'Base Fit Me Matte',
          marca: 'Maybelline NY',
          categoria: 'Maquillaje',
          resenas: '0',
          descripcion:
              'Base líquida matificante que afina poros y controla el brillo con cobertura natural uniforme todo el día.',
          imagen: Imagenes.baseFit,
          precio: 69.90,
          rating: 4.7,
          descuento: 20,
          destacado: true,
        ),
        Producto(
          id: 4,
          nombre: 'Sombras Pro',
          marca: 'GlamAura Studio',
          categoria: 'Maquillaje',
          resenas: '0',
          descripcion:
              'Paleta profesional de 12 tonos entre mates sedosos y shimmers rosas y bronce, fácil de difuminar.',
          imagen: Imagenes.sombras,
          precio: 59.90,
          rating: 4.9,
          descuento: 30,
          destacado: true,
        ),
        Producto(
          id: 5,
          nombre: 'Crema Facial Glow',
          marca: 'Sakura Beauty',
          categoria: 'Cuidado Facial',
          resenas: '0',
          descripcion:
              'Rutina luminosa con extracto de flor de cerezo y ácido hialurónico para hidratar profundamente.',
          imagen: Imagenes.skincare,
          precio: 59.90,
          rating: 4.8,
          descuento: 25,
          destacado: true,
        ),
        Producto(
          id: 6,
          nombre: 'Sérum Glow Hidratante',
          marca: 'GlamAura Skin',
          categoria: 'Skincare',
          resenas: '0',
          descripcion:
              'Sérum concentrado con vitamina C y niacinamida que devuelve firmeza y brillo natural a tu rostro.',
          imagen: Imagenes.skincare,
          precio: 69.90,
          rating: 4.9,
          descuento: 35,
          destacado: true,
        ),
        Producto(
          id: 7,
          nombre: 'Set de Brochas Pro',
          marca: 'Lamora Rose Gold',
          categoria: 'Accesorios',
          resenas: '0',
          descripcion:
              'Set profesional de brochas ultra suaves con mango rose-gold para base, rubor, contorno y difuminado.',
          imagen: Imagenes.brochas,
          precio: 69.90,
          rating: 4.9,
          descuento: 35,
          destacado: true,
        ),
        Producto(
          id: 8,
          nombre: 'Polvo Compacto Silk',
          marca: 'GlamAura Face',
          categoria: 'Cuidado Facial',
          resenas: '0',
          descripcion:
              'Polvo compacto sedoso con espejo incluido que sella el maquillaje y aporta un acabado aterciopelado.',
          imagen: Imagenes.rostro,
          precio: 54.90,
          rating: 4.7,
          descuento: 15,
          destacado: false,
        ),
        Producto(
          id: 9,
          nombre: 'Set Regalo Glam Box',
          marca: 'GlamAura Edition',
          categoria: 'Ofertas',
          resenas: '0',
          descripcion:
              'Caja de regalo de lujo con lazo satinado que incluye paleta de sombras, labial, vincha spa y accesorios.',
          imagen: Imagenes.setRegalo,
          precio: 119.90,
          rating: 5.0,
          descuento: 50,
          destacado: true,
        ),
        Producto(
          id: 10,
          nombre: 'Elixir Capilar Rosa',
          marca: 'GlamAura Hair',
          categoria: 'Cuidado Capilar',
          resenas: '0',
          descripcion:
              'Aceite reparador con argán y extracto de rosas que elimina el frizz y deja el cabello sedoso y perfumado.',
          imagen: Imagenes.unas,
          precio: 44.90,
          rating: 4.8,
          descuento: 40,
          destacado: true,
        ),
        Producto(
          id: 11,
          nombre: 'Loción Corporal Bloom',
          marca: 'GlamAura Body',
          categoria: 'Belleza Corporal',
          resenas: '0',
          descripcion:
              'Crema corporal perfumada de rápida absorción con manteca de karité y destellos perlados sutiles.',
          imagen: Imagenes.labialLiquido,
          precio: 49.90,
          rating: 4.7,
          descuento: 30,
          destacado: false,
        ),
        Producto(
          id: 12,
          nombre: 'Set Accesorios Gold',
          marca: 'Amo More',
          categoria: 'Accesorios',
          resenas: '0',
          descripcion:
              'Colección de aretes dorados con corazones y perlas para complementar tu look glam en cualquier ocasión.',
          imagen: Imagenes.accesorios,
          precio: 45.90,
          rating: 4.8,
          descuento: 20,
          destacado: false,
        ),
      ];

  /// Mapeo inteligente para que las 8 categorías del diseño encuentren tanto productos MySQL como nuevos
  List<Producto> productosPorCategoria(String cat) {
    final c = cat.toLowerCase();
    if (c == 'ofertas') {
      return productos.where((p) => p.descuento > 0 || p.categoria.toLowerCase() == 'sets').toList();
    }
    return productos.where((p) {
      final pc = p.categoria.toLowerCase();
      if (pc == c) return true;
      if (c == 'maquillaje') {
        return ['maquillaje', 'labios', 'ojos', 'rostro'].contains(pc);
      }
      if (c == 'cuidado facial') {
        return ['cuidado facial', 'skincare', 'rostro'].contains(pc);
      }
      if (c == 'fragancias') {
        return ['fragancias', 'perfumes'].contains(pc);
      }
      if (c == 'skincare') {
        return ['skincare', 'cuidado facial'].contains(pc);
      }
      if (c == 'cuidado capilar') {
        return ['cuidado capilar', 'uñas', 'sets'].contains(pc);
      }
      if (c == 'belleza corporal') {
        return ['belleza corporal', 'skincare', 'perfumes'].contains(pc);
      }
      return false;
    }).toList();
  }

  // ==========================================
  // CONEXIÓN CON LA API PHP
  // ==========================================

  Future<Map<String, dynamic>> _llamar(
    String accion, [
    Map<String, Object?> body = const {},
  ]) async {
    try {
      final headers = <String, String>{'Content-Type': 'application/json'};
      if (token != null && token!.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
        headers['X-Auth-Token'] = token!;
      }

      final r = await http
          .post(
            Uri.parse('$apiUrl?accion=$accion'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 5));

      final decoded = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
      modoOffline = false;
      return decoded;
    } catch (_) {
      modoOffline = true;
      return {
        'ok': false,
        'offline': true,
        'error': 'No se pudo conectar con el servidor',
      };
    }
  }

  // ==========================================
  // INICIAR APLICACIÓN
  // ==========================================

  Future<void> iniciar() async {
    final sp = await SharedPreferences.getInstance();

    servidorUrl = sp.getString('glam_servidor_url') ?? '';
    ApiConfig.setUrl(servidorUrl);

    token = sp.getString('sesion_token');
    final id = sp.getInt('sesion_id');
    if (id != null && token != null && token!.isNotEmpty) {
      usuario = {
        'id': id,
        'nombre': sp.getString('sesion_nombre') ?? '',
        'email': sp.getString('sesion_email') ?? '',
        'usuario': sp.getString('sesion_usuario') ?? '',
        'rol': sp.getString('sesion_rol') ?? 'cliente',
        'telefono': sp.getString('sesion_telefono') ?? '',
        'avatar': sp.getString('sesion_avatar') ?? '',
      };
    }

    final favs = sp.getStringList('glam_favoritos');
    if (favs != null) {
      favoritosIds = favs.map((e) => int.tryParse(e) ?? -1).where((e) => e > 0).toSet();
    }

    final dirsRaw = sp.getString('glam_direcciones');
    if (dirsRaw != null) {
      try {
        final list = (jsonDecode(dirsRaw) as List)
            .map((e) => Direccion.fromMap(e as Map<String, dynamic>))
            .toList();
        if (list.isNotEmpty) direcciones = list;
      } catch (_) {}
    }

    direccionActivaIdx = sp.getInt('glam_dir_idx') ?? 0;
    avatarIdx = sp.getInt('glam_avatar_idx') ?? 0;
    avatarPersonalizado = sp.getString('glam_avatar_custom') ?? (usuario?['avatar'] as String? ?? '');
    metodoPagoPreferido = sp.getString('glam_pago_pref') ?? 'Tarjeta de crédito / débito';
    detalleTarjeta = sp.getString('glam_tarjeta_det') ?? '•••• 1864';
    notificaciones = sp.getBool('glam_notif') ?? true;
    modoOscuro = sp.getBool('glam_dark') ?? false;
    idioma = sp.getString('glam_idioma') ?? 'Español';
    autenticacionBiometrica = sp.getBool('glam_bio') ?? false;

    await recargar();
  }

  /// Configurar y probar IP/URL del servidor XAMPP desde el celular real
  Future<({bool conectado, String mensaje})> configurarServidor(String entrada) async {
    final normalizada = entrada.trim().isEmpty ? '' : ApiConfig.normalizar(entrada);
    servidorUrl = normalizada;
    ApiConfig.setUrl(normalizada);
    final sp = await SharedPreferences.getInstance();
    await sp.setString('glam_servidor_url', normalizada);

    final r = await _llamar('ping');
    if (r['ok'] == true) {
      await recargar();
      return (conectado: true, mensaje: 'Conectado a MySQL (${ApiConfig.url})');
    }
    notifyListeners();
    return (
      conectado: false,
      mensaje: 'No se pudo conectar a ${ApiConfig.url}. Verifica XAMPP y tu red Wi-Fi.',
    );
  }

  /// Subir foto real (galería o cámara) al servidor PHP o conservar ruta local
  Future<String> subirImagen(Uint8List bytes, String rutaLocal) async {
    final b64 = base64Encode(bytes);
    final r = await _llamar('subir_imagen', {'base64': b64});
    if (r['ok'] == true && r['url'] != null && '${r['url']}'.isNotEmpty) {
      return '${r['url']}';
    }
    return rutaLocal;
  }

  Future<String?> actualizarPerfil({
    required String nombre,
    required String telefono,
    String? avatar,
  }) async {
    final nom = nombre.trim();
    final tel = telefono.trim();
    final av = avatar ?? avatarPersonalizado;
    if (nom.length < 3) return 'Ingresa un nombre válido';

    if (uid != null) {
      final r = await _llamar('perfil_actualizar', {
        'nombre': nom,
        'telefono': tel,
        'avatar': av,
      });
      if (r['ok'] != true && r['offline'] != true) {
        return '${r['error'] ?? 'No se pudo actualizar el perfil'}';
      }
    }

    usuario = {
      ...?usuario,
      'nombre': nom,
      'telefono': tel,
      'avatar': av,
    };
    avatarPersonalizado = av;
    final sp = await SharedPreferences.getInstance();
    if (sp.getInt('sesion_id') != null) {
      await sp.setString('sesion_nombre', nom);
      await sp.setString('sesion_telefono', tel);
      await sp.setString('sesion_avatar', av);
    }
    await sp.setString('glam_avatar_custom', av);
    notifyListeners();
    return null;
  }

  Future<void> guardarMetodoPago(String metodo, {String? tarjeta}) async {
    metodoPagoPreferido = metodo;
    if (tarjeta != null && tarjeta.isNotEmpty) {
      detalleTarjeta = tarjeta;
    }
    final sp = await SharedPreferences.getInstance();
    await sp.setString('glam_pago_pref', metodoPagoPreferido);
    await sp.setString('glam_tarjeta_det', detalleTarjeta);

    if (uid != null && token != null && token!.isNotEmpty) {
      await _llamar('perfil_pago', {
        'metodo_pago_preferido': metodoPagoPreferido,
        'detalle_tarjeta': detalleTarjeta,
      });
    }
    notifyListeners();
  }

  Future<String?> cambiarClaveActual(String actual, String nueva) async {
    if (nueva.length < 6) return 'La nueva contraseña debe tener mínimo 6 caracteres';
    final r = await _llamar('clave_cambiar', {
      'actual': actual,
      'nueva': nueva,
    });
    if (r['ok'] == true) return null;
    if (r['offline'] == true) {
      return 'Sin conexión al servidor para cambiar la contraseña';
    }
    return '${r['error'] ?? 'Contraseña actual incorrecta'}';
  }

  List<Resena> resenasDe(int productoId) => resenasPorProducto[productoId] ?? const [];

  Future<void> cargarResenasProducto(int productoId) async {
    final r = await _llamar('resenas_ver', {'producto_id': productoId});
    if (r['ok'] == true && r['datos'] is List) {
      resenasPorProducto[productoId] = [
        for (final m in r['datos'] as List)
          Resena(
            autor: '${m['autor']}',
            rating: _d(m['rating']),
            fecha: '${m['fecha']}'.split('-').reversed.join('/'),
            comentario: '${m['comentario']}',
          ),
      ];
      notifyListeners();
    }
  }

  Future<String?> agregarResena(int productoId, double rating, String comentario) async {
    final limpio = comentario.trim();
    if (limpio.isEmpty) return 'Escribe un comentario';

    final r = await _llamar('resena_crear', {
      'producto_id': productoId,
      'rating': rating,
      'comentario': limpio,
    });

    if (r['ok'] == true) {
      await cargarResenasProducto(productoId);
      await recargar();
      return null;
    }

    if (r['offline'] != true) {
      return '${r['error'] ?? 'Inicia sesión para publicar una reseña'}';
    }

    final autor = (usuario?['nombre'] as String?)?.trim();
    final autorFinal = (autor == null || autor.isEmpty) ? 'Clienta GlamAura' : autor;
    final ahora = DateTime.now();
    final fecha =
        '${ahora.day.toString().padLeft(2, '0')}/${ahora.month.toString().padLeft(2, '0')}/${ahora.year}';
    final lista = List<Resena>.from(resenasDe(productoId));
    lista.insert(
      0,
      Resena(autor: autorFinal, rating: rating, fecha: fecha, comentario: limpio),
    );
    resenasPorProducto[productoId] = lista;
    notifyListeners();
    return null;
  }

  // ==========================================
  // CONFIGURACIÓN (MODO OSCURO, IDIOMA, SEGURIDAD)
  // ==========================================

  Future<void> setModoOscuro(bool v) async {
    modoOscuro = v;
    notifyListeners();
    final sp = await SharedPreferences.getInstance();
    await sp.setBool('glam_dark', v);
  }

  Future<void> setIdioma(String v) async {
    idioma = v;
    notifyListeners();
    final sp = await SharedPreferences.getInstance();
    await sp.setString('glam_idioma', v);
  }

  Future<void> setBiometrica(bool v) async {
    autenticacionBiometrica = v;
    notifyListeners();
    final sp = await SharedPreferences.getInstance();
    await sp.setBool('glam_bio', v);
  }

  // ==========================================
  // CHAT EN LÍNEA (ASISTENTE GLAMAURA)
  // ==========================================

  void enviarMensajeChat(String texto) {
    final clean = texto.trim();
    if (clean.isEmpty) return;
    final now = DateTime.now();
    final hora = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    chatMensajes.add(MensajeChat(texto: clean, esUsuario: true, hora: hora));

    final lower = clean.toLowerCase();
    String respuesta;
    if (lower.contains('cupón') || lower.contains('cupon') || lower.contains('descuento')) {
      respuesta =
          '¡Tenemos cupones activos! 🎀 Usa GLAM20 para S/ 20.00 de descuento, GLAM10 para 10% OFF o AURA15 para 15% OFF directamente en Mi Carrito.';
    } else if (lower.contains('pedido') || lower.contains('envío') || lower.contains('envio') || lower.contains('seguimiento')) {
      final ult = pedidos.isNotEmpty ? '#${pedidos.first.id} (${pedidos.first.estado})' : 'tu compra';
      respuesta =
          'Puedes ver el estado y mapa en tiempo real de $ult desde la pestaña "Pedidos" → "Ver detalles". Enviamos con GlamAura Express a todo el Perú 🚚💖';
    } else if (lower.contains('pago') || lower.contains('yape') || lower.contains('paypal') || lower.contains('tarjeta')) {
      respuesta =
          'Aceptamos Tarjeta Visa/Mastercard, Yape / Plin (947 545 629), PayPal, Transferencia bancaria y Contra entrega 💳✨';
    } else if (lower.contains('hola') || lower.contains('buen')) {
      respuesta =
          '¡Hola $primerNombre! ♡ Estoy aquí para ayudarte con tus pedidos, envíos, cupones o recomendaciones de maquillaje.';
    } else {
      respuesta =
          '¡Gracias por escribirnos! 💖 Un asesor GlamAura revisará tu consulta. También puedes contactarnos al WhatsApp 947 545 629 o usar los accesos rápidos de arriba.';
    }

    chatMensajes.add(MensajeChat(texto: respuesta, esUsuario: false, hora: hora));
    notifyListeners();
  }

  // ==========================================
  // RECARGAR INFORMACIÓN
  // ==========================================

  Future<void> recargar() async {
    if (token != null && token!.isNotEmpty) {
      final rs = await _llamar('sesion_actual');
      if (rs['ok'] == true && rs['usuario'] is Map<String, dynamic>) {
        final u = rs['usuario'] as Map<String, dynamic>;
        usuario = {
          'id': _i(u['id']),
          'nombre': '${u['nombre'] ?? ''}',
          'email': '${u['email'] ?? ''}',
          'usuario': '${u['usuario'] ?? ''}',
          'rol': '${u['rol'] ?? 'cliente'}',
          'telefono': '${u['telefono'] ?? ''}',
          'avatar': '${u['avatar'] ?? ''}',
        };
        final av = '${u['avatar'] ?? ''}';
        avatarPersonalizado = av;
        final mp = '${u['metodo_pago_preferido'] ?? ''}';
        if (mp.isNotEmpty) metodoPagoPreferido = mp;
        final dt = '${u['detalle_tarjeta'] ?? ''}';
        if (dt.isNotEmpty) detalleTarjeta = dt;
      } else if (rs['offline'] != true) {
        await logout();
        return;
      }
    }

    final r = await _llamar('productos');
    if (r['ok'] == true && r['datos'] is List) {
      productos = [
        for (final m in r['datos'] as List) Producto.fromMap(m as Map<String, dynamic>),
      ];
    } else {
      final sp = await SharedPreferences.getInstance();
      final localRaw = sp.getString('glam_productos_local');
      if (localRaw != null) {
        try {
          productos = (jsonDecode(localRaw) as List)
              .map((e) => Producto.fromMap(e as Map<String, dynamic>))
              .toList();
        } catch (_) {
          productos = _catalogoDemo;
        }
      } else if (productos.isEmpty) {
        productos = _catalogoDemo;
      }
    }

    if (uid != null && token != null && token!.isNotEmpty) {
      final rf = await _llamar('favoritos_ver');
      if (rf['ok'] == true && rf['datos'] is List) {
        favoritosIds = (rf['datos'] as List).map((e) => _i(e)).where((e) => e > 0).toSet();
        final sp = await SharedPreferences.getInstance();
        await sp.setStringList('glam_favoritos', favoritosIds.map((e) => '$e').toList());
      }

      final rd = await _llamar('direcciones_ver');
      if (rd['ok'] == true && rd['datos'] is List) {
        direcciones = [
          for (final m in rd['datos'] as List) Direccion.fromMap(m as Map<String, dynamic>),
        ];
        final pIdx = direcciones.indexWhere((d) => d.principal);
        direccionActivaIdx = pIdx >= 0 ? pIdx : 0;
        await _guardarDirecciones();
      }
    }

    await _cargarCarrito();
    await _cargarPedidos();

    notifyListeners();
  }

  Future<void> _guardarProductosLocal() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      'glam_productos_local',
      jsonEncode(productos.map((e) => e.toMap()).toList()),
    );
  }

  // ==========================================
  // SESIÓN (API + FALLBACK SEGURO)
  // ==========================================

  Future<void> _entrar(
    Map<String, dynamic> u,
    bool recordar, {
    String? tokenIngreso,
  }) async {
    final tel = '${u['telefono'] ?? ''}';
    final av = '${u['avatar'] ?? ''}';
    final rol = '${u['rol'] ?? 'cliente'}';
    final mp = '${u['metodo_pago_preferido'] ?? ''}';
    final dt = '${u['detalle_tarjeta'] ?? ''}';

    token = tokenIngreso ?? token;
    usuario = {
      'id': _i(u['id']),
      'nombre': '${u['nombre'] ?? ''}',
      'email': '${u['email'] ?? ''}',
      'usuario': '${u['usuario'] ?? ''}',
      'rol': rol,
      'telefono': tel,
      'avatar': av,
    };

    if (mp.isNotEmpty) metodoPagoPreferido = mp;
    if (dt.isNotEmpty) detalleTarjeta = dt;
    avatarPersonalizado = av;

    final sp = await SharedPreferences.getInstance();
    await sp.setString('glam_avatar_custom', av);
    await sp.setString('glam_pago_pref', metodoPagoPreferido);
    await sp.setString('glam_tarjeta_det', detalleTarjeta);

    if (recordar) {
      await sp.setInt('sesion_id', _i(u['id']));
      await sp.setString('sesion_nombre', '${u['nombre'] ?? ''}');
      await sp.setString('sesion_email', '${u['email'] ?? ''}');
      await sp.setString('sesion_usuario', '${u['usuario'] ?? ''}');
      await sp.setString('sesion_rol', rol);
      await sp.setString('sesion_telefono', tel);
      await sp.setString('sesion_avatar', av);
      if (token != null && token!.isNotEmpty) {
        await sp.setString('sesion_token', token!);
      }
    } else {
      await _borrarSesion();
    }

    tab = 0;
    await recargar();
  }

  Future<void> _borrarSesion() async {
    final sp = await SharedPreferences.getInstance();
    for (final k in [
      'sesion_id',
      'sesion_nombre',
      'sesion_email',
      'sesion_usuario',
      'sesion_rol',
      'sesion_telefono',
      'sesion_avatar',
      'sesion_token',
    ]) {
      await sp.remove(k);
    }
  }

  Future<String?> login(String email, String clave, bool recordar) async {
    final cleanEmail = email.trim().toLowerCase();
    final r = await _llamar('login', {'email': cleanEmail, 'clave': clave});

    if (r['ok'] == true && r['usuario'] is Map<String, dynamic>) {
      await _entrar(
        r['usuario'] as Map<String, dynamic>,
        recordar,
        tokenIngreso: r['token']?.toString(),
      );
      return null;
    }

    if (r['offline'] != true) {
      return '${r['error'] ?? 'Correo o contraseña incorrectos'}';
    }

    final sp = await SharedPreferences.getInstance();
    final cuentasRaw = sp.getString('glam_cuentas_local');
    final Map<String, dynamic> cuentas =
        cuentasRaw != null ? Map<String, dynamic>.from(jsonDecode(cuentasRaw)) : {};

    if (cuentas.containsKey(cleanEmail)) {
      final c = cuentas[cleanEmail] as Map<String, dynamic>;
      if (c['clave'] != clave) return 'Contraseña incorrecta';
      await _entrar(c, recordar, tokenIngreso: 'offline_token');
      return null;
    }

    if (cleanEmail == 'demo@glamaura.com' && clave == 'demo123') {
      await _entrar(
        {
          'id': 1,
          'nombre': 'Mayori Demo',
          'email': cleanEmail,
          'rol': 'admin',
        },
        recordar,
        tokenIngreso: 'offline_token',
      );
      return null;
    }

    return 'Sin conexión al servidor. Verifica XAMPP o tus credenciales.';
  }

  Future<void> loginSocial(
    String proveedor, {
    String? nombre,
    String? email,
  }) async {
    final nomFinal = (nombre == null || nombre.trim().isEmpty)
        ? 'Usuaria GlamAura'
        : nombre.trim();
    final mailFinal = (email == null || email.trim().isEmpty)
        ? (proveedor == 'Facebook'
            ? 'usuaria@facebook.com'
            : 'usuaria@gmail.com')
        : email.trim().toLowerCase();

    final r = await _llamar('login_social', {
      'nombre': nomFinal,
      'email': mailFinal,
      'proveedor': proveedor,
    });

    if (r['ok'] == true && r['usuario'] is Map<String, dynamic>) {
      await _entrar(
        r['usuario'] as Map<String, dynamic>,
        true,
        tokenIngreso: r['token']?.toString(),
      );
      return;
    }

    await _entrar(
      {
        'id': mailFinal.hashCode.abs() % 10000 + 20,
        'nombre': nomFinal,
        'email': mailFinal,
        'rol': 'cliente',
      },
      true,
      tokenIngreso: 'offline_token',
    );
  }

  void registrarNotificacionRecuperacion(String email, String mensaje) {
    listaNotificaciones.insert(
      0,
      NotificacionItem(
        titulo: 'Recuperación de contraseña 🔐',
        mensaje: mensaje,
        tiempo: 'Ahora',
        icono: Icons.lock_reset_rounded,
      ),
    );
    notifyListeners();
  }

  /// Solicita envío real de código de 6 dígitos al correo mediante api.php (SMTP Gmail)
  Future<({bool ok, bool enviadoCorreo, String? codigoLocal, String mensaje})>
      solicitarCodigoRecuperacion(String email) async {
    final cleanEmail = email.trim().toLowerCase();
    final r = await _llamar('enviar_codigo_recuperacion', {'email': cleanEmail});

    if (r['ok'] == true) {
      final enviado = r['enviado_correo'] == true;
      final codigoDemo = r['codigo_demo']?.toString();
      final msg = '${r['mensaje'] ?? 'Código enviado'}';
      registrarNotificacionRecuperacion(
        cleanEmail,
        enviado
            ? 'Te enviamos un código de 6 dígitos al correo $cleanEmail.'
            : 'Tu código temporal para $cleanEmail es $codigoDemo.',
      );
      return (
        ok: true,
        enviadoCorreo: enviado,
        codigoLocal: codigoDemo,
        mensaje: msg,
      );
    }

    if (r['offline'] != true) {
      return (
        ok: false,
        enviadoCorreo: false,
        codigoLocal: null,
        mensaje: '${r['error'] ?? 'No se pudo enviar el código'}',
      );
    }

    // Modo sin servidor XAMPP encendido
    final codigo = (100000 + DateTime.now().millisecondsSinceEpoch % 900000).toString();
    registrarNotificacionRecuperacion(
      cleanEmail,
      'Sin conexión a XAMPP. Código local para $cleanEmail: $codigo',
    );
    return (
      ok: true,
      enviadoCorreo: false,
      codigoLocal: codigo,
      mensaje: 'Sin conexión al servidor PHP; usando código de respaldo local.',
    );
  }

  Future<String?> restablecerClave(
    String email,
    String codigo,
    String nuevaClave,
  ) async {
    final cleanEmail = email.trim().toLowerCase();
    final r = await _llamar('recuperar_clave', {
      'email': cleanEmail,
      'codigo': codigo.trim(),
      'clave': nuevaClave,
    });

    if (r['ok'] == true) {
      return null;
    }

    if (r['offline'] != true) {
      return '${r['error'] ?? 'Código incorrecto o expirado'}';
    }

    final sp = await SharedPreferences.getInstance();
    final cuentasRaw = sp.getString('glam_cuentas_local');
    final Map<String, dynamic> cuentas =
        cuentasRaw != null ? Map<String, dynamic>.from(jsonDecode(cuentasRaw)) : {};
    final existente = cuentas[cleanEmail] as Map<String, dynamic>?;
    cuentas[cleanEmail] = {
      'id': existente?['id'] ?? cleanEmail.hashCode.abs() % 10000 + 30,
      'nombre': existente?['nombre'] ?? 'Usuaria GlamAura',
      'email': cleanEmail,
      'clave': nuevaClave,
      'rol': existente?['rol'] ?? 'cliente',
    };
    await sp.setString('glam_cuentas_local', jsonEncode(cuentas));
    return null;
  }

  Future<String?> registrar(
    String nombre,
    String email,
    String clave, {
    String usuarioNombre = '',
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final r = await _llamar('registro', {
      'nombre': nombre.trim(),
      'email': cleanEmail,
      'clave': clave,
      'usuario': usuarioNombre.trim(),
    });

    if (r['ok'] == true && r['usuario'] is Map<String, dynamic>) {
      await _entrar(
        r['usuario'] as Map<String, dynamic>,
        true,
        tokenIngreso: r['token']?.toString(),
      );
      return null;
    }

    if (r['offline'] != true) {
      return '${r['error'] ?? 'Error al registrarse'}';
    }

    final sp = await SharedPreferences.getInstance();
    final cuentasRaw = sp.getString('glam_cuentas_local');
    final Map<String, dynamic> cuentas =
        cuentasRaw != null ? Map<String, dynamic>.from(jsonDecode(cuentasRaw)) : {};

    final nuevoId = DateTime.now().millisecondsSinceEpoch % 100000;
    final nuevoUsuario = {
      'id': nuevoId,
      'nombre': nombre.trim(),
      'email': cleanEmail,
      'usuario': usuarioNombre.trim(),
      'clave': clave,
      'rol': 'cliente',
    };
    cuentas[cleanEmail] = nuevoUsuario;
    await sp.setString('glam_cuentas_local', jsonEncode(cuentas));
    await _entrar(nuevoUsuario, true, tokenIngreso: 'offline_token');
    return null;
  }

  Future<void> logout() async {
    if (token != null && token!.isNotEmpty && token != 'offline_token') {
      await _llamar('logout');
    }
    usuario = null;
    token = null;
    carrito = [];
    seleccionadosCarrito = {};
    pedidos = [];
    pedidosAdmin = [];
    favoritosIds = {};
    direcciones = [];
    direccionActivaIdx = 0;
    avatarPersonalizado = '';
    metodoPagoPreferido = 'Tarjeta de crédito / débito';
    detalleTarjeta = '•••• 1864';
    cuponCodigo = null;
    _cuponMontoFijo = 0;
    _cuponPorcentaje = 0;
    listaNotificaciones = _notificacionesIniciales();
    chatMensajes
      ..clear()
      ..add(
        const MensajeChat(
          texto: '¡Hola! Soy Aura, tu asistente virtual de GlamAura ♡ ¿En qué te puedo ayudar hoy?',
          esUsuario: false,
          hora: 'Ahora',
        ),
      );
    resenasPorProducto.clear();
    tab = 0;

    await _borrarSesion();
    final sp = await SharedPreferences.getInstance();
    for (final k in [
      'glam_favoritos',
      'glam_direcciones',
      'glam_dir_idx',
      'glam_avatar_custom',
      'glam_carrito_local',
      'glam_pedidos_local',
      'glam_pago_pref',
      'glam_tarjeta_det',
    ]) {
      await sp.remove(k);
    }
    notifyListeners();
  }

  void irA(int i) {
    tab = i.clamp(0, 4);
    notifyListeners();
  }

  Future<void> setNotif(bool v) async {
    notificaciones = v;
    final sp = await SharedPreferences.getInstance();
    await sp.setBool('glam_notif', v);
    notifyListeners();
  }

  Future<void> setAvatar(int idx) async {
    avatarIdx = idx;
    final sp = await SharedPreferences.getInstance();
    await sp.setInt('glam_avatar_idx', idx);
    notifyListeners();
  }

  void marcarNotificacionesLeidas() {
    for (final n in listaNotificaciones) {
      n.leida = true;
    }
    notifyListeners();
  }

  // ==========================================
  // FAVORITOS
  // ==========================================

  bool esFavorito(int productoId) => favoritosIds.contains(productoId);

  List<Producto> get favoritos => productos.where((p) => favoritosIds.contains(p.id)).toList();

  Future<void> toggleFavorito(int productoId) async {
    if (favoritosIds.contains(productoId)) {
      favoritosIds.remove(productoId);
    } else {
      favoritosIds.add(productoId);
    }
    notifyListeners();
    final sp = await SharedPreferences.getInstance();
    await sp.setStringList('glam_favoritos', favoritosIds.map((e) => '$e').toList());
    if (uid != null && token != null && token!.isNotEmpty) {
      await _llamar('favorito_toggle', {'producto_id': productoId});
    }
  }

  // ==========================================
  // MIS DIRECCIONES
  // ==========================================

  Future<void> _guardarDirecciones() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      'glam_direcciones',
      jsonEncode(direcciones.map((e) => e.toMap()).toList()),
    );
    await sp.setInt('glam_dir_idx', direccionActivaIdx);
  }

  Future<void> seleccionarDireccion(int idx) async {
    if (idx < 0 || idx >= direcciones.length) return;
    direccionActivaIdx = idx;
    direcciones = [
      for (var i = 0; i < direcciones.length; i++)
        Direccion(
          id: direcciones[i].id,
          etiqueta: direcciones[i].etiqueta,
          direccion: direcciones[i].direccion,
          ciudad: direcciones[i].ciudad,
          referencia: direcciones[i].referencia,
          telefono: direcciones[i].telefono,
          principal: i == idx,
        ),
    ];
    await _guardarDirecciones();
    notifyListeners();

    final numId = int.tryParse(direcciones[idx].id) ?? 0;
    if (uid != null && numId > 0) {
      await _llamar('direccion_principal', {'id': numId});
    }
  }

  Future<void> agregarDireccion(Direccion d) async {
    var guardada = Direccion(
      id: d.id,
      etiqueta: d.etiqueta,
      direccion: d.direccion,
      ciudad: d.ciudad,
      referencia: d.referencia,
      telefono: d.telefono,
      principal: true,
    );
    if (uid != null) {
      final r = await _llamar('direccion_guardar', {
        'etiqueta': d.etiqueta,
        'direccion': d.direccion,
        'ciudad': d.ciudad,
        'referencia': d.referencia,
        'telefono': d.telefono,
      });
      if (r['ok'] == true && r['id'] != null) {
        guardada = Direccion(
          id: '${r['id']}',
          etiqueta: d.etiqueta,
          direccion: d.direccion,
          ciudad: d.ciudad,
          referencia: d.referencia,
          telefono: d.telefono,
          principal: true,
        );
      }
    }
    direcciones = [
      for (final x in direcciones)
        Direccion(
          id: x.id,
          etiqueta: x.etiqueta,
          direccion: x.direccion,
          ciudad: x.ciudad,
          referencia: x.referencia,
          telefono: x.telefono,
          principal: false,
        ),
      guardada,
    ];
    direccionActivaIdx = direcciones.length - 1;
    await _guardarDirecciones();
    notifyListeners();
  }

  Future<void> actualizarDireccion(int idx, Direccion d) async {
    if (idx < 0 || idx >= direcciones.length) return;
    var actualizada = d;
    if (uid != null) {
      final numId = int.tryParse(d.id) ?? 0;
      final r = await _llamar('direccion_guardar', {
        'id': numId,
        'etiqueta': d.etiqueta,
        'direccion': d.direccion,
        'ciudad': d.ciudad,
        'referencia': d.referencia,
        'telefono': d.telefono,
      });
      if (r['ok'] == true && r['id'] != null) {
        actualizada = Direccion(
          id: '${r['id']}',
          etiqueta: d.etiqueta,
          direccion: d.direccion,
          ciudad: d.ciudad,
          referencia: d.referencia,
          telefono: d.telefono,
          principal: idx == direccionActivaIdx,
        );
      }
    }
    final copia = [...direcciones];
    copia[idx] = actualizada;
    direcciones = copia;
    await _guardarDirecciones();
    notifyListeners();
  }

  Future<void> eliminarDireccion(int idx) async {
    if (direcciones.length <= 1 || idx < 0 || idx >= direcciones.length) return;
    final idEliminar = int.tryParse(direcciones[idx].id) ?? 0;
    if (uid != null && idEliminar > 0) {
      await _llamar('direccion_eliminar', {'id': idEliminar});
    }
    final copia = [...direcciones]..removeAt(idx);
    direcciones = copia;
    if (direccionActivaIdx >= direcciones.length) {
      direccionActivaIdx = direcciones.length - 1;
    }
    await _guardarDirecciones();
    notifyListeners();
  }

  // ==========================================
  // CUPONES DE DESCUENTO (VALIDACIÓN EN MYSQL)
  // ==========================================

  Future<String?> aplicarCupon(String codigo) async {
    final c = codigo.trim().toUpperCase();
    if (c.isEmpty) {
      quitarCupon();
      return 'Ingresa un código promocional';
    }

    final r = await _llamar('cupon_validar', {'codigo': c});
    if (r['ok'] == true && r['cupon'] is Map<String, dynamic>) {
      final cup = r['cupon'] as Map<String, dynamic>;
      cuponCodigo = '${cup['codigo']}';
      final tipo = '${cup['tipo']}';
      final valor = _d(cup['valor']);
      if (tipo == 'fijo') {
        _cuponMontoFijo = valor;
        _cuponPorcentaje = 0;
      } else {
        _cuponMontoFijo = 0;
        _cuponPorcentaje = valor / 100.0;
      }
      notifyListeners();
      return null;
    }

    if (r['offline'] != true) {
      return '${r['error'] ?? 'Código no válido'}';
    }

    // Respaldo solo cuando no hay conexión con XAMPP
    if (c == 'GLAM20') {
      cuponCodigo = c;
      _cuponMontoFijo = 20.0;
      _cuponPorcentaje = 0;
      notifyListeners();
      return null;
    }
    if (c == 'BIENVENIDA') {
      cuponCodigo = c;
      _cuponMontoFijo = 15.0;
      _cuponPorcentaje = 0;
      notifyListeners();
      return null;
    }
    if (c == 'GLAM10') {
      cuponCodigo = c;
      _cuponMontoFijo = 0;
      _cuponPorcentaje = 0.10;
      notifyListeners();
      return null;
    }
    if (c == 'AURA15') {
      cuponCodigo = c;
      _cuponMontoFijo = 0;
      _cuponPorcentaje = 0.15;
      notifyListeners();
      return null;
    }
    return 'Código no válido. Prueba GLAM20, GLAM10 o AURA15';
  }

  void quitarCupon() {
    cuponCodigo = null;
    _cuponMontoFijo = 0;
    _cuponPorcentaje = 0;
    notifyListeners();
  }

  double get descuentoCupon {
    if (cuponCodigo == null || subtotal <= 0) return 0;
    if (_cuponMontoFijo > 0) {
      return _cuponMontoFijo > subtotal ? subtotal : _cuponMontoFijo;
    }
    return subtotal * _cuponPorcentaje;
  }

  double get totalConDescuento => (subtotal - descuentoCupon).clamp(0.0, double.infinity);

  // ==========================================
  // CRUD DE PRODUCTOS (API + LOCAL)
  // ==========================================

  Future<String?> crearProducto({
    required String nombre,
    required String marca,
    required String categoria,
    required String descripcion,
    required String imagen,
    required double precio,
    required double rating,
    required int descuento,
    required int destacado,
  }) async {
    final r = await _llamar('producto_crear', {
      'nombre': nombre,
      'marca': marca,
      'categoria': categoria,
      'descripcion': descripcion,
      'imagen': imagen,
      'precio': precio,
      'rating': rating,
      'descuento': descuento,
      'destacado': destacado,
    });

    if (r['ok'] == true) {
      await recargar();
      return null;
    }
    if (r['offline'] != true) {
      return '${r['error'] ?? 'No se pudo crear el producto'}';
    }

    final nextId = productos.isEmpty
        ? 1
        : productos.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;
    productos = [
      Producto(
        id: nextId,
        nombre: nombre,
        marca: marca,
        categoria: categoria,
        resenas: '0',
        descripcion: descripcion,
        imagen: imagen.isEmpty ? (Imagenes.porCategoria[categoria] ?? Imagenes.labial) : imagen,
        precio: precio,
        rating: rating,
        descuento: descuento,
        destacado: destacado == 1,
      ),
      ...productos,
    ];
    await _guardarProductosLocal();
    notifyListeners();
    return null;
  }

  Future<String?> actualizarProducto({
    required int id,
    required String nombre,
    required String marca,
    required String categoria,
    required String descripcion,
    required String imagen,
    required double precio,
    required double rating,
    required int descuento,
    required int destacado,
  }) async {
    final r = await _llamar('producto_actualizar', {
      'id': id,
      'nombre': nombre,
      'marca': marca,
      'categoria': categoria,
      'descripcion': descripcion,
      'imagen': imagen,
      'precio': precio,
      'rating': rating,
      'descuento': descuento,
      'destacado': destacado,
    });

    if (r['ok'] == true) {
      await recargar();
      return null;
    }
    if (r['offline'] != true) {
      return '${r['error'] ?? 'No se pudo actualizar el producto'}';
    }

    productos = [
      for (final p in productos)
        if (p.id == id)
          Producto(
            id: id,
            nombre: nombre,
            marca: marca,
            categoria: categoria,
            resenas: p.resenas,
            descripcion: descripcion,
            imagen: imagen.isEmpty ? p.imagen : imagen,
            precio: precio,
            rating: rating,
            descuento: descuento,
            destacado: destacado == 1,
          )
        else
          p,
    ];
    await _guardarProductosLocal();
    notifyListeners();
    return null;
  }

  Future<String?> eliminarProducto(int id) async {
    final r = await _llamar('producto_eliminar', {'id': id});

    if (r['ok'] == true) {
      await recargar();
      return null;
    }
    if (r['offline'] != true) {
      return '${r['error'] ?? 'No se pudo eliminar el producto'}';
    }

    productos = productos.where((p) => p.id != id).toList();
    favoritosIds.remove(id);
    carrito = carrito.where((c) => c.p.id != id).toList();
    seleccionadosCarrito.removeWhere((k) => k.startsWith('$id|'));
    await _guardarProductosLocal();
    notifyListeners();
    return null;
  }

  // ==========================================
  // CARRITO (CON SELECCIÓN POR CHECKBOX Y VARIANTE)
  // ==========================================

  void _sincronizarSeleccionCarrito({bool seleccionarNuevosSiVacio = true}) {
    final clavesActuales = carrito.map((e) => e.clave).toSet();
    if (seleccionadosCarrito.isEmpty && seleccionarNuevosSiVacio) {
      seleccionadosCarrito = Set<String>.from(clavesActuales);
    } else {
      seleccionadosCarrito = seleccionadosCarrito.intersection(clavesActuales);
    }
  }

  bool estaSeleccionado(String clave) => seleccionadosCarrito.contains(clave);

  void toggleSeleccionCarrito(String clave) {
    if (seleccionadosCarrito.contains(clave)) {
      seleccionadosCarrito.remove(clave);
    } else {
      seleccionadosCarrito.add(clave);
    }
    notifyListeners();
  }

  List<ItemCarrito> get itemsSeleccionados =>
      carrito.where((i) => seleccionadosCarrito.contains(i.clave)).toList();

  Future<void> _guardarCarritoLocal() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      'glam_carrito_local',
      jsonEncode([
        for (final it in carrito)
          {'producto_id': it.p.id, 'variante': it.variante, 'cantidad': it.cantidad},
      ]),
    );
  }

  Future<void> _cargarCarrito() async {
    if (uid == null) {
      carrito = [];
      seleccionadosCarrito = {};
      notifyListeners();
      return;
    }

    final prevSeleccion = Set<String>.from(seleccionadosCarrito);
    final r = await _llamar('carrito_ver');
    if (r['ok'] == true && r['datos'] is List) {
      final lista = <ItemCarrito>[];
      for (final m in r['datos'] as List) {
        final pid = _i(m['producto_id']);
        final p = productos.where((x) => x.id == pid);
        if (p.isNotEmpty) {
          lista.add(ItemCarrito(
            p.first,
            _i(m['cantidad']) > 0 ? _i(m['cantidad']) : 1,
            variante: '${m['variante'] ?? ''}',
          ));
        }
      }
      carrito = lista;
      final actuales = carrito.map((e) => e.clave).toSet();
      seleccionadosCarrito =
          prevSeleccion.isEmpty ? actuales : prevSeleccion.intersection(actuales);
      notifyListeners();
      return;
    }

    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString('glam_carrito_local');
    if (raw != null) {
      try {
        final lista = <ItemCarrito>[];
        for (final m in jsonDecode(raw) as List) {
          final pid = _i(m['producto_id']);
          final p = productos.where((x) => x.id == pid);
          if (p.isNotEmpty) {
            lista.add(ItemCarrito(
              p.first,
              _i(m['cantidad']) > 0 ? _i(m['cantidad']) : 1,
              variante: '${m['variante'] ?? ''}',
            ));
          }
        }
        carrito = lista;
      } catch (_) {}
    }
    final actuales = carrito.map((e) => e.clave).toSet();
    seleccionadosCarrito =
        prevSeleccion.isEmpty ? actuales : prevSeleccion.intersection(actuales);
    notifyListeners();
  }

  Future<void> agregar(Producto p, [int n = 1, String variante = '']) async {
    final varClean = variante.trim();
    seleccionadosCarrito.add('${p.id}|$varClean');

    final r = await _llamar('carrito_agregar', {
      'producto_id': p.id,
      'variante': varClean,
      'cantidad': n,
    });
    if (r['ok'] == true) {
      await _cargarCarrito();
      return;
    }

    final idx = carrito.indexWhere((x) => x.p.id == p.id && x.variante == varClean);
    if (idx >= 0) {
      carrito[idx] = ItemCarrito(p, carrito[idx].cantidad + n, variante: varClean);
    } else {
      carrito = [...carrito, ItemCarrito(p, n, variante: varClean)];
    }
    _sincronizarSeleccionCarrito();
    await _guardarCarritoLocal();
    notifyListeners();
  }

  Future<void> cambiar(ItemCarrito i, int delta) async {
    final n = i.cantidad + delta;
    if (n < 1) return;

    final r = await _llamar('carrito_cambiar', {
      'producto_id': i.p.id,
      'variante': i.variante,
      'cantidad': n,
    });
    if (r['ok'] == true) {
      await _cargarCarrito();
      return;
    }

    carrito = [
      for (final item in carrito)
        if (item.clave == i.clave) ItemCarrito(item.p, n, variante: item.variante) else item,
    ];
    await _guardarCarritoLocal();
    notifyListeners();
  }

  Future<void> quitar(ItemCarrito i) async {
    seleccionadosCarrito.remove(i.clave);
    final r = await _llamar('carrito_quitar', {
      'producto_id': i.p.id,
      'variante': i.variante,
    });
    if (r['ok'] == true) {
      await _cargarCarrito();
      if (carrito.isEmpty) quitarCupon();
      return;
    }

    carrito = carrito.where((item) => item.clave != i.clave).toList();
    if (carrito.isEmpty) quitarCupon();
    await _guardarCarritoLocal();
    notifyListeners();
  }

  Future<void> vaciar() async {
    final r = await _llamar('carrito_vaciar');
    if (r['ok'] == true) {
      quitarCupon();
      seleccionadosCarrito = {};
      await _cargarCarrito();
      return;
    }

    carrito = [];
    seleccionadosCarrito = {};
    quitarCupon();
    await _guardarCarritoLocal();
    notifyListeners();
  }

  double get subtotal => itemsSeleccionados.fold(0.0, (s, i) => s + i.p.precio * i.cantidad);
  int get totalItems => carrito.fold(0, (s, i) => s + i.cantidad);
  int get totalItemsSeleccionados =>
      itemsSeleccionados.fold(0, (s, i) => s + i.cantidad);

  // ==========================================
  // PEDIDOS (API + SEGUIMIENTO DETALLADO)
  // ==========================================

  Future<void> _guardarPedidosLocal() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      'glam_pedidos_local',
      jsonEncode(pedidos.map((e) => e.toMap()).toList()),
    );
  }

  List<ItemPedido> _parsearItemsPedido(dynamic rawItems) {
    if (rawItems is! List) return const [];
    final lista = <ItemPedido>[];
    for (final it in rawItems) {
      if (it is Map<String, dynamic>) {
        lista.add(ItemPedido.fromMap(it));
      } else {
        final pid = _i(it);
        final p = productos.where((x) => x.id == pid).firstOrNull;
        if (p != null) {
          lista.add(ItemPedido(
            productoId: p.id,
            nombre: p.nombre,
            imagen: p.imagen,
            cantidad: 1,
            precioUnitario: p.precio,
          ));
        }
      }
    }
    return lista;
  }

  String _fmtFecha(dynamic raw) {
    final s = '${raw ?? ''}'.trim();
    if (s.isEmpty || s == 'null') return '';
    if (s.contains('-')) return s.split('-').reversed.join('/');
    return s;
  }

  Future<void> _cargarPedidos() async {
    if (uid == null) {
      pedidos = [];
      notifyListeners();
      return;
    }

    final r = await _llamar('pedidos');
    if (r['ok'] == true && r['datos'] is List) {
      final lista = <Pedido>[];
      for (final m in r['datos'] as List) {
        final map = m as Map<String, dynamic>;
        final est = '${map['estado']}';
        final fechaEst = est == 'Cancelado' ? '-' : _fmtFecha(map['fecha_estimada']);
        lista.add(Pedido(
          _i(map['id']),
          _fmtFecha(map['fecha']),
          est,
          _d(map['total']),
          _parsearItemsPedido(map['items']),
          direccion: '${map['direccion'] ?? direccionActiva.completa}',
          metodoEnvio: '${map['metodo_envio'] ?? 'Envío estándar (S/ 9.90)'}',
          metodoPago: '${map['metodo_pago'] ?? 'Tarjeta de crédito / débito'}',
          fechaEstimada: fechaEst.isEmpty ? '-' : fechaEst,
          subtotal: _d(map['subtotal']),
          descuento: _d(map['descuento']),
          costoEnvio: _d(map['costo_envio']),
          cuponCodigo: map['cupon_codigo']?.toString(),
        ));
      }
      pedidos = lista;
      notifyListeners();
      return;
    }

    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString('glam_pedidos_local');
    if (raw != null) {
      try {
        final lista = <Pedido>[];
        for (final m in jsonDecode(raw) as List) {
          final map = m as Map<String, dynamic>;
          lista.add(Pedido(
            _i(map['id']),
            '${map['fecha']}',
            '${map['estado']}',
            _d(map['total']),
            _parsearItemsPedido(map['items']),
            direccion: '${map['direccion'] ?? direccionActiva.completa}',
            metodoEnvio: '${map['metodoEnvio'] ?? 'Envío estándar (S/ 9.90)'}',
            metodoPago: '${map['metodoPago'] ?? 'Tarjeta'}',
            courier: '${map['courier'] ?? 'GlamAura Express'}',
            fechaEstimada: '${map['fechaEstimada'] ?? '-'}',
            subtotal: _d(map['subtotal']),
            descuento: _d(map['descuento']),
            costoEnvio: _d(map['costoEnvio']),
            cuponCodigo: map['cuponCodigo']?.toString(),
          ));
        }
        pedidos = lista;
      } catch (_) {}
    }
    notifyListeners();
  }

  double get totalGastado => pedidos
      .where((p) => p.estado != 'Cancelado')
      .fold(0.0, (s, p) => s + p.total);

  Future<({int id, double total, String? error})> confirmar(
    double totalCalculado, {
    String? direccion,
    String? metodoEnvio,
    String? metodoPago,
  }) async {
    final seleccionados = itemsSeleccionados;
    final itemsSelPayload = [
      for (final it in seleccionados) {'producto_id': it.p.id, 'variante': it.variante},
    ];

    final r = await _llamar('pedido_confirmar', {
      'items_sel': itemsSelPayload,
      'cupon_codigo': cuponCodigo ?? '',
      'direccion': direccion ?? direccionActiva.completa,
      'metodo_envio': metodoEnvio ?? 'Envío estándar (S/ 9.90)',
      'metodo_pago': metodoPago ?? metodoPagoPreferido,
    });

    int idPedido = 0;
    double totalReal = totalCalculado;

    if (r['ok'] == true) {
      idPedido = _i(r['id']);
      if (r['total'] != null) totalReal = _d(r['total']);
      quitarCupon();
      await _cargarCarrito();
      await _cargarPedidos();
    } else if (r['offline'] == true) {
      final maxId = pedidos.isEmpty
          ? 1000
          : pedidos.map((e) => e.id).reduce((a, b) => a > b ? a : b);
      idPedido = maxId + 1;
      final ahora = DateTime.now();
      final estimada = ahora.add(const Duration(days: 3));
      final fecha =
          '${ahora.day.toString().padLeft(2, '0')}/${ahora.month.toString().padLeft(2, '0')}/${ahora.year}';
      final fechaEst =
          '${estimada.day.toString().padLeft(2, '0')}/${estimada.month.toString().padLeft(2, '0')}/${estimada.year}';
      final itemsSnap = [
        for (final it in seleccionados)
          ItemPedido(
            productoId: it.p.id,
            nombre: it.p.nombre,
            imagen: it.p.imagen,
            variante: it.variante,
            cantidad: it.cantidad,
            precioUnitario: it.p.precio,
          ),
      ];
      final nuevo = Pedido(
        idPedido,
        fecha,
        'En proceso',
        totalReal,
        itemsSnap,
        direccion: direccion ?? direccionActiva.completa,
        metodoEnvio: metodoEnvio ?? 'Envío estándar (S/ 9.90)',
        metodoPago: metodoPago ?? metodoPagoPreferido,
        courier: 'GlamAura Express',
        fechaEstimada: fechaEst,
        subtotal: subtotal,
        descuento: descuentoCupon,
        cuponCodigo: cuponCodigo,
      );
      pedidos = [nuevo, ...pedidos];
      carrito = carrito.where((i) => !seleccionadosCarrito.contains(i.clave)).toList();
      seleccionadosCarrito = carrito.map((e) => e.clave).toSet();
      quitarCupon();
      await _guardarCarritoLocal();
      await _guardarPedidosLocal();
    } else {
      return (id: 0, total: totalCalculado, error: '${r['error'] ?? 'No se pudo procesar el pedido'}');
    }

    if (idPedido > 0) {
      listaNotificaciones.insert(
        0,
        NotificacionItem(
          titulo: '¡Pedido #$idPedido confirmado! 🎀',
          mensaje: 'Recibimos tu compra por ${_soles(totalReal)}. Ya puedes seguir tu envío en vivo.',
          tiempo: 'Ahora',
          icono: Icons.check_circle_rounded,
        ),
      );
      notifyListeners();
    }
    return (id: idPedido, total: totalReal, error: null);
  }

  Future<void> cargarTodosPedidos() async {
    final r = await _llamar('pedidos_todos');
    if (r['ok'] == true && r['datos'] is List) {
      final lista = <Pedido>[];
      for (final m in r['datos'] as List) {
        final map = m as Map<String, dynamic>;
        final est = '${map['estado']}';
        final fechaEst = est == 'Cancelado' ? '-' : _fmtFecha(map['fecha_estimada']);
        final cli = '${map['cliente'] ?? ''}'.trim();
        lista.add(Pedido(
          _i(map['id']),
          _fmtFecha(map['fecha']),
          est,
          _d(map['total']),
          _parsearItemsPedido(map['items']),
          cliente: cli.isEmpty ? 'Clienta GlamAura' : cli,
          direccion: '${map['direccion'] ?? direccionActiva.completa}',
          metodoEnvio: '${map['metodo_envio'] ?? 'Envío estándar (S/ 9.90)'}',
          metodoPago: '${map['metodo_pago'] ?? 'Tarjeta de crédito / débito'}',
          fechaEstimada: fechaEst.isEmpty ? '-' : fechaEst,
          subtotal: _d(map['subtotal']),
          descuento: _d(map['descuento']),
          costoEnvio: _d(map['costo_envio']),
          cuponCodigo: map['cupon_codigo']?.toString(),
        ));
      }
      pedidosAdmin = lista;
    } else {
      pedidosAdmin = List<Pedido>.from(pedidos);
    }
    notifyListeners();
  }

  Future<String?> cambiarEstadoPedido(int pedidoId, String nuevoEstado) async {
    final r = await _llamar('pedido_estado', {'id': pedidoId, 'estado': nuevoEstado});
    if (r['ok'] != true && r['offline'] != true) {
      return '${r['error'] ?? 'No se pudo actualizar el estado'}';
    }
    Pedido actualizarItem(Pedido p) => p.id == pedidoId
        ? Pedido(
            p.id,
            p.fecha,
            nuevoEstado,
            p.total,
            p.items,
            cliente: p.cliente,
            direccion: p.direccion,
            metodoEnvio: p.metodoEnvio,
            metodoPago: p.metodoPago,
            courier: p.courier,
            fechaEstimada: nuevoEstado == 'Cancelado' ? '-' : p.fechaEstimada,
            subtotal: p.subtotal,
            descuento: p.descuento,
            costoEnvio: p.costoEnvio,
            cuponCodigo: p.cuponCodigo,
          )
        : p;

    pedidos = [for (final p in pedidos) actualizarItem(p)];
    pedidosAdmin = [for (final p in pedidosAdmin) actualizarItem(p)];
    await _guardarPedidosLocal();
    listaNotificaciones.insert(
      0,
      NotificacionItem(
        titulo: 'Pedido #$pedidoId: $nuevoEstado',
        mensaje: 'El estado de tu pedido fue actualizado a "$nuevoEstado".',
        tiempo: 'Ahora',
        icono: nuevoEstado == 'Cancelado'
            ? Icons.cancel_outlined
            : Icons.local_shipping_rounded,
      ),
    );
    notifyListeners();
    return null;
  }

  Future<int> volverAPedir(Pedido p) async {
    var agregados = 0;
    for (final it in p.items) {
      final prod = productos.where((x) => x.id == it.productoId).firstOrNull;
      if (prod != null) {
        await agregar(prod, it.cantidad, it.variante);
        agregados++;
      }
    }
    return agregados;
  }
}

String _soles(double v) => 'S/ ${v.toStringAsFixed(2)}';
