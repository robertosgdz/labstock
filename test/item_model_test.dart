import 'package:flutter_test/flutter_test.dart';
import 'package:labstock/models/item_model.dart';

import 'datos_prueba.dart';

void main() {
  group('Estado del stock', () {
    test('Sin stock cuando no queda ninguna unidad', () {
      expect(ItemModel.calcularEstado(0, 5), ItemModel.estadoSinStock);
    });

    test('Bajo mínimo cuando hay menos unidades que el mínimo', () {
      expect(ItemModel.calcularEstado(4, 5), ItemModel.estadoBajoMinimo);
    });

    test('OK cuando se llega justo al mínimo', () {
      expect(ItemModel.calcularEstado(5, 5), ItemModel.estadoOk);
    });

    test('Un stock negativo cuenta como sin stock', () {
      expect(ItemModel.calcularEstado(-3, 5), ItemModel.estadoSinStock);
    });

    test('Sin mínimo, cualquier unidad está OK', () {
      expect(ItemModel.calcularEstado(1, 0), ItemModel.estadoOk);
    });
  });

  group('Pedido anterior', () {
    test('Es opcional', () {
      expect(ItemModel.validarPedidoAnterior(''), isNull);
      expect(ItemModel.validarPedidoAnterior('   '), isNull);
      expect(ItemModel.validarPedidoAnterior(null), isNull);
    });

    test('Acepta el formato 12-34-567', () {
      expect(ItemModel.validarPedidoAnterior('12-34-567'), isNull);
      expect(ItemModel.validarPedidoAnterior(' 12-34-567 '), isNull);
    });

    test('Rechaza otros formatos', () {
      for (final mal in ['1234567', '12-34-56', '12/34/567', 'AB-CD-EFG', '12-34-5678']) {
        expect(ItemModel.validarPedidoAnterior(mal), isNotNull, reason: mal);
      }
    });
  });

  test('Se guarda y se lee de la base de datos sin perder nada', () {
    final original = articulo().copyWith(id: 7, pedidoAnterior: '12-34-567');
    final copia = ItemModel.fromMap(original.toMap());
    expect(copia.toMap(), original.toMap());
  });

  test('Un registro incompleto se lee con valores por defecto', () {
    final item = ItemModel.fromMap({'id': 1});
    expect(item.articulo, '');
    expect(item.stockActual, 0);
    expect(item.estado, ItemModel.estadoOk);
    expect(item.categoria, 'Varios');
  });
}
