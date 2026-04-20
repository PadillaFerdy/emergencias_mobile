// ============================================================
// lib/presentation/screens/incidents_screen.dart
// CU7: Reporte de Incidentes - Diseño Fintech Moderno
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/vehicle_service.dart';
import '../../core/services/incident_service.dart';
import '../../config/api_config.dart';
import '../../config/app_theme.dart';

class IncidentsScreen extends StatefulWidget {
  const IncidentsScreen({Key? key}) : super(key: key);

  @override
  State<IncidentsScreen> createState() => _IncidentsScreenState();
}

class _IncidentsScreenState extends State<IncidentsScreen> {
  final _descriptionController = TextEditingController();
  
  String _selectedType = 'avería';
  int? _selectedVehicleId;
  late Future<List<VehicleModel>> _vehiclesFuture;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _vehiclesFuture = context.read<VehicleService>().getMyVehicles();
  }

  Future<void> _reportIncident() async {
    if (_selectedVehicleId == null ||
        _descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos requeridos')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final incident = await context.read<IncidentService>().createIncident(
            vehiculoId: _selectedVehicleId!,
            latitud: -17.8252,
            longitud: -63.1584,
            descripcion: _descriptionController.text,
            tipoIncidente: _selectedType,
          );

      if (!mounted) return;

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
                child: const Icon(Icons.check_circle, color: AppTheme.successColor, size: 24),
              ),
              const SizedBox(width: 12),
              const Text('¡Incidente Reportado!', style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          content: Text(
            'Incidente #${incident.idIncidente} registrado correctamente.\n\nNuestro equipo técnico se pondrá en contacto pronto.',
            style: const TextStyle(height: 1.6),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
                _descriptionController.clear();
                setState(() => _selectedVehicleId = null);
              },
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.errorColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.error_outline, color: AppTheme.errorColor, size: 24),
              ),
              const SizedBox(width: 12),
              const Text('Error al Reportar', style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          content: SingleChildScrollView(
            child: Text('$e', style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
          ],
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportar Emergencia'),
        backgroundColor: AppTheme.surfaceColor,
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.05),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.primaryColor.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Reporta tu emergencia',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Cuéntanos qué sucedió',
                          style: TextStyle(fontSize: 13, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Tipo de Incidente
            Text('Tipo de Incidente', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppTheme.disabledColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.dividerColor),
              ),
              child: DropdownButton<String>(
                value: _selectedType,
                isExpanded: true,
                underline: const SizedBox(),
                items: ['avería', 'accidente', 'falla_mecánica', 'otro']
                    .map((type) => DropdownMenuItem(
                      value: type,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(type.replaceAll('_', ' ').toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w500)),
                      ),
                    ))
                    .toList(),
                onChanged: (value) => setState(() => _selectedType = value ?? 'avería'),
              ),
            ),
            const SizedBox(height: 24),

            // Vehículo
            Text('Vehículo Afectado', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            FutureBuilder<List<VehicleModel>>(
              future: _vehiclesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppTheme.disabledColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                  );
                }

                final vehicles = snapshot.data ?? [];
                if (vehicles.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.errorColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: AppTheme.errorColor, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Debes registrar un vehículo primero',
                            style: TextStyle(color: AppTheme.errorColor, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.disabledColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.dividerColor),
                  ),
                  child: DropdownButton<int>(
                    value: _selectedVehicleId,
                    isExpanded: true,
                    underline: const SizedBox(),
                    hint: const Text('Selecciona vehículo', style: TextStyle(fontWeight: FontWeight.w500)),
                    items: vehicles
                        .map((v) => DropdownMenuItem(
                          value: v.idVehiculo,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text('${v.placa} - ${v.marca} ${v.modelo}', style: const TextStyle(fontWeight: FontWeight.w500)),
                          ),
                        ))
                        .toList(),
                    onChanged: (value) => setState(() => _selectedVehicleId = value),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Ubicación
            Text('Ubicación de Emergencia', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.secondaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.secondaryColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.location_on, color: AppTheme.secondaryColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('La Paz, Bolivia', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        SizedBox(height: 3),
                        Text('-17.8252, -63.1584', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Descripción
            Text('Descripción Detallada', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            TextField(
              controller: _descriptionController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Describe lo que sucedió...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.dividerColor)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.dividerColor)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2)),
                filled: true,
                fillColor: AppTheme.disabledColor,
                contentPadding: const EdgeInsets.all(16),
              ),
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 32),

            // Botón Reportar
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _reportIncident,
                child: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                    : const Text('Reportar Emergencia', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.3)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }
}
