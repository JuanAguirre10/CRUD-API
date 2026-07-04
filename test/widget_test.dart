// Prueba básica: la app arranca en la pantalla de login.
import 'package:flutter_test/flutter_test.dart';

import 'package:pokemon/main.dart';

void main() {
  testWidgets('La app muestra la pantalla de login', (tester) async {
    await tester.pumpWidget(const PokedexApp());
    await tester.pump();

    // El título "Pokédex" y el botón "Ingresar" deben estar presentes.
    expect(find.text('Pokédex'), findsWidgets);
    expect(find.text('Ingresar'), findsOneWidget);
  });
}
