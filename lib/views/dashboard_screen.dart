import 'package:flutter/material.dart';
import 'package:labstock/views/scanner_screen.dart';
import 'dashboard_tab.dart'; // Importamos la nueva pestaña del dashboard
import 'inventory_screen.dart'; // Importamos la pantalla de inventario
import 'sync_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Esta variable controla qué pestaña estamos viendo (0 = Inicio, 1 = Inventario, 2 = Sync)
  int _currentIndex = 0;

  // lista 3 pantallas reales
  final List<Widget> _pantallas = [
    const DashboardTab(), 
    const InventoryScreen(),
    const SyncScreen(), // <--- Añade esto aquí
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Labstock', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        // <-- AÑADIDO: Propiedades para eliminar el sombreado de Material 3 al hacer scroll
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      
      // El cuerpo de la app cambiará dependiendo de la pestaña seleccionada
      body: _pantallas[_currentIndex],

      // EL BOTÓN DEL ESCÁNER (Botón Flotante)
      floatingActionButton: FloatingActionButton(
          onPressed: () {
          // Abrimos el escáner a pantalla completa
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ScannerScreen()),
          );
        },
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.qr_code_scanner, size: 30),
      ),

      // LA BARRA DE NAVEGACIÓN INFERIOR (Material 3)
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index; // Cambiamos de pestaña
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory),
            label: 'Inventario',
          ),
          NavigationDestination(
            icon: Icon(Icons.sync_outlined),
            selectedIcon: Icon(Icons.sync),
            label: 'Sync',
          ),
        ],
      ),
    );
  }
}