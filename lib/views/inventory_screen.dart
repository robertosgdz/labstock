import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/inventory_view_model.dart';
import '../widgets/item_card.dart';
import 'item_detail_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _categoriaSeleccionada = 'Todas';
  
  // <-- AÑADIDO: Controlador y variable para la búsqueda
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // <-- AÑADIDO: Movemos el botón a la esquina inferior izquierda
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ItemDetailScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Item'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
      
      body: Column(
        children: [
          // 1. Buscador y Filtros
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Theme.of(context).colorScheme.surface,
            child: Column(
              children: [
                TextField(
                  controller: _searchController, // <-- AÑADIDO: Conectamos el controlador
                  onChanged: (value) {
                    // <-- AÑADIDO: Cada vez que escribes, actualizamos la variable de búsqueda y refrescamos
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Buscar artículo, ref o barcode',
                    prefixIcon: const Icon(Icons.search),
                    // Añadimos un botón de limpiar ('X') si hay texto escrito
                    suffixIcon: _searchQuery.isNotEmpty 
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : const Icon(Icons.qr_code_scanner),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    border: InputBorder.none,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('Todas'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Neveras'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Envases'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Varios'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. Lista de Productos
          Expanded(
            child: Consumer<InventoryViewModel>(
              builder: (context, viewModel, child) {
                if (viewModel.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (viewModel.errorMessage != null) {
                  return Center(
                    child: Text('Error: ${viewModel.errorMessage}', 
                    style: const TextStyle(color: Colors.red)),
                  );
                }

                // <-- MODIFICADO: Filtramos por Categoría Y por Texto de búsqueda
                final listaFiltrada = viewModel.items.where((item) {
                  // 1. ¿Coincide la categoría?
                  final matchCategoria = _categoriaSeleccionada == 'Todas' || 
                                         item.categoria == _categoriaSeleccionada;
                  
                  // 2. ¿Coincide el texto de búsqueda? (Lo pasamos todo a minúsculas para que no importe cómo escribas)
                  final query = _searchQuery.toLowerCase();
                  final matchBusqueda = query.isEmpty || 
                                        item.articulo.toLowerCase().contains(query) ||
                                        item.referencia.toLowerCase().contains(query) ||
                                        item.codigoBarras.toLowerCase().contains(query);

                  // Tiene que cumplir las dos condiciones para mostrarse
                  return matchCategoria && matchBusqueda;
                }).toList();

                if (listaFiltrada.isEmpty) {
                  return Center(
                    child: Text(
                      _searchQuery.isNotEmpty 
                        ? 'No se encontraron resultados para "$_searchQuery".'
                        : 'No hay productos en esta categoría.\n¡Usa el botón + para añadir!', 
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  // Damos un poco de espacio extra al final para que el botón flotante izquierdo no tape el último elemento
                  itemCount: listaFiltrada.length + 1, 
                  itemBuilder: (context, index) {
                    if (index == listaFiltrada.length) {
                      return const SizedBox(height: 70); // Espacio vacío al final
                    }
                    
                    final articulo = listaFiltrada[index];
                    return ItemCard(
                      item: articulo,
                      viewModel: viewModel,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ItemDetailScreen(item: articulo),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _categoriaSeleccionada == label;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool selected) {
        setState(() {
          _categoriaSeleccionada = label;
        });
      },
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
      checkmarkColor: Theme.of(context).colorScheme.onPrimaryContainer,
    );
  }
}