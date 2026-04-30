import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../repositories/db_helper.dart';

class InventoryViewModel extends ChangeNotifier {
  // Aquí guardamos la lista de todos los artículos que se mostrarán en la pantalla
  List<ItemModel> _items = [];
  List<ItemModel> get items => _items;

  // Variables para saber si la app está cargando o si hubo un error
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // 1. Cargar todos los datos al abrir la app
  Future<void> loadItems() async {
    _isLoading = true;
    notifyListeners();

    try {
      _items = await DatabaseHelper.instance.getAllItems();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = "Error al cargar el inventario: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 2. Lógica para SUMAR o RESTAR stock (Los botones + y -)
  Future<void> updateStock(ItemModel item, int cantidadASumar) async {
    int nuevoStock = item.stockActual + cantidadASumar;

    // Regla de negocio: El stock nunca puede ser negativo
    if (nuevoStock < 0) nuevoStock = 0;

    // Calculamos el nuevo estado basado en el stock y el stock mínimo
    String nuevoEstado = "OK";
    if (nuevoStock == 0) {
      nuevoEstado = "SIN STOCK";
    } else if (nuevoStock < item.stockMinimo) {
      nuevoEstado = "BAJO MINIMO";
    }

    // Usamos el copyWith del Modelo para crear la versión actualizada
    final updatedItem = item.copyWith(
      stockActual: nuevoStock,
      estado: nuevoEstado,
    );

    try {
      await DatabaseHelper.instance.updateItem(updatedItem);
      await loadItems();
    } catch (e) {
      _errorMessage = "Error al actualizar el stock";
      notifyListeners();
    }
  }

  // 3. Lógica para GUARDAR un artículo nuevo o editado desde el formulario
  Future<bool> saveItem(ItemModel item) async {
    if (item.articulo.trim().isEmpty) {
      _errorMessage = "El nombre del artículo no puede estar vacío";
      notifyListeners();
      return false;
    }

    try {
      if (item.id == null) {
        await DatabaseHelper.instance.insertItem(item);
      } else {
        await DatabaseHelper.instance.updateItem(item);
      }

      _errorMessage = null;
      await loadItems();
      return true;
    } catch (e) {
      _errorMessage = "Error al guardar el artículo: $e";
      notifyListeners();
      return false;
    }
  }

  // 4. Lógica para el ESCÁNER
  Future<ItemModel?> searchByBarcode(String barcode) async {
    try {
      return await DatabaseHelper.instance.getItemByBarcode(barcode);
    } catch (e) {
      _errorMessage = "Error al leer el código de barras";
      notifyListeners();
      return null;
    }
  }

  // ==========================================
  // MÉTODOS PARA EL DASHBOARD (Contadores)
  // ==========================================

  // Cuenta el total de artículos de una categoría específica
  int countByCategory(String categoria) {
    return _items.where((item) => item.categoria == categoria).length;
  }

  // Cuenta cuántos artículos de una categoría tienen problemas de stock
  int countAlertsByCategory(String categoria) {
    return _items
        .where((item) => item.categoria == categoria && item.estado != 'OK')
        .length;
  }

  // Obtiene una lista de TODOS los artículos de cualquier categoría que tengan problemas de stock
  List<ItemModel> get getAlertItems {
    return _items.where((item) => item.estado != 'OK').toList();
  }
}