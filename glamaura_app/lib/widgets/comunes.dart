import 'dart:io' show File;
import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/imagenes.dart';

/// ===== PALETA DE COLORES GLAMAURA (CLARO + MODO OSCURO GLAM) =====
class C {
  static const rosa = Color(0xFFE61E76);
  static const rosaClaro = Color(0xFFFF59A3);
  static const rosaOscuro = Color(0xFFB5105B);
  static const plumOscuro = Color(0xFF5D0A30);
  static const rosaSuave = Color(0xFFFFD6E8);
  static const rosaPill = Color(0xFFFFE4F0);
  static const lavanda = Color(0xFFEDE4FA);
  static const morado = Color(0xFF7B3FE4);
  static const negro = Color(0xFF1F161C);
  static const gris = Color(0xFF7A6370);
  static const fondo1 = Color(0xFFFFF0F6);
  static const fondo2 = Color(0xFFFFD6E9);
  static const fondo3 = Color(0xFFFFC1DE);

  // Colores adaptables según tema (Claro / Modo Oscuro)
  static bool esOscuro(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
  static Color texto(BuildContext c) => esOscuro(c) ? const Color(0xFFFFF0F6) : negro;
  static Color textoSuave(BuildContext c) => esOscuro(c) ? const Color(0xFFD5B6C6) : gris;
  static Color tarjeta(BuildContext c, [double alpha = 0.94]) =>
      esOscuro(c) ? const Color(0xFF2B1723).withValues(alpha: alpha) : Colors.white.withValues(alpha: alpha);
  static Color tarjetaRosa(BuildContext c) =>
      esOscuro(c) ? const Color(0xFF3E1C30) : rosaPill;

  static const gradienteBoton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF5BA4), Color(0xFFE21C73), Color(0xFFC81362)],
  );

  static const gradienteBanner = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6B0C37), Color(0xFFB5155D), Color(0xFFE84691)],
  );

  static const gradienteHeader = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4F0727), Color(0xFF9E1152), Color(0xFFD62578)],
  );
}

String soles(double v) => 'S/ ${v.toStringAsFixed(2)}';

void aviso(BuildContext c, String t) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(t, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white)),
        backgroundColor: const Color(0xFF2D1220),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      ),
    );
}

/// Navegación suave con transición fade + slide (buenas prácticas UX)
PageRoute<T> rutaGlam<T>(Widget pagina) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, __, ___) => pagina,
      transitionsBuilder: (_, anim, __, child) {
        final curva = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curva,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero).animate(curva),
            child: child,
          ),
        );
      },
    );

/// Utilidad responsiva para adaptar la presentación a Móvil, Tablet y Web Escritorio
class Responsivo {
  static bool esEscritorio(BuildContext c) => MediaQuery.sizeOf(c).width >= 860;
  static bool esTablet(BuildContext c) =>
      MediaQuery.sizeOf(c).width >= 600 && MediaQuery.sizeOf(c).width < 860;

  static int columnasProductos(BuildContext c) {
    final w = MediaQuery.sizeOf(c).width;
    if (w >= 1150) return 4;
    if (w >= 760) return 3;
    return 2;
  }

  static int columnasCategorias(BuildContext c) {
    final w = MediaQuery.sizeOf(c).width;
    if (w >= 1050) return 4;
    if (w >= 720) return 3;
    return 2;
  }

  static Widget contenedorCentrado({required Widget child, double maxAncho = 1140}) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxAncho),
          child: child,
        ),
      );
}

/// Animación suave de entrada (Fade + Slide) para tarjetas y secciones
class AnimacionEntrada extends StatelessWidget {
  final Widget child;
  final int retrasoMs;
  const AnimacionEntrada({super.key, required this.child, this.retrasoMs = 0});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + retrasoMs.clamp(0, 420)),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - v)),
          child: c,
        ),
      ),
      child: child,
    );
  }
}

/// Micro-interacción de escala táctil al presionar tarjetas o iconos (UX táctil)
class PulsoTactil extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const PulsoTactil({super.key, required this.child, this.onTap});

  @override
  State<PulsoTactil> createState() => _PulsoTactilState();
}

class _PulsoTactilState extends State<PulsoTactil> {
  bool _presionado = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _presionado = true),
      onTapUp: (_) => setState(() => _presionado = false),
      onTapCancel: () => setState(() => _presionado = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _presionado ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Muestra una notificación estilo push real deslizable desde la parte superior de la pantalla
void mostrarNotificacionPush(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  String? textoAccion,
  VoidCallback? onAccion,
  Duration duracion = const Duration(seconds: 7),
}) {
  HapticFeedback.mediumImpact();
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) {
    aviso(context, '$titulo: $mensaje');
    return;
  }

  late OverlayEntry entry;
  var cerrado = false;
  void cerrar() {
    if (cerrado) return;
    cerrado = true;
    entry.remove();
  }

  entry = OverlayEntry(
    builder: (ctx) => _PushNotifOverlay(
      titulo: titulo,
      mensaje: mensaje,
      textoAccion: textoAccion,
      onAccion: () {
        onAccion?.call();
        cerrar();
      },
      onCerrar: cerrar,
      duracion: duracion,
    ),
  );
  overlay.insert(entry);
}

class _PushNotifOverlay extends StatefulWidget {
  final String titulo;
  final String mensaje;
  final String? textoAccion;
  final VoidCallback? onAccion;
  final VoidCallback onCerrar;
  final Duration duracion;

  const _PushNotifOverlay({
    required this.titulo,
    required this.mensaje,
    required this.onCerrar,
    required this.duracion,
    this.textoAccion,
    this.onAccion,
  });

  @override
  State<_PushNotifOverlay> createState() => _PushNotifOverlayState();
}

class _PushNotifOverlayState extends State<_PushNotifOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ac;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 340));
    _slide = Tween<Offset>(begin: const Offset(0, -1.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ac, curve: Curves.easeOutCubic));
    _ac.forward();
    Future.delayed(widget.duracion, _ocultar);
  }

  Future<void> _ocultar() async {
    if (!mounted) return;
    await _ac.reverse();
    if (mounted) widget.onCerrar();
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 8,
      left: 12,
      right: 12,
      child: SlideTransition(
        position: _slide,
        child: Dismissible(
          key: UniqueKey(),
          direction: DismissDirection.up,
          onDismissed: (_) => widget.onCerrar(),
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.98),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: C.rosa.withValues(alpha: 0.3), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.asset(
                      Imagenes.icon,
                      width: 42,
                      height: 42,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 42,
                        height: 42,
                        color: C.rosa,
                        child: const Icon(Icons.notifications_active_rounded, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'GlamAura',
                              style: TextStyle(
                                color: C.rosa,
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                              ),
                            ),
                            const Text(
                              ' • ahora',
                              style: TextStyle(color: C.gris, fontSize: 11),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: _ocultar,
                              child: const Icon(Icons.close_rounded, size: 16, color: C.gris),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.titulo,
                          style: const TextStyle(
                            color: C.negro,
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.mensaje,
                          style: const TextStyle(color: C.gris, fontSize: 12.5, height: 1.3),
                        ),
                        if (widget.textoAccion != null) ...[
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: widget.onAccion,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                gradient: C.gradienteBoton,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                widget.textoAccion!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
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
}

/// ===== FONDO ROSA SEDA (O PLUM OSCURO EN MODO OSCURO) CON CORAZONES Y MARIPOSAS =====
class Fondo extends StatelessWidget {
  final Widget child;
  final bool conLazo;
  final bool conLazoAbajo;

  const Fondo({
    super.key,
    required this.child,
    this.conLazo = false,
    this.conLazoAbajo = false,
  });

  @override
  Widget build(BuildContext context) {
    final oscuro = C.esOscuro(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: oscuro
              ? const [Color(0xFF1A0D14), Color(0xFF27111D), Color(0xFF1F0C17)]
              : const [C.fondo1, C.fondo2, C.fondo3],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: CustomPaint(painter: _CorazonesFondoPainter(oscuro: oscuro)),
          ),
          if (conLazo)
            const Positioned(
              top: -8,
              right: -12,
              child: IgnorePointer(
                child: SizedBox(
                  width: 145,
                  height: 145,
                  child: CustomPaint(painter: LazoSatinPainter()),
                ),
              ),
            ),
          if (conLazoAbajo)
            const Positioned(
              bottom: -14,
              left: -12,
              child: IgnorePointer(
                child: SizedBox(
                  width: 155,
                  height: 155,
                  child: CustomPaint(painter: LazoSatinPainter()),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

class _CorazonesFondoPainter extends CustomPainter {
  final bool oscuro;
  const _CorazonesFondoPainter({this.oscuro = false});

  void _dibujarCorazon(Canvas canvas, Offset center, double size, double angle, double opacity) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(0, size * 0.3)
      ..cubicTo(-size * 0.55, -size * 0.25, -size * 0.95, size * 0.35, 0, size)
      ..cubicTo(size * 0.95, size * 0.35, size * 0.55, -size * 0.25, 0, size * 0.3)
      ..close();

    final rect = Rect.fromCenter(center: Offset(0, size * 0.45), width: size * 1.8, height: size * 1.4);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFFFFFFFF).withValues(alpha: opacity * 0.9),
          const Color(0xFFFF88BE).withValues(alpha: opacity),
          const Color(0xFFE61E76).withValues(alpha: opacity * 0.65),
        ],
      ).createShader(rect);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  void _dibujarMariposa(Canvas canvas, Offset c, double s, double angle, double opacity) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    final p = Paint()..color = const Color(0xFFFF79B8).withValues(alpha: opacity);
    canvas.drawOval(Rect.fromCenter(center: Offset(-s * 0.45, -s * 0.2), width: s * 0.9, height: s * 0.65), p);
    canvas.drawOval(Rect.fromCenter(center: Offset(s * 0.45, -s * 0.2), width: s * 0.9, height: s * 0.65), p);
    canvas.drawOval(Rect.fromCenter(center: Offset(-s * 0.32, s * 0.28), width: s * 0.6, height: s * 0.45), p);
    canvas.drawOval(Rect.fromCenter(center: Offset(s * 0.32, s * 0.28), width: s * 0.6, height: s * 0.45), p);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final factor = oscuro ? 0.45 : 1.0;
    final glow1 = Paint()
      ..shader = RadialGradient(
        colors: [
          (oscuro ? const Color(0xFFE61E76) : Colors.white).withValues(alpha: oscuro ? 0.16 : 0.55),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width * 0.2, size.height * 0.14), radius: 140));
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.14), 140, glow1);

    _dibujarCorazon(canvas, Offset(size.width * 0.11, size.height * 0.08), 18, -0.25, 0.30 * factor);
    _dibujarMariposa(canvas, Offset(size.width * 0.85, size.height * 0.15), 22, 0.2, 0.35 * factor);
    _dibujarCorazon(canvas, Offset(size.width * 0.09, size.height * 0.42), 14, -0.15, 0.22 * factor);
    _dibujarMariposa(canvas, Offset(size.width * 0.89, size.height * 0.58), 18, -0.25, 0.28 * factor);
    _dibujarCorazon(canvas, Offset(size.width * 0.14, size.height * 0.84), 24, -0.22, 0.28 * factor);
    _dibujarCorazon(canvas, Offset(size.width * 0.83, size.height * 0.89), 20, 0.18, 0.32 * factor);
  }

  @override
  bool shouldRepaint(covariant _CorazonesFondoPainter oldDelegate) => oldDelegate.oscuro != oscuro;
}

/// ===== LAZO DE SATÍN ROSA DECORATIVO =====
class LazoSatinPainter extends CustomPainter {
  const LazoSatinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.56;
    final cy = h * 0.40;

    final ribbonGrad = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFB5D8), Color(0xFFF55DA4), Color(0xFFD62578)],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final shadowPaint = Paint()
      ..color = const Color(0xFFAA145A).withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final mainPaint = Paint()..shader = ribbonGrad;
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    final tailLeft = Path()
      ..moveTo(cx - 4, cy + 6)
      ..quadraticBezierTo(cx - 26, cy + 44, cx - 34, cy + 72)
      ..lineTo(cx - 18, cy + 62)
      ..lineTo(cx - 8, cy + 76)
      ..quadraticBezierTo(cx - 4, cy + 44, cx + 4, cy + 12)
      ..close();

    final tailRight = Path()
      ..moveTo(cx + 6, cy + 6)
      ..quadraticBezierTo(cx + 28, cy + 40, cx + 44, cy + 66)
      ..lineTo(cx + 28, cy + 59)
      ..lineTo(cx + 21, cy + 72)
      ..quadraticBezierTo(cx + 10, cy + 40, cx, cy + 10)
      ..close();

    canvas.drawPath(tailLeft.shift(const Offset(0, 4)), shadowPaint);
    canvas.drawPath(tailRight.shift(const Offset(0, 4)), shadowPaint);
    canvas.drawPath(tailLeft, mainPaint);
    canvas.drawPath(tailRight, mainPaint);

    final loopLeft = Path()
      ..moveTo(cx, cy)
      ..cubicTo(cx - 42, cy - 36, cx - 64, cy + 10, cx - 28, cy + 22)
      ..cubicTo(cx - 12, cy + 26, cx - 4, cy + 12, cx, cy)
      ..close();

    final loopRight = Path()
      ..moveTo(cx, cy)
      ..cubicTo(cx + 46, cy - 34, cx + 64, cy + 14, cx + 28, cy + 24)
      ..cubicTo(cx + 12, cy + 28, cx + 4, cy + 12, cx, cy)
      ..close();

    canvas.drawPath(loopLeft.shift(const Offset(0, 4)), shadowPaint);
    canvas.drawPath(loopRight.shift(const Offset(0, 4)), shadowPaint);
    canvas.drawPath(loopLeft, mainPaint);
    canvas.drawPath(loopRight, mainPaint);
    canvas.drawPath(loopLeft, highlightPaint);
    canvas.drawPath(loopRight, highlightPaint);

    final knot = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy + 4), width: 18, height: 18),
      const Radius.circular(7),
    );
    canvas.drawRRect(knot, Paint()..color = const Color(0xFFE62D84));
    canvas.drawCircle(Offset(cx - 3, cy + 1), 3.5, Paint()..color = Colors.white.withValues(alpha: 0.5));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ===== CORONA ELEGANTE GLAMAURA =====
class CoronaGlam extends StatelessWidget {
  final double size;
  final Color color;
  const CoronaGlam({super.key, this.size = 34, this.color = C.negro});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.45,
      height: size * 0.85,
      child: CustomPaint(painter: _CoronaPainter(color)),
    );
  }
}

class _CoronaPainter extends CustomPainter {
  final Color color;
  const _CoronaPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (h * 0.085).clamp(1.4, 3.0)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()..color = color;

    final p = Path()
      ..moveTo(w * 0.16, h * 0.82)
      ..lineTo(w * 0.08, h * 0.30)
      ..lineTo(w * 0.32, h * 0.56)
      ..lineTo(w * 0.50, h * 0.16)
      ..lineTo(w * 0.68, h * 0.56)
      ..lineTo(w * 0.92, h * 0.30)
      ..lineTo(w * 0.84, h * 0.82)
      ..close();
    canvas.drawPath(p, stroke);

    final base = Path()
      ..moveTo(w * 0.16, h * 0.92)
      ..quadraticBezierTo(w * 0.50, h * 1.0, w * 0.84, h * 0.92);
    canvas.drawPath(base, stroke);

    final r = (h * 0.075).clamp(1.8, 4.0);
    canvas.drawCircle(Offset(w * 0.08, h * 0.24), r * 0.85, fill);
    canvas.drawCircle(Offset(w * 0.50, h * 0.10), r * 1.05, fill);
    canvas.drawCircle(Offset(w * 0.92, h * 0.24), r * 0.85, fill);

    final d = Path()
      ..moveTo(w * 0.50, h * 0.45)
      ..lineTo(w * 0.55, h * 0.60)
      ..lineTo(w * 0.50, h * 0.72)
      ..lineTo(w * 0.45, h * 0.60)
      ..close();
    canvas.drawPath(d, fill);
  }

  @override
  bool shouldRepaint(covariant _CoronaPainter oldDelegate) => oldDelegate.color != color;
}

/// ===== LOGO GLAMAURA =====
class Logo extends StatelessWidget {
  final double size;
  final Color? color;
  final String? subtitulo;
  final bool mostrarCorona;

  const Logo({
    super.key,
    this.size = 48,
    this.color,
    this.subtitulo,
    this.mostrarCorona = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? C.texto(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (mostrarCorona) ...[
          CoronaGlam(size: size * 0.62, color: c),
          SizedBox(height: size * 0.04),
        ],
        Text(
          'GlamAura',
          style: GoogleFonts.greatVibes(
            fontSize: size,
            color: c,
            height: 0.98,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (subtitulo != null) ...[
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                subtitulo!,
                style: GoogleFonts.dancingScript(
                  fontSize: (size * 0.36).clamp(15, 24),
                  color: c.withValues(alpha: 0.92),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.favorite_border,
                size: (size * 0.28).clamp(14, 20),
                color: c == Colors.white ? Colors.white : C.rosa,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// ===== BOLSAS GLAMAURA (ENCABEZADO DE CREAR CUENTA - PANEL 3) =====
class BolsasGlamHeader extends StatelessWidget {
  const BolsasGlamHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      width: 220,
      child: CustomPaint(painter: _BolsasPainter()),
    );
  }
}

class _BolsasPainter extends CustomPainter {
  void _bolsa(Canvas canvas, Rect r, List<Color> grad, bool conCorona) {
    // Asas
    final handle = Paint()
      ..color = const Color(0xFF7B1043)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(r.center.dx, r.top), width: r.width * 0.48, height: r.height * 0.42),
      math.pi,
      math.pi,
      false,
      handle,
    );

    // Sombra
    canvas.drawRRect(
      RRect.fromRectAndRadius(r.shift(const Offset(0, 5)), const Radius.circular(10)),
      Paint()
        ..color = const Color(0xFF8C144E).withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    // Cuerpo bolsa
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(10)),
      Paint()
        ..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: grad)
            .createShader(r),
    );

    // Brillo lateral
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(r.left + 6, r.top + 8, 5, r.height - 16),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );

    if (conCorona) {
      final cx = r.center.dx;
      final cy = r.center.dy;
      final p = Path()
        ..moveTo(cx - 12, cy + 6)
        ..lineTo(cx - 14, cy - 6)
        ..lineTo(cx - 5, cy)
        ..lineTo(cx, cy - 10)
        ..lineTo(cx + 5, cy)
        ..lineTo(cx + 14, cy - 6)
        ..lineTo(cx + 12, cy + 6)
        ..close();
      canvas.drawPath(
        p,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.7,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    _bolsa(
      canvas,
      const Rect.fromLTWH(16, 36, 58, 70),
      const [Color(0xFFFFB2D6), Color(0xFFF35B9F)],
      true,
    );
    _bolsa(
      canvas,
      const Rect.fromLTWH(146, 40, 56, 66),
      const [Color(0xFFFF90C4), Color(0xFFD91F72)],
      true,
    );
    _bolsa(
      canvas,
      const Rect.fromLTWH(72, 22, 76, 86),
      const [Color(0xFFFF72B4), Color(0xFFE61E76), Color(0xFFB5105B)],
      true,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ===== CAMIÓN ROSA GLAMAURA EXPRESS (SEGUIMIENTO - PANEL 10) =====
class CamionGlamVisual extends StatelessWidget {
  const CamionGlamVisual({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 118,
      width: 240,
      child: CustomPaint(painter: _CamionPainter()),
    );
  }
}

class _CamionPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Sombra bajo camión
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width * 0.52, size.height * 0.88), width: 190, height: 22),
      Paint()
        ..color = C.rosa.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Caja de carga rosa
    const box = Rect.fromLTWH(32, 18, 126, 70);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(14)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF96C8), Color(0xFFF04694), Color(0xFFD11A6C)],
        ).createShader(box),
    );

    // Corona en la caja
    final cx = box.center.dx;
    final cy = box.center.dy;
    final crown = Path()
      ..moveTo(cx - 20, cy + 12)
      ..lineTo(cx - 24, cy - 8)
      ..lineTo(cx - 10, cy + 2)
      ..lineTo(cx, cy - 16)
      ..lineTo(cx + 10, cy + 2)
      ..lineTo(cx + 24, cy - 8)
      ..lineTo(cx + 20, cy + 12)
      ..close();
    canvas.drawPath(
      crown,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeJoin = StrokeJoin.round,
    );

    // Cabina del camión
    final cab = Path()
      ..moveTo(158, 36)
      ..lineTo(192, 36)
      ..quadraticBezierTo(206, 36, 210, 52)
      ..lineTo(214, 74)
      ..quadraticBezierTo(214, 88, 200, 88)
      ..lineTo(158, 88)
      ..close();
    canvas.drawPath(
      cab,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFF79B6), Color(0xFFC81362)],
        ).createShader(const Rect.fromLTWH(158, 36, 58, 52)),
    );

    // Ventana cabina
    final win = Path()
      ..moveTo(166, 44)
      ..lineTo(191, 44)
      ..lineTo(201, 62)
      ..lineTo(166, 62)
      ..close();
    canvas.drawPath(win, Paint()..color = const Color(0xFFFFE4F2));

    // Llantas
    void rueda(double x) {
      canvas.drawCircle(Offset(x, 88), 16, Paint()..color = const Color(0xFF281922));
      canvas.drawCircle(Offset(x, 88), 7, Paint()..color = const Color(0xFFFFC2DF));
    }

    rueda(72);
    rueda(186);

    // Líneas de velocidad
    final speed = Paint()
      ..color = C.rosa.withValues(alpha: 0.45)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(6, 42), const Offset(24, 42), speed);
    canvas.drawLine(const Offset(12, 56), const Offset(26, 56), speed);
    canvas.drawLine(const Offset(4, 70), const Offset(22, 70), speed);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ===== MAPA ESTILIZADO DE RUTA DE ENTREGA (PANEL 10) =====
class MapaSeguimientoVisual extends StatelessWidget {
  final int paso;
  const MapaSeguimientoVisual({super.key, required this.paso});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 162,
        width: double.infinity,
        child: CustomPaint(painter: _MapaPainter(paso)),
      ),
    );
  }
}

class _MapaPainter extends CustomPainter {
  final int paso;
  const _MapaPainter(this.paso);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Fondo mapa pastel
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFFF6F1EE));

    // Zonas verdes suaves (parques)
    final parque = Paint()..color = const Color(0xFFD7ECD9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.06, h * 0.12, w * 0.24, h * 0.28), const Radius.circular(14)),
      parque,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.68, h * 0.52, w * 0.26, h * 0.34), const Radius.circular(16)),
      parque,
    );

    // Calles secundarias blancas
    final calle = Paint()
      ..color = Colors.white
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, h * 0.28), Offset(w, h * 0.22), calle);
    canvas.drawLine(Offset(0, h * 0.68), Offset(w, h * 0.74), calle);
    canvas.drawLine(Offset(w * 0.32, 0), Offset(w * 0.28, h), calle);
    canvas.drawLine(Offset(w * 0.65, 0), Offset(w * 0.72, h), calle);

    // Avenida principal crema
    final avenida = Paint()
      ..color = const Color(0xFFFFE6A8)
      ..strokeWidth = 9
      ..style = PaintingStyle.stroke;
    final avePath = Path()
      ..moveTo(0, h * 0.50)
      ..quadraticBezierTo(w * 0.45, h * 0.35, w, h * 0.46);
    canvas.drawPath(avePath, avenida);

    // Ruta del pedido GlamAura (azul-magenta)
    final ruta = Path()
      ..moveTo(w * 0.14, h * 0.72)
      ..cubicTo(w * 0.32, h * 0.72, w * 0.38, h * 0.28, w * 0.56, h * 0.30)
      ..cubicTo(w * 0.72, h * 0.32, w * 0.76, h * 0.44, w * 0.85, h * 0.38);

    canvas.drawPath(
      ruta,
      Paint()
        ..color = const Color(0xFF4C7EFF).withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      ruta,
      Paint()
        ..shader = const LinearGradient(colors: [Color(0xFF3E68FF), C.rosa]).createShader(Rect.fromLTWH(0, 0, w, h))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );

    // Pin origen (Tienda GlamAura)
    canvas.drawCircle(Offset(w * 0.14, h * 0.72), 9, Paint()..color = const Color(0xFF3E68FF));
    canvas.drawCircle(Offset(w * 0.14, h * 0.72), 4, Paint()..color = Colors.white);

    // Posición actual del repartidor según paso
    final posRepartidor = switch (paso) {
      0 => Offset(w * 0.22, h * 0.68),
      1 => Offset(w * 0.40, h * 0.44),
      2 => Offset(w * 0.62, h * 0.32),
      _ => Offset(w * 0.85, h * 0.38),
    };
    canvas.drawCircle(posRepartidor, 14, Paint()..color = C.rosa.withValues(alpha: 0.24));
    canvas.drawCircle(posRepartidor, 7, Paint()..color = C.rosa);
    canvas.drawCircle(posRepartidor, 3, Paint()..color = Colors.white);

    // Pin destino magenta
    final dest = Offset(w * 0.85, h * 0.38);
    final pin = Path()
      ..moveTo(dest.dx, dest.dy)
      ..cubicTo(dest.dx - 13, dest.dy - 14, dest.dx - 12, dest.dy - 28, dest.dx, dest.dy - 28)
      ..cubicTo(dest.dx + 12, dest.dy - 28, dest.dx + 13, dest.dy - 14, dest.dx, dest.dy)
      ..close();
    canvas.drawPath(pin, Paint()..color = C.rosa);
    canvas.drawCircle(Offset(dest.dx, dest.dy - 18), 4.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _MapaPainter oldDelegate) => oldDelegate.paso != paso;
}

/// ===== AUDÍFONOS ROSAS DE SOPORTE (PANEL 15) =====
class AudifonosSoporteVisual extends StatelessWidget {
  const AudifonosSoporteVisual({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 118,
      height: 108,
      child: CustomPaint(painter: _AudifonosPainter()),
    );
  }
}

class _AudifonosPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final arcRect = Rect.fromCenter(center: Offset(cx, 54), width: 76, height: 76);

    // Halo rosado
    canvas.drawCircle(
      Offset(cx, 56),
      46,
      Paint()
        ..shader = RadialGradient(
          colors: [C.rosaClaro.withValues(alpha: 0.28), Colors.transparent],
        ).createShader(Rect.fromCircle(center: Offset(cx, 56), radius: 46)),
    );

    // Diadema
    canvas.drawArc(
      arcRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..shader = C.gradienteBoton.createShader(arcRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );

    // Almohadillas
    final leftCup = RRect.fromRectAndRadius(const Rect.fromLTWH(16, 48, 20, 36), const Radius.circular(10));
    final rightCup = RRect.fromRectAndRadius(const Rect.fromLTWH(82, 48, 20, 36), const Radius.circular(10));
    final cupPaint = Paint()..shader = C.gradienteBoton.createShader(const Rect.fromLTWH(16, 48, 86, 36));
    canvas.drawRRect(leftCup, cupPaint);
    canvas.drawRRect(rightCup, cupPaint);

    // Micrófono curvo
    final mic = Path()
      ..moveTo(90, 82)
      ..quadraticBezierTo(84, 96, 62, 95);
    canvas.drawPath(
      mic,
      Paint()
        ..color = C.rosaOscuro
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(const Offset(58, 95), 4.5, Paint()..color = C.rosa);

    // Burbuja de chat central
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, 58), width: 32, height: 24), const Radius.circular(10)),
      Paint()..color = Colors.white,
    );
    for (var dx in [-7.0, 0.0, 7.0]) {
      canvas.drawCircle(Offset(cx + dx, 58), 2.3, Paint()..color = C.rosa);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ===== IMAGEN INTELIGENTE (ASSET, URL O STUDIO VECTORIAL) =====
class ImagenRed extends StatelessWidget {
  final String? url;
  final BoxFit fit;
  const ImagenRed(this.url, {super.key, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final vacio = Container(
      color: C.tarjetaRosa(context),
      child: const Center(child: Icon(Icons.auto_awesome, color: C.rosa, size: 34)),
    );

    if (url == null || url!.isEmpty || url!.startsWith('URL_')) {
      return vacio;
    }

    if (url == 'custom://perfume_glamour') {
      return const _PerfumeGlamourVisual();
    }
    if (url == 'custom://unas_glam') {
      return const _UnasGlamVisual();
    }

    if (url!.startsWith('assets/')) {
      return Image.asset(
        url!,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => vacio,
      );
    }

    // Foto local tomada desde galería o cámara del dispositivo
    if (!kIsWeb && !url!.startsWith('http://') && !url!.startsWith('https://')) {
      final f = File(url!);
      if (f.existsSync()) {
        return Image.file(
          f,
          fit: fit,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, __, ___) => vacio,
        );
      }
      return vacio;
    }

    return CachedNetworkImage(
      imageUrl: url!,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, __) => Container(
        color: C.tarjetaRosa(context),
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: C.rosa)),
      ),
      errorWidget: (_, __, ___) => vacio,
    );
  }
}

class _PerfumeGlamourVisual extends StatelessWidget {
  const _PerfumeGlamourVisual();
  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.1),
            radius: 0.9,
            colors: [Color(0xFFFFF7FA), Color(0xFFFFDCEB), Color(0xFFFFC5DF)],
          ),
        ),
        child: CustomPaint(size: Size.infinite, painter: _PerfumePainter()),
      ),
    );
  }
}

class _PerfumePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.56;
    final s = math.min(w, h);

    void petalo(Offset pos, double rx, double ry, double rot, Color c) {
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(rot);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: rx, height: ry), Paint()..color = c);
      canvas.restore();
    }

    petalo(Offset(cx - s * 0.30, cy + s * 0.14), s * 0.18, s * 0.11, -0.5, const Color(0xFFFF88BE));
    petalo(Offset(cx - s * 0.24, cy + s * 0.24), s * 0.15, s * 0.09, 0.3, const Color(0xFFFFB2D6));
    petalo(Offset(cx + s * 0.28, cy + s * 0.12), s * 0.18, s * 0.11, 0.5, const Color(0xFFFF79B6));
    petalo(Offset(cx + s * 0.24, cy + s * 0.24), s * 0.14, s * 0.09, -0.4, const Color(0xFFFFA9D1));

    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + s * 0.31), width: s * 0.42, height: s * 0.08),
      Paint()
        ..color = const Color(0xFF9C1655).withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    final bottleRect = Rect.fromCenter(center: Offset(cx, cy + s * 0.05), width: s * 0.38, height: s * 0.44);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bottleRect, Radius.circular(s * 0.04)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFCCE4), Color(0xFFF65AA2), Color(0xFFD81E73), Color(0xFFFFB8DA)],
        ).createShader(bottleRect),
    );

    final innerRect = bottleRect.deflate(s * 0.032);
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, Radius.circular(s * 0.025)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF9AC9), Color(0xFFE63083), Color(0xFFC21867)],
        ).createShader(innerRect),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(bottleRect.left + s * 0.05, bottleRect.top + s * 0.03, s * 0.05, bottleRect.height - s * 0.06),
        Radius.circular(s * 0.02),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.38),
    );

    final neckRect = Rect.fromCenter(center: Offset(cx, bottleRect.top - s * 0.04), width: s * 0.13, height: s * 0.08);
    canvas.drawRect(
      neckRect,
      Paint()
        ..shader = const LinearGradient(colors: [Color(0xFFD4A255), Color(0xFFFFE5A3), Color(0xFFB57F30)])
            .createShader(neckRect),
    );

    final capRect = Rect.fromCenter(center: Offset(cx, bottleRect.top - s * 0.15), width: s * 0.18, height: s * 0.15);
    canvas.drawRRect(
      RRect.fromRectAndRadius(capRect, Radius.circular(s * 0.02)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFB57F30), Color(0xFFFFEAB5), Color(0xFFD9A44E), Color(0xFF9E6B24)],
        ).createShader(capRect),
    );

    final bowY = bottleRect.top - s * 0.02;
    final bowPaint = Paint()..color = const Color(0xFFFF90C4);
    final bLeft = Path()
      ..moveTo(cx, bowY)
      ..cubicTo(cx - s * 0.14, bowY - s * 0.09, cx - s * 0.16, bowY + s * 0.07, cx, bowY + s * 0.02)
      ..close();
    final bRight = Path()
      ..moveTo(cx, bowY)
      ..cubicTo(cx + s * 0.14, bowY - s * 0.09, cx + s * 0.16, bowY + s * 0.07, cx, bowY + s * 0.02)
      ..close();
    canvas.drawPath(bLeft, bowPaint);
    canvas.drawPath(bRight, bowPaint);
    canvas.drawCircle(Offset(cx, bowY + s * 0.01), s * 0.028, Paint()..color = const Color(0xFFE93488));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _UnasGlamVisual extends StatelessWidget {
  const _UnasGlamVisual();
  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(colors: [Color(0xFFFFF6FA), Color(0xFFFFDCEB)]),
        ),
        child: CustomPaint(size: Size.infinite, painter: _UnasPainter()),
      ),
    );
  }
}

class _UnasPainter extends CustomPainter {
  void _botella(Canvas canvas, Offset base, double s, Color c1, Color c2) {
    final body = Rect.fromCenter(center: base, width: s * 0.22, height: s * 0.27);
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, Radius.circular(s * 0.04)),
      Paint()..shader = LinearGradient(colors: [c1, c2]).createShader(body),
    );
    final cap = Rect.fromCenter(center: Offset(base.dx, body.top - s * 0.11), width: s * 0.10, height: s * 0.22);
    canvas.drawRRect(
      RRect.fromRectAndRadius(cap, Radius.circular(s * 0.02)),
      Paint()..color = const Color(0xFF2B2027),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final cx = size.width * 0.5;
    final cy = size.height * 0.62;
    _botella(canvas, Offset(cx - s * 0.22, cy + s * 0.02), s * 0.92, const Color(0xFFFFB2D6), const Color(0xFFF36BA8));
    _botella(canvas, Offset(cx + s * 0.22, cy + s * 0.02), s * 0.92, const Color(0xFFFFD1B8), const Color(0xFFFA7A9B));
    _botella(canvas, Offset(cx, cy - s * 0.02), s * 1.05, const Color(0xFFFF59A3), const Color(0xFFD6186C));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ===== CAMPO DE TEXTO ESTILO GLAMAURA =====
class Campo extends StatefulWidget {
  final String hint;
  final IconData icono;
  final TextEditingController c;
  final bool clave;
  final String? Function(String?)? validar;
  final TextInputType tipo;

  const Campo(
    this.hint,
    this.icono,
    this.c, {
    super.key,
    this.clave = false,
    this.validar,
    this.tipo = TextInputType.text,
  });

  @override
  State<Campo> createState() => _CampoState();
}

class _CampoState extends State<Campo> {
  late bool _oculto = widget.clave;

  @override
  Widget build(BuildContext context) {
    final oscuro = C.esOscuro(context);
    final borde = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(
        color: oscuro ? C.rosa.withValues(alpha: 0.35) : Colors.white.withValues(alpha: 0.92),
        width: 1.2,
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: C.rosa.withValues(alpha: oscuro ? 0.14 : 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextFormField(
          controller: widget.c,
          obscureText: _oculto,
          keyboardType: widget.tipo,
          validator: widget.validar,
          style: TextStyle(fontSize: 14, color: C.texto(context)),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(color: C.textoSuave(context), fontSize: 13.5),
            filled: true,
            fillColor: C.tarjeta(context, 0.94),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            prefixIcon: Icon(widget.icono, color: C.textoSuave(context), size: 20),
            suffixIcon: widget.clave
                ? IconButton(
                    icon: Icon(
                      _oculto ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      color: C.textoSuave(context),
                      size: 20,
                    ),
                    onPressed: () => setState(() => _oculto = !_oculto),
                  )
                : null,
            border: borde,
            enabledBorder: borde,
            focusedBorder: borde.copyWith(borderSide: const BorderSide(color: C.rosa, width: 1.5)),
            errorBorder: borde.copyWith(borderSide: const BorderSide(color: Colors.redAccent, width: 1.2)),
          ),
        ),
      ),
    );
  }
}

/// ===== BOTÓN PRINCIPAL CON DEGRADADO MAGENTA GLAMAURA =====
class Boton extends StatelessWidget {
  final String t;
  final VoidCallback? onTap;
  final bool negro;
  final IconData? icono;
  final double alto;

  const Boton(
    this.t,
    this.onTap, {
    super.key,
    this.negro = false,
    this.icono = Icons.arrow_forward_rounded,
    this.alto = 52,
  });

  @override
  Widget build(BuildContext context) {
    final deshabilitado = onTap == null;
    return Opacity(
      opacity: deshabilitado ? 0.55 : 1,
      child: Container(
        width: double.infinity,
        height: alto,
        decoration: BoxDecoration(
          gradient: negro ? null : C.gradienteBoton,
          color: negro ? C.negro : null,
          borderRadius: BorderRadius.circular(28),
          boxShadow: deshabilitado
              ? []
              : [
                  BoxShadow(
                    color: (negro ? C.negro : C.rosa).withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(28),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      t,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  if (icono != null) ...[
                    const SizedBox(width: 8),
                    Icon(icono, color: Colors.white, size: 19),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ===== BOTONES SOCIALES: SOLO GOOGLE Y FACEBOOK =====
class Redes extends StatelessWidget {
  final Future<void> Function(String proveedor)? onSocial;
  const Redes({super.key, this.onSocial});

  Widget _botonSocial(BuildContext context, Widget icono, String nombre) {
    return Expanded(
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: C.tarjeta(context, 0.96),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: C.rosa.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () {
              if (onSocial != null) {
                onSocial!(nombre);
              } else {
                aviso(context, 'Iniciando con $nombre...');
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icono,
                const SizedBox(width: 9),
                Text(
                  nombre,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: C.texto(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _botonSocial(context, const GoogleLogo(size: 20), 'Google'),
        const SizedBox(width: 14),
        _botonSocial(
          context,
          const Icon(Icons.facebook_rounded, size: 23, color: Color(0xFF1877F2)),
          'Facebook',
        ),
      ],
    );
  }
}

class GoogleLogo extends StatelessWidget {
  final double size;
  const GoogleLogo({super.key, this.size = 22});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _GoogleGPainter()),
      );
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = s * 0.19;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, s - stroke, s - stroke);

    Paint arc(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(rect, -0.55, 1.35, false, arc(const Color(0xFF4285F4)));
    canvas.drawArc(rect, 0.78, 1.65, false, arc(const Color(0xFF34A853)));
    canvas.drawArc(rect, 2.40, 1.35, false, arc(const Color(0xFFFBBC05)));
    canvas.drawArc(rect, 3.70, 1.98, false, arc(const Color(0xFFEA4335)));

    canvas.drawLine(
      Offset(s * 0.52, s * 0.50),
      Offset(s * 0.96, s * 0.50),
      Paint()
        ..color = const Color(0xFF4285F4)
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
