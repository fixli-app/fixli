// lib/presentation/screens/notifications_screen.dart

import 'package:fixli_app/data/repositories/notification_repository.dart';
import 'package:fixli_app/data/repositories/request_repository.dart';
import 'package:fixli_app/presentation/providers/notification_provider.dart';
import 'package:fixli_app/presentation/screens/forum/thread_detail_screen.dart'; // ✅ TILLAGD IMPORT
import 'package:fixli_app/presentation/screens/news_screen.dart';
import 'package:fixli_app/presentation/widgets/detail_dialogs.dart';
import 'package:fixli_app/presentation/widgets/empty_state_widget.dart';
import 'package:fixli_app/presentation/widgets/shimmer_list_placeholder.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // Stream med alla notiser
    final notificationsAsync = ref.watch(notificationsProvider);
    // Stream med antal olästa (för att aktivera/inaktivera knappen)
    final unreadCountAsync = ref.watch(unreadNotificationCountProvider);

    // Beräkna onPressed dynamiskt utifrån om det finns olästa
    VoidCallback? buildMarkAllAsReadAction() {
      return unreadCountAsync.maybeWhen(
        data: (count) => count > 0
            ? () async {
          await ref.read(notificationActionsProvider).markAllAsRead();
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Alla aviseringar markerades som lästa.')),
          );
        }
            : null,
        orElse: () => null, // disabled när laddar/fel
      );
    }

    // Visa ev. liten badge med antalet olästa (diskret, stör ej UX)
    Widget buildMarkAllIcon() {
      final icon = const Icon(Icons.mark_email_read_outlined);
      return unreadCountAsync.when(
        data: (count) {
          if (count <= 0) return icon;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              icon,
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.error,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontSize: 10,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => icon,
        error: (_, __) => icon,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aviseringar'),
        actions: [
          IconButton(
            tooltip: 'Markera alla som lästa',
            onPressed: buildMarkAllAsReadAction(),
            icon: buildMarkAllIcon(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const ShimmerListPlaceholder(),
        error: (err, st) => Center(child: Text('Fel: $err')),
        data: (notifications) {
          // ✅ FIX: Flyttade RefreshIndicator så den omsluter både tomt läge och listan
          return RefreshIndicator(
            onRefresh: () async {
              // Anropar din metod för att hämta nya notiser från servern
              await ref.read(notificationActionsProvider).manualRefresh();
            },
            child: notifications.isEmpty
                ? LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: const Center(
                    child: EmptyStateWidget(
                      title: 'Inga aviseringar',
                      subtitle: 'När något händer i appen kommer du se det här.',
                    ),
                  ),
                ),
              ),
            )
                : ListView.builder(
              // ✅ FIX: Gör att man kan dra ner även om listan är kort
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: notifications.length,
              itemBuilder: (ctx, index) {
                final notification = notifications[index];

                // Bestäm ikon baserat på typ
                IconData leadingIcon = Icons.notifications;
                if (notification.articleId != null) leadingIcon = Icons.article_outlined;
                else if (notification.requestId != null) leadingIcon = Icons.work_outline;
                else if (notification.threadId != null) leadingIcon = Icons.forum_outlined; // ✅ Forum ikon

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: notification.isRead ? Colors.grey.shade200 : Colors.teal.shade100,
                    child: Icon(
                      leadingIcon,
                      color: notification.isRead ? Colors.grey : Colors.teal,
                    ),
                  ),
                  title: Text(
                    notification.title,
                    style: TextStyle(
                      fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(notification.body),
                  trailing: Text(
                    timeago.format(notification.createdAt, locale: 'sv'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  onTap: () async {
                    await locator<NotificationRepository>().markAsRead(notification.id);

                    if (notification.requestId != null) {
                      final requestRepo = locator<RequestRepository>();
                      final targetRequest = await requestRepo.getRequestById(notification.requestId!);

                      if (targetRequest != null && context.mounted) {
                        showRequestDetailDialog(context, targetRequest, ref);
                      } else if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Det länkade uppdraget kunde inte hittas.')),
                        );
                      }
                    }
                    else if (notification.articleId != null) {
                      if (context.mounted) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ArticleDetailScreen(articleId: notification.articleId!),
                          ),
                        );
                      }
                    }
                    // ✅ Hantera forum-notis
                    else if (notification.threadId != null) {
                      if (context.mounted) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ThreadDetailScreen(threadId: notification.threadId!),
                          ),
                        );
                      }
                    }
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}