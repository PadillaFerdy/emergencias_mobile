// ============================================================
// lib/presentation/screens/vehicles_screen.dart
// CU5: Gestión de Vehículos - Diseño Fintech Moderno
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/vehicle_service.dart';
import '../../config/app_theme.dart';

class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({Key? key}) : super(key: key);

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  final _plateController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _colorController = TextEditingController();
  
  late Future<List<VehicleModel>> _vehiclesFuture;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  void _loadVehicles() {
    _vehiclesFuture = context.read<VehicleService>().getMyVehicles();
  }

  void _showAddVehicleDialog() {
    _plateController.clear();
    _brandController.clear();
    _modelController.clear();
    _colorController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.secondaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.directions_car, color: AppTheme.secondaryColor, size: 22),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text('Agregar Vehículo', style: TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _plateController,
                decoration: InputDecoration(
                  labelText: 'Placa*',
                  hintText: 'ABC-1234',
                  prefixIcon: Icon(Icons.badge, color: AppTheme.primaryColor.withOpacity(0.6)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _brandController,
                decoration: InputDecoration(
                  labelText: 'Marca*',
                  hintText: 'Toyota',
                  prefixIcon: Icon(Icons.business, color: AppTheme.primaryColor.withOpacity(0.6)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _modelController,
                decoration: InputDecoration(
                  labelText: 'Modelo*',
                  hintText: 'Corolla 2020',
                  prefixIcon: Icon(Icons.settings, color: AppTheme.primaryColor.withOpacity(0.6)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _colorController,
                decoration: InputDecoration(
                  labelText: 'Color',
                  hintText: 'Blanco',
                  prefixIcon: Icon(Icons.palette, color: AppTheme.primaryColor.withOpacity(0.6)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: _isLoading ? null : () => _createVehicle(),
            child: _isLoading
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                : const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  Future<void> _createVehicle() async {
    if (_plateController.text.isEmpty || _brandController.text.isEmpty || _modelController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos obligatorios')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await context.read<VehicleService>().createVehicle(
            placa: _plateController.text,
            marca: _brandController.text,
            modelo: _modelController.text,
            color: _colorController.text,
          );

      if (!mounted) return;
      Navigator.pop(context);
      setState(() => _loadVehicles());

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.check_circle, color: AppTheme.successColor, size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(child: Text('¡Vehículo Agregado!', style: TextStyle(fontWeight: FontWeight.w600))),
            ],
          ),
          content: Text('${_plateController.text} se agregó correctamente.', style: const TextStyle(height: 1.6)),
          actions: [ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Aceptar'))],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteVehicle(int vehicleId, String placa) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.warningColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.delete_outline, color: AppTheme.warningColor, size: 22),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text('Eliminar Vehículo', style: TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
        content: Text('¿Eliminar $placa de tu flota?', style: const TextStyle(height: 1.6)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar')),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await context.read<VehicleService>().deleteVehicle(vehicleId);
      setState(() => _loadVehicles());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$placa eliminado de tu flota'), backgroundColor: AppTheme.successColor),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Vehículos'),
        backgroundColor: AppTheme.surfaceColor,
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.05),
      ),
      body: FutureBuilder<List<VehicleModel>>(
        future: _vehiclesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 56, color: AppTheme.errorColor.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}', style: const TextStyle(fontSize: 14)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() => _loadVehicles()),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final vehicles = snapshot.data ?? [];

          if (vehicles.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.directions_car_outlined, size: 56, color: AppTheme.secondaryColor),
                  ),
                  const SizedBox(height: 16),
                  Text('No tienes vehículos', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('Agrega tu primer vehículo', style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _showAddVehicleDialog,
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text('Agregar Vehículo'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              final vehicle = vehicles[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: AppTheme.dividerColor, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Imagen del vehículo
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                      child: Image.network(
                        'https://www.dfsk.cl/media/eirjcmuc/tipos-de-vehiculos-electricos.webp',
                        height: 140,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 140,
                            color: AppTheme.secondaryColor.withOpacity(0.1),
                            child: Center(
                              child: Icon(Icons.directions_car, size: 48, color: AppTheme.secondaryColor),
                            ),
                          );
                        },
                      ),
                    ),
                    
                    // Información del vehículo
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.secondaryColor.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(Icons.directions_car, color: AppTheme.secondaryColor, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      vehicle.placa,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${vehicle.marca} ${vehicle.modelo}',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete, size: 18, color: AppTheme.errorColor),
                                        const SizedBox(width: 8),
                                        const Text('Eliminar'),
                                      ],
                                    ),
                                  ),
                                ],
                                onSelected: (value) {
                                  if (value == 'delete') {
                                    _deleteVehicle(vehicle.idVehiculo, vehicle.placa);
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Icon(Icons.palette, size: 16, color: AppTheme.textSecondary),
                                    const SizedBox(width: 6),
                                    Text(
                                      vehicle.color ?? 'No especificado',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.successColor.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.check_circle, size: 12, color: AppTheme.successColor),
                                    const SizedBox(width: 4),
                                    Text('Activo', style: TextStyle(fontSize: 11, color: AppTheme.successColor, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddVehicleDialog,
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  @override
  void dispose() {
    _plateController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _colorController.dispose();
    super.dispose();
  }
}
