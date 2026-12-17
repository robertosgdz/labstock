import 'package:labstock/models/item_model.dart';

/// Artículo de ejemplo para los tests.
ItemModel articulo({
  String nombre = 'Nevera compacta 45L',
  String codigo = '8412345678901',
  int stock = 10,
  int minimo = 5,
  String categoria = 'Neveras',
}) {
  return ItemModel(
    articulo: nombre,
    referencia: 'REF-NV-01',
    codigoBarras: codigo,
    proveedor: 'Suministros Médicos SL',
    fecha: '30/4/2026',
    stockActual: stock,
    stockMinimo: minimo,
    estado: ItemModel.calcularEstado(stock, minimo),
    categoria: categoria,
  );
}
