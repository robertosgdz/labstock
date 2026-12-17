import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../viewmodels/inventory_view_model.dart';
import '../models/item_model.dart';
import 'item_detail_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  // El controlador de la cámara
  final MobileScannerController _cameraController = MobileScannerController(
    // Ponemos la velocidad "normal" para que no lea 40 veces el mismo código por segundo
    detectionSpeed: DetectionSpeed.normal,
    // Usamos la cámara trasera
    facing: CameraFacing.back,
  );

  bool _isProcessing = false; // Para evitar que procese dos códigos a la vez

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  // Qué hacer cuando la cámara encuentra un código de barras
  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return; // Si ya está buscando uno, ignoramos el resto
    
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final String? code = barcodes.first.rawValue;
    if (code == null) return;

    // Bloqueamos nuevos escaneos temporalmente y paramos la cámara
    setState(() => _isProcessing = true);
    _cameraController.stop();

    // Reproducimos un pequeño sonido o vibración (opcional, muy común en escáneres)
    // HapticFeedback.mediumImpact(); 

    // Buscamos en la base de datos a través de nuestro ViewModel
    final viewModel = Provider.of<InventoryViewModel>(context, listen: false);
    final ItemModel? foundItem = await viewModel.searchByBarcode(code);

    if (!mounted) return;

    if (foundItem != null) {
      // EL PRODUCTO EXISTE: Vamos a la pantalla de detalle para editarlo/sumar stock
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('¡Producto encontrado: ${foundItem.articulo}!'), backgroundColor: Colors.green),
      );
      
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ItemDetailScreen(item: foundItem)),
      );
    } else {
      // EL PRODUCTO NO EXISTE: Vamos al formulario en blanco pero le pasamos el código leído
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Código nuevo. Crea el artículo.'), backgroundColor: Colors.orange),
      );
      
      // Creamos un "molde" temporal solo con el código de barras para que se auto-rellene el campo
      final nuevoItemTemp = ItemModel(
        articulo: '',
        referencia: '',
        codigoBarras: code, // <--- Aquí inyectamos el código recién leído
        proveedor: 'Sin proveedor',
        fecha: '',
        stockActual: 0,
        stockMinimo: 0,
        estado: 'OK',
        categoria: 'Varios',
      );

      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ItemDetailScreen(item: nuevoItemTemp)),
      );
    }

    // Cuando el usuario vuelva del formulario, reactivamos la cámara para seguir escaneando
    if (mounted) {
      setState(() => _isProcessing = false);
      _cameraController.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Escáner', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Botón para encender/apagar la linterna del móvil
          IconButton(
            icon: ValueListenableBuilder<MobileScannerState>(
              valueListenable: _cameraController,
              builder: (context, state, child) {
                switch (state.torchState) {
                  case TorchState.on:
                    return const Icon(Icons.flashlight_on, color: Colors.yellow);
                  case TorchState.off:
                  case TorchState.auto:
                  case TorchState.unavailable:
                    return const Icon(Icons.flashlight_off, color: Colors.grey);
                }
              },
            ),
            onPressed: () => _cameraController.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          // La vista de la cámara
          MobileScanner(
            controller: _cameraController,
            onDetect: _onDetect,
          ),
          
          // La capa visual superpuesta (El marco blanco con el rayo láser)
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(child: Container(color: Colors.black54)), // Sombra arriba
              Row(
                children: [
                  Expanded(child: Container(color: Colors.black54)), // Sombra izquierda
                  // El cuadrado del visor
                  Container(
                    height: 250,
                    width: 250,
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).colorScheme.primary, width: 3),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: _isProcessing 
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Container( // Una línea azul simulando el escáner
                              height: 2,
                              width: 200,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                    ),
                  ),
                  Expanded(child: Container(color: Colors.black54)), // Sombra derecha
                ],
              ),
              Expanded(
                child: Container(
                  color: Colors.black54,
                  width: double.infinity,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'SCANNER ACTIVE',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isProcessing ? 'Procesando...' : 'Escanea el código de barras del producto',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ), // Sombra abajo
            ],
          ),
        ],
      ),
    );
  }
}