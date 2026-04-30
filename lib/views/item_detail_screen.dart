import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/item_model.dart';
import '../viewmodels/inventory_view_model.dart';
import '../widgets/custom_text_field.dart';

class ItemDetailScreen extends StatefulWidget {
  final ItemModel? item;

  const ItemDetailScreen({super.key, this.item});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _articuloController;
  late TextEditingController _referenciaController;
  late TextEditingController _codigoBarrasController;
  late TextEditingController _stockActualController;
  late TextEditingController _stockMinimoController;
  late TextEditingController _fechaController;
  late TextEditingController _proveedorController;
  late TextEditingController _pedidoAnteriorController;

  String _categoriaSeleccionada = 'Varios';
  final List<String> _categorias = ['Neveras', 'Envases', 'Varios'];

  @override
  void initState() {
    super.initState();
    _articuloController = TextEditingController(text: widget.item?.articulo ?? '');
    _referenciaController = TextEditingController(text: widget.item?.referencia ?? '');
    _codigoBarrasController = TextEditingController(text: widget.item?.codigoBarras ?? '');
    _stockActualController = TextEditingController(text: widget.item?.stockActual.toString() ?? '0');
    _stockMinimoController = TextEditingController(text: widget.item?.stockMinimo.toString() ?? '0');
    _proveedorController = TextEditingController(text: widget.item?.proveedor ?? '');
    _pedidoAnteriorController = TextEditingController(text: widget.item?.pedidoAnterior ?? '');

    String fechaPorDefecto = "${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}";
    _fechaController = TextEditingController(text: widget.item?.fecha ?? fechaPorDefecto);

    if (widget.item != null) {
      _categoriaSeleccionada = widget.item!.categoria;
    }
  }

  @override
  void dispose() {
    _articuloController.dispose();
    _referenciaController.dispose();
    _codigoBarrasController.dispose();
    _stockActualController.dispose();
    _stockMinimoController.dispose();
    _fechaController.dispose();
    _proveedorController.dispose();
    _pedidoAnteriorController.dispose();
    super.dispose();
  }

  void _guardarArticulo() async {
    if (_formKey.currentState!.validate()) {
      int stockActual = int.tryParse(_stockActualController.text) ?? 0;
      int stockMinimo = int.tryParse(_stockMinimoController.text) ?? 0;

      String estadoCalculado = 'OK';
      if (stockActual == 0) {
        estadoCalculado = 'SIN STOCK';
      } else if (stockActual < stockMinimo) {
        estadoCalculado = 'BAJO MINIMO';
      }

      final nuevoItem = ItemModel(
        id: widget.item?.id,
        articulo: _articuloController.text.trim(),
        referencia: _referenciaController.text.trim(),
        codigoBarras: _codigoBarrasController.text.trim(),
        proveedor: _proveedorController.text.trim().isEmpty
            ? 'Sin proveedor'
            : _proveedorController.text.trim(),
        fecha: _fechaController.text.trim(),
        stockActual: stockActual,
        stockMinimo: stockMinimo,
        estado: estadoCalculado,
        categoria: _categoriaSeleccionada,
        pedidoAnterior: _pedidoAnteriorController.text.trim(),
      );

      final viewModel = Provider.of<InventoryViewModel>(context, listen: false);
      final exito = await viewModel.saveItem(nuevoItem);

      if (exito && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Artículo guardado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final esNuevo = widget.item == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esNuevo ? 'Nuevo Artículo' : 'Editar Artículo'),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FilledButton(
          onPressed: _guardarArticulo,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text(
            'GUARDAR CAMBIOS',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'DATOS PRINCIPALES',
                style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                label: 'Nombre del Artículo',
                hint: 'Ej: Nevera compacta 45L',
                controller: _articuloController,
                prefixIcon: Icons.inventory_2_outlined,
                validator: (value) => value!.isEmpty ? 'El nombre es obligatorio' : null,
              ),

              CustomTextField(
                label: 'Referencia Interna',
                hint: 'Ej: REF-NV-2024',
                controller: _referenciaController,
              ),

              CustomTextField(
                label: 'Código de Barras',
                hint: 'Escanea o escribe el código',
                controller: _codigoBarrasController,
                keyboardType: TextInputType.number,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.qr_code_scanner, color: Colors.blue),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Abriendo cámara...')),
                    );
                  },
                ),
              ),

              CustomTextField(
                label: 'Fecha de actualización',
                hint: 'Selecciona una fecha',
                controller: _fechaController,
                isReadOnly: true,
                prefixIcon: Icons.calendar_today,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.edit_calendar, color: Colors.blue),
                  onPressed: () async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );

                    if (pickedDate != null) {
                      setState(() {
                        _fechaController.text =
                            "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                      });
                    }
                  },
                ),
              ),

              const SizedBox(height: 24),
              const Text(
                'CLASIFICACIÓN',
                style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              _buildDropdown('Categoría', _categorias, _categoriaSeleccionada, (val) {
                setState(() => _categoriaSeleccionada = val!);
              }),

              const SizedBox(height: 16),

              CustomTextField(
                label: 'Proveedor',
                hint: 'Ej: Suministros Médicos SL',
                controller: _proveedorController,
                prefixIcon: Icons.business,
              ),

              const SizedBox(height: 16),

              CustomTextField(
                label: 'Pedido anterior (opcional)',
                hint: '12-34-567',
                controller: _pedidoAnteriorController,
                prefixIcon: Icons.receipt_long_outlined,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return null;
                  final regex = RegExp(r'^\d{2}-\d{2}-\d{3}$');
                  if (!regex.hasMatch(text)) {
                    return 'Formato válido: 12-34-567';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),
              const Text(
                'CONTROL DE STOCK',
                style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Stock Actual',
                      hint: '0',
                      controller: _stockActualController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      label: 'Stock Mínimo (Alerta)',
                      hint: '0',
                      controller: _stockMinimoController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    List<String> items,
    String value,
    Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: value,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
          items: items.map((String item) {
            return DropdownMenuItem(value: item, child: Text(item));
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}