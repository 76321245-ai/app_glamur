import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../config/imagenes.dart';
import '../providers/app_state.dart';
import '../widgets/comunes.dart';
import 'auth_screens.dart';
import 'compra_screens.dart';
import 'extras_screens.dart';
import 'favoritos_screen.dart';
import 'perfil_screen.dart';
import 'productos_admin_screen.dart';

/// 8 Categorías exactas del diseño (Panel 5)
const categoriasDiseno = [
  ('Maquillaje', Imagenes.labial),
  ('Cuidado Facial', Imagenes.rostro),
  ('Fragancias', Imagenes.perfume),
  ('Accesorios', Imagenes.accesorios),
  ('Skincare', Imagenes.skincare),
  ('Cuidado Capilar', Imagenes.brochas),
  ('Belleza Corporal', Imagenes.labialLiquido),
  ('Ofertas', Imagenes.setRegalo),
];

/// ============================================================
/// SHELL ADAPTATIVO: BARRA INFERIOR EN MÓVIL / NAVIGATION RAIL EN WEB ESCRITORIO
/// ============================================================
class Shell extends StatelessWidget {
  const Shell({super.key});

  static const _paginas = <Widget>[
    HomeScreen(),
    CategoriasScreen(),
    CarritoScreen(),
    PedidosScreen(enTab: true),
    PerfilScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final esEscritorio = Responsivo.esEscritorio(context);
    final extendido = MediaQuery.sizeOf(context).width >= 1120;

    final cuerpo = AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: KeyedSubtree(
        key: ValueKey<int>(s.tab),
        child: _paginas[s.tab],
      ),
    );

    if (esEscritorio) {
      return Fondo(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: s.tab,
                extended: extendido,
                backgroundColor: C.tarjeta(context, 0.96),
                indicatorColor: C.tarjetaRosa(context),
                selectedIconTheme: const IconThemeData(color: C.rosa, size: 24),
                unselectedIconTheme: IconThemeData(color: C.textoSuave(context), size: 22),
                selectedLabelTextStyle: const TextStyle(
                  color: C.rosa,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
                unselectedLabelTextStyle: TextStyle(
                  color: C.textoSuave(context),
                  fontWeight: FontWeight.w500,
                  fontSize: 12.5,
                ),
                onDestinationSelected: s.irA,
                leading: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 14, 10, 18),
                  child: extendido
                      ? const Logo(size: 30, mostrarCorona: true)
                      : const CoronaGlam(size: 28, color: C.rosa),
                ),
                trailing: Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: IconButton(
                        tooltip: s.modoOscuro ? 'Modo Claro' : 'Modo Oscuro',
                        style: IconButton.styleFrom(
                          backgroundColor: C.tarjetaRosa(context),
                          foregroundColor: C.rosa,
                        ),
                        icon: Icon(s.modoOscuro ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                        onPressed: () => s.setModoOscuro(!s.modoOscuro),
                      ),
                    ),
                  ),
                ),
                destinations: [
                  NavigationRailDestination(
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home_rounded),
                    label: Text(s.t('Inicio', 'Home')),
                  ),
                  NavigationRailDestination(
                    icon: const Icon(Icons.grid_view_outlined),
                    selectedIcon: const Icon(Icons.grid_view_rounded),
                    label: Text(s.t('Categorías', 'Categories')),
                  ),
                  NavigationRailDestination(
                    icon: Badge(
                      isLabelVisible: s.totalItems > 0,
                      backgroundColor: C.rosa,
                      label: Text('${s.totalItems}'),
                      child: const Icon(Icons.shopping_cart_outlined),
                    ),
                    selectedIcon: Badge(
                      isLabelVisible: s.totalItems > 0,
                      backgroundColor: C.rosa,
                      label: Text('${s.totalItems}'),
                      child: const Icon(Icons.shopping_cart_rounded),
                    ),
                    label: Text(s.t('Carrito', 'Cart')),
                  ),
                  NavigationRailDestination(
                    icon: const Icon(Icons.receipt_long_outlined),
                    selectedIcon: const Icon(Icons.receipt_long_rounded),
                    label: Text(s.t('Pedidos', 'Orders')),
                  ),
                  NavigationRailDestination(
                    icon: const Icon(Icons.person_outline_rounded),
                    selectedIcon: const Icon(Icons.person_rounded),
                    label: Text(s.t('Perfil', 'Profile')),
                  ),
                ],
              ),
              VerticalDivider(width: 1, color: C.rosa.withValues(alpha: 0.14)),
              Expanded(child: cuerpo),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: cuerpo,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: C.tarjeta(context, 0.98),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          boxShadow: [
            BoxShadow(
              color: C.rosa.withValues(alpha: 0.14),
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(
                  context,
                  activo: s.tab == 0,
                  icono: Icons.home_outlined,
                  iconoActivo: Icons.home_rounded,
                  etiqueta: s.t('Inicio', 'Home'),
                  onTap: () => s.irA(0),
                ),
                _navItem(
                  context,
                  activo: s.tab == 1,
                  icono: Icons.grid_view_outlined,
                  iconoActivo: Icons.grid_view_rounded,
                  etiqueta: s.t('Categorías', 'Categories'),
                  onTap: () => s.irA(1),
                ),
                _navItem(
                  context,
                  activo: s.tab == 2,
                  icono: Icons.shopping_cart_outlined,
                  iconoActivo: Icons.shopping_cart_rounded,
                  etiqueta: s.t('Carrito', 'Cart'),
                  badge: s.totalItems,
                  onTap: () => s.irA(2),
                ),
                _navItem(
                  context,
                  activo: s.tab == 3,
                  icono: Icons.receipt_long_outlined,
                  iconoActivo: Icons.receipt_long_rounded,
                  etiqueta: s.t('Pedidos', 'Orders'),
                  onTap: () => s.irA(3),
                ),
                _navItem(
                  context,
                  activo: s.tab == 4,
                  icono: Icons.person_outline_rounded,
                  iconoActivo: Icons.person_rounded,
                  etiqueta: s.t('Perfil', 'Profile'),
                  onTap: () => s.irA(4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    BuildContext context, {
    required bool activo,
    required IconData icono,
    required IconData iconoActivo,
    required String etiqueta,
    required VoidCallback onTap,
    int badge = 0,
  }) {
    final color = activo ? C.rosa : C.textoSuave(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          decoration: BoxDecoration(
            color: activo ? C.tarjetaRosa(context) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: badge > 0,
                backgroundColor: C.rosa,
                label: Text(
                  '$badge',
                  style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800),
                ),
                child: Icon(activo ? iconoActivo : icono, color: color, size: 22),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  etiqueta,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: activo ? FontWeight.w700 : FontWeight.w500,
                    color: color,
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
/// PANTALLA 4: INICIO (Cabecera magenta curva + -50% + Ofertas Exclusivas)
/// ============================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _bannerCtrl = PageController();
  Timer? _bannerTimer;
  int _bannerIdx = 0;
  bool _mostrarBuscador = false;
  String q = '';

  @override
  void initState() {
    super.initState();
    _bannerTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_bannerCtrl.hasClients) return;
      final next = (_bannerIdx + 1) % 3;
      _bannerCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final ofertas = s.productos.where((p) => p.descuento > 0).toList();
    final listaOfertas = ofertas.isNotEmpty ? ofertas : s.productos;
    final resultados = q.trim().isEmpty
        ? s.productos
        : s.productos
            .where((p) =>
                p.nombre.toLowerCase().contains(q.toLowerCase()) ||
                p.categoria.toLowerCase().contains(q.toLowerCase()) ||
                p.marca.toLowerCase().contains(q.toLowerCase()))
            .toList();

    return Fondo(
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.transparent,
        drawer: _GlamDrawer(onSelectTab: (i) {
          Navigator.pop(context);
          s.irA(i);
        }),
        body: RefreshIndicator(
          color: C.rosa,
          onRefresh: s.recargar,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // ---- CABECERA MAGENTA OSCURA CON CORONA + GLAMAURA ----
              Container(
                padding: EdgeInsets.fromLTRB(10, MediaQuery.of(context).padding.top + 6, 10, 26),
                decoration: const BoxDecoration(
                  gradient: C.gradienteHeader,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 26),
                      onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                    ),
                    const Expanded(
                      child: Center(
                        child: Logo(size: 34, color: Colors.white, mostrarCorona: true),
                      ),
                    ),
                    Stack(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.notifications_rounded, color: Colors.white, size: 25),
                          onPressed: () => mostrarNotificaciones(context),
                        ),
                        if (s.notificacionesSinLeer > 0)
                          Positioned(
                            right: 10,
                            top: 10,
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFD54F),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              Responsivo.contenedorCentrado(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    // ---- TARJETA DE SALUDO SUPERPUESTA (Hola, Mayori ♡) ----
                    Transform.translate(
                      offset: const Offset(0, -16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: C.tarjeta(context, 0.96),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: C.rosa.withValues(alpha: 0.14),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => s.irA(4),
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: C.gradienteBoton,
                                ),
                                child: ClipOval(
                                  child: SizedBox(
                                    width: 44,
                                    height: 44,
                                    child: ImagenRed(
                                      s.avatarPersonalizado.isNotEmpty
                                          ? s.avatarPersonalizado
                                          : avatarPorIndice(s.avatarIdx),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          '${s.t('Hola,', 'Hello,')} ${s.primerNombre}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15.5,
                                            color: C.texto(context),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.favorite_border_rounded, size: 16, color: C.rosa),
                                    ],
                                  ),
                                  Text(
                                    s.t('Bienvenida de nuevo', 'Welcome back'),
                                    style: TextStyle(fontSize: 12, color: C.textoSuave(context)),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              style: IconButton.styleFrom(
                                backgroundColor: C.tarjetaRosa(context),
                                foregroundColor: C.rosa,
                              ),
                              icon: Icon(
                                _mostrarBuscador ? Icons.close_rounded : Icons.search_rounded,
                                size: 20,
                              ),
                              onPressed: () => setState(() {
                                _mostrarBuscador = !_mostrarBuscador;
                                if (!_mostrarBuscador) q = '';
                              }),
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (_mostrarBuscador) ...[
                      TextField(
                        autofocus: true,
                        onChanged: (v) => setState(() => q = v),
                        decoration: InputDecoration(
                          hintText: s.t('Buscar labial, perfume, sombras...', 'Search lipstick, perfume, shadows...'),
                          prefixIcon: const Icon(Icons.search_rounded, color: C.rosa),
                          filled: true,
                          fillColor: C.tarjeta(context, 0.96),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    if (q.trim().isNotEmpty) ...[
                      Text(
                        '${s.t('Resultados', 'Results')} (${resultados.length})',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                      const SizedBox(height: 10),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: Responsivo.columnasProductos(context),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: resultados.length,
                        itemBuilder: (_, i) => ProductoCard(resultados[i], heroPrefix: 'search'),
                      ),
                    ] else ...[
                      // ---- CARRUSEL PROMOCIONAL ANIMADO (3 BANNERS DEL NEGOCIO) ----
                      SizedBox(
                        height: 170,
                        child: PageView.builder(
                          controller: _bannerCtrl,
                          itemCount: 3,
                          onPageChanged: (i) => setState(() => _bannerIdx = i),
                          itemBuilder: (_, idx) {
                            final slides = [
                              (
                                titulo: '-50%',
                                subtitulo: 'en toda la tienda',
                                cta: 'Comprar ahora',
                                img: Imagenes.banner,
                                onTap: () => Navigator.push(context, rutaGlam(const OfertasScreen())),
                              ),
                              (
                                titulo: 'Envío gratis',
                                subtitulo: 'GlamAura Express en 24h',
                                cta: 'Ver pedidos',
                                img: Imagenes.setRegalo,
                                onTap: () => s.irA(3),
                              ),
                              (
                                titulo: 'Fragancias ♡',
                                subtitulo: 'Perfume Glamour Pink -40%',
                                cta: 'Descubrir',
                                img: Imagenes.perfume,
                                onTap: () => Navigator.push(
                                  context,
                                  rutaGlam(const CategoriaScreen('Fragancias')),
                                ),
                              ),
                            ];
                            final sl = slides[idx];
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  gradient: C.gradienteBanner,
                                  boxShadow: [
                                    BoxShadow(
                                      color: C.rosa.withValues(alpha: 0.28),
                                      blurRadius: 16,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Positioned(
                                      right: 0,
                                      top: 0,
                                      bottom: 0,
                                      width: 170,
                                      child: ImagenRed(sl.img),
                                    ),
                                    Container(
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                          colors: [
                                            Color(0xFF6B0A37),
                                            Color(0xEEB5145D),
                                            Color(0x88E74A92),
                                            Color(0x12FFFFFF),
                                          ],
                                          stops: [0.0, 0.48, 0.74, 1.0],
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(18, 14, 120, 14),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            sl.titulo,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: idx == 0 ? 34 : 24,
                                              fontWeight: FontWeight.w900,
                                              height: 1.05,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            sl.subtitulo,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.white,
                                              foregroundColor: C.rosaOscuro,
                                              elevation: 0,
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 8,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(24),
                                              ),
                                            ),
                                            onPressed: sl.onTap,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  sl.cta,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 12.5,
                                                  ),
                                                ),
                                                const SizedBox(width: 5),
                                                const Icon(Icons.arrow_forward_rounded, size: 15),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < 3; i++)
                            GestureDetector(
                              onTap: () => _bannerCtrl.animateToPage(
                                i,
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeOutCubic,
                              ),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                height: 7,
                                width: _bannerIdx == i ? 24 : 7,
                                decoration: BoxDecoration(
                                  color: _bannerIdx == i ? C.rosa : C.rosaSuave,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // ---- 4 ACCESOS RÁPIDOS (Categorías, Favoritos, Mis Pedidos, Perfil) ----
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _accesoRapido(context, Icons.grid_view_rounded, s.t('Categorías', 'Categories'), () => s.irA(1)),
                          _accesoRapido(
                            context,
                            Icons.favorite_border_rounded,
                            s.t('Favoritos', 'Favorites'),
                            () => Navigator.push(context, rutaGlam(const FavoritosScreen())),
                          ),
                          _accesoRapido(context, Icons.receipt_long_outlined, s.t('Mis Pedidos', 'My Orders'), () => s.irA(3)),
                          _accesoRapido(context, Icons.person_outline_rounded, s.t('Perfil', 'Profile'), () => s.irA(4)),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // ---- OFERTAS EXCLUSIVAS 🔥 ----
                      _tituloSeccion(
                        context,
                        s.t('Ofertas Exclusivas 🔥', 'Exclusive Deals 🔥'),
                        onVerTodas: () => Navigator.push(context, rutaGlam(const OfertasScreen())),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 224,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: listaOfertas.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (_, i) => SizedBox(
                            width: 154,
                            child: ProductoCard(listaOfertas[i], heroPrefix: 'oferta'),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // ---- CATÁLOGO COMPLETO ----
                      _tituloSeccion(
                        context,
                        s.t('Recomendados para ti ✨', 'Recommended for you ✨'),
                        onVerTodas: () => s.irA(1),
                      ),
                      const SizedBox(height: 10),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: Responsivo.columnasProductos(context),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: s.productos.length,
                        itemBuilder: (_, i) => AnimacionEntrada(
                          retrasoMs: (i * 45).clamp(0, 320),
                          child: ProductoCard(s.productos[i], heroPrefix: 'grid'),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ---- SERVICIOS Y GARANTÍAS DEL NEGOCIO GLAMAURA ----
                      AnimacionEntrada(
                        retrasoMs: 220,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.t('Servicios GlamAura ♡', 'GlamAura Services ♡'),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15.5,
                                color: C.texto(context),
                              ),
                            ),
                            const SizedBox(height: 10),
                            GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: Responsivo.esEscritorio(context) ? 4 : 2,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 2.35,
                              children: [
                                _servicioCard(
                                  context,
                                  Icons.local_shipping_outlined,
                                  'Envíos a todo el Perú',
                                  'Express 24h-72h',
                                  () => Navigator.push(context, rutaGlam(const SobreGlamAuraScreen())),
                                ),
                                _servicioCard(
                                  context,
                                  Icons.verified_user_outlined,
                                  'Pago 100% Seguro',
                                  'Tarjeta, Yape, PayPal',
                                  () => Navigator.push(context, rutaGlam(const SobreGlamAuraScreen())),
                                ),
                                _servicioCard(
                                  context,
                                  Icons.workspace_premium_outlined,
                                  'Productos Originales',
                                  'Garantía GlamAura',
                                  () => Navigator.push(context, rutaGlam(const SobreGlamAuraScreen())),
                                ),
                                _servicioCard(
                                  context,
                                  Icons.support_agent_rounded,
                                  'Soporte en Línea',
                                  'Chat y WhatsApp',
                                  () => Navigator.push(context, rutaGlam(const AyudaSoporteScreen())),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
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

  Widget _servicioCard(
    BuildContext context,
    IconData icono,
    String titulo,
    String sub,
    VoidCallback onTap,
  ) {
    return PulsoTactil(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: C.tarjeta(context, 0.92),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: C.rosa.withValues(alpha: 0.14)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: C.tarjetaRosa(context),
              child: Icon(icono, color: C.rosa, size: 19),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                      color: C.texto(context),
                    ),
                  ),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5, color: C.textoSuave(context)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _accesoRapido(BuildContext context, IconData icono, String texto, VoidCallback onTap) {
    return Expanded(
      child: PulsoTactil(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: C.tarjetaRosa(context),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.8),
                boxShadow: [
                  BoxShadow(
                    color: C.rosa.withValues(alpha: 0.14),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icono, color: C.texto(context), size: 24),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  texto,
                  maxLines: 1,
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: C.texto(context)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tituloSeccion(BuildContext context, String titulo, {required VoidCallback onVerTodas}) {
    final s = context.watch<AppState>();
    return Row(
      children: [
        Expanded(
          child: Text(
            titulo,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, color: C.texto(context)),
          ),
        ),
        GestureDetector(
          onTap: onVerTodas,
          child: Row(
            children: [
              Text(
                s.t('Ver todas', 'See all'),
                style: const TextStyle(color: C.rosa, fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
              const Icon(Icons.chevron_right_rounded, color: C.rosa, size: 18),
            ],
          ),
        ),
      ],
    );
  }
}

/// ============================================================
/// MENÚ LATERAL (DRAWER) GLAMAURA
/// ============================================================
class _GlamDrawer extends StatelessWidget {
  final ValueChanged<int> onSelectTab;
  const _GlamDrawer({required this.onSelectTab});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final nombre = (s.usuario?['nombre'] ?? 'Invitada') as String;
    final email = (s.usuario?['email'] ?? '') as String;

    Widget opcion(IconData ic, String label, VoidCallback onTap, {Color? color}) => ListTile(
          leading: Icon(ic, color: color ?? C.rosa),
          title: Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: color ?? C.texto(context)),
          ),
          onTap: onTap,
        );

    return Drawer(
      backgroundColor: C.esOscuro(context) ? const Color(0xFF1F0E18) : C.fondo1,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
              decoration: const BoxDecoration(
                gradient: C.gradienteHeader,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Logo(size: 36, color: Colors.white),
                  const SizedBox(height: 12),
                  Text(
                    nombre,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  Text(email, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  opcion(Icons.home_outlined, s.t('Inicio', 'Home'), () => onSelectTab(0)),
                  opcion(Icons.grid_view_rounded, s.t('Categorías', 'Categories'), () => onSelectTab(1)),
                  opcion(Icons.local_offer_outlined, s.t('Ofertas Exclusivas', 'Exclusive Deals'), () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const OfertasScreen()));
                  }),
                  opcion(Icons.favorite_outline_rounded, s.t('Mis Favoritos', 'My Favorites'), () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritosScreen()));
                  }),
                  opcion(Icons.receipt_long_outlined, s.t('Mis Pedidos', 'My Orders'), () => onSelectTab(3)),
                  opcion(Icons.settings_outlined, s.t('Configuración', 'Settings'), () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ConfiguracionScreen()));
                  }),
                  opcion(Icons.help_outline_rounded, s.t('Ayuda y Soporte', 'Help & Support'), () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const AyudaSoporteScreen()));
                  }),
                  const Divider(indent: 16, endIndent: 16),
                  if (s.esAdmin)
                    opcion(Icons.inventory_2_outlined, s.t('Administrar productos', 'Manage products'), () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProductosAdminScreen()),
                      );
                    }),
                  opcion(
                    Icons.logout_rounded,
                    s.t('Cerrar sesión', 'Log out'),
                    () async {
                      Navigator.pop(context);
                      await s.logout();
                      if (context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                          (_) => false,
                        );
                      }
                    },
                    color: Colors.redAccent,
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
/// TARJETA DE PRODUCTO ESTILO GLAMAURA (CON HERO Y PULSO TÁCTIL)
/// ============================================================
class ProductoCard extends StatelessWidget {
  final Producto p;
  final String heroPrefix;
  const ProductoCard(this.p, {super.key, this.heroPrefix = 'grid'});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final fav = s.esFavorito(p.id);
    final hTag = '${heroPrefix}_prod_${p.id}';

    return PulsoTactil(
      onTap: () => Navigator.push(context, rutaGlam(DetalleScreen(p, heroTag: hTag))),
      child: Container(
        decoration: BoxDecoration(
          color: C.tarjeta(context, 0.94),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: C.rosa.withValues(alpha: 0.10),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        padding: const EdgeInsets.all(9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: hTag,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(color: C.tarjetaRosa(context), child: ImagenRed(p.imagen)),
                    ),
                  ),
                  if (p.descuento > 0)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          gradient: C.gradienteBoton,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '-${p.descuento}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: GestureDetector(
                      onTap: () => s.toggleFavorito(p.id),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          transitionBuilder: (child, anim) =>
                              ScaleTransition(scale: anim, child: child),
                          child: Icon(
                            fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            key: ValueKey<bool>(fav),
                            size: 16,
                            color: fav ? const Color(0xFFE5194C) : C.gris,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              p.nombre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: C.texto(context)),
            ),
            const SizedBox(height: 2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        soles(p.precio),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          color: C.rosa,
                        ),
                      ),
                      if (p.descuento > 0)
                        Text(
                          soles(p.precioOriginal),
                          style: TextStyle(
                            fontSize: 10.5,
                            color: C.textoSuave(context),
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () async {
                    await s.agregar(p);
                    if (context.mounted) aviso(context, '${p.nombre} agregado al carrito 🛒');
                  },
                  borderRadius: BorderRadius.circular(11),
                  child: Container(
                    padding: const EdgeInsets.all(6.5),
                    decoration: BoxDecoration(
                      gradient: C.gradienteBoton,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(Icons.add_shopping_cart_rounded, size: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// ============================================================
/// PANTALLA 5: CATEGORÍAS (8 Categorías + Banner "Cuida tu belleza")
/// ============================================================
class CategoriasScreen extends StatefulWidget {
  const CategoriasScreen({super.key});

  @override
  State<CategoriasScreen> createState() => _CategoriasState();
}

class _CategoriasState extends State<CategoriasScreen> {
  String q = '';

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final buscando = q.trim().isNotEmpty;
    final productosFiltrados = buscando
        ? s.productos
            .where((p) =>
                p.nombre.toLowerCase().contains(q.toLowerCase()) ||
                p.categoria.toLowerCase().contains(q.toLowerCase()))
            .toList()
        : const <Producto>[];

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
            s.t('Categorías', 'Categories'),
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.texto(context)),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.notifications_none_rounded, color: C.texto(context)),
              onPressed: () => mostrarNotificaciones(context),
            ),
          ],
        ),
        body: Responsivo.contenedorCentrado(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 22),
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: C.rosa.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  onChanged: (v) => setState(() => q = v),
                  decoration: InputDecoration(
                    hintText: s.t('Buscar productos...', 'Search products...'),
                    hintStyle: TextStyle(color: C.textoSuave(context), fontSize: 14),
                    prefixIcon: Icon(Icons.search_rounded, color: C.textoSuave(context)),
                    filled: true,
                    fillColor: C.tarjeta(context, 0.94),
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (buscando) ...[
                Text(
                  'Productos encontrados (${productosFiltrados.length})',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 10),
                if (productosFiltrados.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('No encontramos productos con ese nombre')),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: Responsivo.columnasProductos(context),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: productosFiltrados.length,
                    itemBuilder: (_, i) => ProductoCard(productosFiltrados[i], heroPrefix: 'cat_search'),
                  ),
              ] else ...[
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: Responsivo.columnasCategorias(context),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.04,
                  ),
                  itemCount: categoriasDiseno.length,
                  itemBuilder: (_, i) {
                    final cat = categoriasDiseno[i];
                    return PulsoTactil(
                      onTap: () => Navigator.push(
                        context,
                        rutaGlam(
                          cat.$1 == 'Ofertas' ? const OfertasScreen() : CategoriaScreen(cat.$1),
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: C.tarjetaRosa(context),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.75), width: 1.4),
                          boxShadow: [
                            BoxShadow(
                              color: C.rosa.withValues(alpha: 0.10),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: ImagenRed(cat.$2),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 4, 8, 9),
                              child: Text(
                                cat.$1,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: C.texto(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // ---- BANNER INFERIOR "Cuida tu belleza en cada detalle ♡" ----
                PulsoTactil(
                  onTap: () => Navigator.push(context, rutaGlam(const OfertasScreen())),
                  child: Container(
                    height: 92,
                    decoration: BoxDecoration(
                      gradient: C.gradienteBanner,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: C.rosa.withValues(alpha: 0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          width: 128,
                          child: ImagenRed(Imagenes.splash),
                        ),
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFE3287B), Color(0xD8B5145D), Color(0x20FFFFFF)],
                              stops: [0.0, 0.58, 1.0],
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 18),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Cuida tu belleza\nen cada detalle ♡',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 16.5,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// ============================================================
/// PRODUCTOS POR CATEGORÍA / OFERTAS
/// ============================================================
class CategoriaScreen extends StatefulWidget {
  final String nombre;
  const CategoriaScreen(this.nombre, {super.key});

  @override
  State<CategoriaScreen> createState() => _CategoriaScreenState();
}

class _CategoriaScreenState extends State<CategoriaScreen> {
  int _orden = 0; // 0=Destacados, 1=Menor precio, 2=Mayor precio, 3=Descuento
  static const _ordenes = ['Destacados', 'Menor precio', 'Mayor precio', 'Ofertas'];

  @override
  Widget build(BuildContext context) {
    final base = context.watch<AppState>().productosPorCategoria(widget.nombre);
    final lista = [...base];
    switch (_orden) {
      case 1:
        lista.sort((a, b) => a.precio.compareTo(b.precio));
      case 2:
        lista.sort((a, b) => b.precio.compareTo(a.precio));
      case 3:
        lista.sort((a, b) => b.descuento.compareTo(a.descuento));
      default:
        lista.sort((a, b) => b.rating.compareTo(a.rating));
    }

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
            widget.nombre,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.texto(context)),
          ),
        ),
        body: lista.isEmpty
            ? const Center(child: Text('Aún no hay productos en esta categoría'))
            : Responsivo.contenedorCentrado(
                child: Column(
                  children: [
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _ordenes.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) => ChoiceChip(
                          label: Text(_ordenes[i]),
                          selected: _orden == i,
                          selectedColor: C.rosa,
                          backgroundColor: C.tarjeta(context, 0.9),
                          labelStyle: TextStyle(
                            color: _orden == i ? Colors.white : C.texto(context),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          onSelected: (_) => setState(() => _orden = i),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: Responsivo.columnasProductos(context),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: lista.length,
                        itemBuilder: (_, i) => ProductoCard(lista[i], heroPrefix: 'cat_${widget.nombre}'),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class OfertasScreen extends StatelessWidget {
  const OfertasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final todos = s.productos;
    final lista = todos.where((p) => p.descuento > 0).toList()
      ..sort((a, b) => b.descuento.compareTo(a.descuento));
    final mostrar = lista.isNotEmpty ? lista : todos;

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
            s.t('Ofertas Exclusivas 🔥', 'Exclusive Deals 🔥'),
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.texto(context)),
          ),
        ),
        body: Responsivo.contenedorCentrado(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: Responsivo.columnasProductos(context),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemCount: mostrar.length,
            itemBuilder: (_, i) => ProductoCard(mostrar[i], heroPrefix: 'ofertas'),
          ),
        ),
      ),
    );
  }
}

/// ============================================================
/// PANTALLA 6: DETALLE DE PRODUCTO (Perfume Glamour Pink)
/// ============================================================
class DetalleScreen extends StatefulWidget {
  final Producto p;
  final String? heroTag;
  const DetalleScreen(this.p, {super.key, this.heroTag});

  @override
  State<DetalleScreen> createState() => _DetalleState();
}

class _DetalleState extends State<DetalleScreen> {
  int n = 1;
  int _varianteIdx = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AppState>().cargarResenasProducto(widget.p.id);
    });
  }

  List<String> _variantesPara(Producto p) {
    final c = p.categoria.toLowerCase();
    if (c.contains('fraganc') || c.contains('perfum')) return const ['50 ml', '100 ml', 'Edición Deluxe'];
    if (c.contains('labio') || c.contains('maquill')) return const ['Rosa Velvet', 'Nude Silk', 'Ruby Glam'];
    return const ['Estándar', 'Edición Regalo'];
  }

  Widget _botonCircular(IconData ic, Color c, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: C.rosa.withValues(alpha: 0.15), blurRadius: 10, offset: const Offset(0, 3)),
            ],
          ),
          child: Icon(ic, color: c, size: 22),
        ),
      );

  Future<void> _escribirOpinion(Producto p) async {
    final res = await showDialog<(double, String)>(
      context: context,
      builder: (_) => const _OpinionDialog(),
    );
    if (res == null || !mounted) return;
    final err = await context.read<AppState>().agregarResena(p.id, res.$1, res.$2);
    if (mounted) {
      aviso(context, err ?? '¡Gracias por tu opinión! 💖');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final p = s.productos.where((x) => x.id == widget.p.id).firstOrNull ?? widget.p;
    final fav = s.esFavorito(p.id);
    final resenas = s.resenasDe(p.id);
    final hTag = widget.heroTag ?? 'grid_prod_${p.id}';
    final esEscritorio = Responsivo.esEscritorio(context);

    final imagenHero = Stack(
      fit: StackFit.expand,
      children: [
        Hero(
          tag: hTag,
          child: Container(color: C.tarjetaRosa(context), child: ImagenRed(p.imagen)),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 10,
          left: 16,
          child: _botonCircular(Icons.arrow_back_rounded, C.negro, () => Navigator.pop(context)),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 10,
          right: 16,
          child: Row(
            children: [
              _botonCircular(
                Icons.share_outlined,
                C.negro,
                () {
                  final txt =
                      '✨ Mira "${p.nombre}" en GlamAura a solo ${soles(p.precio)}'
                      '${p.descuento > 0 ? ' (-${p.descuento}% OFF)' : ''} 💖';
                  Clipboard.setData(ClipboardData(text: txt));
                  aviso(context, 'Enlace del producto copiado para compartir 💌');
                },
              ),
              const SizedBox(width: 8),
              _botonCircular(
                fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                C.rosa,
                () {
                  s.toggleFavorito(p.id);
                  aviso(context, fav ? 'Quitado de favoritos' : 'Guardado en favoritos ♡');
                },
              ),
            ],
          ),
        ),
        if (p.descuento > 0)
          Positioned(
            right: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                gradient: C.gradienteBoton,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: C.rosa.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                '-${p.descuento}%',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ),
          ),
      ],
    );

    final panelInfo = ListView(
      padding: EdgeInsets.fromLTRB(esEscritorio ? 28 : 20, 22, esEscritorio ? 28 : 20, 26),
      children: [
        Text(
          p.nombre,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: C.texto(context)),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Icon(Icons.star_rounded, color: Color(0xFFFFA726), size: 20),
            const SizedBox(width: 4),
            Text(
              '${p.rating}',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: C.rosa),
            ),
            Text(
              ' (${p.resenas} reseñas) • ${p.marca}',
              style: TextStyle(fontSize: 12.5, color: C.textoSuave(context)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              soles(p.precio),
              style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: C.rosa),
            ),
            if (p.descuento > 0) ...[
              const SizedBox(width: 10),
              Text(
                soles(p.precioOriginal),
                style: TextStyle(
                  fontSize: 15,
                  color: C.textoSuave(context),
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Text(
          p.descripcion.isEmpty
              ? 'Producto original GlamAura seleccionado para resaltar tu belleza natural.'
              : p.descripcion,
          style: TextStyle(fontSize: 13.5, color: C.texto(context), height: 1.45),
        ),
        const SizedBox(height: 14),
        Text(
          s.t('Presentación / Tono', 'Size / Shade'),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < _variantesPara(p).length; i++)
              ChoiceChip(
                label: Text(_variantesPara(p)[i]),
                selected: _varianteIdx == i,
                selectedColor: C.rosa,
                backgroundColor: C.tarjetaRosa(context),
                labelStyle: TextStyle(
                  color: _varianteIdx == i ? Colors.white : C.texto(context),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                onSelected: (_) => setState(() => _varianteIdx = i),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Container(
              height: 50,
              decoration: BoxDecoration(
                color: C.tarjetaRosa(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_rounded, size: 19),
                    onPressed: () => setState(() => n = n > 1 ? n - 1 : 1),
                  ),
                  Text('$n', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  IconButton(
                    icon: const Icon(Icons.add_rounded, size: 19),
                    onPressed: () => setState(() => n++),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Boton(
                s.t('Agregar al carrito', 'Add to cart'),
                () async {
                  final variante = _variantesPara(p)[_varianteIdx];
                  await s.agregar(p, n, variante);
                  if (context.mounted) {
                    aviso(context, '${p.nombre} ($variante) ${s.t('agregado al carrito', 'added to cart')} 🛒');
                    Navigator.pop(context);
                  }
                },
                icono: Icons.shopping_cart_outlined,
                alto: 50,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            color: C.tarjetaRosa(context).withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ExpansionTile(
                  shape: const Border(),
                  leading: Icon(Icons.description_outlined, color: C.texto(context), size: 21),
                  title: Text(s.t('Descripción', 'Description'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  children: [
                    Text(
                      '${p.descripcion}\n\nFórmula dermatológicamente probada, libre de crueldad animal y sellada de fábrica GlamAura.',
                      style: TextStyle(fontSize: 13, color: C.textoSuave(context), height: 1.4),
                    ),
                  ],
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ExpansionTile(
                  shape: const Border(),
                  leading: Icon(Icons.fact_check_outlined, color: C.texto(context), size: 21),
                  title: Text(s.t('Especificaciones', 'Specifications'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  children: [
                    _spec(context, s.t('Marca', 'Brand'), p.marca),
                    _spec(context, s.t('Categoría', 'Category'), p.categoria),
                    _spec(context, s.t('Calidad', 'Quality'), '100% Original • Cruelty-Free'),
                    _spec(context, s.t('Envío', 'Shipping'), 'GlamAura Express a todo el Perú'),
                  ],
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ExpansionTile(
                  shape: const Border(),
                  leading: Icon(Icons.chat_bubble_outline_rounded, color: C.texto(context), size: 21),
                  title: Text('${s.t('Opiniones', 'Reviews')} (${p.resenas})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  children: [
                    if (resenas.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          s.t(
                            'Aún no hay opiniones. ¡Sé la primera en opinar!',
                            'No reviews yet. Be the first to review!',
                          ),
                          style: TextStyle(fontSize: 12.5, color: C.textoSuave(context)),
                        ),
                      ),
                    for (final r in resenas)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: C.tarjeta(context),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(r.autor, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                                const Spacer(),
                                const Icon(Icons.star_rounded, color: Colors.amber, size: 15),
                                Text(' ${r.rating}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(r.comentario, style: TextStyle(fontSize: 12.5, color: C.textoSuave(context))),
                          ],
                        ),
                      ),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: C.rosa,
                          side: const BorderSide(color: C.rosa),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () => _escribirOpinion(p),
                        icon: const Icon(Icons.rate_review_outlined, size: 18),
                        label: Text(s.t('Escribir una opinión', 'Write a review')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );

    if (esEscritorio) {
      return Fondo(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Responsivo.contenedorCentrado(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: SizedBox(height: double.infinity, child: imagenHero),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: C.tarjeta(context, 0.96),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: panelInfo,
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

    return Scaffold(
      backgroundColor: C.esOscuro(context) ? const Color(0xFF1A0D14) : const Color(0xFFFFF5F9),
      body: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.40,
            width: double.infinity,
            child: imagenHero,
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: C.tarjeta(context, 0.99),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: panelInfo,
            ),
          ),
        ],
      ),
    );
  }

  Widget _spec(BuildContext context, String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: TextStyle(color: C.textoSuave(context), fontSize: 13)),
            Text(v, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      );
}

class _OpinionDialog extends StatefulWidget {
  const _OpinionDialog();

  @override
  State<_OpinionDialog> createState() => _OpinionDialogState();
}

class _OpinionDialogState extends State<_OpinionDialog> {
  double _rating = 5;
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: C.tarjeta(context, 0.98),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('Escribir opinión', style: TextStyle(fontWeight: FontWeight.w800)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  icon: Icon(
                    i <= _rating ? Icons.star_rounded : Icons.star_border_rounded,
                    color: Colors.amber.shade700,
                    size: 30,
                  ),
                  onPressed: () => setState(() => _rating = i.toDouble()),
                ),
            ],
          ),
          TextField(
            controller: _ctrl,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Cuéntanos qué te pareció este producto...',
              filled: true,
              fillColor: C.tarjetaRosa(context),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancelar', style: TextStyle(color: C.textoSuave(context))),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: C.rosa),
          onPressed: () {
            final texto = _ctrl.text.trim();
            if (texto.isEmpty) return;
            Navigator.pop(context, (_rating, texto));
          },
          child: const Text('Publicar'),
        ),
      ],
    );
  }
}

String avatarPorIndice(int idx) {
  const opciones = [
    Imagenes.avatar,
    Imagenes.splash,
    Imagenes.labial,
    Imagenes.icon,
  ];
  return opciones[idx % opciones.length];
}
