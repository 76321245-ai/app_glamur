/// ===== IMÁGENES Y RECURSOS VISUALES DE GLAMAURA =====
class Imagenes {
  static const String icon = 'assets/icon_glamaura.png';
  static const String splash = 'assets/fondo..jpg';
  static const String banner = 'assets/fondo.jpg';
  static const String avatar = 'assets/fondo.jpg';

  /// Categorías: Rostro, Ojos, Labios, Accesorios, Skincare, Sets, Perfumes, Uñas
  static const List<String> categorias = [
    'assets/cat_rostro.jpg',       // Rostro
    'assets/sombras.jpg',          // Ojos
    'assets/labios.jpg',           // Labios
    'assets/brochas.jpg',          // Accesorios
    'assets/skincer.jpg',          // Skincare
    'assets/set.jpg',              // Sets
    'assets/perfume.jpg',          // Perfumes / Fragancias
    'assets/unas.jpg',             // Uñas
  ];

  static const Map<String, String> porCategoria = {
    'Maquillaje': 'assets/labios.jpg',
    'Cuidado Facial': 'assets/cat_rostro.jpg',
    'Fragancias': 'assets/perfume.jpg',
    'Accesorios': 'assets/accesorios.jpg',
    'Skincare': 'assets/skincer.jpg',
    'Cuidado Capilar': 'assets/brochas.jpg',
    'Belleza Corporal': 'assets/labial mate.jpg',
    'Ofertas': 'assets/set.jpg',
    'Rostro': 'assets/cat_rostro.jpg',
    'Ojos': 'assets/sombras.jpg',
    'Labios': 'assets/labios.jpg',
    'Sets': 'assets/set.jpg',
    'Perfumes': 'assets/perfume.jpg',
    'Uñas': 'assets/unas.jpg',
  };

  /// Productos principales
  static const String perfume = 'assets/perfume.jpg';
  static const String labial = 'assets/labios.jpg';
  static const String labialLiquido = 'assets/labial mate.jpg';
  static const String baseFit = 'assets/base fit.jpg';
  static const String sombras = 'assets/sombras.jpg';
  static const String skincare = 'assets/skincer.jpg';
  static const String brochas = 'assets/brochas.jpg';
  static const String rostro = 'assets/cat_rostro.jpg';
  static const String setRegalo = 'assets/set.jpg';
  static const String accesorios = 'assets/accesorios.jpg';
  static const String unas = 'assets/unas.jpg';
}
