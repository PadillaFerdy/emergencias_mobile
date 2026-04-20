// ============================================================
// lib/presentation/screens/notifications_screen.dart
// CU15: Notificaciones - Diseño Fintech Moderno
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/notification_service.dart';
import '../../config/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<NotificationModel>> _notificationsFuture;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() {
    _notificationsFuture = context.read<NotificationService>().getMyNotifications();
  }

  Future<void> _markAsRead(int notificationId) async {
    try {
      await context.read<NotificationService>().markAsRead(notificationId);
      setState(() => _loadNotifications());
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Color _getNotificationColor(String? tipo) {
    if (tipo == null) return AppTheme.primaryColor;
    final tipoLower = tipo.toLowerCase();
    if (tipoLower.contains('error') || tipoLower.contains('problema')) return AppTheme.errorColor;
    if (tipoLower.contains('exitoso') || tipoLower.contains('completado')) return AppTheme.successColor;
    if (tipoLower.contains('advertencia') || tipoLower.contains('alerta')) return AppTheme.warningColor;
    return AppTheme.primaryColor;
  }

  IconData _getNotificationIcon(String? tipo) {
    if (tipo == null) return Icons.notifications;
    final tipoLower = tipo.toLowerCase();
    if (tipoLower.contains('error') || tipoLower.contains('problema')) return Icons.error_outline;
    if (tipoLower.contains('exitoso') || tipoLower.contains('completado')) return Icons.check_circle_outline;
    if (tipoLower.contains('advertencia') || tipoLower.contains('alerta')) return Icons.warning_amber;
    return Icons.notifications;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        backgroundColor: AppTheme.surfaceColor,
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.05),
      ),
      body: RefreshIndicator(
        onRefresh: () async => setState(() => _loadNotifications()),
        child: FutureBuilder<List<NotificationModel>>(
          future: _notificationsFuture,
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
                      onPressed: () => setState(() => _loadNotifications()),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              );
            }

            final notifications = snapshot.data ?? [];

            if (notifications.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.tertiaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.notifications_off_outlined, size: 56, color: AppTheme.tertiaryColor),
                    ),
                    const SizedBox(height: 16),
                    Text('Sin notificaciones', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text('Estás al día', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              );
            }

            final unreadCount = notifications.where((n) => !n.leidoBoolean).length;

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: notifications.length + (unreadCount > 0 ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == 0 && unreadCount > 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.warningColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.fiber_manual_record, size: 6, color: AppTheme.warningColor),
                              const SizedBox(width: 6),
                              Text(
                                '$unreadCount sin leer',
                                style: TextStyle(fontSize: 11, color: AppTheme.warningColor, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final notificationIndex = unreadCount > 0 ? index - 1 : index;
                final notification = notifications[notificationIndex];
                final isRead = notification.leidoBoolean;
                final notifColor = _getNotificationColor(null);

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: isRead ? AppTheme.dividerColor : notifColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  color: isRead ? AppTheme.surfaceColor : notifColor.withOpacity(0.05),
                  child: InkWell(
                    onTap: () => _markAsRead(notification.idNotificacion),
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isRead ? AppTheme.disabledColor : notifColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              _getNotificationIcon(null),
                              color: isRead ? AppTheme.textTertiary : notifColor,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        notification.titulo,
                                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
                                          color: isRead ? AppTheme.textPrimary : AppTheme.textPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (!isRead) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: notifColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  notification.mensaje,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: isRead ? AppTheme.textSecondary : AppTheme.textPrimary,
                                    height: 1.4,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _formatDateTime(notification.fechaCreacion),
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: isRead ? AppTheme.textTertiary : AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isRead)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Icon(Icons.chevron_right, color: notifColor, size: 20),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Ahora mismo';
    } else if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return 'Hace ${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return 'Hace ${difference.inDays}d';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
