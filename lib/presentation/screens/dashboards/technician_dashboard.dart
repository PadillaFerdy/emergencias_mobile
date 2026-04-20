// ============================================================
// lib/presentation/screens/dashboards/technician_dashboard.dart
// Dashboard para TÉCNICO - Solo lectura de asignaciones
// ============================================================

import 'package:flutter/material.dart';
import '../../../config/app_theme.dart';

class TechnicianDashboard extends StatelessWidget {
  const TechnicianDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.secondaryColor, AppTheme.secondaryColor.withOpacity(0.7)],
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
                  child: const Icon(Icons.engineering, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bienvenido Técnico',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Visualiza tus asignaciones',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Estado
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.assignment_turned_in,
                  label: 'Completados',
                  value: '5',
                  color: AppTheme.successColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.timer,
                  label: 'En Progreso',
                  value: '2',
                  color: AppTheme.warningColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.pending_actions,
                  label: 'Pendientes',
                  value: '3',
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Opciones
          Text('Opciones Disponibles', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          
          Column(
            children: [
              _OptionTile(
                icon: Icons.assignment,
                title: 'Mis Asignaciones',
                subtitle: 'Ver todos mis incidentes asignados',
                enabled: true,
              ),
              const SizedBox(height: 12),
              _OptionTile(
                icon: Icons.info,
                title: 'Detalles del Incidente',
                subtitle: 'Ver información completa',
                enabled: true,
              ),
              const SizedBox(height: 12),
              _OptionTile(
                icon: Icons.edit,
                title: 'Editar Incidente',
                subtitle: 'Actualizar estado',
                enabled: false,
                reason: 'Disponible próximamente',
              ),
              const SizedBox(height: 12),
              _OptionTile(
                icon: Icons.check_circle,
                title: 'Marcar como Completado',
                subtitle: 'Finalizar incidente',
                enabled: false,
                reason: 'Disponible próximamente',
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Info permisos
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.secondaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.secondaryColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.lock, color: AppTheme.secondaryColor, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Permisos de Técnico',
                        style: TextStyle(
                          color: AppTheme.secondaryColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '✓ Ver asignaciones\n✓ Ver detalles\n✗ NO crear incidentes\n✗ NO asignar técnicos',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final String? reason;

  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.enabled = true,
    this.reason,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        border: Border.all(
          color: enabled ? AppTheme.dividerColor : AppTheme.dividerColor.withOpacity(0.5),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.6,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? () {} : null,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      color: AppTheme.secondaryColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          reason ?? subtitle,
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!enabled)
                    Icon(Icons.lock, size: 16, color: AppTheme.textTertiary),
                  if (enabled)
                    Icon(Icons.arrow_forward_ios, size: 14, color: AppTheme.textTertiary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
