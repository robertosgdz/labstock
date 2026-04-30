import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../viewmodels/inventory_view_model.dart';

class ItemCard extends StatelessWidget {
  final ItemModel item;
  final InventoryViewModel viewModel;
  final VoidCallback? onTap;

  const ItemCard({
    super.key,
    required this.item,
    required this.viewModel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Calculamos colores según el estado del stock
    Color borderColor = Colors.green;
    if (item.estado == 'BAJO MINIMO') borderColor = Colors.orange;
    if (item.estado == 'SIN STOCK') borderColor = Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: 1.5),
      ),
      child: InkWell(
        onTap: onTap, // Permite hacer clic en toda la tarjeta
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Lado Izquierdo: Textos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.articulo,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    // Referencia y Código de barras juntos
                    Row(
                      children: [
                        const Icon(Icons.qr_code, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          item.codigoBarras.isNotEmpty
                              ? item.codigoBarras
                              : 'Sin código',
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 12),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '|  REF: ${item.referencia}',
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Proveedor y Fecha
                    Row(
                      children: [
                        const Icon(Icons.business,
                            size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.proveedor,
                            style: const TextStyle(fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.calendar_today,
                            size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(item.fecha, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    
                    // Indicador de Stock Mínimo
                    Text(
                      'Mínimo recomendado: ${item.stockMinimo}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                        fontStyle: FontStyle.italic,
                      ),
                    ),

                    // <-- NUEVO: Pedido Anterior (solo si existe)
                    if (item.pedidoAnterior.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Row(
                          children: [
                            const Icon(Icons.receipt_long_outlined,
                                size: 14, color: Colors.blueGrey),
                            const SizedBox(width: 4),
                            Text(
                              'Último pedido: ${item.pedidoAnterior}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.blueGrey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              // Lado Derecho: Stock y Botones
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (item.estado != 'OK')
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      margin: const EdgeInsets.only(bottom: 4),
                      decoration: BoxDecoration(
                        color: borderColor.withAlpha(25), 
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        item.estado,
                        style: TextStyle(
                            color: borderColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  Row(
                    children: [
                      Text(
                        '${item.stockActual}',
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: borderColor),
                      ),
                      const SizedBox(width: 4),
                      const Text('uds', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        color: Colors.grey.shade600,
                        onPressed: item.stockActual > 0
                            ? () => viewModel.updateStock(item, -1)
                            : null,
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        color: Theme.of(context).colorScheme.primary,
                        onPressed: () => viewModel.updateStock(item, 1),
                      ),
                    ],
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}