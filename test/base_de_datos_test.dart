import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:labstock/repositories/db_helper.dart';
import 'package:labstock/viewmodels/inventory_view_model.dart';
import 'package:labstock/models/item_model.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'datos_prueba.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  final db = DatabaseHelper.instance;

  setUp(() => db.abrirParaTests(inMemoryDatabasePath));

  group('Base de datos', () {
    test('Guarda un artículo y le asigna un id', () async {
      final guardado = await db.insertItem(articulo());
      expect(guardado.id, isNotNull);
      expect((await db.getAllItems()).single.articulo, 'Nevera compacta 45L');
    });

    test('Ordena por categoría y luego por nombre', () async {
      await db.insertItem(articulo(nombre: 'Tubos', categoria: 'Varios', codigo: '1'));
      await db.insertItem(articulo(nombre: 'Nevera B', categoria: 'Neveras', codigo: '2'));
      await db.insertItem(articulo(nombre: 'Frascos', categoria: 'Envases', codigo: '3'));
      await db.insertItem(articulo(nombre: 'Nevera A', categoria: 'Neveras', codigo: '4'));

      final nombres = (await db.getAllItems()).map((i) => i.articulo);
      expect(nombres, ['Frascos', 'Nevera A', 'Nevera B', 'Tubos']);
    });

    test('Busca por código de barras', () async {
      await db.insertItem(articulo(codigo: '111'));
      expect((await db.getItemByBarcode('111'))?.codigoBarras, '111');
      expect(await db.getItemByBarcode('999'), isNull);
    });

    test('Actualiza y borra', () async {
      final guardado = await db.insertItem(articulo());
      await db.updateItem(guardado.copyWith(stockActual: 2));
      expect((await db.getAllItems()).single.stockActual, 2);

      await db.deleteItem(guardado.id!);
      expect(await db.getAllItems(), isEmpty);
    });

    test('Actualiza una base de datos antigua sin perder artículos', () async {
      final carpeta = await Directory.systemTemp.createTemp('labstock');
      final ruta = p.join(carpeta.path, 'v1.db');
      try {
        // Versión 1: la tabla aún no tenía "pedido_anterior"
        final antigua = await openDatabase(ruta, version: 1, onCreate: (d, _) async {
          await d.execute('''CREATE TABLE items (
            id INTEGER PRIMARY KEY AUTOINCREMENT, articulo TEXT NOT NULL,
            referencia TEXT NOT NULL, codigo_barras TEXT NOT NULL, proveedor TEXT NOT NULL,
            fecha TEXT NOT NULL, stock_actual INTEGER NOT NULL, stock_minimo INTEGER NOT NULL,
            estado TEXT NOT NULL, categoria TEXT NOT NULL)''');
          await d.insert('items', {
            'articulo': 'Nevera antigua', 'referencia': 'R', 'codigo_barras': 'C',
            'proveedor': 'P', 'fecha': 'F', 'stock_actual': 3, 'stock_minimo': 1,
            'estado': 'OK', 'categoria': 'Neveras',
          });
        });
        await antigua.close();

        await db.abrirParaTests(ruta);
        final item = (await db.getAllItems()).single;
        expect(item.articulo, 'Nevera antigua');
        expect(item.pedidoAnterior, '');
      } finally {
        await db.abrirParaTests(inMemoryDatabasePath);
        await carpeta.delete(recursive: true);
      }
    });
  });

  group('Inventario', () {
    test('Sumar y restar stock recalcula el estado', () async {
      final vm = InventoryViewModel();
      await db.insertItem(articulo(stock: 5, minimo: 5));
      await vm.loadItems();

      await vm.updateStock(vm.items.single, -1);
      expect(vm.items.single.stockActual, 4);
      expect(vm.items.single.estado, ItemModel.estadoBajoMinimo);

      await vm.updateStock(vm.items.single, 1);
      expect(vm.items.single.estado, ItemModel.estadoOk);
    });

    test('El stock nunca baja de cero', () async {
      final vm = InventoryViewModel();
      await db.insertItem(articulo(stock: 2));
      await vm.loadItems();

      await vm.updateStock(vm.items.single, -5);
      expect(vm.items.single.stockActual, 0);
      expect(vm.items.single.estado, ItemModel.estadoSinStock);
    });

    test('No guarda un artículo sin nombre', () async {
      final vm = InventoryViewModel();
      expect(await vm.saveItem(articulo(nombre: '  ')), isFalse);
      expect(vm.errorMessage, isNotNull);
      expect(await db.getAllItems(), isEmpty);
    });

    test('Cuenta artículos y alertas por categoría', () async {
      final vm = InventoryViewModel();
      await vm.saveItem(articulo(nombre: 'A', stock: 10, codigo: '1'));
      await vm.saveItem(articulo(nombre: 'B', stock: 0, codigo: '2'));
      await vm.saveItem(articulo(nombre: 'C', stock: 1, categoria: 'Envases', codigo: '3'));

      expect(vm.countByCategory('Neveras'), 2);
      expect(vm.countAlertsByCategory('Neveras'), 1);
      expect(vm.countAlertsByCategory('Envases'), 1);
      expect(vm.getAlertItems.map((i) => i.articulo), unorderedEquals(['B', 'C']));
    });
  });
}
