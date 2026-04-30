class ItemModel {
  final int? id; // ID único para SQLite
  final String articulo;
  final String referencia;
  final String codigoBarras;
  final String proveedor;
  final String fecha;
  final int stockActual;
  final int stockMinimo;
  final String estado;
  final String categoria; // Neveras, Envases o Varios
  final String pedidoAnterior; // NUEVO CAMPO OPCIONAL

  ItemModel({
    this.id,
    required this.articulo,
    required this.referencia,
    required this.codigoBarras,
    required this.proveedor,
    required this.fecha,
    required this.stockActual,
    required this.stockMinimo,
    required this.estado,
    required this.categoria,
    this.pedidoAnterior = '',
  });

  // 1. Convertir un ItemModel a un Mapa (para guardar en SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'articulo': articulo,
      'referencia': referencia,
      'codigo_barras': codigoBarras,
      'proveedor': proveedor,
      'fecha': fecha,
      'stock_actual': stockActual,
      'stock_minimo': stockMinimo,
      'estado': estado,
      'categoria': categoria,
      'pedido_anterior': pedidoAnterior,
    };
  }

  // 2. Crear un ItemModel desde un Mapa (al leer de SQLite)
  factory ItemModel.fromMap(Map<String, dynamic> map) {
    return ItemModel(
      id: map['id'],
      articulo: map['articulo'] ?? '',
      referencia: map['referencia'] ?? '',
      codigoBarras: map['codigo_barras'] ?? '',
      proveedor: map['proveedor'] ?? '',
      fecha: map['fecha'] ?? '',
      stockActual: map['stock_actual'] ?? 0,
      stockMinimo: map['stock_minimo'] ?? 0,
      estado: map['estado'] ?? 'OK',
      categoria: map['categoria'] ?? 'Varios',
      pedidoAnterior: map['pedido_anterior'] ?? '',
    );
  }

  // 3. Crear una copia del artículo con datos modificados
  ItemModel copyWith({
    int? id,
    String? articulo,
    String? referencia,
    String? codigoBarras,
    String? proveedor,
    String? fecha,
    int? stockActual,
    int? stockMinimo,
    String? estado,
    String? categoria,
    String? pedidoAnterior,
  }) {
    return ItemModel(
      id: id ?? this.id,
      articulo: articulo ?? this.articulo,
      referencia: referencia ?? this.referencia,
      codigoBarras: codigoBarras ?? this.codigoBarras,
      proveedor: proveedor ?? this.proveedor,
      fecha: fecha ?? this.fecha,
      stockActual: stockActual ?? this.stockActual,
      stockMinimo: stockMinimo ?? this.stockMinimo,
      estado: estado ?? this.estado,
      categoria: categoria ?? this.categoria,
      pedidoAnterior: pedidoAnterior ?? this.pedidoAnterior,
    );
  }
}