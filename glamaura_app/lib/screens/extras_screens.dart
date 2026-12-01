import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/api.dart';
import '../config/imagenes.dart';
import '../providers/app_state.dart';
import '../widgets/comunes.dart';

/// ============================================================
/// PANTALLA 14: CONFIGURACIÓN (Modo Oscuro, Idioma, Privacidad, Seguridad, Actualizaciones)
/// ============================================================
class ConfiguracionScreen extends StatefulWidget {
  const ConfiguracionScreen({super.key});

  @override
  State<ConfiguracionScreen> createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  bool _buscandoActualizacion = false;

  void _selectorIdioma(AppState s) {
    showModalBottomSheet(
      context: context,
      backgroundColor: C.tarjeta(context, 0.98),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Seleccionar idioma', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 12),
            for (final lang in ['Español', 'English'])
              ListTile(
                leading: Icon(
                  s.idioma == lang ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: C.rosa,
                ),
                title: Text(lang, style: const TextStyle(fontWeight: FontWeight.w600)),
                onTap: () {
                  s.setIdioma(lang);
                  Navigator.pop(ctx);
                  aviso(context, 'Idioma actualizado a $lang 🌐');
                },
              ),
          ],
        ),
      ),
    );
  }

  void _mostrarPrivacidad() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.tarjeta(ctx, 0.98),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Privacidad GlamAura', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text(
          'Tu información personal, direcciones y pedidos se almacenan de forma privada y nunca se comparten con terceros sin tu permiso.\n\n'
          'Puedes administrar o eliminar tus direcciones y sesión en cualquier momento.',
          style: TextStyle(fontSize: 13, height: 1.45),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.rosa),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  void _mostrarSeguridad(AppState s) {
    showModalBottomSheet(
      context: context,
      backgroundColor: C.tarjeta(context, 0.98),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Seguridad de la cuenta', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: Colors.white,
                activeTrackColor: C.rosa,
                title: const Text('Bloqueo biométrico / huella', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Solicitar verificación al abrir pagos'),
                value: s.autenticacionBiometrica,
                onChanged: (v) async {
                  await s.setBiometrica(v);
                  setS(() {});
                },
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.lock_reset_rounded, color: C.rosa),
                title: const Text('Cambiar mi contraseña', style: TextStyle(fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  Navigator.pop(ctx);
                  final res = await showDialog<({String actual, String nueva})>(
                    context: context,
                    builder: (_) => const _CambiarClaveDialog(),
                  );
                  if (res == null || !mounted) return;
                  final err = await s.cambiarClaveActual(res.actual, res.nueva);
                  if (mounted) {
                    aviso(context, err ?? '¡Contraseña actualizada en tu cuenta! 🔐');
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _buscarActualizaciones() async {
    setState(() => _buscandoActualizacion = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _buscandoActualizacion = false);
    aviso(context, '¡GlamAura v2.0 ya está en la última versión! ✨');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();

    Widget fila(IconData ic, String titulo, {Widget? fin, VoidCallback? onTap}) => ListTile(
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
          leading: Icon(ic, color: C.texto(context), size: 22),
          title: Text(titulo, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: C.texto(context))),
          trailing: fin ?? Icon(Icons.chevron_right_rounded, color: C.textoSuave(context)),
          onTap: onTap,
        );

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
            s.t('Configuración', 'Settings'),
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.texto(context)),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Container(
              decoration: BoxDecoration(
                color: C.tarjeta(context, 0.94),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: C.rosa.withValues(alpha: 0.08), blurRadius: 14, offset: const Offset(0, 6)),
                ],
              ),
              child: Material(
                type: MaterialType.transparency,
                borderRadius: BorderRadius.circular(24),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                  fila(
                    Icons.notifications_none_rounded,
                    s.t('Notificaciones', 'Notifications'),
                    fin: Switch(
                      value: s.notificaciones,
                      activeThumbColor: Colors.white,
                      activeTrackColor: C.rosa,
                      onChanged: s.setNotif,
                    ),
                    onTap: () => s.setNotif(!s.notificaciones),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  fila(
                    Icons.dark_mode_outlined,
                    s.t('Modo Oscuro', 'Dark Mode'),
                    fin: Switch(
                      value: s.modoOscuro,
                      activeThumbColor: Colors.white,
                      activeTrackColor: C.rosa,
                      onChanged: s.setModoOscuro,
                    ),
                    onTap: () => s.setModoOscuro(!s.modoOscuro),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  fila(
                    Icons.location_on_outlined,
                    s.t('Ubicación', 'Location'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DireccionesScreen()),
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  fila(
                    Icons.language_rounded,
                    s.t('Idioma', 'Language'),
                    fin: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(s.idioma, style: TextStyle(color: C.textoSuave(context), fontSize: 13)),
                        const SizedBox(width: 4),
                        Icon(Icons.chevron_right_rounded, color: C.textoSuave(context)),
                      ],
                    ),
                    onTap: () => _selectorIdioma(s),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  fila(Icons.lock_outline_rounded, s.t('Privacidad', 'Privacy'), onTap: _mostrarPrivacidad),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  fila(Icons.verified_user_outlined, s.t('Seguridad', 'Security'), onTap: () => _mostrarSeguridad(s)),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  fila(
                    Icons.dns_outlined,
                    s.t('Conexión al servidor (MySQL)', 'Server connection (MySQL)'),
                    fin: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: s.modoOffline
                                ? const Color(0xFFFFF0C2)
                                : const Color(0xFFD9F7E4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            s.modoOffline ? 'Local' : 'MySQL',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: s.modoOffline
                                  ? const Color(0xFFB57600)
                                  : const Color(0xFF1B7A43),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.chevron_right_rounded, color: C.textoSuave(context)),
                      ],
                    ),
                    onTap: () async {
                      final entrada = await showDialog<String>(
                        context: context,
                        builder: (_) => _ServidorDialog(urlActual: ApiConfig.url),
                      );
                      if (entrada == null || !context.mounted) return;
                      final res = await s.configurarServidor(entrada);
                      if (context.mounted) aviso(context, res.mensaje);
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  fila(
                    Icons.info_outline_rounded,
                    s.t('Acerca de GlamAura', 'About GlamAura'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SobreGlamAuraScreen()),
                    ),
                  ),
                ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ---- TARJETA ACTUALIZACIONES (PANEL 14) ----
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: C.tarjetaRosa(context),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.5),
              ),
              child: Column(
                children: [
                  Text(
                    s.t('Actualizaciones', 'Updates'),
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16.5, color: C.texto(context)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.t('Siempre la mejor versión (v2.0.0)', 'Always the best version (v2.0.0)'),
                    style: TextStyle(fontSize: 12.5, color: C.textoSuave(context)),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: 170,
                    child: _buscandoActualizacion
                        ? const Center(child: CircularProgressIndicator(color: C.rosa))
                        : Boton(s.t('Actualizar', 'Update'), _buscarActualizaciones, icono: null, alto: 44),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ============================================================
/// PANTALLA 15: AYUDA Y SOPORTE (Audífonos + FAQs + Contáctanos + Chat en línea)
/// ============================================================
class AyudaSoporteScreen extends StatelessWidget {
  const AyudaSoporteScreen({super.key});

  void _mostrarFaqs(BuildContext context) {
    const faqs = [
      (
        '¿Cuánto tarda el envío a todo el Perú?',
        'En Huancayo y Lima entregamos en 24 a 48 horas con GlamAura Express. A provincias tarda de 3 a 5 días hábiles.',
      ),
      (
        '¿Qué métodos de pago aceptan?',
        'Aceptamos Tarjeta Visa/Mastercard, Yape, Plin, PayPal y Transferencia bancaria.',
      ),
      (
        '¿Cómo aplico un cupón de descuento?',
        'En "Mi Carrito", ingresa GLAM20, GLAM10 o AURA15 y presiona "Aplicar".',
      ),
      (
        '¿Cómo hago seguimiento de mi pedido?',
        'Ve a la pestaña "Pedidos" y toca "Ver detalles" para ver la ruta en mapa y fecha estimada.',
      ),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: C.tarjeta(context, 0.98),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(color: C.rosaSuave, borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Preguntas Frecuentes', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(height: 10),
            for (final f in faqs)
              ExpansionTile(
                iconColor: C.rosa,
                title: Text(f.$1, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                children: [Text(f.$2, style: const TextStyle(fontSize: 13))],
              ),
          ],
        ),
      ),
    );
  }

  void _mostrarContacto(BuildContext context) {
    Future<void> abrir(Uri uri, String respaldoCopiar, String etiqueta) async {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        await Clipboard.setData(ClipboardData(text: respaldoCopiar));
        if (context.mounted) aviso(context, '$etiqueta copiado: $respaldoCopiar 📋');
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: C.tarjeta(context, 0.98),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Contáctanos ♡', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(height: 12),
            ListTile(
              leading: const CircleAvatar(backgroundColor: C.rosaPill, child: Icon(Icons.chat_rounded, color: Color(0xFF25D366))),
              title: const Text('Abrir WhatsApp GlamAura', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('+51 947 545 629'),
              trailing: const Icon(Icons.open_in_new_rounded, color: C.rosa),
              onTap: () {
                Navigator.pop(ctx);
                abrir(
                  Uri.parse('https://wa.me/51947545629?text=Hola%20GlamAura,%20necesito%20ayuda%20con%20mi%20pedido'),
                  '947545629',
                  'WhatsApp',
                );
              },
            ),
            ListTile(
              leading: const CircleAvatar(backgroundColor: C.rosaPill, child: Icon(Icons.phone_rounded, color: C.rosa)),
              title: const Text('Llamar por teléfono', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('947 545 629'),
              trailing: const Icon(Icons.call_rounded, color: C.rosa),
              onTap: () {
                Navigator.pop(ctx);
                abrir(Uri.parse('tel:947545629'), '947545629', 'Teléfono');
              },
            ),
            ListTile(
              leading: const CircleAvatar(backgroundColor: C.rosaPill, child: Icon(Icons.mail_outline_rounded, color: C.rosa)),
              title: const Text('Enviar correo de soporte', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('soporte@glamaura.pe'),
              trailing: const Icon(Icons.send_rounded, color: C.rosa),
              onTap: () {
                Navigator.pop(ctx);
                abrir(
                  Uri.parse('mailto:soporte@glamaura.pe?subject=Soporte%20GlamAura'),
                  'soporte@glamaura.pe',
                  'Correo',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    Widget opcion(IconData ic, String titulo, VoidCallback onTap) => Container(
          margin: const EdgeInsets.only(bottom: 11),
          decoration: BoxDecoration(
            color: C.tarjeta(context, 0.94),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(color: C.rosa.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: C.tarjetaRosa(context), shape: BoxShape.circle),
                child: Icon(ic, color: C.rosa, size: 20),
              ),
              title: Text(
                titulo,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: C.texto(context)),
              ),
              trailing: Icon(Icons.chevron_right_rounded, color: C.textoSuave(context)),
              onTap: onTap,
            ),
          ),
        );

    return Fondo(
      conLazoAbajo: true,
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
            s.t('Ayuda y Soporte', 'Help & Support'),
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.texto(context)),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
          children: [
            const Center(child: AudifonosSoporteVisual()),
            const SizedBox(height: 8),
            Text(
              s.t('¿Necesitas ayuda?', 'Need help?'),
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: C.texto(context)),
            ),
            const SizedBox(height: 2),
            Text(
              s.t('Estamos aquí para ti', 'We are here for you'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: C.textoSuave(context)),
            ),
            const SizedBox(height: 20),
            opcion(Icons.help_outline_rounded, s.t('Preguntas Frecuentes', 'FAQs'), () => _mostrarFaqs(context)),
            opcion(Icons.phone_in_talk_outlined, s.t('Contáctanos', 'Contact us'), () => _mostrarContacto(context)),
            opcion(
              Icons.chat_bubble_outline_rounded,
              s.t('Chat en línea', 'Live chat'),
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatSoporteScreen())),
            ),
            const SizedBox(height: 16),

            // ---- TARJETA INFERIOR GLAMAURA ROSAS (PANEL 15) ----
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SobreGlamAuraScreen()),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFD1E7), Color(0xFFFF98C8), Color(0xFFF363A6)],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(color: C.rosa.withValues(alpha: 0.22), blurRadius: 16, offset: const Offset(0, 6)),
                  ],
                ),
                child: const Center(
                  child: Logo(
                    size: 46,
                    color: C.negro,
                    subtitulo: 'Belleza que te inspira',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ============================================================
/// CHAT EN LÍNEA CON ASISTENTE VIRTUAL AURA (SOPORTE)
/// ============================================================
class ChatSoporteScreen extends StatefulWidget {
  const ChatSoporteScreen({super.key});

  @override
  State<ChatSoporteScreen> createState() => _ChatSoporteScreenState();
}

class _ChatSoporteScreenState extends State<ChatSoporteScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _enviar([String? texto]) {
    final msg = texto ?? _ctrl.text;
    if (msg.trim().isEmpty) return;
    context.read<AppState>().enviarMensajeChat(msg);
    if (texto == null) _ctrl.clear();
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
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.texto(context)),
            onPressed: () => Navigator.pop(context),
          ),
          title: Row(
            children: [
              const CircleAvatar(
                radius: 17,
                backgroundColor: C.rosa,
                child: Icon(Icons.support_agent_rounded, color: Colors.white, size: 19),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Chat GlamAura', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, color: C.texto(context))),
                  const Text('En línea ahora • Respuesta inmediata', style: TextStyle(fontSize: 11, color: Colors.green)),
                ],
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            // Respuestas rápidas
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  for (final q in ['¿Tienen cupones?', 'Estado de mi pedido', 'Métodos de pago', 'Envíos a provincia'])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        backgroundColor: C.tarjeta(context, 0.92),
                        side: BorderSide(color: C.rosa.withValues(alpha: 0.3)),
                        label: Text(q, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        onPressed: () => _enviar(q),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                itemCount: s.chatMensajes.length,
                itemBuilder: (_, i) {
                  final m = s.chatMensajes[i];
                  return Align(
                    alignment: m.esUsuario ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      decoration: BoxDecoration(
                        gradient: m.esUsuario ? C.gradienteBoton : null,
                        color: m.esUsuario ? null : C.tarjeta(context, 0.96),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            m.texto,
                            style: TextStyle(
                              color: m.esUsuario ? Colors.white : C.texto(context),
                              fontSize: 13.5,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            m.hora,
                            style: TextStyle(
                              fontSize: 10,
                              color: m.esUsuario ? Colors.white70 : C.textoSuave(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(14, 10, 14, MediaQuery.of(context).padding.bottom + 10),
              decoration: BoxDecoration(color: C.tarjeta(context, 0.96)),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      onSubmitted: (_) => _enviar(),
                      decoration: InputDecoration(
                        hintText: 'Escribe tu consulta...',
                        filled: true,
                        fillColor: C.tarjetaRosa(context),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: C.rosa,
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                      onPressed: () => _enviar(),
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
}

/// ============================================================
/// SOBRE GLAMAURA (Promesa de marca + Beneficios)
/// ============================================================
class SobreGlamAuraScreen extends StatelessWidget {
  const SobreGlamAuraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const beneficios = [
      'Productos de calidad',
      'Compras seguras',
      'Envíos a todo el Perú',
      'Ofertas exclusivas',
    ];

    return Fondo(
      conLazoAbajo: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.texto(context)),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(26, 8, 26, 36),
            child: Column(
              children: [
                const Logo(size: 60, subtitulo: 'Belleza que te inspira'),
                const SizedBox(height: 26),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
                  decoration: BoxDecoration(
                    color: C.tarjeta(context, 0.88),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Column(
                    children: [
                      for (final b in beneficios)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: const BoxDecoration(gradient: C.gradienteBoton, shape: BoxShape.circle),
                                child: const Icon(Icons.check_rounded, color: Colors.white, size: 18),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  b,
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: C.texto(context)),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                  decoration: BoxDecoration(
                    gradient: C.gradienteBoton,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '¡Gracias por tu confianza! ',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      Icon(Icons.favorite_border_rounded, color: Colors.white, size: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox(
                    height: 140,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const ImagenRed(Imagenes.brochas),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, C.rosaOscuro.withValues(alpha: 0.6)],
                            ),
                          ),
                        ),
                        const Positioned(
                          bottom: 12,
                          left: 14,
                          right: 14,
                          child: Text(
                            'GlamAura Perú • Maquillaje 100% Original & Cruelty-Free',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Versión 2.0.0 • Huancayo, Perú', style: TextStyle(fontSize: 12, color: C.textoSuave(context))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ============================================================
/// MIS DIRECCIONES (CRUD COMPLETO + SELECTOR PARA CHECKOUT)
/// ============================================================
class DireccionesScreen extends StatelessWidget {
  final bool modoSeleccion;
  const DireccionesScreen({super.key, this.modoSeleccion = false});

  Future<void> _formulario(BuildContext context, {Direccion? editar, int? index}) async {
    final nueva = await showModalBottomSheet<Direccion>(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.tarjeta(context, 0.98),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _DireccionFormSheet(editar: editar),
    );
    if (nueva == null || !context.mounted) return;
    final s = context.read<AppState>();
    if (editar == null) {
      await s.agregarDireccion(nueva);
    } else if (index != null) {
      await s.actualizarDireccion(index, nueva);
    }
    if (context.mounted) {
      aviso(context, editar == null ? 'Dirección guardada 📍' : 'Dirección actualizada 📍');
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
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            modoSeleccion
                ? s.t('Elegir dirección', 'Choose address')
                : s.t('Mis Direcciones', 'My Addresses'),
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.texto(context)),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: C.rosa,
          foregroundColor: Colors.white,
          onPressed: () => _formulario(context),
          icon: const Icon(Icons.add_location_alt_outlined),
          label: Text(s.t('Nueva dirección', 'New address')),
        ),
        body: s.direcciones.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Text(
                    'Aún no tienes direcciones guardadas 📍\nToca "Nueva dirección" para agregar una.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: C.textoSuave(context), fontSize: 14),
                  ),
                ),
              )
            : ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
          itemCount: s.direcciones.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final d = s.direcciones[i];
            final activa = i == s.direccionActivaIdx;
            return GestureDetector(
              onTap: () async {
                await s.seleccionarDireccion(i);
                if (modoSeleccion && context.mounted) Navigator.pop(context);
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: C.tarjeta(context, activa ? 0.98 : 0.88),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: activa ? C.rosa : Colors.transparent, width: 1.8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: C.tarjetaRosa(context), shape: BoxShape.circle),
                      child: Icon(Icons.location_on_rounded, color: activa ? C.rosa : C.textoSuave(context)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(d.etiqueta, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                              if (activa) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: C.tarjetaRosa(context),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'Principal',
                                    style: TextStyle(color: C.rosa, fontSize: 10.5, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(d.completa, style: const TextStyle(fontSize: 13.5)),
                          if (d.referencia.isNotEmpty)
                            Text(d.referencia, style: TextStyle(fontSize: 12, color: C.textoSuave(context))),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'editar') _formulario(context, editar: d, index: i);
                        if (v == 'eliminar') s.eliminarDireccion(i);
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'editar', child: Text('Editar')),
                        if (s.direcciones.length > 1)
                          const PopupMenuItem(
                            value: 'eliminar',
                            child: Text('Eliminar', style: TextStyle(color: Colors.red)),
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
    );
  }
}

class _DireccionFormSheet extends StatefulWidget {
  final Direccion? editar;
  const _DireccionFormSheet({this.editar});

  @override
  State<_DireccionFormSheet> createState() => _DireccionFormSheetState();
}

class _DireccionFormSheetState extends State<_DireccionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _etiqueta;
  late final TextEditingController _dir;
  late final TextEditingController _ciudad;
  late final TextEditingController _ref;
  late final TextEditingController _tel;

  @override
  void initState() {
    super.initState();
    final e = widget.editar;
    _etiqueta = TextEditingController(text: e?.etiqueta ?? 'Casa');
    _dir = TextEditingController(text: e?.direccion ?? '');
    _ciudad = TextEditingController(text: e?.ciudad ?? 'Huancayo, Perú');
    _ref = TextEditingController(text: e?.referencia ?? '');
    _tel = TextEditingController(text: e?.telefono ?? '');
  }

  @override
  void dispose() {
    _etiqueta.dispose();
    _dir.dispose();
    _ciudad.dispose();
    _ref.dispose();
    _tel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editar = widget.editar;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 18, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(color: C.rosaSuave, borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                editar == null ? 'Nueva dirección' : 'Editar dirección',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              const SizedBox(height: 14),
              Campo(
                'Etiqueta (Casa, Trabajo, etc.)',
                Icons.bookmark_border_rounded,
                _etiqueta,
                validar: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa una etiqueta' : null,
              ),
              Campo(
                'Dirección (Av., Jr., N°)',
                Icons.location_on_outlined,
                _dir,
                validar: (v) => (v == null || v.trim().length < 4) ? 'Ingresa la dirección' : null,
              ),
              Campo(
                'Ciudad / Distrito',
                Icons.location_city_rounded,
                _ciudad,
                validar: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa la ciudad' : null,
              ),
              Campo('Referencia (opcional)', Icons.info_outline_rounded, _ref),
              Campo('Teléfono de contacto', Icons.phone_outlined, _tel, tipo: TextInputType.phone),
              const SizedBox(height: 6),
              Boton(editar == null ? 'Guardar dirección' : 'Actualizar dirección', () {
                if (!(_formKey.currentState?.validate() ?? false)) return;
                Navigator.pop(
                  context,
                  Direccion(
                    id: editar?.id ?? 'dir_${DateTime.now().millisecondsSinceEpoch}',
                    etiqueta: _etiqueta.text.trim(),
                    direccion: _dir.text.trim(),
                    ciudad: _ciudad.text.trim(),
                    referencia: _ref.text.trim(),
                    telefono: _tel.text.trim(),
                  ),
                );
              }, icono: Icons.check_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

/// ============================================================
/// MODAL DE NOTIFICACIONES
/// ============================================================
void mostrarNotificaciones(BuildContext context) {
  final s = context.read<AppState>();
  s.marcarNotificacionesLeidas();
  showModalBottomSheet(
    context: context,
    backgroundColor: C.tarjeta(context, 0.98),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) {
      final state = ctx.watch<AppState>();
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.62,
        minChildSize: 0.4,
        maxChildSize: 0.88,
        builder: (_, ctrl) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(color: C.rosaSuave, borderRadius: BorderRadius.circular(10)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                children: [
                  Text(
                    state.t('Notificaciones', 'Notifications'),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                  ),
                  const Spacer(),
                  const Icon(Icons.notifications_active_rounded, color: C.rosa),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: ctrl,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                itemCount: state.listaNotificaciones.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final n = state.listaNotificaciones[i];
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: C.tarjetaRosa(ctx).withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: C.tarjeta(ctx),
                          child: Icon(n.icono, color: C.rosa, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(n.titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                                  ),
                                  Text(n.tiempo, style: TextStyle(fontSize: 11, color: C.textoSuave(ctx))),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(n.mensaje, style: TextStyle(fontSize: 12.5, color: C.textoSuave(ctx))),
                              if (n.cupon != null) ...[
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () async {
                                    final err = await state.aplicarCupon(n.cupon!);
                                    if (ctx.mounted) Navigator.pop(ctx);
                                    if (context.mounted) {
                                      aviso(
                                        context,
                                        err ?? 'Cupón ${n.cupon} aplicado a tu carrito 🎀',
                                      );
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: C.tarjeta(ctx),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Aplicar ${n.cupon} →',
                                      style: const TextStyle(color: C.rosa, fontWeight: FontWeight.w700, fontSize: 12),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _ServidorDialog extends StatefulWidget {
  final String urlActual;
  const _ServidorDialog({required this.urlActual});

  @override
  State<_ServidorDialog> createState() => _ServidorDialogState();
}

class _ServidorDialogState extends State<_ServidorDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.urlActual);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: C.tarjeta(context, 0.99),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('Conexión al servidor', style: TextStyle(fontWeight: FontWeight.w800)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Si instalaste el APK en tu celular real, escribe la IP de tu PC con XAMPP (ej. 192.168.1.20) o la URL completa de tu hosting:',
            style: TextStyle(fontSize: 12.5, color: C.textoSuave(context)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            decoration: InputDecoration(
              hintText: 'Ej. 192.168.100.144',
              prefixIcon: const Icon(Icons.wifi_rounded, color: C.rosa),
              filled: true,
              fillColor: C.tarjetaRosa(context),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ActionChip(
                label: const Text('192.168.100.144 (Esta PC)', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                backgroundColor: C.tarjetaRosa(context),
                side: BorderSide.none,
                onPressed: () => setState(() => _ctrl.text = '192.168.100.144'),
              ),
              ActionChip(
                label: const Text('10.0.2.2 (Emulador)', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                backgroundColor: C.tarjetaRosa(context),
                side: BorderSide.none,
                onPressed: () => setState(() => _ctrl.text = '10.0.2.2'),
              ),
              ActionChip(
                label: const Text('localhost', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                backgroundColor: C.tarjetaRosa(context),
                side: BorderSide.none,
                onPressed: () => setState(() => _ctrl.text = 'localhost'),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, ''),
          child: const Text('Restaurar', style: TextStyle(color: C.gris)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: C.rosa),
          onPressed: () => Navigator.pop(context, _ctrl.text.trim()),
          child: const Text('Probar y guardar'),
        ),
      ],
    );
  }
}

class _CambiarClaveDialog extends StatefulWidget {
  const _CambiarClaveDialog();

  @override
  State<_CambiarClaveDialog> createState() => _CambiarClaveDialogState();
}

class _CambiarClaveDialogState extends State<_CambiarClaveDialog> {
  final _actual = TextEditingController();
  final _nueva = TextEditingController();
  final _confirmar = TextEditingController();
  String? _err;

  @override
  void dispose() {
    _actual.dispose();
    _nueva.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: C.tarjeta(context, 0.99),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('Cambiar contraseña', style: TextStyle(fontWeight: FontWeight.w800)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Campo('Contraseña actual', Icons.lock_outline_rounded, _actual, clave: true),
            Campo('Nueva contraseña', Icons.lock_reset_rounded, _nueva, clave: true),
            Campo('Confirmar nueva clave', Icons.lock_outline_rounded, _confirmar, clave: true),
            if (_err != null)
              Text(_err!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancelar', style: TextStyle(color: C.textoSuave(context))),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: C.rosa),
          onPressed: () {
            if (_nueva.text.length < 6) {
              setState(() => _err = 'La nueva clave debe tener mínimo 6 caracteres');
              return;
            }
            if (_nueva.text != _confirmar.text) {
              setState(() => _err = 'Las contraseñas no coinciden');
              return;
            }
            Navigator.pop(context, (actual: _actual.text, nueva: _nueva.text));
          },
          child: const Text('Actualizar'),
        ),
      ],
    );
  }
}
