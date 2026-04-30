import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/inventory_view_model.dart';
import '../widgets/summary_card.dart';
import '../widgets/item_card.dart'; // Reutilizamos el molde de la tarjeta de inventario

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        // Obtenemos la lista de los artículos que necesitan reponerse
        final alertas = viewModel.getAlertItems;

        return RefreshIndicator(
          onRefresh: viewModel.loadItems,
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              const Text(
                'Categorías',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              
              // 1. Las 3 Tarjetas Superiores
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SummaryCard(
                    title: 'Neveras',
                    count: viewModel.countByCategory('Neveras'),
                    alertsCount: viewModel.countAlertsByCategory('Neveras'),
                    icon: Icons.ac_unit,
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 12),
                  SummaryCard(
                    title: 'Envases',
                    count: viewModel.countByCategory('Envases'),
                    alertsCount: viewModel.countAlertsByCategory('Envases'),
                    icon: Icons.science_outlined,
                    color: Colors.teal,
                  ),
                  const SizedBox(width: 12),
                  SummaryCard(
                    title: 'Varios',
                    count: viewModel.countByCategory('Varios'),
                    alertsCount: viewModel.countAlertsByCategory('Varios'),
                    icon: Icons.category_outlined,
                    color: Colors.purple,
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // 2. Sección de Alertas
              const Text(
                'Alertas de Stock',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              
              if (alertas.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text('¡Todo perfecto! No hay productos bajo mínimo.',
                        style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  ),
                )
              else
                // Reutilizamos el ItemCard pero solo para las alertas
                ...alertas.map((articulo) => ItemCard(
                      item: articulo,
                      viewModel: viewModel,
                    )),
            ],
          ),
        );
      },
    );
  }
}