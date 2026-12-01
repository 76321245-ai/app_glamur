import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/comunes.dart';

/// Datos reales de billetera digital de la tienda GlamAura
const String numeroYapePlin = '947 545 629';
const String titularYapePlin = 'GlamAura Perú';

class _Metodo {
  final String nombre;
  final String detalle;
  final IconData icono;
  final Color color;
  const _Metodo(this.nombre, this.detalle, this.icono, this.color);
}

const _metodos = [
  _Metodo('Tarjeta', 'Crédito o débito (VISA / Mastercard)', Icons.credit_card_rounded, C.rosa),
  _Metodo('Yape / Plin', 'Paga al instante al 947 545 629', Icons.qr_code_2_rounded, Color(0xFF742284)),
  _Metodo('PayPal', 'Pago internacional protegido', Icons.account_balance_wallet_rounded, Color(0xFF003087)),
  _Metodo('Transferencia', 'BCP / Interbank / CCI', Icons.account_balance_rounded, Color(0xFF00796B)),
  _Metodo('Efectivo', 'Pagas al recibir tu pedido', Icons.payments_outlined, C.negro),
];

class MetodosPagoScreen extends StatefulWidget {
  final double total;
  const MetodosPagoScreen({super.key, required this.total});

  @override
  State<MetodosPagoScreen> createState() => _MetodosPagoState();
}

class _MetodosPagoState extends State<MetodosPagoScreen> {
  int sel = 0;
  final _form = GlobalKey<FormState>();
  final numero = TextEditingController();
  final titular = TextEditingController();
  final vence = TextEditingController();
  final cvv = TextEditingController();

  @override
  void initState() {
    super.initState();
    final pref = context.read<AppState>().metodoPagoPreferido.toLowerCase();
    if (pref.contains('yape')) {
      sel = 1;
    } else if (pref.contains('paypal')) {
      sel = 2;
    } else if (pref.contains('transferencia')) {
      sel = 3;
    } else if (pref.contains('entrega') || pref.contains('efectivo')) {
      sel = 4;
    } else {
      sel = 0;
    }
  }

  @override
  void dispose() {
    numero.dispose();
    titular.dispose();
    vence.dispose();
    cvv.dispose();
    super.dispose();
  }

  String _mascara(String t) {
    final d = t.replaceAll(RegExp(r'\D'), '');
    final p = d.padRight(16, '•');
    return [for (var i = 0; i < 16; i += 4) p.substring(i, i + 4)].join('  ');
  }

  Future<void> _confirmar() async {
    final s = context.read<AppState>();
    String metodo;
    String? tarjeta;
    if (sel == 0) {
      if (!(_form.currentState?.validate() ?? false)) return;
      final digits = numero.text.replaceAll(RegExp(r'\D'), '');
      if (digits.length >= 4) {
        tarjeta = '•••• ${digits.substring(digits.length - 4)}';
      }
      metodo = 'Tarjeta de crédito / débito';
    } else if (sel == 1) {
      metodo = 'Yape / Plin';
    } else if (sel == 2) {
      metodo = 'PayPal';
    } else if (sel == 3) {
      metodo = 'Transferencia bancaria';
    } else {
      metodo = 'Contra entrega';
    }
    await s.guardarMetodoPago(metodo, tarjeta: tarjeta);
    if (mounted) Navigator.pop(context, _metodos[sel].nombre);
  }

  Widget _opcion(int i) {
    final m = _metodos[i];
    final activo = sel == i;
    return GestureDetector(
      onTap: () => setState(() => sel = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: C.tarjeta(context, activo ? 0.98 : 0.78),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: activo ? C.rosa : Colors.transparent, width: 1.8),
          boxShadow: activo
              ? [BoxShadow(color: C.rosa.withValues(alpha: 0.22), blurRadius: 14, offset: const Offset(0, 6))]
              : [],
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: m.color, borderRadius: BorderRadius.circular(14)),
              child: Icon(m.icono, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.nombre,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: C.texto(context)),
                  ),
                  const SizedBox(height: 2),
                  Text(m.detalle, style: TextStyle(fontSize: 12, color: C.textoSuave(context))),
                ],
              ),
            ),
            Icon(
              activo ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: activo ? C.rosa : C.textoSuave(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _panelBilletera(_Metodo m) => _panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Paga con ${m.nombre}', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: C.texto(context))),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: C.tarjetaRosa(context), borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Número GlamAura', style: TextStyle(fontSize: 11.5, color: C.textoSuave(context))),
                        Text(
                          numeroYapePlin,
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 1, color: C.texto(context)),
                        ),
                        Text(titularYapePlin, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: C.texto(context))),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy_rounded, color: C.rosa),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: numeroYapePlin.replaceAll(' ', '')));
                      aviso(context, 'Número copiado al portapapeles 📋');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _paso('1', 'Abre Yape o Plin y elige "Yapear / Enviar".'),
            _paso(
              '2',
              widget.total > 0
                  ? 'Envía ${soles(widget.total)} a este número.'
                  : 'Usa este número al confirmar tu compra.',
            ),
            _paso('3', 'Vuelve aquí y presiona "Guardar método".'),
          ],
        ),
      );

  Widget _panelPaypal() => _panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pago internacional PayPal', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: C.texto(context))),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: C.tarjetaRosa(context), borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Cuenta PayPal GlamAura', style: TextStyle(fontSize: 11.5, color: C.textoSuave(context))),
                        const SizedBox(height: 2),
                        Text(
                          'pagos@glamaura.pe',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: C.texto(context)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy_rounded, color: C.rosa),
                    onPressed: () {
                      Clipboard.setData(const ClipboardData(text: 'pagos@glamaura.pe'));
                      aviso(context, 'Correo PayPal copiado al portapapeles 📋');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _paso('1', 'Inicia sesión en tu app o web de PayPal.'),
            _paso(
              '2',
              widget.total > 0
                  ? 'Envía el equivalente a ${soles(widget.total)} a pagos@glamaura.pe.'
                  : 'Selecciona PayPal al finalizar tu compra en Checkout.',
            ),
            _paso('3', 'Protección al comprador GlamAura garantizada.'),
          ],
        ),
      );

  Widget _panelTransferencia() => _panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Transferencia bancaria (BCP / Interbank / BBVA)',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: C.texto(context))),
            const SizedBox(height: 12),
            _cuentaBanco('Cuenta Soles BCP', '193-98451230-0-42'),
            const SizedBox(height: 8),
            _cuentaBanco('CCI Interbancario', '00219319845123004215'),
            const SizedBox(height: 10),
            Text('Titular: GlamAura Perú S.A.C.',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: C.textoSuave(context))),
          ],
        ),
      );

  Widget _cuentaBanco(String etiqueta, String numeroCuenta) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: C.tarjetaRosa(context), borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(etiqueta, style: TextStyle(fontSize: 11.5, color: C.textoSuave(context))),
                  Text(numeroCuenta, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: C.texto(context))),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.copy_rounded, color: C.rosa),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: numeroCuenta));
                aviso(context, '$etiqueta copiada 📋');
              },
            ),
          ],
        ),
      );

  Widget _paso(String n, String t) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 10,
              backgroundColor: C.rosa,
              child: Text(n, style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(t, style: const TextStyle(fontSize: 13))),
          ],
        ),
      );

  Widget _panelTarjeta() => Form(
        key: _form,
        child: Column(
          children: [
            ListenableBuilder(
              listenable: Listenable.merge([numero, titular, vence]),
              builder: (_, __) => Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFF5CA8), Color(0xFFD6196E), Color(0xFF430A27)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: C.rosa.withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CoronaGlam(size: 24, color: Colors.white),
                        Icon(Icons.contactless_outlined, color: Colors.white70),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      _mascara(numero.text),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            titular.text.isEmpty ? 'NOMBRE APELLIDO' : titular.text.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          vence.text.isEmpty ? 'MM/AA' : vence.text,
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Campo('Número de tarjeta (16 dígitos)', Icons.credit_card, numero, tipo: TextInputType.number, validar: (v) {
              final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
              return d.length == 16 ? null : 'Ingresa los 16 dígitos';
            }),
            Campo(
              'Nombre del titular',
              Icons.person_outline,
              titular,
              validar: (v) => (v ?? '').trim().length < 3 ? 'Ingresa el nombre' : null,
            ),
            Row(
              children: [
                Expanded(
                  child: Campo(
                    'MM/AA',
                    Icons.calendar_today_outlined,
                    vence,
                    tipo: TextInputType.datetime,
                    validar: (v) => RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$').hasMatch((v ?? '').trim())
                        ? null
                        : 'Ej. 08/28',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Campo(
                    'CVV',
                    Icons.lock_outline,
                    cvv,
                    clave: true,
                    tipo: TextInputType.number,
                    validar: (v) => RegExp(r'^\d{3,4}$').hasMatch((v ?? '').trim()) ? null : '3 o 4 dígitos',
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _panelEfectivo() => _panel(
        Row(
          children: [
            CircleAvatar(
              backgroundColor: C.tarjetaRosa(context),
              radius: 24,
              child: const Icon(Icons.delivery_dining_rounded, color: C.rosa, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.total > 0
                    ? 'Pagarás ${soles(widget.total)} en efectivo al recibir tu pedido GlamAura.'
                    : 'Pagarás en efectivo al momento de recibir tu pedido en casa.',
                style: TextStyle(fontSize: 13, color: C.texto(context)),
              ),
            ),
          ],
        ),
      );

  Widget _panel(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: C.tarjeta(context, 0.94),
          borderRadius: BorderRadius.circular(20),
        ),
        child: child,
      );

  Widget _detalle() {
    switch (sel) {
      case 0:
        return _panelTarjeta();
      case 1:
        return _panelBilletera(_metodos[sel]);
      case 2:
        return _panelPaypal();
      case 3:
        return _panelTransferencia();
      default:
        return _panelEfectivo();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final etiqueta = widget.total > 0
        ? (sel == 4
            ? s.t('Confirmar contra entrega', 'Confirm cash on delivery')
            : '${s.t('Usar', 'Use')} ${_metodos[sel].nombre} • ${soles(widget.total)}')
        : s.t('Guardar método de pago', 'Save payment method');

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
            s.t('Mis métodos de pago', 'My payment methods'),
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.texto(context)),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.total > 0)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          gradient: C.gradienteBanner,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              s.t('Total a pagar', 'Total to pay'),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                            Text(
                              soles(widget.total),
                              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                    Text(
                      s.t('Elige cómo pagar', 'Choose how to pay'),
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, color: C.texto(context)),
                    ),
                    const SizedBox(height: 10),
                    for (var i = 0; i < _metodos.length; i++) _opcion(i),
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: KeyedSubtree(key: ValueKey(sel), child: _detalle()),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
              decoration: BoxDecoration(
                color: C.tarjeta(context, 0.96),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Boton(etiqueta, _confirmar, icono: Icons.lock_outline_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
