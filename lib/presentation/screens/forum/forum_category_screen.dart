// lib/presentation/screens/forum/forum_category_screen.dart

import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/forum_provider.dart';
import 'package:fixli_app/presentation/screens/forum/create_thread_screen.dart';
import 'package:fixli_app/presentation/screens/forum/thread_detail_screen.dart';
import 'package:fixli_app/presentation/widgets/empty_state_widget.dart';
import 'package:fixli_app/presentation/widgets/shimmer_list_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;

class ForumCategoryScreen extends ConsumerStatefulWidget {
  final String category;
  const ForumCategoryScreen({super.key, required this.category});

  @override
  ConsumerState<ForumCategoryScreen> createState() => _ForumCategoryScreenState();
}

class _ForumCategoryScreenState extends ConsumerState<ForumCategoryScreen> {
  @override
  void initState() {
    super.initState();
    // Nollställ sökning när man går in i en kategori
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(forumSearchProvider.notifier).state = '';
      ref.read(forumCategoryProvider.notifier).state = widget.category;
    });
  }

  @override
  Widget build(BuildContext context) {
    final threadsAsync = ref.watch(forumThreadsProvider);
    final user = ref.read(authProvider).user;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(widget.category, style: const TextStyle(fontSize: 16)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (user == null) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logga in för att skapa en tråd.')));
            return;
          }
          Navigator.push(context, MaterialPageRoute(builder: (_) => CreateThreadScreen(categories: [widget.category])));
        },
        backgroundColor: Colors.teal,
        icon: const Icon(Icons.create, color: Colors.white),
        label: const Text('Ny Tråd', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: threadsAsync.when(
        loading: () => const ShimmerListPlaceholder(),
        error: (e, s) => Center(child: Padding(padding: const EdgeInsets.all(16), child: Text('Fel: $e', textAlign: TextAlign.center))),
        data: (threads) {
          if (threads.isEmpty) {
            return const EmptyStateWidget(
              title: 'Tomt här inne',
              subtitle: 'Var den första att starta en diskussion!',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.refresh(forumThreadsProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: threads.length,
              itemBuilder: (ctx, index) {
                final thread = threads[index];
                return _ThreadCard(thread: thread);
              },
            ),
          );
        },
      ),
    );
  }
}

class _ThreadCard extends StatelessWidget {
  final Map<String, dynamic> thread;
  const _ThreadCard({required this.thread});

  @override
  Widget build(BuildContext context) {
    final user = thread['profiles'] ?? {'name': 'Okänd', 'profile_picture_url': null};
    final replyCount = (thread['_count_replies'] as List?)?.isNotEmpty == true
        ? thread['_count_replies'][0]['count']
        : 0;

    final lastActivity = DateTime.parse(thread['last_activity_at']);
    final created = DateTime.parse(thread['created_at']);
    final isBumped = lastActivity.difference(created).inMinutes > 1;
    final timeStr = timeago.format(lastActivity, locale: 'sv');

    // ✅ NYA FLAGGOR
    final bool isPinned = thread['is_pinned'] == true;
    final bool isLocked = thread['is_locked'] == true;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      surfaceTintColor: Colors.white,
      // ✅ Nålade trådar får en lätt gul nyans
      color: isPinned ? const Color(0xFFFFFDE7) : Colors.white,
      shape: isPinned ? RoundedRectangleBorder(side: const BorderSide(color: Colors.orangeAccent, width: 0.5), borderRadius: BorderRadius.circular(12)) : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => ThreadDetailScreen(threadId: thread['id'])));
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ VISA ICONS FÖR NÅLAD/LÅST
              if (isPinned || isLocked)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    children: [
                      if (isPinned) ...[
                        const Icon(Icons.push_pin, size: 14, color: Colors.orange),
                        const SizedBox(width: 4),
                        const Text('Nålad', style: TextStyle(fontSize: 11, color: Colors.orange, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                      ],
                      if (isLocked) ...[
                        const Icon(Icons.lock, size: 14, color: Colors.red),
                        const SizedBox(width: 4),
                        const Text('Låst', style: TextStyle(fontSize: 11, color: Colors.red, fontWeight: FontWeight.bold)),
                      ],
                    ],
                  ),
                ),

              // Rubrik
              Text(
                thread['title'] ?? 'Ingen rubrik',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),

              Text(
                thread['content'] ?? '',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 8),

              // Footer info
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Av: ${user['name']}',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),

                  Icon(Icons.chat_bubble_outline, size: 12, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text('$replyCount', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                  const SizedBox(width: 12),

                  Icon(Icons.access_time, size: 12, color: isBumped ? Colors.teal : Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(
                    isBumped ? 'Senast: $timeStr' : 'Skapad: $timeStr',
                    style: TextStyle(
                        fontSize: 11,
                        color: isBumped ? Colors.teal.shade700 : Colors.grey.shade600,
                        fontWeight: isBumped ? FontWeight.bold : FontWeight.normal
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}