import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import '../config/imagenes.dart';
import '../providers/app_state.dart';
import '../widgets/comunes.dart';
import 'tienda_screens.dart';

/// ============================================================
/// PANTALLA 1: SPLASH SCREEN (GlamAura - Tu belleza, nuestra pasión)
/// ============================================================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navego = false;

  void _continuar() {
    if (_navego || !mounted) return;
    _navego = true;
    final s = context.read<AppState>();
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => s.usuario == null ? const LoginScreen() : const Shell(),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const ImagenRed(Imagenes.splash),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x66400824),
                  Color(0x887C1046),
                  Color(0xE04E0728),
                  Color(0xF7280415),
                ],
                stops: [0.0, 0.42, 0.72, 1.0],
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 30,
            left: 26,
            child: Transform.rotate(
              angle: -0.22,
              child: const CoronaGlam(size: 36, color: Colors.white70),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 44,
            right: 28,
            child: Icon(
              Icons.favorite,
              color: const Color(0xFFFF88C2).withValues(alpha: 0.78),
              size: 30,
            ),
          ),
          Align(
            alignment: const Alignment(0, -0.20),
            child: Container(
              width: 112,
              height: 112,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFA8D3), Colors.white, Color(0xFFE61E76)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF4F9D).withValues(alpha: 0.55),
                    blurRadius: 30,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  Imagenes.icon,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: C.rosa,
                    child: const Center(child: CoronaGlam(size: 36, color: Colors.white)),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 0, 32, 34),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Logo(
                    size: 62,
                    color: Colors.white,
                    subtitulo: 'Belleza que te inspira',
                    mostrarCorona: true,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Tu belleza, nuestra pasión',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 2200),
                    curve: Curves.easeInOutCubic,
                    onEnd: _continuar,
                    builder: (_, v, __) => Column(
                      children: [
                        Container(
                          height: 10,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.65), width: 1),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: v.clamp(0.08, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFFB2D6), Color(0xFFFF3691), Colors.white],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Cargando...',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ============================================================
/// AUTENTICACIÓN REAL CON GOOGLE Y FACEBOOK (+ RESPALDO SI FALTAN CREDENCIALES OAUTH)
/// ============================================================
Future<({String nombre, String email})?> _autenticarConProveedor(
  BuildContext context,
  String proveedor,
) async {
  // 1) Intento de OAuth REAL nativo en Android / iOS / Web
  final soportaNativo = kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  if (soportaNativo) {
    try {
      if (proveedor == 'Google') {
        final gs = GoogleSignIn(scopes: const ['email', 'profile']);
        await gs.signOut();
        final cuenta = await gs.signIn();
        if (cuenta == null) return null; // Usuaria canceló el selector real de Google
        return (
          nombre: (cuenta.displayName ?? cuenta.email.split('@').first).trim(),
          email: cuenta.email.trim(),
        );
      } else if (proveedor == 'Facebook') {
        final res = await FacebookAuth.instance.login(
          permissions: const ['email', 'public_profile'],
        );
        if (res.status == LoginStatus.success) {
          final data = await FacebookAuth.instance.getUserData(fields: 'name,email');
          final nombre = '${data['name'] ?? 'Usuaria Facebook'}'.trim();
          final email = '${data['email'] ?? ''}'.trim();
          if (email.contains('@')) {
            return (nombre: nombre, email: email);
          }
          return (
            nombre: nombre,
            email: '${nombre.toLowerCase().replaceAll(' ', '.')}@facebook.com',
          );
        }
        if (res.status == LoginStatus.cancelled) return null;
      }
    } catch (_) {
      // Si aún no se configuró SHA-1 (Google Cloud) o Facebook App ID (Meta Developers),
      // abrimos el selector elegante con aviso claro en lugar de cerrar la app.
    }
  }

  if (!context.mounted) return null;
  return showModalBottomSheet<({String nombre, String email})>(
    context: context,
    isScrollControlled: true,
    backgroundColor: C.tarjeta(context, 0.99),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _SocialAuthSheet(proveedor: proveedor),
  );
}

class _SocialAuthSheet extends StatefulWidget {
  final String proveedor;
  const _SocialAuthSheet({required this.proveedor});

  @override
  State<_SocialAuthSheet> createState() => _SocialAuthSheetState();
}

class _SocialAuthSheetState extends State<_SocialAuthSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _correoCtrl = TextEditingController();

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _correoCtrl.dispose();
    super.dispose();
  }

  void _seleccionar(String nombre, String email) {
    Navigator.pop(context, (nombre: nombre, email: email));
  }

  @override
  Widget build(BuildContext context) {
    final esFb = widget.proveedor == 'Facebook';
    final colorMarca = esFb ? const Color(0xFF1877F2) : const Color(0xFF4285F4);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        16,
        22,
        MediaQuery.of(context).viewInsets.bottom + 26,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(color: C.rosaSuave, borderRadius: BorderRadius.circular(10)),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  esFb
                      ? const Icon(Icons.facebook_rounded, color: Color(0xFF1877F2), size: 30)
                      : const GoogleLogo(size: 26),
                  const SizedBox(width: 10),
                  Text(
                    'Iniciar sesión con ${widget.proveedor}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      color: C.texto(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                esFb
                    ? 'Ingresa tu cuenta de Facebook (o configura tu Facebook App ID en strings.xml para OAuth automático)'
                    : 'Ingresa tu cuenta de Google (o registra tu SHA-1 en Google Cloud/Firebase para OAuth automático)',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: C.textoSuave(context)),
              ),
              const SizedBox(height: 16),
              Campo(
                'Tu nombre completo',
                Icons.person_outline_rounded,
                _nombreCtrl,
                validar: (v) => (v == null || v.trim().length < 3) ? 'Ingresa tu nombre' : null,
              ),
              Campo(
                esFb ? 'Correo de Facebook' : 'Correo de Gmail',
                Icons.mail_outline_rounded,
                _correoCtrl,
                tipo: TextInputType.emailAddress,
                validar: (v) => (v == null || !v.contains('@')) ? 'Ingresa un correo válido' : null,
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: colorMarca,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  onPressed: () {
                    if (!(_formKey.currentState?.validate() ?? false)) return;
                    _seleccionar(_nombreCtrl.text.trim(), _correoCtrl.text.trim());
                  },
                  child: Text(
                    'Continuar con ${widget.proveedor}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ============================================================
/// PANTALLA 2: INICIAR SESIÓN (Google + Facebook reales + Recuperación por correo)
/// ============================================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen> {
  final _f = GlobalKey<FormState>();
  final _mail = TextEditingController();
  final _clave = TextEditingController();
  bool _recordar = true;
  bool _cargando = false;

  @override
  void dispose() {
    _mail.dispose();
    _clave.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_f.currentState!.validate()) return;
    setState(() => _cargando = true);
    final err = await context.read<AppState>().login(_mail.text, _clave.text, _recordar);
    if (!mounted) return;
    setState(() => _cargando = false);
    if (err != null) return aviso(context, err);
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Shell()));
  }

  Future<void> _entrarSocial(String proveedor) async {
    final cuenta = await _autenticarConProveedor(context, proveedor);
    if (cuenta == null || !mounted) return;

    setState(() => _cargando = true);
    await context.read<AppState>().loginSocial(
          proveedor,
          nombre: cuenta.nombre,
          email: cuenta.email,
        );
    if (!mounted) return;
    setState(() => _cargando = false);

    mostrarNotificacionPush(
      context,
      titulo: 'Sesión iniciada con $proveedor ✨',
      mensaje: '¡Bienvenida, ${cuenta.nombre.split(' ').first}! Conectada como ${cuenta.email}',
      duracion: const Duration(seconds: 4),
    );
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Shell()));
  }

  Future<void> _recuperarClave() async {
    final correoActualizado = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _RecuperarClaveDialog(correoInicial: _mail.text),
    );
    if (correoActualizado == null || !mounted) return;
    _mail.text = correoActualizado;
    _clave.clear();
    mostrarNotificacionPush(
      context,
      titulo: 'Contraseña actualizada ✨',
      mensaje: 'Tu contraseña para $correoActualizado fue cambiada. Ya puedes iniciar sesión.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Fondo(
      conLazo: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 18),
              child: Form(
                key: _f,
                child: Column(
                  children: [
                    const Logo(size: 56, subtitulo: 'Belleza que te inspira'),
                    const SizedBox(height: 18),
                    Text(
                      'Iniciar sesión',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: C.texto(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Accede a tu cuenta',
                      style: TextStyle(fontSize: 13, color: C.textoSuave(context)),
                    ),
                    const SizedBox(height: 22),
                    Campo(
                      'Correo electrónico',
                      Icons.person_outline_rounded,
                      _mail,
                      tipo: TextInputType.emailAddress,
                      validar: (v) =>
                          (v == null || !v.contains('@')) ? 'Ingresa un correo válido' : null,
                    ),
                    Campo(
                      'Contraseña',
                      Icons.lock_outline_rounded,
                      _clave,
                      clave: true,
                      validar: (v) => (v == null || v.length < 6) ? 'Mínimo 6 caracteres' : null,
                    ),
                    Row(
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _recordar,
                            activeColor: C.rosa,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                            onChanged: (v) => setState(() => _recordar = v ?? true),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Recordarme',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: C.texto(context),
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          style: TextButton.styleFrom(padding: EdgeInsets.zero),
                          onPressed: _recuperarClave,
                          child: Text(
                            '¿Olvidaste tu contraseña?',
                            style: TextStyle(
                              fontSize: 12,
                              color: C.texto(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _cargando
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(color: C.rosa),
                          )
                        : Boton('Ingresar', _entrar),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(child: Divider(color: C.rosa.withValues(alpha: 0.25))),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'o continúa con',
                            style: TextStyle(
                              fontSize: 12,
                              color: C.textoSuave(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: C.rosa.withValues(alpha: 0.25))),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Redes(onSocial: _entrarSocial),
                    const SizedBox(height: 22),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RegistroScreen()),
                      ),
                      child: Text.rich(
                        TextSpan(
                          text: '¿No tienes cuenta? ',
                          style: TextStyle(fontSize: 13, color: C.texto(context)),
                          children: const [
                            TextSpan(
                              text: 'Regístrate',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: C.rosa,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ============================================================
/// PANTALLA 3: CREAR CUENTA (Google + Facebook reales)
/// ============================================================
class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroState();
}

class _RegistroState extends State<RegistroScreen> {
  final _f = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _mail = TextEditingController();
  final _user = TextEditingController();
  final _c1 = TextEditingController();
  final _c2 = TextEditingController();
  bool _cargando = false;

  @override
  void dispose() {
    _nom.dispose();
    _mail.dispose();
    _user.dispose();
    _c1.dispose();
    _c2.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_f.currentState!.validate()) return;
    setState(() => _cargando = true);
    final err = await context.read<AppState>().registrar(
          _nom.text,
          _mail.text,
          _c1.text,
          usuarioNombre: _user.text,
        );
    if (!mounted) return;
    setState(() => _cargando = false);
    if (err != null) return aviso(context, err);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Shell()),
      (_) => false,
    );
  }

  Future<void> _registrarSocial(String proveedor) async {
    final cuenta = await _autenticarConProveedor(context, proveedor);
    if (cuenta == null || !mounted) return;

    setState(() => _cargando = true);
    await context.read<AppState>().loginSocial(
          proveedor,
          nombre: cuenta.nombre,
          email: cuenta.email,
        );
    if (!mounted) return;
    setState(() => _cargando = false);

    mostrarNotificacionPush(
      context,
      titulo: 'Cuenta creada con $proveedor ✨',
      mensaje: '¡Bienvenida a GlamAura, ${cuenta.nombre.split(' ').first}! ♡',
      duracion: const Duration(seconds: 4),
    );
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Shell()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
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
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              const BolsasGlamHeader(),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                decoration: BoxDecoration(
                  color: C.tarjeta(context, 0.84),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
                ),
                child: Form(
                  key: _f,
                  child: Column(
                    children: [
                      Text(
                        'Crear cuenta',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: C.texto(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Únete a GlamAura',
                        style: TextStyle(fontSize: 13, color: C.textoSuave(context)),
                      ),
                      const SizedBox(height: 18),
                      Campo(
                        'Nombre completo',
                        Icons.person_outline_rounded,
                        _nom,
                        validar: (v) =>
                            (v == null || v.trim().length < 3) ? 'Ingresa tu nombre completo' : null,
                      ),
                      Campo(
                        'Correo electrónico',
                        Icons.mail_outline_rounded,
                        _mail,
                        tipo: TextInputType.emailAddress,
                        validar: (v) =>
                            (v == null || !v.contains('@')) ? 'Ingresa un correo válido' : null,
                      ),
                      Campo(
                        'Usuario',
                        Icons.alternate_email_rounded,
                        _user,
                        validar: (v) =>
                            (v == null || v.trim().length < 3) ? 'Ingresa un nombre de usuario' : null,
                      ),
                      Campo(
                        'Contraseña',
                        Icons.lock_outline_rounded,
                        _c1,
                        clave: true,
                        validar: (v) => (v == null || v.length < 6) ? 'Mínimo 6 caracteres' : null,
                      ),
                      Campo(
                        'Confirmar contraseña',
                        Icons.lock_outline_rounded,
                        _c2,
                        clave: true,
                        validar: (v) => v != _c1.text ? 'Las contraseñas no coinciden' : null,
                      ),
                      const SizedBox(height: 8),
                      _cargando
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(color: C.rosa),
                            )
                          : Boton('Registrarme', _registrar),
                      const SizedBox(height: 18),
                      Text(
                        'o regístrate con',
                        style: TextStyle(
                          fontSize: 12,
                          color: C.textoSuave(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Redes(onSocial: _registrarSocial),
                      const SizedBox(height: 20),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Text.rich(
                          TextSpan(
                            text: '¿Ya tienes cuenta? ',
                            style: TextStyle(fontSize: 13, color: C.texto(context)),
                            children: const [
                              TextSpan(
                                text: 'Inicia sesión',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: C.rosa,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ============================================================
/// RECUPERAR CONTRASEÑA CON ENVÍO REAL AL CORREO (SMTP EN api.php)
/// ============================================================
class _RecuperarClaveDialog extends StatefulWidget {
  final String correoInicial;
  const _RecuperarClaveDialog({required this.correoInicial});

  @override
  State<_RecuperarClaveDialog> createState() => _RecuperarClaveDialogState();
}

class _RecuperarClaveDialogState extends State<_RecuperarClaveDialog> {
  late final TextEditingController _correoCtrl;
  final _codigoCtrl = TextEditingController();
  final _nuevaClaveCtrl = TextEditingController();
  final _confirmarCtrl = TextEditingController();

  int _paso = 0; // 0 = ingresar correo, 1 = ingresar código del correo + nueva clave
  bool _enviadoPorCorreoReal = false;
  String? _codigoLocal;
  String? _error;
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    _correoCtrl = TextEditingController(text: widget.correoInicial);
  }

  @override
  void dispose() {
    _correoCtrl.dispose();
    _codigoCtrl.dispose();
    _nuevaClaveCtrl.dispose();
    _confirmarCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviarCodigo() async {
    final correo = _correoCtrl.text.trim();
    if (!correo.contains('@') || correo.length < 5) {
      setState(() => _error = 'Ingresa un correo electrónico válido');
      return;
    }

    setState(() {
      _ocupado = true;
      _error = null;
    });

    final res = await context.read<AppState>().solicitarCodigoRecuperacion(correo);
    if (!mounted) return;
    setState(() => _ocupado = false);

    if (!res.ok) {
      setState(() => _error = res.mensaje);
      return;
    }

    setState(() {
      _enviadoPorCorreoReal = res.enviadoCorreo;
      _codigoLocal = res.codigoLocal;
      _paso = 1;
    });

    if (res.enviadoCorreo) {
      mostrarNotificacionPush(
        context,
        titulo: 'Código enviado a tu correo 📩',
        mensaje: 'Revisa tu bandeja de entrada ($correo) e ingresa el código de 6 dígitos.',
        duracion: const Duration(seconds: 7),
      );
    } else if (res.codigoLocal != null) {
      final code = res.codigoLocal!;
      mostrarNotificacionPush(
        context,
        titulo: 'Código de verificación 🔐',
        mensaje: 'Código: $code (Configura Gmail SMTP en api.php para recibirlo directo en tu correo)',
        textoAccion: 'Usar código',
        onAccion: () {
          Clipboard.setData(ClipboardData(text: code));
          if (mounted) setState(() => _codigoCtrl.text = code);
        },
        duracion: const Duration(seconds: 9),
      );
    }
  }

  Future<void> _confirmarCambio() async {
    final codigoIngresado = _codigoCtrl.text.trim();
    if (codigoIngresado.length != 6) {
      setState(() => _error = 'Ingresa el código de 6 dígitos');
      return;
    }
    if (!_enviadoPorCorreoReal && _codigoLocal != null && codigoIngresado != _codigoLocal) {
      setState(() => _error = 'El código ingresado no es correcto');
      return;
    }
    if (_nuevaClaveCtrl.text.length < 6) {
      setState(() => _error = 'La nueva contraseña debe tener al menos 6 caracteres');
      return;
    }
    if (_nuevaClaveCtrl.text != _confirmarCtrl.text) {
      setState(() => _error = 'Las contraseñas no coinciden');
      return;
    }

    setState(() {
      _ocupado = true;
      _error = null;
    });

    final err = await context.read<AppState>().restablecerClave(
          _correoCtrl.text.trim(),
          codigoIngresado,
          _nuevaClaveCtrl.text,
        );
    if (!mounted) return;
    setState(() => _ocupado = false);

    if (err != null) {
      setState(() => _error = err);
      return;
    }

    Navigator.pop(context, _correoCtrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: C.tarjeta(context, 0.99),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        _paso == 0 ? 'Recuperar contraseña' : 'Verificar código 🔐',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _paso == 0
                  ? 'Ingresa tu correo registrado y te enviaremos un código de 6 dígitos a tu bandeja de entrada.'
                  : (_enviadoPorCorreoReal
                      ? 'Te enviamos un código de 6 dígitos al correo ${_correoCtrl.text.trim()}. Ingrésalo junto a tu nueva contraseña.'
                      : 'Ingresa el código de 6 dígitos de la notificación superior junto a tu nueva contraseña.'),
              style: TextStyle(fontSize: 13, color: C.textoSuave(context)),
            ),
            const SizedBox(height: 14),
            if (_paso == 0)
              TextField(
                controller: _correoCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'Correo electrónico',
                  prefixIcon: const Icon(Icons.mail_outline, color: C.rosa),
                  filled: true,
                  fillColor: C.tarjetaRosa(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              )
            else ...[
              TextField(
                controller: _codigoCtrl,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: InputDecoration(
                  hintText: 'Código de 6 dígitos',
                  counterText: '',
                  prefixIcon: const Icon(Icons.pin_outlined, color: C.rosa),
                  filled: true,
                  fillColor: C.tarjetaRosa(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nuevaClaveCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Nueva contraseña',
                  prefixIcon: const Icon(Icons.lock_outline, color: C.rosa),
                  filled: true,
                  fillColor: C.tarjetaRosa(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _confirmarCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Confirmar contraseña',
                  prefixIcon: const Icon(Icons.lock_outline, color: C.rosa),
                  filled: true,
                  fillColor: C.tarjetaRosa(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _ocupado ? null : _enviarCodigo,
                  child: const Text(
                    'Reenviar código al correo',
                    style: TextStyle(color: C.rosa, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _ocupado ? null : () => Navigator.pop(context),
          child: Text('Cancelar', style: TextStyle(color: C.textoSuave(context))),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: C.rosa),
          onPressed: _ocupado ? null : (_paso == 0 ? _enviarCodigo : _confirmarCambio),
          child: _ocupado
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text(_paso == 0 ? 'Enviar código' : 'Cambiar clave'),
        ),
      ],
    );
  }
}
