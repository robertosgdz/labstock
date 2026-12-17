import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

// Le ponemos el apodo "ex" al paquete excel para evitar conflictos con Flutter
import 'package:excel/excel.dart' as ex;

import '../viewmodels/inventory_view_model.dart';
import '../viewmodels/sync_view_model.dart'; // <-- IMPORTAMOS EL NUEVO VIEWMODEL
import '../models/item_model.dart';

class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  bool _isExporting = false;

  Future<void> _exportToExcel() async {
    setState(() {
      _isExporting = true;
    });

    try {
      // 1. Obtenemos los datos
      final viewModel = Provider.of<InventoryViewModel>(context, listen: false);
      final List<ItemModel> items = viewModel.items;

      // 2. Creamos el archivo Excel usando el apodo "ex"
      var excel = ex.Excel.createExcel();
      
      excel.rename('Sheet1', 'Stock');
      ex.Sheet sheetObject = excel['Stock'];

      // 3. Escribimos las cabeceras (SIN const)
      sheetObject.appendRow([
        ex.TextCellValue('ARTICULO'),
        ex.TextCellValue('REFERENCIA'),
        ex.TextCellValue('CODIGO BARRAS'),
        ex.TextCellValue('PROVEEDOR'),
        ex.TextCellValue('FECHA'),
        ex.TextCellValue('STOCK ACTUAL'),
        ex.TextCellValue('STOCK MINIMO'),
        ex.TextCellValue('ESTADO'),
        ex.TextCellValue('CATEGORIA')
      ]);

      // 4. Rellenamos las filas (SIN const)
      for (var item in items) {
        sheetObject.appendRow([
          ex.TextCellValue(item.articulo),
          ex.TextCellValue(item.referencia),
          ex.TextCellValue(item.codigoBarras),
          ex.TextCellValue(item.proveedor),
          ex.TextCellValue(item.fecha),
          ex.IntCellValue(item.stockActual),
          ex.IntCellValue(item.stockMinimo),
          ex.TextCellValue(item.estado),
          ex.TextCellValue(item.categoria),
        ]);
      }

      // 5. Guardamos en el teléfono
      var fileBytes = excel.save();
      var directory = await getApplicationDocumentsDirectory();
      
      String dateStr = DateFormat('dd-MM-yyyy_HH-mm').format(DateTime.now());
      String filePath = '${directory.path}/Control_Stock_$dateStr.xlsx';
      
      File file = File(filePath);
      await file.writeAsBytes(fileBytes!);

      // 6. Lanzamos el menú de compartir
      await SharePlus.instance.share(ShareParams(
        files: [XFile(filePath)],
        text: 'Aquí tienes el inventario actualizado a $dateStr',
      ));

      // Comprobamos if (!mounted) justo antes de modificar cosas que afecten a la pantalla
      if (!mounted) return;

      // <-- AÑADIDO: Guardamos el mensaje en el historial GLOBAL
      Provider.of<SyncViewModel>(context, listen: false)
          .agregarSincronizacion("Excel generado: Control_Stock_$dateStr.xlsx");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Excel generado con éxito'), backgroundColor: Colors.green),
      );

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al exportar: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ZONA SUPERIOR: EXPLICACIÓN Y BOTÓN
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_sync_outlined, size: 60, color: Colors.blue),
              const SizedBox(height: 16),
              
              const Text('Exportar Inventario', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                'Al pulsar el botón, se generará un archivo .xlsx con los niveles de stock actuales de la aplicación listos para enviar al ordenador.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: _isExporting ? null : _exportToExcel,
                  icon: _isExporting 
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.download),
                  label: Text(
                    _isExporting ? 'Generando Excel...' : 'Generar y Compartir Excel',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),

        const Divider(height: 1),

        // ZONA INFERIOR: HISTORIAL DE SINCRONIZACIONES (Global)
        Expanded(
          child: Consumer<SyncViewModel>(
            builder: (context, syncVM, child) {
              if (syncVM.historial.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 48, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text('No hay exportaciones recientes', style: TextStyle(color: Colors.grey.shade500)),
                    ],
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Historial de exportaciones', 
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade700)
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: syncVM.historial.length,
                      itemBuilder: (context, index) {
                        final item = syncVM.historial[index];
                        final hora = "${item.fecha.hour.toString().padLeft(2, '0')}:${item.fecha.minute.toString().padLeft(2, '0')}";
                        final fecha = "${item.fecha.day}/${item.fecha.month}/${item.fecha.year}";

                        return Dismissible(
                          key: Key(item.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red.shade400,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (direction) {
                            syncVM.eliminarSincronizacion(item.id);
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.green.shade200),
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.green.shade50,
                            ),
                            child: ListTile(
                              leading: const Icon(Icons.check_circle, color: Colors.green),
                              title: Text(item.mensaje, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              subtitle: Text('Exportado el $fecha a las $hora', style: const TextStyle(fontSize: 12)),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}