import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../config/imagenes.dart';
import '../providers/app_state.dart';
import '../widgets/comunes.dart';

class ProductosAdminScreen extends StatefulWidget {
  const ProductosAdminScreen({super.key});

  @override
  State<ProductosAdminScreen> createState() => _ProductosAdminScreenState();
}

class _ProductosAdminScreenState extends State<ProductosAdminScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  bool _ocupado = false;
  String _busqueda = '';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this)
      ..addListener(() {
        if (mounted) setState(() {});
      });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AppState>().cargarTodosPedidos();
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _refrescarTodo() async {
    final s = context.read<AppState>();
    setState(() => _ocupado = true);
    await s.recargar();
    await s.cargarTodosPedidos();
    if (mounted) setState(() => _ocupado = false);
  }

  Future<void> _formulario({Producto? producto}) async {
    if (_ocupado) return;

    final data = await showDialog<_ProductoFormData>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ProductoFormDialog(producto: producto),
    );

    if (data == null || !mounted) return;

    await _guardar(producto: producto, data: data);
  }

  Future<void> _guardar({
    required Producto? producto,
    required _ProductoFormData data,
  }) async {
    setState(() => _ocupado = true);
    final s = context.read<AppState>();

    final error = producto == null
        ? await s.crearProducto(
            nombre: data.nombre,
            marca: data.marca,
            categoria: data.categoria,
            descripcion: data.descripcion,
            imagen: data.imagen,
            precio: data.precio,
            rating: data.rating,
            descuento: data.descuento,
            destacado: data.destacado ? 1 : 0,
          )
        : await s.actualizarProducto(
            id: producto.id,
            nombre: data.nombre,
            marca: data.marca,
            categoria: data.categoria,
            descripcion: data.descripcion,
            imagen: data.imagen,
            precio: data.precio,
            rating: data.rating,
            descuento: data.descuento,
            destacado: data.destacado ? 1 : 0,
          );

    if (!mounted) return;
    setState(() => _ocupado = false);

    aviso(
      context,
      error ??
          (producto == null
              ? 'Producto registrado correctamente ✨'
              : 'Producto actualizado correctamente ✨'),
    );
  }

  Future<void> _eliminar(Producto p) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.fondo1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Eliminar producto', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text('¿Deseas eliminar "${p.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar', style: TextStyle(color: C.gris)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;
    setState(() => _ocupado = true);
    final error = await context.read<AppState>().eliminarProducto(p.id);
    if (!mounted) return;
    setState(() => _ocupado = false);
    aviso(context, error ?? 'Producto eliminado correctamente');
  }

  (Color bg, Color fg) _coloresEstado(String e) => switch (e) {
        'Entregado' => (const Color(0xFFD9F7E4), const Color(0xFF1B7A43)),
        'En camino' || 'Enviado' => (const Color(0xFFFFF0C2), const Color(0xFFB57600)),
        'Cancelado' => (const Color(0xFFFFDCE0), const Color(0xFFC62828)),
        _ => (C.rosaPill, C.rosaOscuro),
      };

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final todos = s.productos;
    final productos = _busqueda.isEmpty
        ? todos
        : todos
            .where((p) =>
                p.nombre.toLowerCase().contains(_busqueda.toLowerCase()) ||
                p.categoria.toLowerCase().contains(_busqueda.toLowerCase()))
            .toList();

    final pedidos = s.pedidosAdmin;
    final activos = pedidos
        .where((p) => p.estado == 'En proceso' || p.estado == 'Enviado' || p.estado == 'En camino')
        .length;
    final ingresos = pedidos
        .where((p) => p.estado != 'Cancelado')
        .fold(0.0, (acc, p) => acc + p.total);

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
            s.t('Panel de Administración', 'Admin Panel'),
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.texto(context)),
          ),
          actions: [
            IconButton(
              tooltip: s.t('Actualizar lista', 'Refresh list'),
              onPressed: _ocupado ? null : _refrescarTodo,
              icon: Icon(Icons.refresh_rounded, color: C.texto(context)),
            ),
          ],
          bottom: TabBar(
            controller: _tabCtrl,
            labelColor: C.rosa,
            unselectedLabelColor: C.textoSuave(context),
            indicatorColor: C.rosa,
            indicatorWeight: 3,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            tabs: [
              Tab(icon: const Icon(Icons.inventory_2_outlined, size: 20), text: s.t('Productos', 'Products')),
              Tab(icon: const Icon(Icons.local_shipping_outlined, size: 20), text: s.t('Pedidos', 'Orders')),
            ],
          ),
        ),
        floatingActionButton: _tabCtrl.index == 0
            ? FloatingActionButton.extended(
                backgroundColor: C.rosa,
                foregroundColor: Colors.white,
                onPressed: _ocupado ? null : () => _formulario(),
                icon: const Icon(Icons.add_rounded),
                label: Text(s.t('Nuevo producto', 'New product'), style: const TextStyle(fontWeight: FontWeight.w700)),
              )
            : null,
        body: TabBarView(
          controller: _tabCtrl,
          children: [
              // ---- TAB 1: PRODUCTOS ----
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: TextField(
                      onChanged: (v) => setState(() => _busqueda = v),
                      decoration: InputDecoration(
                        hintText: s.t('Filtrar productos...', 'Filter products...'),
                        prefixIcon: Icon(Icons.search_rounded, color: C.textoSuave(context)),
                        filled: true,
                        fillColor: C.tarjeta(context, 0.92),
                        contentPadding: const EdgeInsets.symmetric(vertical: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _ocupado
                        ? const Center(child: CircularProgressIndicator(color: C.rosa))
                        : productos.isEmpty
                            ? const Center(child: Text('No hay productos registrados'))
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                                itemCount: productos.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 10),
                                itemBuilder: (_, i) {
                                  final p = productos[i];
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: C.tarjeta(context, 0.92),
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: C.rosa.withValues(alpha: 0.08),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Material(
                                      type: MaterialType.transparency,
                                      borderRadius: BorderRadius.circular(20),
                                      clipBehavior: Clip.antiAlias,
                                      child: ListTile(
                                        contentPadding: const EdgeInsets.all(10),
                                        leading: ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: SizedBox(
                                            width: 60,
                                            height: 60,
                                            child: ImagenRed(p.imagen),
                                          ),
                                        ),
                                        title: Text(
                                          p.nombre,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14.5,
                                            color: C.texto(context),
                                          ),
                                        ),
                                        subtitle: Text(
                                          '${p.categoria} • ${soles(p.precio)}'
                                          '${p.descuento > 0 ? ' (-${p.descuento}%)' : ''}',
                                          style: TextStyle(fontSize: 12.5, color: C.textoSuave(context)),
                                        ),
                                        trailing: PopupMenuButton<String>(
                                          onSelected: (v) {
                                            if (v == 'editar') _formulario(producto: p);
                                            if (v == 'eliminar') _eliminar(p);
                                          },
                                          itemBuilder: (_) => const [
                                            PopupMenuItem(
                                              value: 'editar',
                                              child: Row(
                                                children: [
                                                  Icon(Icons.edit_outlined, size: 19),
                                                  SizedBox(width: 8),
                                                  Text('Editar'),
                                                ],
                                              ),
                                            ),
                                            PopupMenuItem(
                                              value: 'eliminar',
                                              child: Row(
                                                children: [
                                                  Icon(Icons.delete_outline, color: Colors.red, size: 19),
                                                  SizedBox(width: 8),
                                                  Text('Eliminar'),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),

              // ---- TAB 2: PEDIDOS ----
              Column(
                children: [
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: C.gradienteBanner,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: C.rosa.withValues(alpha: 0.22),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(child: _resumenStat(s.t('Pedidos', 'Orders'), '${pedidos.length}')),
                        Container(width: 1, height: 32, color: Colors.white30),
                        Expanded(child: _resumenStat(s.t('Activos', 'Active'), '$activos')),
                        Container(width: 1, height: 32, color: Colors.white30),
                        Expanded(child: _resumenStat(s.t('Ingresos', 'Revenue'), soles(ingresos))),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _ocupado
                        ? const Center(child: CircularProgressIndicator(color: C.rosa))
                        : pedidos.isEmpty
                            ? Center(
                                child: Text(
                                  'Aún no hay pedidos registrados',
                                  style: TextStyle(color: C.textoSuave(context), fontSize: 14),
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                                itemCount: pedidos.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 12),
                                itemBuilder: (_, i) {
                                  final p = pedidos[i];
                                  final col = _coloresEstado(p.estado);
                                  const estados = [
                                    'En proceso',
                                    'Enviado',
                                    'En camino',
                                    'Entregado',
                                    'Cancelado',
                                  ];
                                  return Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: C.tarjeta(context, 0.94),
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: C.rosa.withValues(alpha: 0.08),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '#${p.id} • ${p.cliente}',
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.w800,
                                                      fontSize: 15,
                                                      color: C.texto(context),
                                                    ),
                                                  ),
                                                  Text(
                                                    '${p.fecha} • ${p.metodoPago}',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: C.textoSuave(context),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: col.$1,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                p.estado,
                                                style: TextStyle(
                                                  color: col.$2,
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Entrega: ${p.direccion}',
                                          style: TextStyle(fontSize: 12.5, color: C.textoSuave(context)),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Total: ${soles(p.total)}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14.5,
                                            color: C.rosa,
                                          ),
                                        ),
                                        const Divider(height: 16),
                                        Text(
                                          'Cambiar estado en vivo:',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: C.textoSuave(context),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: [
                                            for (final est in estados)
                                              ChoiceChip(
                                                label: Text(
                                                  est,
                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: p.estado == est ? Colors.white : C.texto(context),
                                                  ),
                                                ),
                                                selected: p.estado == est,
                                                selectedColor: est == 'Cancelado' ? Colors.redAccent : C.rosa,
                                                backgroundColor: C.tarjetaRosa(context),
                                                side: BorderSide.none,
                                                onSelected: p.estado == est
                                                    ? null
                                                    : (_) async {
                                                        final err = await s.cambiarEstadoPedido(p.id, est);
                                                        if (context.mounted) {
                                                          aviso(
                                                            context,
                                                            err ?? 'Pedido #${p.id} actualizado a $est ✨',
                                                          );
                                                        }
                                                      },
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
            ],
          ),
      ),
    );
  }

  Widget _resumenStat(String label, String val) => Column(
        children: [
          Text(
            val,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        ],
      );
}

class _ProductoFormData {
  final String nombre;
  final String marca;
  final String categoria;
  final String descripcion;
  final String imagen;
  final double precio;
  final double rating;
  final int descuento;
  final bool destacado;

  const _ProductoFormData({
    required this.nombre,
    required this.marca,
    required this.categoria,
    required this.descripcion,
    required this.imagen,
    required this.precio,
    required this.rating,
    required this.descuento,
    required this.destacado,
  });
}

/// Diálogo con ciclo de vida propio para que los TextEditingController
/// nunca se liberen antes de que termine la animación de cierre.
class _ProductoFormDialog extends StatefulWidget {
  final Producto? producto;
  const _ProductoFormDialog({this.producto});

  @override
  State<_ProductoFormDialog> createState() => _ProductoFormDialogState();
}

class _ProductoFormDialogState extends State<_ProductoFormDialog> {
  static const _categorias = [
    'Maquillaje',
    'Cuidado Facial',
    'Fragancias',
    'Accesorios',
    'Skincare',
    'Cuidado Capilar',
    'Belleza Corporal',
    'Ofertas',
    'Rostro',
    'Ojos',
    'Labios',
    'Sets',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _marca;
  late final TextEditingController _descripcion;
  late final TextEditingController _imagen;
  late final TextEditingController _precio;
  late final TextEditingController _rating;
  late final TextEditingController _descuento;

  late String _categoria;
  late bool _destacado;
  bool _subiendoFoto = false;

  Future<void> _elegirFotoProducto(ImageSource fuente) async {
    try {
      final state = context.read<AppState>();
      final picker = ImagePicker();
      final file = await picker.pickImage(source: fuente, maxWidth: 900, imageQuality: 82);
      if (file == null || !mounted) return;
      setState(() => _subiendoFoto = true);
      final bytes = await file.readAsBytes();
      final url = await state.subirImagen(bytes, file.path);
      if (!mounted) return;
      setState(() {
        _imagen.text = url;
        _subiendoFoto = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _subiendoFoto = false);
        aviso(context, 'No se pudo cargar la foto');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    final p = widget.producto;
    _nombre = TextEditingController(text: p?.nombre ?? '');
    _marca = TextEditingController(text: p?.marca ?? 'GlamAura');
    _descripcion = TextEditingController(text: p?.descripcion ?? '');
    _imagen = TextEditingController(text: p?.imagen ?? '');
    _precio = TextEditingController(text: p != null ? p.precio.toString() : '');
    _rating = TextEditingController(text: p != null ? p.rating.toString() : '4.8');
    _descuento = TextEditingController(text: p != null ? p.descuento.toString() : '0');
    _categoria = _categorias.contains(p?.categoria) ? p!.categoria : 'Rostro';
    _destacado = p?.destacado ?? true;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _marca.dispose();
    _descripcion.dispose();
    _imagen.dispose();
    _precio.dispose();
    _rating.dispose();
    _descuento.dispose();
    super.dispose();
  }

  InputDecoration _decoracion(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: C.rosa),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      );

  Widget _campo(
    TextEditingController c,
    String label,
    IconData icon, {
    int maxLines = 1,
    TextInputType tipo = TextInputType.text,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        maxLines: maxLines,
        keyboardType: tipo,
        decoration: _decoracion(label, icon),
        validator: (v) {
          if (required && (v == null || v.trim().isEmpty)) {
            return 'Completa este campo';
          }
          return null;
        },
      ),
    );
  }

  void _enviar() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final precio = double.tryParse(_precio.text.trim().replaceAll(',', '.'));
    final rating = double.tryParse(_rating.text.trim().replaceAll(',', '.')) ?? 4.8;
    final descuento = int.tryParse(_descuento.text.trim()) ?? 0;

    if (precio == null || precio <= 0 || rating < 0 || rating > 5 || descuento < 0 || descuento > 100) {
      aviso(context, 'Revisa el precio, calificación (0-5) y descuento (0-100)');
      return;
    }

    final imgTexto = _imagen.text.trim();
    final imgFinal = imgTexto.isEmpty
        ? (Imagenes.porCategoria[_categoria] ?? Imagenes.labial)
        : imgTexto;

    Navigator.pop(
      context,
      _ProductoFormData(
        nombre: _nombre.text.trim(),
        marca: _marca.text.trim(),
        categoria: _categoria,
        descripcion: _descripcion.text.trim(),
        imagen: imgFinal,
        precio: precio,
        rating: rating,
        descuento: descuento,
        destacado: _destacado,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esNuevo = widget.producto == null;
    return AlertDialog(
      backgroundColor: C.fondo1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        esNuevo ? 'Nuevo producto' : 'Editar producto',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _campo(_nombre, 'Nombre del producto', Icons.shopping_bag_outlined),
                _campo(_marca, 'Marca', Icons.sell_outlined),
                DropdownButtonFormField<String>(
                  initialValue: _categoria,
                  decoration: _decoracion('Categoría', Icons.category_outlined),
                  items: _categorias
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _categoria = v ?? _categoria),
                ),
                const SizedBox(height: 12),
                _campo(_descripcion, 'Descripción', Icons.description_outlined, maxLines: 3),
                _campo(
                  _imagen,
                  'URL o ruta de imagen (opcional)',
                  Icons.image_outlined,
                  required: false,
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: C.rosa,
                            side: const BorderSide(color: C.rosa),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _subiendoFoto ? null : () => _elegirFotoProducto(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_outlined, size: 17),
                          label: Text(_subiendoFoto ? 'Subiendo...' : 'Galería'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: C.rosa,
                            side: const BorderSide(color: C.rosa),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _subiendoFoto ? null : () => _elegirFotoProducto(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_outlined, size: 17),
                          label: const Text('Cámara'),
                        ),
                      ),
                    ],
                  ),
                ),
                _campo(
                  _precio,
                  'Precio (S/)',
                  Icons.payments_outlined,
                  tipo: const TextInputType.numberWithOptions(decimal: true),
                ),
                _campo(
                  _rating,
                  'Calificación (0 a 5)',
                  Icons.star_outline,
                  tipo: const TextInputType.numberWithOptions(decimal: true),
                ),
                _campo(
                  _descuento,
                  'Descuento (%)',
                  Icons.discount_outlined,
                  tipo: TextInputType.number,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: Colors.white,
                  activeTrackColor: C.rosa,
                  title: const Text('Producto destacado', style: TextStyle(fontWeight: FontWeight.w600)),
                  value: _destacado,
                  onChanged: (v) => setState(() => _destacado = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar', style: TextStyle(color: C.gris)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: C.rosa),
          onPressed: _enviar,
          child: Text(esNuevo ? 'Guardar' : 'Actualizar'),
        ),
      ],
    );
  }
}
