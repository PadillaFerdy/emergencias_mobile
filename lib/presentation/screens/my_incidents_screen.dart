// ============================================================
// lib/presentation/screens/my_incidents_screen.dart
// CU7: Mis Incidentes - Diseño Fintech Moderno
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/incident_service.dart';
import '../../config/app_theme.dart';
import 'incident_detail_screen.dart';

class MyIncidentsScreen extends StatefulWidget {
  const MyIncidentsScreen({Key? key}) : super(key: key);

  @override
  State<MyIncidentsScreen> createState() => _MyIncidentsScreenState();
}

class _MyIncidentsScreenState extends State<MyIncidentsScreen> {
  late Future<List<IncidentModel>> _incidentsFuture;

  @override
  void initState() {
    super.initState();
    _loadIncidents();
  }

  void _loadIncidents() {
    _incidentsFuture = context.read<IncidentService>().getMyIncidents();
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

  IconData _getStateIcon(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return Icons.pending_actions;
      case 'en proceso':
        return Icons.engineering;
      case 'atendido':
        return Icons.task_alt;
      default:
        return Icons.info;
    }
  }

  String _getStateLabel(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return 'Pendiente';
      case 'en proceso':
        return 'En Proceso';
      case 'atendido':
        return 'Atendido';
      default:
        return estado;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Incidentes'),
        backgroundColor: AppTheme.surfaceColor,
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.05),
      ),
      body: FutureBuilder<List<IncidentModel>>(
        future: _incidentsFuture,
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
                    onPressed: () => setState(() => _loadIncidents()),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final incidents = snapshot.data ?? [];

          if (incidents.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.inbox_outlined, size: 56, color: AppTheme.primaryColor),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No tienes incidentes',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tus reportes aparecerán aquí',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => setState(() => _loadIncidents()),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: incidents.length,
              itemBuilder: (context, index) {
                final incident = incidents[index];
                final stateColor = _getStateColor(incident.estadoEnum);
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: AppTheme.dividerColor, width: 1),
                  ),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => IncidentDetailScreen(incident: incident)),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: stateColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(_getStateIcon(incident.estadoEnum), color: stateColor, size: 22),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Incidente #${incident.idIncidente}',
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: stateColor.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        _getStateLabel(incident.estadoEnum),
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: stateColor),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.arrow_forward_ios, size: 16, color: AppTheme.textTertiary),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(Icons.directions_car, size: 16, color: AppTheme.textSecondary),
                              const SizedBox(width: 8),
                              Text('Vehículo #${incident.vehiculoId}', style: Theme.of(context).textTheme.bodySmall),
                              const SizedBox(width: 16),
                              Icon(Icons.location_on, size: 16, color: AppTheme.textSecondary),
                              const SizedBox(width: 8),
                              Text('${incident.latitudEmergencia.toStringAsFixed(2)}°', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                          if (incident.descripcionTexto != null && incident.descripcionTexto!.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              incident.descripcionTexto!.length > 80
                                  ? '${incident.descripcionTexto!.substring(0, 80)}...'
                                  : incident.descripcionTexto!,
                              style: Theme.of(context).textTheme.bodySmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
