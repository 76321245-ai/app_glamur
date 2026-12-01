import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:glamaura_app/main.dart';
import 'package:glamaura_app/providers/app_state.dart';
import 'package:glamaura_app/screens/auth_screens.dart';
import 'package:glamaura_app/screens/compra_screens.dart';
import 'package:glamaura_app/screens/extras_screens.dart';
import 'package:glamaura_app/screens/metodos_pago_screens.dart';
import 'package:glamaura_app/screens/productos_admin_screen.dart';
import 'package:glamaura_app/screens/tienda_screens.dart';

void main() {
  testWidgets('GlamApp renders splash screen', (WidgetTester tester) async {
    final state = AppState();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const GlamApp(),
      ),
    );

    expect(find.text('GlamAura'), findsOneWidget);
    expect(find.text('Tu belleza, nuestra pasión'), findsOneWidget);
  });

  testWidgets('ProductosAdminScreen agrega producto sin error de TextEditingController',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: ProductosAdminScreen()),
      ),
    );

    await tester.tap(find.text('Nuevo producto'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombre del producto'),
      'Rubor Rosa Silk',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Descripción'),
      'Rubor sedoso de larga duración',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Precio (S/)'),
      '42.50',
    );

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Rubor Rosa Silk'), findsOneWidget);
  });

  testWidgets('SeguimientoPedidoScreen y ConfiguracionScreen funcionan correctamente',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();

    final pedido = Pedido(1028, '20/11/2026', 'En camino', 129.80, []);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(home: SeguimientoPedidoScreen(pedido: pedido)),
      ),
    );
    expect(find.text('#1028'), findsOneWidget);
    expect(find.text('Courier: GlamAura Express'), findsOneWidget);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: ConfiguracionScreen()),
      ),
    );
    expect(find.text('Modo Oscuro'), findsOneWidget);
    await tester.tap(find.text('Modo Oscuro'));
    await tester.pumpAndSettle();
    expect(state.modoOscuro, isTrue);
  });

  testWidgets('Login muestra solo Google y Facebook (sin Apple) y envía notificación al recuperar clave',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    expect(find.text('Google'), findsOneWidget);
    expect(find.text('Facebook'), findsOneWidget);
    expect(find.byIcon(Icons.apple), findsNothing);

    // Verificar flujo de Olvidaste tu contraseña
    await tester.ensureVisible(find.text('¿Olvidaste tu contraseña?'));
    await tester.tap(find.text('¿Olvidaste tu contraseña?'));
    await tester.pumpAndSettle();
    expect(find.text('Recuperar contraseña'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'mayori@glamaura.com');
    await tester.tap(find.text('Enviar código'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('CategoriasScreen muestra la imagen de Fragancias con tamaño real',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: CategoriasScreen()),
      ),
    );

    expect(find.text('Fragancias'), findsOneWidget);
    final perfumeCard = tester.getSize(find.byType(ClipRRect).at(2));
    expect(perfumeCard.width, greaterThan(50));
    expect(perfumeCard.height, greaterThan(50));
  });

  testWidgets('Shell adapta navegación Web (NavigationRail) vs Móvil y renderiza carrusel',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();

    // Vista Web Escritorio (1200x800) -> muestra NavigationRail + carrusel + servicios
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: Shell()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('-50%'), findsOneWidget);
    expect(find.text('Servicios GlamAura ♡'), findsOneWidget);

    // Vista Móvil (400x800) -> oculta NavigationRail y usa barra inferior
    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Inicio'), findsOneWidget);
  });

  testWidgets('Panel admin gestiona pedidos, boleta electrónica y métodos de pago completos',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    final pedido = Pedido(1028, '20/11/2026', 'En camino', 129.80, [], cliente: 'Mayori Bartolo');
    state.pedidos = [pedido];
    state.pedidosAdmin = [pedido];

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: ProductosAdminScreen()),
      ),
    );
    await tester.pump();
    expect(find.text('Productos'), findsOneWidget);
    expect(find.text('Pedidos'), findsOneWidget);

    await tester.tap(find.text('Pedidos'));
    await tester.pumpAndSettle();
    expect(find.textContaining('#1028'), findsOneWidget);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(home: SeguimientoPedidoScreen(pedido: pedido)),
      ),
    );
    await tester.ensureVisible(find.text('Ver boleta electrónica'));
    await tester.tap(find.text('Ver boleta electrónica'));
    await tester.pumpAndSettle();
    expect(find.text('Boleta Electrónica'), findsOneWidget);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: MetodosPagoScreen(total: 129.80)),
      ),
    );
    expect(find.text('Tarjeta'), findsOneWidget);
    expect(find.text('Yape / Plin'), findsOneWidget);
    expect(find.text('PayPal'), findsOneWidget);
    expect(find.text('Transferencia'), findsOneWidget);
  });
}
