import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/item_model.dart';
import 'package:sqflite_live/sqflite_live.dart';

class DatabaseHelper {
  // 1. Crear el Singleton (única instancia en toda la app)
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // 2. Abrir la base de datos (o crearla si no existe)
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('inventario_lab.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    final db = await _abrir(path);

    // Inspector web de la base de datos (puerto 8080), solo mientras se
    // desarrolla: en la versión instalada dejaría el inventario a la vista
    // de cualquiera en la misma red wifi.
    if (kDebugMode) {
      await db.live(port: 8080);
    }
    return db;
  }

  Future<Database> _abrir(String path) {
    return openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  /// Solo para los tests: usa la base de datos de [path] (por ejemplo,
  /// inMemoryDatabasePath) en lugar de la del teléfono.
  @visibleForTesting
  Future<void> abrirParaTests(String path) async {
    await _database?.close();
    _database = await _abrir(path);
  }

  // 3. Crear la estructura de la tabla
  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      articulo TEXT NOT NULL,
      referencia TEXT NOT NULL,
      codigo_barras TEXT NOT NULL,
      proveedor TEXT NOT NULL,
      fecha TEXT NOT NULL,
      stock_actual INTEGER NOT NULL,
      stock_minimo INTEGER NOT NULL,
      estado TEXT NOT NULL,
      categoria TEXT NOT NULL,
      pedido_anterior TEXT NOT NULL DEFAULT ''
    )
    ''');
  }

  // 4. Migraciones para usuarios que ya tenían la app instalada
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE items ADD COLUMN pedido_anterior TEXT NOT NULL DEFAULT ''"
      );
    }
  }

  // ==========================================
  // OPERACIONES CRUD (Crear, Leer, Actualizar, Borrar)
  // ==========================================

  // AÑADIR un nuevo artículo
  Future<ItemModel> insertItem(ItemModel item) async {
    final db = await instance.database;
    final id = await db.insert('items', item.toMap());
    return item.copyWith(id: id);
  }

  // LEER todos los artículos
  Future<List<ItemModel>> getAllItems() async {
    final db = await instance.database;
    final result = await db.query('items', orderBy: 'categoria ASC, articulo ASC');

    return result.map((json) => ItemModel.fromMap(json)).toList();
  }

  // BUSCAR un artículo por Código de Barras
  Future<ItemModel?> getItemByBarcode(String barcode) async {
    final db = await instance.database;
    final maps = await db.query(
      'items',
      where: 'codigo_barras = ?',
      whereArgs: [barcode],
    );

    if (maps.isNotEmpty) {
      return ItemModel.fromMap(maps.first);
    } else {
      return null;
    }
  }

  // ACTUALIZAR un artículo
  Future<int> updateItem(ItemModel item) async {
    final db = await instance.database;
    return db.update(
      'items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  // BORRAR un artículo
  Future<int> deleteItem(int id) async {
    final db = await instance.database;
    return await db.delete(
      'items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Cerrar la base de datos
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}