// lib/presentation/screens/forum/forum_home_screen.dart

import 'dart:async';
import 'package:fixli_app/presentation/providers/forum_provider.dart';
import 'package:fixli_app/presentation/screens/forum/forum_category_screen.dart';
import 'package:fixli_app/presentation/screens/forum/thread_detail_screen.dart';
import 'package:fixli_app/presentation/widgets/shimmer_list_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timeago/timeago.dart' as timeago;

// ✅ NY PROVIDER: Hämtar statistik (trådar, inlägg) och senaste aktivitet per kategori
final forumCategoryStatsProvider = FutureProvider<Map<String, Map<String, dynamic>>>((ref) async {
  final client = Supabase.instance.client;

  // Hämta alla trådar med info om svar (count) och profil
  final response = await client
      .from('forum_threads')
      .select('*, profiles(name), forum_replies(count)');

  final Map<String, Map<String, dynamic>> stats = {};

  for (var thread in response) {
    final category = thread['category'] as String?;
    // ✅ IGNORERA Pinned-trådar för "Senaste tråd" i statistiken
    final isPinned = thread['is_pinned'] == true;

    if (category == null) continue;

    if (!stats.containsKey(category)) {
      stats[category] = {
        'thread_count': 0,
        'post_count': 0, // Trådstarten räknas som ett inlägg
        'latest_thread': null,
      };
    }

    // Uppdatera antal trådar
    stats[category]!['thread_count'] += 1;

    // Uppdatera antal inlägg (svar + själva tråden)
    int replies = 0;
    if (thread['forum_replies'] != null && (thread['forum_replies'] as List).isNotEmpty) {
      replies = (thread['forum_replies'] as List)[0]['count'] as int;
    }
    stats[category]!['post_count'] += (replies + 1);

    // Kolla om denna tråd är den senaste i kategorin (MEN BARA OM DEN INTE ÄR PINNED)
    if (!isPinned) {
      final currentLatest = stats[category]!['latest_thread'];
      final threadTime = DateTime.tryParse(thread['last_activity_at'] ?? thread['created_at']) ?? DateTime(2000);

      if (currentLatest == null) {
        stats[category]!['latest_thread'] = thread;
      } else {
        final latestTime = DateTime.tryParse(currentLatest['last_activity_at'] ?? currentLatest['created_at']) ?? DateTime(2000);
        if (threadTime.isAfter(latestTime)) {
          stats[category]!['latest_thread'] = thread;
        }
      }
    }
  }
  return stats;
});

class ForumHomeScreen extends ConsumerStatefulWidget {
  const ForumHomeScreen({super.key});

  @override
  ConsumerState<ForumHomeScreen> createState() => _ForumHomeScreenState();
}

class _ForumHomeScreenState extends ConsumerState<ForumHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  Timer? _debounce;
  List<Map<String, dynamic>> _searchResults = [];
  bool _isLoadingResults = false;

  final List<Map<String, dynamic>> categories = [
    {'name': 'Material bortskänkes / Återbruk'},
    {'name': 'Allmänt snack / Övrigt'},
    {'name': 'Flytt, Transport & Leverans'},
    {'name': 'Fordon, Maskin & Reparation'},
    {'name': 'Glas & Fönster'},
    {'name': 'IT-support & Teknikhjälp'},
    {'name': 'Lås & Säkerhet'},
    {'name': 'Läxhjälp & Lektioner'},
    {'name': 'Marknadsföring & Sociala Medier'},
    {'name': 'Montering & Ihopsättning'},
    {'name': 'Måleri, Tapetsering & Textil'},
    {'name': 'Rörmokeri & VVS'},
    {'name': 'Sanering & Skadedjur'},
    {'name': 'Snickeri & Bygg'},
    {'name': 'Städ & Hemvård'},
    {'name': 'Trädgård & Utemiljö'},
    {'name': 'Djur & Gårdshjälp'},
    {'name': 'El & Installation'},
    {'name': 'Event & Festhjälp'},
    {'name': 'Diverse & Övriga tjänster'},
  ];

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  // ✅ UPPDATERAD: Söker nu i CONTENT i både threads och replies
  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (query.trim().isEmpty) {
        if (mounted) {
          setState(() {
            _searchResults = [];
            _isLoadingResults = false;
          });
        }
        return;
      }

      setState(() => _isLoadingResults = true);

      final client = Supabase.instance.client;
      final Set<String> matchingThreadIds = {};

      try {
        // 1. Sök i Trådar
        try {
          final threadResults = await client
              .from('forum_threads')
              .select('id')
              .or('title.ilike.%$query%,content.ilike.%$query%');

          for (var item in threadResults) matchingThreadIds.add(item['id'].toString());
        } catch (e) {
          debugPrint('Error searching threads (title/content): $e');
        }

        // 2. Sök i Svar
        try {
          final replyResults = await client
              .from('forum_replies')
              .select('thread_id')
              .ilike('content', '%$query%');

          for (var item in replyResults) {
            if (item['thread_id'] != null) {
              matchingThreadIds.add(item['thread_id'].toString());
            }
          }
        } catch (e) {
          debugPrint('Error searching replies content: $e');
        }

        // 3. Sök efter Profiler
        try {
          final profileResults = await client
              .from('profiles')
              .select('id')
              .ilike('name', '%$query%');

          if (profileResults.isNotEmpty) {
            final userIds = profileResults.map((p) => p['id']).toList();

            final userThreads = await client
                .from('forum_threads')
                .select('id')
                .filter('user_id', 'in', userIds);
            for (var t in userThreads) matchingThreadIds.add(t['id'].toString());

            final userReplies = await client
                .from('forum_replies')
                .select('thread_id')
                .filter('user_id', 'in', userIds);
            for (var r in userReplies) {
              if(r['thread_id'] != null) matchingThreadIds.add(r['thread_id'].toString());
            }
          }
        } catch (e) {
          debugPrint('Error searching profiles: $e');
        }

        if (matchingThreadIds.isEmpty) {
          if (mounted) {
            setState(() {
              _searchResults = [];
              _isLoadingResults = false;
            });
          }
          return;
        }

        final finalData = await client
            .from('forum_threads')
            .select('*, profiles(*)')
            .filter('id', 'in', matchingThreadIds.toList())
            .order('last_activity_at', ascending: false);

        if (mounted) {
          setState(() {
            _searchResults = List<Map<String, dynamic>>.from(finalData);
            _isLoadingResults = false;
          });
        }
      } catch (e) {
        debugPrint('General search error: $e');
        if (mounted) setState(() => _isLoadingResults = false);
      }
    });
  }

  Future<void> _refreshData() async {
    ref.refresh(forumCategoryStatsProvider);
    return ref.refresh(latestActiveThreadsProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final latestThreadsAsync = ref.watch(latestActiveThreadsProvider);
    final categoryStatsAsync = ref.watch(forumCategoryStatsProvider); // Lyssna på stats
    final bool showSearchResults = _isSearching && _searchController.text.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.teal,
        title: _isSearching
            ? TextField(
          controller: _searchController,
          autofocus: true,
          style: const TextStyle(color: Colors.black),
          cursorColor: Colors.teal,
          onChanged: _onSearchChanged,
          decoration: const InputDecoration(
            hintText: 'Sök trådar, svar, namn...',
            hintStyle: TextStyle(color: Colors.grey),
            border: InputBorder.none,
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          textInputAction: TextInputAction.search,
        )
            : const Text('Forum & Community'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _searchResults.clear();
                }
              });
            },
          ),
        ],
      ),
      body: showSearchResults
          ? _buildLiveSearchResults()
          : _buildDefaultContent(latestThreadsAsync, categoryStatsAsync),
    );
  }

  Widget _buildLiveSearchResults() {
    if (_isLoadingResults) {
      return const Center(child: CircularProgressIndicator(color: Colors.teal));
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 48, color: Colors.grey),
            const SizedBox(height: 10),
            Text('Inga träffar på "${_searchController.text}"',
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 5),
            const Text('Sökningen letar i rubriker, innehåll och avsändare.',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final thread = _searchResults[index];
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 8),
          child: _LatestThreadRow(thread: thread),
        );
      },
    );
  }

  Widget _buildDefaultContent(AsyncValue latestThreadsAsync, AsyncValue<Map<String, Map<String, dynamic>>> categoryStatsAsync) {
    return RefreshIndicator(
      onRefresh: _refreshData,
      color: Colors.teal,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(12),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.whatshot, color: Colors.orange, size: 20),
                      SizedBox(width: 8),
                      Text('HETT JUST NU', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  latestThreadsAsync.when(
                    loading: () => const ShimmerListPlaceholder(itemCount: 1),
                    error: (e, s) => const SizedBox(),
                    data: (threads) {
                      if (threads.isEmpty) return const Text('Ingen aktivitet än.');
                      final list = threads as List<dynamic>;
                      return Column(
                        children: list.map((thread) => _LatestThreadRow(thread: thread as Map<String, dynamic>)).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: Colors.white,
              child: const Text('AVDELNINGAR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
            ),
          ),

          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                final catName = categories[index]['name'];

                // Hämta stats för denna kategori om de finns
                final stats = categoryStatsAsync.value?[catName];
                final threadCount = stats?['thread_count'] ?? 0;
                final postCount = stats?['post_count'] ?? 0;
                final latestThread = stats?['latest_thread'];

                return InkWell(
                  onTap: () {
                    ref.read(forumSearchProvider.notifier).state = '';
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ForumCategoryScreen(category: catName),
                      ),
                    );
                  },
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(bottom: BorderSide(color: Colors.black12, width: 0.5)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // VÄNSTER: Kategori + Statistik
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                catName,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$threadCount ämnen • $postCount inlägg',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),

                        // HÖGER: Senaste tråd info (om det finns)
                        if (latestThread != null) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 4,
                            child: InkWell(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ThreadDetailScreen(threadId: latestThread['id']))),
                              child: Container(
                                padding: const EdgeInsets.only(left: 8),
                                decoration: const BoxDecoration(
                                  border: Border(left: BorderSide(color: Colors.black12)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      latestThread['title'] ?? 'Utan rubrik',
                                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF004D40)),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'av ${latestThread['profiles']?['name'] ?? 'Okänd'}',
                                      style: const TextStyle(fontSize: 11, color: Colors.black54),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      timeago.format(DateTime.parse(latestThread['last_activity_at'] ?? latestThread['created_at']), locale: 'sv'),
                                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ] else ...[
                          const Expanded(flex: 4, child: SizedBox()) // Tom utfyllnad om ingen tråd finns
                        ],
                      ],
                    ),
                  ),
                );
              },
              childCount: categories.length,
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
        ],
      ),
    );
  }
}

class _LatestThreadRow extends StatelessWidget {
  final Map<String, dynamic> thread;
  const _LatestThreadRow({required this.thread});

  @override
  Widget build(BuildContext context) {
    final user = thread['profiles'] ?? {'name': 'Anonym'};
    final timeStr = timeago.format(DateTime.parse(thread['last_activity_at'] ?? thread['created_at']), locale: 'sv');

    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ThreadDetailScreen(threadId: thread['id']))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    thread['title'],
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF004D40)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text('Senast: $timeStr', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      const SizedBox(width: 4),
                      const Text('•', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      const SizedBox(width: 4),
                      Text('av ${user['name']}', style: const TextStyle(fontSize: 11, color: Colors.black87)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}