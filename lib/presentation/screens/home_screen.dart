// ============================================================
// lib/presentation/screens/home_screen.dart
// Pantalla Principal - Diseño Fintech Moderno
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/storage_service.dart';
import '../../config/app_theme.dart';
import 'login_screen.dart';
import 'vehicles_screen.dart';
import 'incidents_screen.dart';
import 'notifications_screen.dart';
import 'my_incidents_screen.dart';
import 'technician_assignments_screen.dart';
import 'dashboards/client_dashboard.dart';
import 'dashboards/technician_dashboard.dart';
import 'dashboards/workshop_dashboard.dart';
import 'dashboards/admin_dashboard.dart';
import 'taller_incident_assignment_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String? _userName;
  String? _userRole;
  late List<Widget> _pages;
  late List<BottomNavigationBarItem> _navItems;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final storage = context.read<StorageService>();
    final userName = await storage.getUserName();
    final userRole = await storage.getUserRol();
    
    setState(() {
      _userName = userName;
      _userRole = userRole;
      _initializePages();
    });
  }

  void _initializePages() {
    if (_userRole == 'tecnico') {
      // 🔧 VISTA TÉCNICO: 3 tabs
      _pages = [
        const TechnicianDashboard(),
        const TechnicianAssignmentsScreen(),
        const NotificationsScreen(),
      ];
      _navItems = const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
        BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Asignaciones'),
        BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notificaciones'),
      ];
    } else if (_userRole == 'taller') {
      // VISTA TALLER: 3 tabs
      _pages = [
        const WorkshopDashboard(),
        const TallerIncidentAssignmentScreen(),
        const NotificationsScreen(),
      ];
      _navItems = const [
        BottomNavigationBarItem(icon: Icon(Icons.business), label: 'Taller'),
        BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Asignaciones'),
        BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notificaciones'),
      ];
    } else if (_userRole == 'admin') {
      // 🛡️ VISTA ADMIN: 2 tabs
      _pages = [
        const AdminDashboard(),
        const NotificationsScreen(),
      ];
      _navItems = const [
        BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings), label: 'Admin'),
        BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notificaciones'),
      ];
    } else {
      // 👤 VISTA CLIENTE: 5 tabs
      _pages = [
        const ClientDashboard(),
        const VehiclesScreen(),
        const IncidentsScreen(),
        const MyIncidentsScreen(),
        const NotificationsScreen(),
      ];
      _navItems = const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
        BottomNavigationBarItem(icon: Icon(Icons.directions_car), label: 'Vehículos'),
        BottomNavigationBarItem(icon: Icon(Icons.warning), label: 'Reportar'),
        BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Mis Incidentes'),
        BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notificaciones'),
      ];
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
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
              child: const Icon(Icons.logout, color: AppTheme.warningColor, size: 22),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text('Cerrar Sesión', style: TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
        content: const Text('¿Estás seguro de que deseas cerrar sesión?', style: TextStyle(height: 1.6)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final storage = context.read<StorageService>();
      await storage.clearAll();

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('EmergenciasRápido', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            if (_userName != null)
              Text(
                'Hola, $_userName',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
              ),
          ],
        ),
        backgroundColor: AppTheme.surfaceColor,
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.05),
        actions: [
          PopupMenuButton<String>(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            itemBuilder: (BuildContext context) {
              return <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  enabled: false,
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppTheme.primaryColor, AppTheme.primaryColor.withOpacity(0.7)],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.person, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_userName ?? 'Usuario', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            const Text('Perfil de usuario', style: TextStyle(fontSize: 11, color: AppTheme.textTertiary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout, size: 18, color: AppTheme.errorColor),
                      const SizedBox(width: 12),
                      const Text('Cerrar Sesión'),
                    ],
                  ),
                ),
              ];
            },
            onSelected: (String value) {
              if (value == 'logout') {
                _handleLogout();
              }
            },
          ),
        ],
      ),
      body: _pages.isNotEmpty ? _pages[_selectedIndex] : const SizedBox(),
      bottomNavigationBar: _navItems.isNotEmpty ? BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.surfaceColor,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textTertiary,
        items: _navItems,
      ) : null,
    );
  }
}

class _DashboardPage extends StatelessWidget {
  const _DashboardPage();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner de bienvenida con gradiente
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryColor, AppTheme.primaryColor.withOpacity(0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.verified_user, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('Protección 24/7', style: TextStyle(fontSize: 13, color: Colors.white70, fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Servicio de Emergencias Vehiculares',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Asistencia rápida y confiable ante cualquier emergencia en la carretera',
                  style: TextStyle(fontSize: 13, color: Colors.white70, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Servicios rápidos
          Text('Servicios Rápidos', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildServiceCard(
                  icon: Icons.directions_car,
                  label: 'Vehículos',
                  color: AppTheme.secondaryColor,
                  context: context,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildServiceCard(
                  icon: Icons.warning,
                  label: 'Reportar',
                  color: AppTheme.warningColor,
                  context: context,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildServiceCard(
                  icon: Icons.notifications,
                  label: 'Notificaciones',
                  color: AppTheme.tertiaryColor,
                  context: context,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Información de contacto
          Text('Información de Contacto', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.successColor.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                _infoRow(Icons.phone, 'Línea Emergencias', '+591 2 1234567', context),
                const SizedBox(height: 14),
                Divider(color: AppTheme.dividerColor, height: 1),
                const SizedBox(height: 14),
                _infoRow(Icons.schedule, 'Disponibilidad', 'Abierto 24/7', context),
                const SizedBox(height: 14),
                Divider(color: AppTheme.dividerColor, height: 1),
                const SizedBox(height: 14),
                _infoRow(Icons.location_on, 'Cobertura', 'Toda la ciudad', context),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Seguridad
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.disabledColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.dividerColor),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.security, color: AppTheme.primaryColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Datos Seguros', style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 2),
                      const Text('Encriptación de extremo a extremo', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
                Icon(Icons.verified, color: AppTheme.successColor, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildServiceCard({
    required IconData icon,
    required String label,
    required Color color,
    required BuildContext context,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 28, color: color),
          ),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppTheme.textPrimary), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value, BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary)),
              const SizedBox(height: 2),
              Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
            ],
          ),
        ),
      ],
    );
  }
}

