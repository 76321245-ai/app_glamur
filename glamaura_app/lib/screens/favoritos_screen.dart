import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/comunes.dart';
import 'tienda_screens.dart';

/// ============================================================
/// PANTALLA 11: MIS FAVORITOS ♡ (Con botón "Ver más productos →")
/// ============================================================
class FavoritosScreen extends StatelessWidget {
  const FavoritosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final lista = s.favoritos;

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
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${s.t('Mis Favoritos', 'My Favorites')} ',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: C.texto(context)),
              ),
              const Icon(Icons.favorite_border_rounded, color: C.rosa, size: 20),
            ],
          ),
        ),
        body: lista.isEmpty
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
                          boxShadow: [BoxShadow(color: C.rosa.withValues(alpha: 0.15), blurRadius: 16)],
                        ),
                        child: const Icon(Icons.favorite_border_rounded, size: 46, color: C.rosa),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        s.t('Aún no tienes favoritos ♡', 'No favorites yet ♡'),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.t(
                          'Toca el corazón en los productos que más te gusten para guardarlos aquí.',
                          'Tap the heart on products you love to save them here.',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: C.textoSuave(context), fontSize: 13),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: 220,
                        child: Boton(s.t('Ver más productos', 'Browse more products'), () {
                          Navigator.pop(context);
                          s.irA(1);
                        }),
                      ),
                    ],
                  ),
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.72,
                      ),
                      itemCount: lista.length,
                      itemBuilder: (_, i) {
                        final p = lista[i];
                        return GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => DetalleScreen(p)),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: C.tarjeta(context, 0.94),
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: C.rosa.withValues(alpha: 0.10),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(16),
                                        child: Container(color: C.tarjetaRosa(context), child: ImagenRed(p.imagen)),
                                      ),
                                      Positioned(
                                        top: 6,
                                        right: 6,
                                        child: GestureDetector(
                                          onTap: () {
                                            s.toggleFavorito(p.id);
                                            aviso(context, '${p.nombre} quitado de favoritos');
                                          },
                                          child: Container(
                                            width: 30,
                                            height: 30,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                              boxShadow: [
                                                BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 6),
                                              ],
                                            ),
                                            child: const Icon(
                                              Icons.favorite_rounded,
                                              color: Color(0xFFE5194C),
                                              size: 17,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  p.nombre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                    color: C.texto(context),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        soles(p.precio),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                          color: C.rosa,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () async {
                                        await s.agregar(p);
                                        if (context.mounted) aviso(context, '${p.nombre} agregado al carrito 🛒');
                                      },
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: C.tarjetaRosa(context),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Icon(Icons.add_shopping_cart_rounded, size: 16, color: C.rosa),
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
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      6,
                      20,
                      MediaQuery.of(context).padding.bottom + 14,
                    ),
                    child: Boton(s.t('Ver más productos', 'Browse more products'), () {
                      Navigator.pop(context);
                      s.irA(1);
                    }),
                  ),
                ],
              ),
      ),
    );
  }
}
