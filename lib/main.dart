import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Importamos los ViewModels
import 'viewmodels/inventory_view_model.dart';
import 'viewmodels/sync_view_model.dart'; // <-- AÑADIDO: Importación del nuevo ViewModel

// Importamos la pantalla principal
import 'views/dashboard_screen.dart';

void main() {
  // Inicializamos los motores de Flutter (necesario si usas bases de datos al inicio)
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(const LabstockApp());
}

class LabstockApp extends StatelessWidget {
  const LabstockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Aquí "enchufamos" nuestro InventoryViewModel a toda la app
        // El "..loadItems()" hace que, nada más abrir la app, cargue el inventario de SQLite
        ChangeNotifierProvider(
          create: (context) => InventoryViewModel()..loadItems(),
        ),
        // <-- AÑADIDO: Enchufamos el historial de sincronizaciones a toda la app
        ChangeNotifierProvider(
          create: (context) => SyncViewModel(),
        ),
      ],
      child: MaterialApp(
        title: 'Labstock',
        debugShowCheckedModeBanner: false, // Quita la etiqueta fea de "DEBUG"
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D47A1)),
          appBarTheme: const AppBarTheme(
            scrolledUnderElevation: 0,              // sin sombra al hacer scroll
            surfaceTintColor: Colors.transparent,   // sin tinte raro de M3
            centerTitle: false,
          ),
        ),
        home: const DashboardScreen(), // La primera pantalla que se abre
      ),
    );
  }
}