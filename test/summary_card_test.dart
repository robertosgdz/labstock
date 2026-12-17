import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labstock/widgets/summary_card.dart';

Widget _tarjeta(int alertas) => MaterialApp(
      home: Scaffold(
        // En la app las tarjetas van dentro de una fila
        body: Row(children: [
          SummaryCard(
            title: 'Neveras', count: 4, alertsCount: alertas,
            icon: Icons.ac_unit, color: Colors.blue,
          ),
        ]),
      ),
    );

void main() {
  testWidgets('Una alerta va en singular', (tester) async {
    await tester.pumpWidget(_tarjeta(1));
    expect(find.text('1 alerta'), findsOneWidget);
  });

  testWidgets('Varias alertas van en plural', (tester) async {
    await tester.pumpWidget(_tarjeta(3));
    expect(find.text('3 alertas'), findsOneWidget);
  });

  testWidgets('Sin alertas no se muestra la etiqueta', (tester) async {
    await tester.pumpWidget(_tarjeta(0));
    expect(find.textContaining('alerta'), findsNothing);
  });
}
