import 'package:excel/excel.dart';

import '../models/item_model.dart';

/// Genera el Excel del inventario: una hoja "Stock" con una fila por artículo.
class ExportadorExcel {
  static const List<String> cabeceras = [
    'ARTICULO',
    'REFERENCIA',
    'CODIGO BARRAS',
    'PROVEEDOR',
    'FECHA',
    'STOCK ACTUAL',
    'STOCK MINIMO',
    'ESTADO',
    'CATEGORIA',
  ];

  /// Devuelve los bytes del archivo .xlsx.
  static List<int> generar(List<ItemModel> items) {
    final excel = Excel.createExcel();
    excel.rename('Sheet1', 'Stock');
    final hoja = excel['Stock'];

    hoja.appendRow([for (final c in cabeceras) TextCellValue(c)]);

    for (final item in items) {
      hoja.appendRow([
        TextCellValue(item.articulo),
        TextCellValue(item.referencia),
        TextCellValue(item.codigoBarras),
        TextCellValue(item.proveedor),
        TextCellValue(item.fecha),
        IntCellValue(item.stockActual),
        IntCellValue(item.stockMinimo),
        TextCellValue(item.estado),
        TextCellValue(item.categoria),
      ]);
    }

    final bytes = excel.save();
    if (bytes == null) {
      throw StateError('No se ha podido generar el Excel.');
    }
    return bytes;
  }
}
