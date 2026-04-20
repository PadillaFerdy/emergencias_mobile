import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:emergencias_mobile/core/services/incident_service.dart';
import 'package:emergencias_mobile/core/services/storage_service.dart';

class TallerIncidentAssignmentScreen extends StatefulWidget {
  const TallerIncidentAssignmentScreen({Key? key}) : super(key: key);

  @override
  State<TallerIncidentAssignmentScreen> createState() =>
      _TallerIncidentAssignmentScreenState();
}

class _TallerIncidentAssignmentScreenState
    extends State<TallerIncidentAssignmentScreen> {
  List<IncidentModel> incidents = [];
  List<TecnicoModel> technicians = [];
  bool isLoading = true;
  String? selectedIncidentId;
  String? selectedTechnicianId;
  String? errorMessage;
  bool isAssigning = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final incidentService =
          Provider.of<IncidentService>(context, listen: false);

      // Cargar incidentes pendientes (sin técnico asignado)
      final pendingIncidents =
          await incidentService.getPendingIncidents();

      // Cargar técnicos disponibles del taller 1 (por ahora hardcodeado)
      // TODO: Obtener el ID del taller del usuario actual
      final allTechnicians =
          await incidentService.getTecnicosDisponibles(2);
      final availableTechnicians = allTechnicians
          .where((tech) => tech.disponible == true)
          .toList();

      setState(() {
        incidents = pendingIncidents;
        technicians = availableTechnicians;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Error al cargar datos: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _assignTechnician() async {
    if (selectedIncidentId == null || selectedTechnicianId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona un incidente y un técnico'),
          backgroundColor: Color(0xFFFF3B30),
        ),
      );
      return;
    }

    try {
      setState(() {
        isAssigning = true;
      });

      final incidentService =
          Provider.of<IncidentService>(context, listen: false);

      await incidentService.assignTechnicianToIncident(
        incidenteId: int.parse(selectedIncidentId!),
        tecnicoId: int.parse(selectedTechnicianId!),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Técnico asignado correctamente'),
          backgroundColor: Color(0xFF00D97E),
        ),
      );

      // Recargar datos
      setState(() {
        selectedIncidentId = null;
        selectedTechnicianId = null;
      });
      await _loadData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al asignar: $e'),
          backgroundColor: const Color(0xFFFF3B30),
        ),
      );
    } finally {
      setState(() {
        isAssigning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF005DD9),
        title: const Text('Asignar Técnicos', style: TextStyle(fontSize: 18)),
        elevation: 0,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0066FF)),
              ),
            )
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 48, color: Color(0xFFFF3B30)),
                        const SizedBox(height: 16),
                        Text(errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Color(0xFF4A5B7A), fontSize: 16)),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadData,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0066FF)),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sección: Seleccionar Incidente
                      const Text('Selecciona un Incidente',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0033A0))),
                      const SizedBox(height: 12),
                      if (incidents.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F7FF),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFFF3B30)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: Color(0xFF00D97E), size: 24),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Todos los incidentes tienen técnico asignado',
                                  style: TextStyle(
                                      color: Color(0xFF4A5B7A), fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFF00B4E6)),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white,
                          ),
                          child: DropdownButton<String>(
                            value: selectedIncidentId,
                            hint: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('Elige un incidente...',
                                  style: TextStyle(color: Color(0xFF4A5B7A))),
                            ),
                            isExpanded: true,
                            underline: const SizedBox(),
                            items: incidents.map((incident) {
                              final id = incident.idIncidente.toString();
                              final desc = incident.descripcionTexto ??
                                  'Sin descripción';
                              final prioridad = incident.prioridadEnum;
                              return DropdownMenuItem<String>(
                                value: id,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('Incidente #$id',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF0033A0))),
                                      Text(
                                          '${desc.length > 30 ? desc.substring(0, 30) + '...' : desc} (${prioridad.toUpperCase()})',
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF4A5B7A))),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedIncidentId = value;
                              });
                            },
                          ),
                        ),
                      const SizedBox(height: 24),

                      // Sección: Seleccionar Técnico
                      const Text('Selecciona un Técnico',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0033A0))),
                      const SizedBox(height: 12),
                      if (technicians.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F7FF),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFFF3B30)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.warning_amber_rounded,
                                  color: Color(0xFFFF3B30), size: 24),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'No hay técnicos disponibles',
                                  style: TextStyle(
                                      color: Color(0xFF4A5B7A), fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFF00B4E6)),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white,
                          ),
                          child: DropdownButton<String>(
                            value: selectedTechnicianId,
                            hint: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text('Elige un técnico...',
                                  style: TextStyle(color: Color(0xFF4A5B7A))),
                            ),
                            isExpanded: true,
                            underline: const SizedBox(),
                            items: technicians.map((tech) {
                              final id = tech.idTecnico.toString();
                              final nombre = tech.nombre;
                              final especialidad = tech.especialidad;
                              return DropdownMenuItem<String>(
                                value: id,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(nombre,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF0033A0))),
                                      Text(especialidad,
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF4A5B7A))),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedTechnicianId = value;
                              });
                            },
                          ),
                        ),
                      const SizedBox(height: 32),

                      // Botón de Asignar
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: isAssigning ? null : _assignTechnician,
                          icon: isAssigning
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                              Colors.white)),
                                )
                              : const Icon(Icons.check_circle),
                          label: Text(
                              isAssigning ? 'Asignando...' : 'Asignar Técnico',
                              style: const TextStyle(fontSize: 16)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0066FF),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Botón de Recargar
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: isLoading ? null : _loadData,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Recargar',
                              style: TextStyle(fontSize: 16)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00B4E6),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
