import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/comunes.dart';
import 'extras_screens.dart';
import 'metodos_pago_screens.dart';

/// ============================================================
/// PANTALLA 7: MI CARRITO (Con selección por checkbox + cupón)
/// ============================================================
class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  final _cuponCtrl = TextEditingController();

  @override
  void dispose() {
    _cuponCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmarVaciar(AppState s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.tarjeta(ctx, 0.98),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Vaciar carrito', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('¿Deseas eliminar todos los productos de tu carrito?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancelar', style: TextStyle(color: C.textoSuave(ctx))),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.rosa),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Vaciar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await s.vaciar();
      _cuponCtrl.clear();
    }
  }

  Future<void> _aplicarCodigo(AppState s, [String? codigoDirecto]) async {
    final code = codigoDirecto ?? _cuponCtrl.text;
    if (codigoDirecto != null) _cuponCtrl.text = codigoDirecto;
    final err = await s.aplicarCupon(code);
    if (!mounted) return;
    if (err != null) {
      aviso(context, err);
    } else {
      aviso(context, 'Cupón ${s.cuponCodigo} aplicado: -${soles(s.descuentoCupon)} 🎀');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();

    return Fondo(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.texto(context)),
            onPressed: () => s.irA(0),
          ),
          title: Text(
            s.t('Mi Carrito', 'My Cart'),
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.texto(context)),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: C.texto(context)),
              onPressed: s.carrito.isEmpty ? null : () => _confirmarVaciar(s),
            ),
          ],
        ),
        body: s.carrito.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: C.tarjeta(context),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.shopping_bag_outlined, size: 46, color: C.rosa),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        s.t('Tu carrito está vacío 🛍️', 'Your cart is empty 🛍️'),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.t(
                          'Agrega tus cosméticos favoritos para disfrutar ofertas exclusivas.',
                          'Add your favorite cosmetics to enjoy exclusive offers.',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: C.textoSuave(context), fontSize: 13),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(width: 210, child: Boton(s.t('Ir a comprar', 'Start shopping'), () => s.irA(1))),
                    ],
                  ),
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                      children: [
                        for (final it in s.carrito)
                          Builder(builder: (_) {
                            final sel = s.estaSeleccionado(it.clave);
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: C.tarjeta(context, 0.95),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: sel ? C.rosa.withValues(alpha: 0.35) : Colors.transparent,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: C.rosa.withValues(alpha: 0.08),
                                    blurRadius: 12,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: sel,
                                    activeColor: C.rosa,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                    onChanged: (_) => s.toggleSeleccionCarrito(it.clave),
                                  ),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      width: 68,
                                      height: 74,
                                      color: C.tarjetaRosa(context),
                                      child: ImagenRed(it.p.imagen),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          it.p.nombre,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                            color: C.texto(context),
                                          ),
                                        ),
                                        if (it.variante.isNotEmpty)
                                          Text(
                                            it.variante,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: C.textoSuave(context),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        const SizedBox(height: 2),
                                        Text(
                                          soles(it.p.precio),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13.5,
                                            color: C.rosa,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Container(
                                              decoration: BoxDecoration(
                                                color: C.tarjetaRosa(context),
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  InkWell(
                                                    onTap: () => s.cambiar(it, -1),
                                                    child: const Padding(
                                                      padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                                      child: Icon(Icons.remove_rounded, size: 15),
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets.symmetric(horizontal: 7),
                                                    child: Text(
                                                      '${it.cantidad}',
                                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                                    ),
                                                  ),
                                                  InkWell(
                                                    onTap: () => s.cambiar(it, 1),
                                                    child: const Padding(
                                                      padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                                      child: Icon(Icons.add_rounded, size: 15),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Spacer(),
                                            InkWell(
                                              onTap: () => s.quitar(it),
                                              borderRadius: BorderRadius.circular(10),
                                              child: Container(
                                                padding: const EdgeInsets.all(6),
                                                decoration: BoxDecoration(
                                                  color: C.tarjetaRosa(context),
                                                  borderRadius: BorderRadius.circular(10),
                                                ),
                                                child: const Icon(
                                                  Icons.delete_outline_rounded,
                                                  size: 17,
                                                  color: C.rosa,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                        // ---- CUPÓN DE DESCUENTO ----
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: C.tarjeta(context, 0.92),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text('Cupón de descuento', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                                  const Spacer(),
                                  if (s.cuponCodigo != null)
                                    GestureDetector(
                                      onTap: () {
                                        s.quitarCupon();
                                        _cuponCtrl.clear();
                                      },
                                      child: Text(
                                        'Quitar (${s.cuponCodigo})',
                                        style: const TextStyle(
                                          color: C.rosa,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _cuponCtrl,
                                      textCapitalization: TextCapitalization.characters,
                                      decoration: InputDecoration(
                                        hintText: 'Ingresa tu cupón',
                                        hintStyle: TextStyle(fontSize: 13, color: C.textoSuave(context)),
                                        filled: true,
                                        fillColor: C.tarjetaRosa(context),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(14),
                                          borderSide: BorderSide.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    height: 44,
                                    decoration: BoxDecoration(
                                      gradient: C.gradienteBoton,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () => _aplicarCodigo(s),
                                        borderRadius: BorderRadius.circular(14),
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 18),
                                          child: Center(
                                            child: Text(
                                              'Aplicar',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  _chipCupon(context, 'GLAM20 (-S/ 20)', () => _aplicarCodigo(s, 'GLAM20')),
                                  _chipCupon(context, 'GLAM10 (-10%)', () => _aplicarCodigo(s, 'GLAM10')),
                                  _chipCupon(context, 'AURA15 (-15%)', () => _aplicarCodigo(s, 'AURA15')),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ---- RESUMEN DE TOTALES + PROCEDER AL PAGO ----
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                    decoration: BoxDecoration(
                      color: C.tarjeta(context, 0.96),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                      boxShadow: [
                        BoxShadow(
                          color: C.rosa.withValues(alpha: 0.12),
                          blurRadius: 16,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _filaPrecio(context, '${s.t('Subtotal', 'Subtotal')}:', soles(s.subtotal)),
                        if (s.descuentoCupon > 0)
                          _filaPrecio(
                            context,
                            '${s.t('Descuento', 'Discount')}:',
                            '- ${soles(s.descuentoCupon)}',
                            colorValor: C.rosa,
                          ),
                        const Divider(height: 14),
                        _filaPrecio(context, '${s.t('Total', 'Total')}:', soles(s.totalConDescuento), negrita: true),
                        const SizedBox(height: 12),
                        Boton(
                          s.t('Proceder al pago', 'Proceed to checkout'),
                          s.itemsSeleccionados.isEmpty
                              ? null
                              : () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _chipCupon(BuildContext context, String label, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: C.tarjetaRosa(context),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: const TextStyle(color: C.rosa, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ),
      );

  Widget _filaPrecio(BuildContext context, String label, String val,
          {bool negrita = false, Color? colorValor}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: negrita ? FontWeight.w800 : FontWeight.w500,
                fontSize: negrita ? 16 : 13.5,
                color: C.texto(context),
              ),
            ),
            Text(
              val,
              style: TextStyle(
                fontWeight: negrita ? FontWeight.w800 : FontWeight.w700,
                fontSize: negrita ? 17 : 14,
                color: colorValor ?? C.texto(context),
              ),
            ),
          ],
        ),
      );
}

/// ============================================================
/// PANTALLA 8: CHECKOUT (3 pasos + 4 métodos de pago + Términos)
/// ============================================================
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _envio = 0; // 0 = Estándar S/ 9.90, 1 = Recojo en tienda Gratis
  int _pago = 0; // 0 = Tarjeta, 1 = Yape/Plin, 2 = PayPal, 3 = Transferencia, 4 = Contra entrega
  bool _aceptoTerminos = true;
  bool _procesando = false;

  @override
  void initState() {
    super.initState();
    final pref = context.read<AppState>().metodoPagoPreferido.toLowerCase();
    if (pref.contains('yape')) {
      _pago = 1;
    } else if (pref.contains('paypal')) {
      _pago = 2;
    } else if (pref.contains('transferencia')) {
      _pago = 3;
    } else if (pref.contains('entrega') || pref.contains('efectivo')) {
      _pago = 4;
    } else {
      _pago = 0;
    }
  }

  double get _costoEnvio => _envio == 0 ? 9.90 : 0.0;
  String get _nombreEnvio => _envio == 0 ? 'Envío estándar (S/ 9.90)' : 'Recojo en tienda (Gratis)';
  String get _nombrePago => switch (_pago) {
        0 => 'Tarjeta de crédito / débito',
        1 => 'Yape / Plin',
        2 => 'PayPal',
        3 => 'Transferencia bancaria',
        _ => 'Contra entrega',
      };

  Future<void> _abrirDetallesPago(double total) async {
    final elegido = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => MetodosPagoScreen(total: total)),
    );
    if (elegido == null || !mounted) return;
    setState(() {
      if (elegido == 'Tarjeta') {
        _pago = 0;
      } else if (elegido == 'Yape / Plin') {
        _pago = 1;
      } else if (elegido == 'PayPal') {
        _pago = 2;
      } else if (elegido == 'Transferencia') {
        _pago = 3;
      } else {
        _pago = 4;
      }
    });
    aviso(context, 'Método seleccionado: $elegido');
  }

  void _mostrarTerminos() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.tarjeta(ctx, 0.98),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Términos y condiciones', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const SingleChildScrollView(
          child: Text(
            'Al realizar tu pedido en GlamAura Perú:\n\n'
            '• Todos los productos son 100% originales y sellados.\n'
            '• El envío estándar con GlamAura Express tarda de 3 a 5 días hábiles a todo el Perú.\n'
            '• Tienes 7 días calendario para cambios por falla de fábrica.\n'
            '• Tus datos de pago y envío se protegen bajo cifrado seguro.',
            style: TextStyle(fontSize: 13, height: 1.45),
          ),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.rosa),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  Future<void> _realizarPedido(AppState s, double totalFinal) async {
    if (s.itemsSeleccionados.isEmpty || _procesando) return;
    if (!_aceptoTerminos) {
      aviso(context, 'Acepta los términos y condiciones para continuar');
      return;
    }
    if (_envio == 0 && s.direcciones.isEmpty) {
      aviso(context, 'Agrega una dirección de envío para continuar 📍');
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const DireccionesScreen(modoSeleccion: true)),
      );
      if (!mounted || s.direcciones.isEmpty) return;
    }
    if (s.autenticacionBiometrica) {
      final confirmado = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: C.tarjeta(ctx, 0.99),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: const Text('Verificación de seguridad', style: TextStyle(fontWeight: FontWeight.w800)),
          content: Text('Confirma el pago de ${soles(totalFinal)} con $_nombrePago.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Cancelar', style: TextStyle(color: C.textoSuave(ctx))),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: C.rosa),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmar pago'),
            ),
          ],
        ),
      );
      if (confirmado != true || !mounted) return;
    }

    setState(() => _procesando = true);

    final direccionEntrega =
        _envio == 0 ? s.direccionActiva.completa : 'Tienda GlamAura - Huancayo';
    final res = await s.confirmar(
      totalFinal,
      direccion: direccionEntrega,
      metodoEnvio: _nombreEnvio,
      metodoPago: _nombrePago,
    );

    if (!mounted) return;
    setState(() => _procesando = false);

    if (res.id <= 0) {
      aviso(context, res.error ?? 'No se pudo procesar el pedido. Intenta nuevamente.');
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmacionPedidoScreen(
          pedidoId: res.id,
          total: res.total,
          direccion: direccionEntrega,
          metodoPago: _nombrePago,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final totalFinal = s.totalConDescuento + _costoEnvio;

    return Fondo(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.texto(context)),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Checkout',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.texto(context)),
          ),
        ),
        body: Column(
          children: [
            // ---- INDICADOR DE 3 PASOS ----
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
              child: Row(
                children: [
                  _pasoChip(context, '1', 'Envío', activo: true),
                  Expanded(
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        gradient: C.gradienteBoton,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  _pasoChip(context, '2', 'Pago', activo: true),
                  Expanded(
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      color: C.rosaSuave,
                    ),
                  ),
                  _pasoChip(context, '3', 'Confirmación', activo: false),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.t('Dirección de envío', 'Shipping address'),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DireccionesScreen(modoSeleccion: true),
                          ),
                        ),
                        child: Text(
                          s.t('Editar', 'Edit'),
                          style: const TextStyle(color: C.rosa, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: C.tarjeta(context, 0.95),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(color: C.tarjetaRosa(context), shape: BoxShape.circle),
                          child: const Icon(Icons.location_on_rounded, color: C.rosa, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.direcciones.isEmpty
                                    ? 'Sin dirección registrada'
                                    : s.direccionActiva.direccion,
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                              ),
                              Text(
                                s.direcciones.isEmpty
                                    ? 'Toca "Editar" para agregar tu dirección'
                                    : s.direccionActiva.ciudad,
                                style: TextStyle(fontSize: 12.5, color: C.textoSuave(context)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
                  Text(
                    s.t('Método de envío', 'Shipping method'),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                  ),
                  const SizedBox(height: 8),
                  _opcionEnvio(
                    context,
                    activo: _envio == 0,
                    icono: Icons.local_shipping_rounded,
                    titulo: s.t('Envío estándar', 'Standard shipping'),
                    subtitulo: s.t('(3-5 días)  S/ 9.90', '(3-5 days)  S/ 9.90'),
                    onTap: () => setState(() => _envio = 0),
                  ),
                  const SizedBox(height: 8),
                  _opcionEnvio(
                    context,
                    activo: _envio == 1,
                    icono: Icons.storefront_rounded,
                    titulo: s.t('Recojo en tienda', 'Store pickup'),
                    subtitulo: s.t('(Gratis)  Listo en 24h', '(Free)  Ready in 24h'),
                    onTap: () => setState(() => _envio = 1),
                  ),

                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.t('Método de pago', 'Payment method'),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                      ),
                      TextButton(
                        onPressed: () => _abrirDetallesPago(totalFinal),
                        child: Text(
                          s.t('Configurar', 'Configure'),
                          style: const TextStyle(color: C.rosa, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  _opcionPago(
                    context,
                    activo: _pago == 0,
                    icono: Icons.credit_card_rounded,
                    titulo: 'Tarjeta de crédito / débito',
                    subtitulo: 'VISA / Mastercard ${s.detalleTarjeta}',
                    badges: const ['VISA', 'MC'],
                    onTap: () => setState(() => _pago = 0),
                  ),
                  const SizedBox(height: 8),
                  _opcionPago(
                    context,
                    activo: _pago == 1,
                    icono: Icons.qr_code_2_rounded,
                    titulo: 'Yape / Plin',
                    subtitulo: 'Transferencia al 947 545 629',
                    badges: const ['YAPE'],
                    onTap: () => setState(() => _pago = 1),
                  ),
                  const SizedBox(height: 8),
                  _opcionPago(
                    context,
                    activo: _pago == 2,
                    icono: Icons.account_balance_wallet_rounded,
                    titulo: 'PayPal',
                    subtitulo: 'Pago internacional protegido',
                    badges: const ['PP'],
                    onTap: () => setState(() => _pago = 2),
                  ),
                  const SizedBox(height: 8),
                  _opcionPago(
                    context,
                    activo: _pago == 3,
                    icono: Icons.account_balance_rounded,
                    titulo: 'Transferencia bancaria',
                    subtitulo: 'BCP / Interbank / BBVA',
                    onTap: () => setState(() => _pago = 3),
                  ),
                  const SizedBox(height: 8),
                  _opcionPago(
                    context,
                    activo: _pago == 4,
                    icono: Icons.payments_outlined,
                    titulo: 'Contra entrega (Efectivo)',
                    subtitulo: 'Pagas al recibir tu pedido',
                    onTap: () => setState(() => _pago = 4),
                  ),

                  const SizedBox(height: 12),

                  // ---- CHECKBOX TÉRMINOS Y CONDICIONES ----
                  Row(
                    children: [
                      Checkbox(
                        value: _aceptoTerminos,
                        activeColor: C.rosa,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                        onChanged: (v) => setState(() => _aceptoTerminos = v ?? false),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: _mostrarTerminos,
                          child: Text.rich(
                            TextSpan(
                              text: 'Acepto los ',
                              style: TextStyle(fontSize: 12.5, color: C.texto(context)),
                              children: const [
                                TextSpan(
                                  text: 'términos y condiciones',
                                  style: TextStyle(
                                    color: C.rosa,
                                    fontWeight: FontWeight.w700,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: C.tarjeta(context, 0.92),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        _resumenFila(context, 'Productos (${s.totalItemsSeleccionados})', soles(s.subtotal)),
                        if (s.descuentoCupon > 0)
                          _resumenFila(context, 'Descuento (${s.cuponCodigo})', '- ${soles(s.descuentoCupon)}', rosa: true),
                        _resumenFila(context, 'Envío', _costoEnvio == 0 ? 'Gratis' : soles(_costoEnvio)),
                        const Divider(height: 16),
                        _resumenFila(context, 'Total a pagar', soles(totalFinal), negrita: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Container(
              padding: EdgeInsets.fromLTRB(18, 12, 18, MediaQuery.of(context).padding.bottom + 14),
              decoration: BoxDecoration(
                color: C.tarjeta(context, 0.96),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: _procesando
                  ? const Center(child: CircularProgressIndicator(color: C.rosa))
                  : Boton(s.t('Realizar pedido', 'Place order'), () => _realizarPedido(s, totalFinal)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pasoChip(BuildContext context, String num, String texto, {required bool activo}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            gradient: activo ? C.gradienteBoton : null,
            color: activo ? null : C.tarjeta(context),
            shape: BoxShape.circle,
            border: activo ? null : Border.all(color: C.rosaSuave, width: 1.5),
          ),
          child: Center(
            child: Text(
              num,
              style: TextStyle(
                color: activo ? Colors.white : C.textoSuave(context),
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          texto,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: activo ? FontWeight.w700 : FontWeight.w500,
            color: activo ? C.texto(context) : C.textoSuave(context),
          ),
        ),
      ],
    );
  }

  Widget _opcionEnvio(
    BuildContext context, {
    required bool activo,
    required IconData icono,
    required String titulo,
    required String subtitulo,
    required VoidCallback onTap,
  }) {
    final oscuro = C.esOscuro(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: activo ? (oscuro ? const Color(0xFF3E2252) : C.lavanda) : C.tarjeta(context, 0.92),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: activo ? C.morado.withValues(alpha: 0.65) : Colors.transparent,
            width: 1.6,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: activo ? C.morado : C.tarjetaRosa(context), shape: BoxShape.circle),
              child: Icon(icono, color: activo ? Colors.white : C.rosa, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  Text(subtitulo, style: TextStyle(fontSize: 12, color: C.textoSuave(context))),
                ],
              ),
            ),
            Icon(
              activo ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
              color: activo ? C.morado : C.textoSuave(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _opcionPago(
    BuildContext context, {
    required bool activo,
    required IconData icono,
    required String titulo,
    required String subtitulo,
    required VoidCallback onTap,
    List<String> badges = const [],
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: C.tarjeta(context, activo ? 0.98 : 0.86),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: activo ? C.rosa : Colors.transparent, width: 1.6),
        ),
        child: Row(
          children: [
            Icon(icono, color: activo ? C.rosa : C.texto(context), size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  Text(subtitulo, style: TextStyle(fontSize: 11.5, color: C.textoSuave(context))),
                ],
              ),
            ),
            for (final b in badges)
              Container(
                margin: const EdgeInsets.only(left: 4),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: switch (b) {
                    'VISA' => const Color(0xFF1A1F71),
                    'YAPE' => const Color(0xFF742284),
                    'PP' => const Color(0xFF003087),
                    _ => const Color(0xFFEB001B),
                  },
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  b,
                  style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _resumenFila(BuildContext context, String k, String v,
          {bool negrita = false, bool rosa = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: TextStyle(fontWeight: negrita ? FontWeight.w800 : FontWeight.w500)),
            Text(
              v,
              style: TextStyle(
                fontWeight: negrita ? FontWeight.w800 : FontWeight.w700,
                color: rosa ? C.rosa : C.texto(context),
                fontSize: negrita ? 16 : 13.5,
              ),
            ),
          ],
        ),
      );
}

/// ============================================================
/// BOLETA ELECTRÓNICA DE COMPRA (COMPARTIBLE / COPIABLE)
/// ============================================================
void mostrarBoletaPedido(
  BuildContext context, {
  required int pedidoId,
  required String fecha,
  required String estado,
  required String cliente,
  required String email,
  required String direccion,
  required String metodoPago,
  required double total,
  required List<ItemPedido> items,
}) {
  final serie = 'B001-${pedidoId.toString().padLeft(6, '0')}';
  final buffer = StringBuffer()
    ..writeln('GLAMAURA PERÚ S.A.C. - BOLETA ELECTRÓNICA')
    ..writeln('Serie: $serie')
    ..writeln('Pedido: #$pedidoId ($estado)')
    ..writeln('Fecha: $fecha')
    ..writeln('Cliente: $cliente ($email)')
    ..writeln('Entrega: $direccion')
    ..writeln('Método de pago: $metodoPago')
    ..writeln('--------------------------------');
  for (final it in items) {
    final varTxt = it.variante.isNotEmpty ? ' (${it.variante})' : '';
    buffer.writeln('• ${it.cantidad}x ${it.nombre}$varTxt  ${soles(it.subtotal)}');
  }
  buffer
    ..writeln('--------------------------------')
    ..writeln('TOTAL PAGADO: ${soles(total)}');

  showModalBottomSheet(
    context: context,
    backgroundColor: C.tarjeta(context, 0.99),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(ctx).padding.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(color: C.rosaSuave, borderRadius: BorderRadius.circular(10)),
            ),
            const SizedBox(height: 14),
            const CoronaGlam(size: 32, color: C.rosa),
            const SizedBox(height: 4),
            Text(
              'Boleta Electrónica',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 19, color: C.texto(ctx)),
            ),
            Text(
              'N° $serie',
              style: const TextStyle(color: C.rosa, fontWeight: FontWeight.w700, fontSize: 13),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: C.tarjetaRosa(ctx),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _boletaFila(ctx, 'Cliente', cliente),
                  if (email.isNotEmpty) _boletaFila(ctx, 'Correo', email),
                  _boletaFila(ctx, 'Fecha', fecha),
                  _boletaFila(ctx, 'Estado', estado),
                  _boletaFila(ctx, 'Pago', metodoPago),
                  _boletaFila(ctx, 'Entrega', direccion),
                  if (items.isNotEmpty) ...[
                    const Divider(height: 18),
                    Text('Detalle de productos',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: C.texto(ctx))),
                    const SizedBox(height: 6),
                    for (final it in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '• ${it.cantidad}x ${it.nombre}${it.variante.isNotEmpty ? ' (${it.variante})' : ''}',
                                style: TextStyle(fontSize: 12.5, color: C.texto(ctx)),
                              ),
                            ),
                            Text(soles(it.subtotal),
                                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: C.texto(ctx))),
                          ],
                        ),
                      ),
                  ],
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total pagado',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: C.texto(ctx))),
                      Text(soles(total),
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: C.rosa)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Boton('Copiar comprobante', () async {
              await Clipboard.setData(ClipboardData(text: buffer.toString()));
              if (ctx.mounted) {
                Navigator.pop(ctx);
                aviso(context, 'Comprobante copiado al portapapeles 📋');
              }
            }, icono: Icons.copy_rounded),
          ],
        ),
      ),
    ),
  );
}

Widget _boletaFila(BuildContext ctx, String k, String v) => Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text('$k:', style: TextStyle(fontSize: 12, color: C.textoSuave(ctx))),
          ),
          Expanded(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: C.texto(ctx)),
            ),
          ),
        ],
      ),
    );

/// ============================================================
/// PASO 3: CONFIRMACIÓN DE PEDIDO
/// ============================================================
class ConfirmacionPedidoScreen extends StatelessWidget {
  final int pedidoId;
  final double total;
  final String direccion;
  final String metodoPago;

  const ConfirmacionPedidoScreen({
    super.key,
    required this.pedidoId,
    required this.total,
    required this.direccion,
    required this.metodoPago,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Fondo(
      conLazo: true,
      conLazoAbajo: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      gradient: C.gradienteBoton,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: C.rosa.withValues(alpha: 0.35), blurRadius: 20, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 46),
                  ),
                  const SizedBox(height: 16),
                  const Logo(size: 46, subtitulo: 'Belleza que te inspira'),
                  const SizedBox(height: 14),
                  Text(
                    s.t('¡Pedido confirmado!', 'Order confirmed!'),
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: C.texto(context)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.t('Pedido #$pedidoId registrado con éxito', 'Order #$pedidoId placed successfully'),
                    style: TextStyle(color: C.textoSuave(context), fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: C.tarjeta(context, 0.94),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        _dato(context, s.t('Total pagado', 'Total paid'), soles(total)),
                        const Divider(height: 18),
                        _dato(context, s.t('Método de pago', 'Payment method'), metodoPago),
                        const Divider(height: 18),
                        _dato(context, s.t('Entrega', 'Delivery'), direccion),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Boton(s.t('Seguir mi pedido en vivo', 'Track my order live'), () {
                    final ped = s.pedidos.isNotEmpty ? s.pedidos.first : null;
                    if (ped != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => SeguimientoPedidoScreen(pedido: ped)),
                      );
                    } else {
                      s.irA(3);
                      Navigator.pop(context);
                    }
                  }, icono: Icons.local_shipping_outlined),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: C.rosa,
                        side: const BorderSide(color: C.rosa),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      onPressed: () {
                        final ped = s.pedidos.where((x) => x.id == pedidoId).firstOrNull;
                        mostrarBoletaPedido(
                          context,
                          pedidoId: pedidoId,
                          fecha: ped?.fecha ?? 'Hoy',
                          estado: ped?.estado ?? 'En proceso',
                          cliente: '${s.usuario?['nombre'] ?? 'Clienta GlamAura'}',
                          email: '${s.usuario?['email'] ?? ''}',
                          direccion: direccion,
                          metodoPago: metodoPago,
                          total: total,
                          items: ped?.items ?? const [],
                        );
                      },
                      icon: const Icon(Icons.receipt_long_rounded, size: 19),
                      label: Text(
                        s.t('Ver boleta electrónica', 'View electronic receipt'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () {
                      s.irA(0);
                      Navigator.pop(context);
                    },
                    child: Text(
                      s.t('Seguir comprando', 'Continue shopping'),
                      style: TextStyle(color: C.texto(context), fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dato(BuildContext context, String k, String v) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: TextStyle(color: C.textoSuave(context), fontSize: 13)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(v, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          ),
        ],
      );
}

/// ============================================================
/// PANTALLA 9: MIS PEDIDOS (Pestaña 4 + acceso directo)
/// ============================================================
class PedidosScreen extends StatefulWidget {
  final bool enTab;
  const PedidosScreen({super.key, this.enTab = false});

  @override
  State<PedidosScreen> createState() => _PedidosState();
}

class _PedidosState extends State<PedidosScreen> {
  int filtro = 0;
  static const filtros = ['Todos', 'En proceso', 'Enviados'];

  (Color bg, Color fg) _coloresEstado(String e) => switch (e) {
        'Entregado' => (const Color(0xFFD9F7E4), const Color(0xFF1B7A43)),
        'Enviado' || 'En camino' => (const Color(0xFFFFF0C2), const Color(0xFFB57600)),
        'Cancelado' => (const Color(0xFFFFDCE0), const Color(0xFFC62828)),
        _ => (C.rosaPill, C.rosaOscuro),
      };

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final lista = s.pedidos.where((p) => switch (filtro) {
          1 => p.estado == 'En proceso',
          2 => p.estado == 'Enviado' || p.estado == 'En camino' || p.estado == 'Entregado',
          _ => true,
        }).toList();

    return Fondo(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.texto(context)),
            onPressed: () {
              if (widget.enTab) {
                s.irA(0);
              } else {
                Navigator.pop(context);
              }
            },
          ),
          title: Text(
            s.t('Mis Pedidos', 'My Orders'),
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.texto(context)),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: C.tarjeta(context, 0.78),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < filtros.length; i++)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => filtro = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: filtro == i ? C.tarjeta(context, 1) : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: filtro == i
                                  ? [BoxShadow(color: C.rosa.withValues(alpha: 0.14), blurRadius: 8)]
                                  : [],
                            ),
                            child: Center(
                              child: Text(
                                i == 0
                                    ? s.t('Todos', 'All')
                                    : (i == 1 ? s.t('En proceso', 'In progress') : s.t('Enviados', 'Shipped')),
                                style: TextStyle(
                                  fontWeight: filtro == i ? FontWeight.w800 : FontWeight.w500,
                                  fontSize: 13,
                                  color: filtro == i ? C.rosa : C.textoSuave(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: lista.isEmpty
                  ? const Center(child: Text('No hay pedidos en esta sección'))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: lista.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final p = lista[i];
                        final col = _coloresEstado(p.estado);
                        return GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => SeguimientoPedidoScreen(pedido: p)),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: C.tarjeta(context, 0.95),
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: C.rosa.withValues(alpha: 0.08),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('#${p.id}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                        Text(p.fecha, style: TextStyle(fontSize: 11.5, color: C.textoSuave(context))),
                                      ],
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                      decoration: BoxDecoration(color: col.$1, borderRadius: BorderRadius.circular(14)),
                                      child: Text(
                                        p.estado,
                                        style: TextStyle(color: col.$2, fontSize: 11.5, fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    for (final x in p.items.take(3))
                                      Padding(
                                        padding: const EdgeInsets.only(right: 8),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: Container(
                                            width: 56,
                                            height: 56,
                                            color: C.tarjetaRosa(context),
                                            child: ImagenRed(x.imagen),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Text(soles(p.total), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                    const SizedBox(width: 5),
                                    const Icon(Icons.favorite_border_rounded, size: 16, color: C.rosa),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                      decoration: BoxDecoration(
                                        color: C.tarjetaRosa(context),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Row(
                                        children: [
                                          Text(
                                            'Ver detalles',
                                            style: TextStyle(color: C.rosa, fontSize: 12, fontWeight: FontWeight.w700),
                                          ),
                                          SizedBox(width: 2),
                                          Icon(Icons.chevron_right_rounded, size: 16, color: C.rosa),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ============================================================
/// PANTALLA 10: SEGUIMIENTO DE PEDIDO (Camión rosa + 4 pasos + Mapa)
/// ============================================================
class SeguimientoPedidoScreen extends StatelessWidget {
  final Pedido pedido;
  const SeguimientoPedidoScreen({super.key, required this.pedido});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final actual = s.pedidos.where((x) => x.id == pedido.id).firstOrNull ?? pedido;
    const pasos = ['Pedido', 'Enviado', 'En reparto', 'Entregado'];
    final pasoActual = actual.pasoTracking;

    return Fondo(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.texto(context)),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            s.t('Seguimiento de Pedido', 'Order Tracking'),
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.texto(context)),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.notifications_none_rounded, color: C.texto(context)),
              onPressed: () => mostrarNotificaciones(context),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
          children: [
            // Número de pedido + estado
            Row(
              children: [
                Text(
                  '#${actual.id}',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: C.texto(context)),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: actual.estado == 'Entregado'
                        ? const Color(0xFFD9F7E4)
                        : (actual.estado == 'Cancelado'
                            ? const Color(0xFFFFDCE0)
                            : const Color(0xFFFFF0C2)),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    actual.estado,
                    style: TextStyle(
                      color: actual.estado == 'Entregado'
                          ? const Color(0xFF1B7A43)
                          : (actual.estado == 'Cancelado'
                              ? const Color(0xFFC62828)
                              : const Color(0xFFB57600)),
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Camión rosa GlamAura Express
            const Center(child: CamionGlamVisual()),

            const SizedBox(height: 14),

            // Línea de progreso 4 estados o aviso de cancelación
            if (actual.estado == 'Cancelado')
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFDCE0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.cancel_rounded, color: Color(0xFFC62828), size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Este pedido fue cancelado.',
                        style: TextStyle(
                          color: Color(0xFFC62828),
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  color: C.tarjeta(context, 0.94),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < pasos.length; i++) ...[
                      Expanded(
                        child: Column(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                gradient: i <= pasoActual ? C.gradienteBoton : null,
                                color: i <= pasoActual ? null : C.tarjetaRosa(context),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                i <= pasoActual ? Icons.check_rounded : Icons.circle,
                                size: i <= pasoActual ? 16 : 8,
                                color: i <= pasoActual ? Colors.white : C.rosaSuave,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              pasos[i],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: i <= pasoActual ? FontWeight.w700 : FontWeight.w500,
                                color: i <= pasoActual ? C.texto(context) : C.textoSuave(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (i < pasos.length - 1)
                        Container(
                          width: 18,
                          height: 3,
                          margin: const EdgeInsets.only(bottom: 18),
                          decoration: BoxDecoration(
                            color: i < pasoActual ? C.rosa : C.rosaSuave,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Mapa de ruta de entrega
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: C.tarjeta(context, 0.94),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: C.rosa.withValues(alpha: 0.10), blurRadius: 14, offset: const Offset(0, 6)),
                  ],
                ),
                child: MapaSeguimientoVisual(paso: pasoActual),
              ),
            ],

            const SizedBox(height: 16),

            // Detalles del envío
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: C.tarjeta(context, 0.94),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.t('Detalles del envío', 'Shipping details'),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                  ),
                  const SizedBox(height: 12),
                  _detalleRow(context, Icons.local_shipping_outlined, 'Courier: ${actual.courier}'),
                  const SizedBox(height: 8),
                  _detalleRow(
                    context,
                    Icons.calendar_today_outlined,
                    'Fecha estimada: ${actual.fechaEstimada.isEmpty ? '-' : actual.fechaEstimada}',
                  ),
                  const SizedBox(height: 8),
                  _detalleRow(context, Icons.location_on_outlined, actual.direccion),
                  const SizedBox(height: 8),
                  _detalleRow(context, Icons.credit_card_rounded, 'Pago: ${actual.metodoPago}'),
                  if (actual.items.isNotEmpty) ...[
                    const Divider(height: 22),
                    const Text('Productos en tu paquete', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                    const SizedBox(height: 8),
                    for (final item in actual.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(width: 44, height: 44, child: ImagenRed(item.imagen)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${item.cantidad}x ${item.nombre}',
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                                  ),
                                  if (item.variante.isNotEmpty)
                                    Text(
                                      item.variante,
                                      style: TextStyle(fontSize: 11.5, color: C.textoSuave(context)),
                                    ),
                                ],
                              ),
                            ),
                            Text(soles(item.subtotal), style: const TextStyle(fontWeight: FontWeight.w800, color: C.rosa)),
                          ],
                        ),
                      ),
                  ],
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total del pedido', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      Text(soles(actual.total), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: C.rosa)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.rosa,
                  side: const BorderSide(color: C.rosa),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                onPressed: () => mostrarBoletaPedido(
                  context,
                  pedidoId: actual.id,
                  fecha: actual.fecha,
                  estado: actual.estado,
                  cliente: '${s.usuario?['nombre'] ?? actual.cliente}',
                  email: '${s.usuario?['email'] ?? ''}',
                  direccion: actual.direccion,
                  metodoPago: actual.metodoPago,
                  total: actual.total,
                  items: actual.items,
                ),
                icon: const Icon(Icons.receipt_long_rounded, size: 19),
                label: Text(
                  s.t('Ver boleta electrónica', 'View electronic receipt'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),

            const SizedBox(height: 14),
            if (actual.estado == 'En camino') ...[
              Boton(
                s.t('Confirmar que ya recibí mi pedido', 'Confirm order received'),
                () async {
                  final err = await s.cambiarEstadoPedido(actual.id, 'Entregado');
                  if (context.mounted) {
                    aviso(context, err ?? '¡Gracias por confirmar la entrega! 💖');
                  }
                },
                icono: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                if (actual.items.isNotEmpty)
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: C.rosa,
                        side: const BorderSide(color: C.rosa),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      onPressed: () async {
                        await s.volverAPedir(actual);
                        if (context.mounted) {
                          aviso(context, 'Productos agregados al carrito 🛒');
                          s.irA(2);
                          Navigator.pop(context);
                        }
                      },
                      icon: const Icon(Icons.replay_rounded, size: 18),
                      label: Text(
                        s.t('Volver a pedir', 'Order again'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                if (actual.estado == 'En proceso' || actual.estado == 'Enviado') ...[
                  if (actual.items.isNotEmpty) const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: C.tarjeta(ctx, 0.99),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                            title: const Text('Cancelar pedido', style: TextStyle(fontWeight: FontWeight.w800)),
                            content: Text('¿Deseas cancelar el pedido #${actual.id}?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('No'),
                              ),
                              FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Sí, cancelar'),
                              ),
                            ],
                          ),
                        );
                        if (ok == true) {
                          final err = await s.cambiarEstadoPedido(actual.id, 'Cancelado');
                          if (context.mounted) aviso(context, err ?? 'Pedido #${actual.id} cancelado');
                        }
                      },
                      icon: const Icon(Icons.cancel_outlined, size: 18),
                      label: Text(
                        s.t('Cancelar', 'Cancel'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Boton(
              '¿Necesitas ayuda con tu envío?',
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChatSoporteScreen()),
              ),
              icono: Icons.chat_bubble_outline_rounded,
            ),
          ],
        ),
      ),
    );
  }

  Widget _detalleRow(BuildContext context, IconData ic, String texto) => Row(
        children: [
          Icon(ic, size: 19, color: C.rosa),
          const SizedBox(width: 10),
          Expanded(
            child: Text(texto, style: TextStyle(fontSize: 13, color: C.texto(context), fontWeight: FontWeight.w500)),
          ),
        ],
      );
}
