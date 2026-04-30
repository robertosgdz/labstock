import 'package:flutter/material.dart';
import '../models/sync_model.dart'; // Importamos el modelo correctamente separado

class SyncViewModel extends ChangeNotifier {
  final List<SyncModel> _historial = [];

  List<SyncModel> get historial => _historial;

  // Añade un nuevo mensaje arriba del todo
  void agregarSincronizacion(String mensaje) {
    _historial.insert(0, SyncModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // Generamos un ID único con la hora
      mensaje: mensaje,
      fecha: DateTime.now(),
    ));
    notifyListeners();
  }

  // Elimina un mensaje cuando el usuario lo desliza
  void eliminarSincronizacion(String id) {
    _historial.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}