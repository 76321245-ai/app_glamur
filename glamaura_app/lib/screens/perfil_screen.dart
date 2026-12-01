import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/comunes.dart';
import 'auth_screens.dart';
import 'extras_screens.dart';
import 'favoritos_screen.dart';
import 'metodos_pago_screens.dart';
import 'productos_admin_screen.dart';
import 'tienda_screens.dart';

/// ============================================================
/// PANTALLA 12/13: MI PERFIL (Foto real Cámara/Galería + Editar Perfil + MySQL)
/// ============================================================
class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  Future<void> _tomarFoto(BuildContext context, AppState s, ImageSource fuente) async {
    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(source: fuente, maxWidth: 640, imageQuality: 80);
      if (xfile == null || !context.mounted) return;
      final bytes = await xfile.readAsBytes();
      final url = await s.subirImagen(bytes, xfile.path);
      final nombre = (s.usuario?['nombre'] ?? 'Mayori Iveth Bartolo Huaman') as String;
      await s.actualizarPerfil(nombre: nombre, telefono: s.telefonoUsuario, avatar: url);
      if (context.mounted) aviso(context, 'Foto de perfil actualizada 📸');
    } catch (_) {
      if (context.mounted) aviso(context, 'No se pudo abrir la galería/cámara');
    }
  }

  void _cambiarAvatar(BuildContext context, AppState s) {
    showModalBottomSheet(
      context: context,
      backgroundColor: C.tarjeta(context, 0.98),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: C.rosaSuave, borderRadius: BorderRadius.circular(10)),
            ),
            const SizedBox(height: 14),
            const Text('Foto de perfil ♡', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: C.rosa,
                      side: const BorderSide(color: C.rosa),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _tomarFoto(context, s, ImageSource.gallery);
                    },
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Galería'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: C.rosa,
                      side: const BorderSide(color: C.rosa),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _tomarFoto(context, s, ImageSource.camera);
                    },
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Cámara'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('O elige un estilo rápido:', style: TextStyle(fontSize: 12, color: C.textoSuave(ctx))),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < 4; i++)
                  GestureDetector(
                    onTap: () async {
                      final nombre = (s.usuario?['nombre'] ?? 'Mayori') as String;
                      await s.setAvatar(i);
                      await s.actualizarPerfil(nombre: nombre, telefono: s.telefonoUsuario, avatar: '');
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) aviso(context, 'Foto de perfil actualizada ✨');
                    },
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: s.avatarPersonalizado.isEmpty && s.avatarIdx == i
                              ? C.rosa
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: ClipOval(
                        child: SizedBox(width: 58, height: 58, child: ImagenRed(avatarPorIndice(i))),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editarPerfil(BuildContext context, AppState s) async {
    final res = await showDialog<({String nombre, String telefono})>(
      context: context,
      builder: (_) => _EditarPerfilDialog(
        nombreInicial: (s.usuario?['nombre'] ?? '') as String,
        telefonoInicial: s.telefonoUsuario,
      ),
    );
    if (res == null || !context.mounted) return;
    final err = await s.actualizarPerfil(nombre: res.nombre, telefono: res.telefono);
    if (context.mounted) {
      aviso(context, err ?? 'Perfil guardado correctamente ✨');
    }
  }

  Future<void> _confirmarCerrarSesion(BuildContext context, AppState s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.tarjeta(ctx, 0.98),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Cerrar sesión', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('¿Segura que deseas cerrar tu sesión en GlamAura?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancelar', style: TextStyle(color: C.textoSuave(ctx))),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.rosa),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sí, salir'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await s.logout();
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final nombre = (s.usuario?['nombre'] ?? 'Mayori Iveth Bartolo Huaman') as String;
    final email = (s.usuario?['email'] ?? 'mayori.bartolo@iestp.edu.pe') as String;
    final foto = s.avatarPersonalizado.isNotEmpty
        ? s.avatarPersonalizado
        : avatarPorIndice(s.avatarIdx);

    Widget statCard(String valor, String etiqueta, {VoidCallback? onTap}) => Expanded(
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
              decoration: BoxDecoration(
                color: C.tarjetaRosa(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.3),
              ),
              child: Column(
                children: [
                  Text(
                    valor,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: C.texto(context)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    etiqueta,
                    style: TextStyle(fontSize: 11.5, color: C.textoSuave(context), fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        );

    Widget item(IconData icono, String titulo, VoidCallback accion, {Color? color}) => ListTile(
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          leading: Icon(icono, color: color ?? C.texto(context), size: 22),
          title: Text(
            titulo,
            style: TextStyle(fontSize: 14, color: color ?? C.texto(context), fontWeight: FontWeight.w600),
          ),
          trailing: Icon(Icons.chevron_right_rounded, color: C.textoSuave(context)),
          onTap: accion,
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
            onPressed: () => s.irA(0),
          ),
          title: Text(
            s.t('Mi Perfil', 'My Profile'),
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.texto(context)),
          ),
          actions: [
            IconButton(
              tooltip: 'Editar perfil',
              icon: Icon(Icons.edit_outlined, color: C.texto(context)),
              onPressed: () => _editarPerfil(context, s),
            ),
            IconButton(
              tooltip: 'Configuración',
              icon: Icon(Icons.settings_rounded, color: C.texto(context)),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ConfiguracionScreen()),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
          children: [
            Column(
              children: [
                GestureDetector(
                  onTap: () => _cambiarAvatar(context, s),
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: C.gradienteBoton,
                          boxShadow: [
                            BoxShadow(
                              color: C.rosa.withValues(alpha: 0.28),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: SizedBox(width: 92, height: 92, child: ImagenRed(foto)),
                        ),
                      ),
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: C.rosaSuave),
                          ),
                          child: const Icon(Icons.camera_alt_rounded, size: 15, color: C.negro),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  nombre,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16.5, color: C.texto(context)),
                ),
                const SizedBox(height: 2),
                Text(
                  s.telefonoUsuario.isEmpty ? email : '$email • ${s.telefonoUsuario}',
                  style: TextStyle(fontSize: 12.5, color: C.textoSuave(context)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                statCard('${s.pedidos.length}', s.t('Pedidos', 'Orders'), onTap: () => s.irA(3)),
                const SizedBox(width: 10),
                statCard(
                  '${s.favoritos.length}',
                  s.t('Favoritos', 'Favorites'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FavoritosScreen()),
                  ),
                ),
                const SizedBox(width: 10),
                statCard(soles(s.totalGastado), s.t('Gastado', 'Spent'), onTap: () => s.irA(3)),
              ],
            ),
            const SizedBox(height: 16),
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
                    item(Icons.shopping_bag_outlined, s.t('Mis Pedidos', 'My Orders'), () => s.irA(3)),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    item(
                      Icons.favorite_border_rounded,
                      s.t('Mis Favoritos', 'My Favorites'),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const FavoritosScreen()),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    item(
                      Icons.location_on_outlined,
                      s.t('Mis Direcciones', 'My Addresses'),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const DireccionesScreen()),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    item(
                      Icons.credit_card_rounded,
                      s.t('Métodos de Pago', 'Payment Methods'),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => MetodosPagoScreen(total: s.totalConDescuento)),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    item(
                      Icons.settings_outlined,
                      s.t('Configuración', 'Settings'),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ConfiguracionScreen()),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    item(
                      Icons.help_outline_rounded,
                      s.t('Ayuda y Soporte', 'Help & Support'),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AyudaSoporteScreen()),
                      ),
                    ),
                    if (s.esAdmin) ...[
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      item(
                        Icons.inventory_2_outlined,
                        s.t('Administrar Productos', 'Manage Products'),
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ProductosAdminScreen()),
                        ),
                        color: C.rosa,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Boton(
              s.t('Cerrar sesión', 'Log out'),
              () => _confirmarCerrarSesion(context, s),
              icono: Icons.logout_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

class _EditarPerfilDialog extends StatefulWidget {
  final String nombreInicial;
  final String telefonoInicial;
  const _EditarPerfilDialog({required this.nombreInicial, required this.telefonoInicial});

  @override
  State<_EditarPerfilDialog> createState() => _EditarPerfilDialogState();
}

class _EditarPerfilDialogState extends State<_EditarPerfilDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _tel;

  @override
  void initState() {
    super.initState();
    _nombre = TextEditingController(text: widget.nombreInicial);
    _tel = TextEditingController(text: widget.telefonoInicial);
  }

  @override
  void dispose() {
    _nombre.dispose();
    _tel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: C.tarjeta(context, 0.99),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('Editar perfil', style: TextStyle(fontWeight: FontWeight.w800)),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Campo(
              'Nombre completo',
              Icons.person_outline_rounded,
              _nombre,
              validar: (v) => (v == null || v.trim().length < 3) ? 'Ingresa tu nombre' : null,
            ),
            Campo(
              'Teléfono / WhatsApp',
              Icons.phone_outlined,
              _tel,
              tipo: TextInputType.phone,
            ),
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
            if (!(_formKey.currentState?.validate() ?? false)) return;
            Navigator.pop(context, (nombre: _nombre.text.trim(), telefono: _tel.text.trim()));
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
