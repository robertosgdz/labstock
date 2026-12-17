import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labstock/services/exportador_excel.dart';

import 'datos_prueba.dart';

void main() {
  test('Genera la hoja Stock con cabeceras y una fila por artículo', () {
    final bytes = ExportadorExcel.generar([
      articulo(nombre: 'Nevera compacta 45L', stock: 3, minimo: 5),
      articulo(nombre: 'Frascos 100 ml', stock: 0, categoria: 'Envases'),
    ]);

    final excel = Excel.decodeBytes(bytes);
    expect(excel.tables.keys, ['Stock']);

    final filas = excel.tables['Stock']!.rows
        .map((fila) => fila.map((celda) => celda?.value.toString()).toList())
        .toList();

    expect(filas.first, ExportadorExcel.cabeceras);
    expect(filas, hasLength(3));
    expect(filas[1], [
      'Nevera compacta 45L', 'REF-NV-01', '8412345678901', 'Suministros Médicos SL',
      '30/4/2026', '3', '5', 'BAJO MINIMO', 'Neveras',
    ]);
    expect(filas[2][0], 'Frascos 100 ml');
    expect(filas[2][7], 'SIN STOCK');
  });

  test('Sin artículos solo lleva las cabeceras', () {
    final excel = Excel.decodeBytes(ExportadorExcel.generar([]));
    expect(excel.tables['Stock']!.rows, hasLength(1));
  });
}
