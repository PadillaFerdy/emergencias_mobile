// ============================================================
// lib/presentation/screens/incident_detail_screen.dart
// CU11: Detalles y Asignación de Técnicos - Diseño Fintech
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/incident_service.dart';
import '../../config/app_theme.dart';

class IncidentDetailScreen extends StatefulWidget {
  final IncidentModel incident;

  const IncidentDetailScreen({
    Key? key,
    required this.incident,
  }) : super(key: key);

  @override
  State<IncidentDetailScreen> createState() => _IncidentDetailScreenState();
}

class _IncidentDetailScreenState extends State<IncidentDetailScreen> {
  late Future<List<TecnicoModel>> _tecnicosFuture;
  TecnicoModel? _selectedTecnico;
  bool _isAssigning = false;

  @override
  void initState() {
    super.initState();
    _tecnicosFuture = context.read<IncidentService>().getTecnicosDisponibles(1);
  }

  Future<void> _assignTechnician() async {
    if (_selectedTecnico == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un técnico')),
      );
      return;
    }

    setState(() => _isAssigning = true);

    try {
      await context.read<IncidentService>().assignTechnicianToIncident(
            incidenteId: widget.incident.idIncidente,
            tecnicoId: _selectedTecnico!.idTecnico,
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
              const Expanded(child: Text('¡Técnico Asignado!', style: TextStyle(fontWeight: FontWeight.w600))),
            ],
          ),
          content: Text('${_selectedTecnico!.nombre} está en camino.', style: const TextStyle(height: 1.6)),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );

      setState(() => _selectedTecnico = null);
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
              const Expanded(child: Text('Error', style: TextStyle(fontWeight: FontWeight.w600))),
            ],
          ),
          content: SingleChildScrollView(child: Text('$e', style: const TextStyle(fontFamily: 'monospace', fontSize: 12))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
          ],
        ),
      );
    } finally {
      setState(() => _isAssigning = false);
    }
  }

  Color _getStateColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return AppTheme.warningColor;
      case 'en proceso':
        return AppTheme.secondaryColor;
      case 'atendido':
        return AppTheme.successColor;
      default:
        return AppTheme.textTertiary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Incidente #${widget.incident.idIncidente}'),
        backgroundColor: AppTheme.surfaceColor,
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.05),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Estado Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_getStateColor(widget.incident.estadoEnum), _getStateColor(widget.incident.estadoEnum).withOpacity(0.8)],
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
                    child: Icon(
                      widget.incident.estadoEnum.toLowerCase() == 'atendido' ? Icons.task_alt : Icons.schedule,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Estado Actual', style: TextStyle(fontSize: 13, color: Colors.white70, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 4),
                        Text(
                          widget.incident.estadoEnum.toUpperCase(),
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Información General
            Text('Información del Incidente', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: AppTheme.dividerColor)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _infoRow(context, 'ID Incidente', '#${widget.incident.idIncidente}', Icons.info_outline),
                    Divider(color: AppTheme.dividerColor, height: 16),
                    _infoRow(context, 'Vehículo', 'ID #${widget.incident.vehiculoId}', Icons.directions_car),
                    Divider(color: AppTheme.dividerColor, height: 16),
                    _infoRow(context, 'Cliente', 'ID #${widget.incident.clienteId}', Icons.person),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Ubicación
            Text('Ubicación de Emergencia', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.secondaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.secondaryColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.location_on, color: AppTheme.secondaryColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('La Paz, Bolivia', style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 3),
                        Text(
                          '${widget.incident.latitudEmergencia.toStringAsFixed(4)}, ${widget.incident.longitudEmergencia.toStringAsFixed(4)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Descripción
            if (widget.incident.descripcionTexto != null && widget.incident.descripcionTexto!.isNotEmpty) ...[
              Text('Descripción', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.disabledColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.dividerColor),
                ),
                child: Text(widget.incident.descripcionTexto!, style: const TextStyle(height: 1.6)),
              ),
              const SizedBox(height: 24),
            ],

            // Asignar Técnico
            Text('Asignar Técnico', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            FutureBuilder<List<TecnicoModel>>(
              future: _tecnicosFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Container(
                    height: 50,
                    decoration: BoxDecoration(color: AppTheme.disabledColor, borderRadius: BorderRadius.circular(12)),
                    child: const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                  );
                }

                if (snapshot.hasError) {
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.errorColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber, color: AppTheme.errorColor, size: 20),
                        const SizedBox(width: 12),
                        Expanded(child: Text('Error cargando técnicos', style: TextStyle(color: AppTheme.errorColor, fontSize: 13))),
                      ],
                    ),
                  );
                }

                final disponibles = (snapshot.data ?? []).where((t) => t.disponible).toList();

                if (disponibles.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.warningColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.warningColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info, color: AppTheme.warningColor, size: 20),
                        const SizedBox(width: 12),
                        Expanded(child: Text('Sin técnicos disponibles', style: TextStyle(color: AppTheme.warningColor, fontSize: 13))),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppTheme.disabledColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.dividerColor),
                      ),
                      child: DropdownButton<TecnicoModel>(
                        value: _selectedTecnico,
                        isExpanded: true,
                        underline: const SizedBox(),
                        hint: const Text('Selecciona un técnico', style: TextStyle(fontWeight: FontWeight.w500)),
                        items: disponibles
                            .map((t) => DropdownMenuItem(
                              value: t,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(Icons.engineering, color: AppTheme.primaryColor, size: 18),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(t.nombre, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                          Text(t.especialidad, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ))
                            .toList(),
                        onChanged: (value) => setState(() => _selectedTecnico = value),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _isAssigning ? null : _assignTechnician,
                        icon: _isAssigning
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                            : const Icon(Icons.engineering, size: 20),
                        label: Text(_isAssigning ? 'Asignando...' : 'Asignar Técnico', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(value, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}
