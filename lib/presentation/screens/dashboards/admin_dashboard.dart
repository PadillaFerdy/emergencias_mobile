// ============================================================
// lib/presentation/screens/dashboards/admin_dashboard.dart
// Dashboard para ADMIN - Acceso total al sistema
// ============================================================

import 'package:flutter/material.dart';
import '../../../config/app_theme.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({Key? key}) : super(key: key);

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
                colors: [AppTheme.errorColor, AppTheme.errorColor.withOpacity(0.7)],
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
                  child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bienvenido Administrador',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Control total del sistema',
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

          // Stats generales
          Text('Estadísticas Generales', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              _StatCard(
                icon: Icons.person,
                label: 'Clientes',
                value: '50',
                color: AppTheme.primaryColor,
              ),
              _StatCard(
                icon: Icons.engineering,
                label: 'Técnicos',
                value: '12',
                color: AppTheme.secondaryColor,
              ),
              _StatCard(
                icon: Icons.business,
                label: 'Talleres',
                value: '5',
                color: AppTheme.tertiaryColor,
              ),
              _StatCard(
                icon: Icons.warning,
                label: 'Incidentes',
                value: '127',
                color: AppTheme.warningColor,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Gestión de Sistema
          Text('Gestión del Sistema', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          
          Column(
            children: [
              _AdminTile(
                icon: Icons.people,
                title: 'Gestionar Usuarios',
                subtitle: 'Ver, crear, editar usuarios',
              ),
              const SizedBox(height: 12),
              _AdminTile(
                icon: Icons.business,
                title: 'Gestionar Talleres',
                subtitle: 'Crear y administrar talleres',
              ),
              const SizedBox(height: 12),
              _AdminTile(
                icon: Icons.engineering,
                title: 'Gestionar Técnicos',
                subtitle: 'Supervisar técnicos globalmente',
              ),
              const SizedBox(height: 12),
              _AdminTile(
                icon: Icons.warning,
                title: '📍 Ver Incidentes',
                subtitle: 'Monitoreo de todas las emergencias',
              ),
              const SizedBox(height: 12),
              _AdminTile(
                icon: Icons.assessment,
                title: 'Reportes Avanzados',
                subtitle: 'Análisis y estadísticas del sistema',
              ),
              const SizedBox(height: 12),
              _AdminTile(
                icon: Icons.settings,
                title: 'Configuración',
                subtitle: 'Ajustes del sistema',
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Info de seguridad
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.errorColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.errorColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.security, color: AppTheme.errorColor, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Permisos de Administrador',
                        style: TextStyle(
                          color: AppTheme.errorColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '✓ Acceso a TODOS los módulos\n✓ Crear/editar/eliminar usuarios\n✓ Ver reportes globales\n✓ Configurar sistema\n⚠ Usar con cuidado',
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _AdminTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        border: Border.all(color: AppTheme.dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: AppTheme.errorColor,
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
                        subtitle,
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios, size: 14, color: AppTheme.textTertiary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
