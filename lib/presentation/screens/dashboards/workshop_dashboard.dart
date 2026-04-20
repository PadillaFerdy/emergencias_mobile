// ============================================================
// lib/presentation/screens/dashboards/workshop_dashboard.dart
// Dashboard para TALLER - Gestiona técnicos y estadísticas
// ============================================================

import 'package:flutter/material.dart';
import '../../../config/app_theme.dart';

class WorkshopDashboard extends StatelessWidget {
  const WorkshopDashboard({Key? key}) : super(key: key);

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
                colors: [AppTheme.tertiaryColor, AppTheme.tertiaryColor.withOpacity(0.7)],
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
                  child: const Icon(Icons.business, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bienvenido Taller',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Gestiona tu equipo',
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

          // Estadísticas de Técnicos
          Text('Equipo de Técnicos', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.engineering,
                  label: 'Total Técnicos',
                  value: '3',
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.check_circle,
                  label: 'Disponibles',
                  value: '2',
                  color: AppTheme.successColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.directions_run,
                  label: 'En Ruta',
                  value: '1',
                  color: AppTheme.warningColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Gestión
          Text('Gestión de Taller', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          
          Column(
            children: [
              _ManagementTile(
                icon: Icons.group_add,
                title: 'Crear Técnico',
                subtitle: 'Agregar nuevo técnico al equipo',
                enabled: true,
              ),
              const SizedBox(height: 12),
              _ManagementTile(
                icon: Icons.list,
                title: 'Ver Técnicos',
                subtitle: 'Listar y gestionar equipo',
                enabled: true,
              ),
              const SizedBox(height: 12),
              _ManagementTile(
                icon: Icons.edit,
                title: 'Editar Técnico',
                subtitle: 'Actualizar datos de técnico',
                enabled: true,
              ),
              const SizedBox(height: 12),
              _ManagementTile(
                icon: Icons.delete,
                title: 'Eliminar Técnico',
                subtitle: 'Remover del equipo',
                enabled: true,
              ),
              const SizedBox(height: 12),
              _ManagementTile(
                icon: Icons.check_circle_outline,
                title: 'Cambiar Disponibilidad',
                subtitle: 'Marcar disponible/ocupado',
                enabled: true,
              ),
              const SizedBox(height: 12),
              _ManagementTile(
                icon: Icons.analytics,
                title: 'Reportes',
                subtitle: 'Estadísticas y rendimiento',
                enabled: false,
                reason: 'Próximamente',
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Info permisos
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.tertiaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.tertiaryColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.admin_panel_settings, color: AppTheme.tertiaryColor, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Permisos de Taller',
                        style: TextStyle(
                          color: AppTheme.tertiaryColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '✓ Crear técnicos\n✓ Editar técnicos\n✓ Cambiar disponibilidad\n✓ Ver asignaciones de equipo\n✗ NO crear incidentes\n✗ NO ver datos de clientes',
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

class _ManagementTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final String? reason;

  const _ManagementTile({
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
                      color: AppTheme.tertiaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      color: AppTheme.tertiaryColor,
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
