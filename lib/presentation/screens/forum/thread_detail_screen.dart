// lib/presentation/screens/forum/thread_detail_screen.dart

import 'dart:io';
import 'package:fixli_app/data/repositories/forum_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/forum_provider.dart';
import 'package:fixli_app/presentation/screens/public_profile_screen.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';
import 'package:mime/mime.dart';

// ✅ LinkableText-klassen
class LinkableText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  const LinkableText({super.key, required this.text, this.style});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(!url.startsWith('http') ? 'https://$url' : url);
    try {
      if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final RegExp linkRegExp = RegExp(r'((https?:www\.)|(https?:\/\/)|(www\.))[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9]{1,6}(\/[-a-zA-Z0-9()@:%_\+.~#?&\/=]*)?', caseSensitive: false);
    final List<InlineSpan> spans = [];
    text.splitMapJoin(linkRegExp, onMatch: (m) {
      final url = m[0]!;
      spans.add(TextSpan(text: url, style: (style ?? const TextStyle()).copyWith(color: Colors.blue, decoration: TextDecoration.underline), recognizer: TapGestureRecognizer()..onTap = () => _launchURL(url)));
      return '';
    }, onNonMatch: (n) {
      spans.add(TextSpan(text: n, style: style));
      return '';
    });
    return RichText(text: TextSpan(children: spans, style: DefaultTextStyle.of(context).style));
  }
}

// Global key för att nå input-fältet
final GlobalKey<_ReplyInputState> _replyInputKey = GlobalKey();

class ThreadDetailScreen extends ConsumerStatefulWidget {
  final String threadId;
  const ThreadDetailScreen({super.key, required this.threadId});

  @override
  ConsumerState<ThreadDetailScreen> createState() => _ThreadDetailScreenState();
}

class _ThreadDetailScreenState extends ConsumerState<ThreadDetailScreen> {
  // ✅ SID-STATE
  int _currentPage = 1;
  static const int _pageSize = 20;

  void refreshData() {
    ref.refresh(threadDetailsProvider(widget.threadId));
    ref.refresh(threadRepliesPagedProvider(ThreadPageParams(threadId: widget.threadId, page: _currentPage)));
    ref.refresh(threadReplyCountProvider(widget.threadId));
  }

  void _changePage(int page) {
    setState(() {
      _currentPage = page;
    });
    // Scrolla upp när man byter sida? Kan läggas till om önskat.
  }

  @override
  Widget build(BuildContext context) {
    final threadAsync = ref.watch(threadDetailsProvider(widget.threadId));
    final repliesAsync = ref.watch(threadRepliesPagedProvider(ThreadPageParams(threadId: widget.threadId, page: _currentPage)));
    final totalRepliesAsync = ref.watch(threadReplyCountProvider(widget.threadId));

    final currentUser = ref.watch(authProvider).user;
    final isAdmin = currentUser?.isAdmin ?? false;

    // ✅ Hämta titeln dynamiskt om datan finns, annars 'Tråd'
    final threadTitle = threadAsync.value?['title'] ?? 'Tråd';
    final isLocked = threadAsync.value?['is_locked'] == true;
    final isPinned = threadAsync.value?['is_pinned'] == true;

    // ✅ Räkna ut antal sidor
    final totalReplies = totalRepliesAsync.asData?.value ?? 0;
    // Om det finns 0 svar är det ändå 1 sida (själva tråden + 0 svar)
    final totalPages = (totalReplies / _pageSize).ceil();
    final safeTotalPages = totalPages == 0 ? 1 : totalPages;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(threadTitle, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16)),
            if (safeTotalPages > 1)
              Text('Sida $_currentPage av $safeTotalPages', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          // ✅ ADMIN ACTIONS
          if (isAdmin)
            PopupMenuButton(
              icon: const Icon(Icons.admin_panel_settings),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'toggle_lock',
                  child: Text(isLocked ? 'Lås upp tråd' : 'Lås tråd'),
                ),
                PopupMenuItem(
                  value: 'toggle_pin',
                  child: Text(isPinned ? 'Avnåla tråd' : 'Nåla tråd'),
                ),
              ],
              onSelected: (val) async {
                if (val == 'toggle_lock') {
                  await locator<ForumRepository>().updateThreadStatus(threadId: widget.threadId, isLocked: !isLocked);
                } else if (val == 'toggle_pin') {
                  await locator<ForumRepository>().updateThreadStatus(threadId: widget.threadId, isPinned: !isPinned);
                }
                refreshData();
              },
            )
        ],
      ),
      body: threadAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) {
          if (e.toString().contains('PGRST116') || e.toString().contains('Bad state')) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.delete_forever, size: 60, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Den här tråden har tagits bort.', style: TextStyle(fontSize: 16, color: Colors.grey)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Gå tillbaka'),
                  )
                ],
              ),
            );
          }
          return Center(child: Text('Fel: $e'));
        },
        data: (thread) {
          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    refreshData();
                  },
                  child: ListView(
                    padding: const EdgeInsets.only(top: 8, bottom: 20),
                    children: [
                      // ✅ PAGINERING TOPP
                      if (safeTotalPages > 1)
                        _PaginationControls(currentPage: _currentPage, totalPages: safeTotalPages, onPageChanged: _changePage),

                      // --- HUVUDINLÄGG (OP) ---
                      // Visa bara OP på sida 1
                      if (_currentPage == 1)
                        _PostItem(
                          data: thread,
                          isThread: true,
                          currentUser: currentUser,
                          isAdmin: isAdmin,
                          onDelete: () => Navigator.pop(context),
                          onEdit: refreshData,
                          onQuote: (text, author) => _replyInputKey.currentState?.insertQuote(text, author),
                        ),

                      if (repliesAsync.asData?.value.isNotEmpty ?? false)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Text('KOMMENTARER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                        ),

                      // --- SVARSLISTA ---
                      repliesAsync.when(
                        loading: () => const Center(child: Padding(padding: EdgeInsets.all(20.0), child: CircularProgressIndicator())),
                        error: (e, s) => Padding(padding: const EdgeInsets.all(16), child: Text('Kunde inte ladda svar: $e')),
                        data: (replies) {
                          if (replies.isEmpty && _currentPage > 1) {
                            return const Padding(padding: EdgeInsets.all(20), child: Center(child: Text('Inga inlägg på denna sida.')));
                          }
                          return ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: replies.length,
                            itemBuilder: (ctx, index) => _PostItem(
                              data: replies[index],
                              isThread: false,
                              currentUser: currentUser,
                              isAdmin: isAdmin,
                              onDelete: () => refreshData(),
                              onEdit: refreshData,
                              onQuote: (text, author) => _replyInputKey.currentState?.insertQuote(text, author),
                            ),
                          );
                        },
                      ),

                      // ✅ PAGINERING BOTTEN
                      if (safeTotalPages > 1)
                        _PaginationControls(currentPage: _currentPage, totalPages: safeTotalPages, onPageChanged: _changePage),
                    ],
                  ),
                ),
              ),
              // --- SVARSRUTA ---
              // ✅ Visa bara om tråden inte är låst, eller om man är admin
              if (!isLocked || isAdmin)
                _ReplyInput(key: _replyInputKey, threadId: widget.threadId, onReplied: () {
                  // Om man svarar och det finns fler sidor, kanske man vill hoppa till sista?
                  // Enkel lösning: Uppdatera data. Om det blir en ny sida får användaren navigera dit.
                  ref.invalidate(threadReplyCountProvider(widget.threadId));
                  // Om vi är på sista sidan, ladda om den
                  if (_currentPage == safeTotalPages) {
                    ref.invalidate(threadRepliesPagedProvider(ThreadPageParams(threadId: widget.threadId, page: _currentPage)));
                  }
                })
              else
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.grey.shade200,
                  width: double.infinity,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock, size: 16, color: Colors.grey),
                      SizedBox(width: 8),
                      Text('Tråden är låst.', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                    ],
                  ),
                )
            ],
          );
        },
      ),
    );
  }
}

// ✅ UPPDATERAD PAGINERINGSKONTROLL (Pixel-säker)
class _PaginationControls extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final Function(int) onPageChanged;

  const _PaginationControls({required this.currentPage, required this.totalPages, required this.onPageChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      // ✅ FIX: FittedBox med scaleDown gör att knapparna krymper
      // istället för att skapa "overflow" om de inte får plats på bredden.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Föregående
            IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 14),
              onPressed: currentPage > 1 ? () => onPageChanged(currentPage - 1) : null,
            ),

            // Siffror
            if (currentPage > 2) ...[
              _PageBtn(page: 1, isCurrent: false, onTap: onPageChanged),
              const Text('...', style: TextStyle(color: Colors.grey)),
            ],

            if (currentPage > 1)
              _PageBtn(page: currentPage - 1, isCurrent: false, onTap: onPageChanged),

            _PageBtn(page: currentPage, isCurrent: true, onTap: onPageChanged),

            if (currentPage < totalPages)
              _PageBtn(page: currentPage + 1, isCurrent: false, onTap: onPageChanged),

            if (currentPage < totalPages - 1) ...[
              const Text('...', style: TextStyle(color: Colors.grey)),
              _PageBtn(page: totalPages, isCurrent: false, onTap: onPageChanged),
            ],

            // Nästa
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, size: 14),
              onPressed: currentPage < totalPages ? () => onPageChanged(currentPage + 1) : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _PageBtn extends StatelessWidget {
  final int page;
  final bool isCurrent;
  final Function(int) onTap;

  const _PageBtn({required this.page, required this.isCurrent, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(page),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isCurrent ? Colors.teal : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          '$page',
          style: TextStyle(
            color: isCurrent ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// ✅ Uppgraderad till Stateful för "Optimistisk Gilla"
class _PostItem extends StatefulWidget {
  final Map<String, dynamic> data;
  final bool isThread;
  final dynamic currentUser;
  final bool isAdmin;
  final VoidCallback onDelete;
  final VoidCallback onEdit; // ✅ Callback för redigering
  final Function(String, String) onQuote;

  const _PostItem({
    required this.data,
    required this.isThread,
    required this.currentUser,
    required this.isAdmin,
    required this.onDelete,
    required this.onEdit,
    required this.onQuote,
  });

  @override
  State<_PostItem> createState() => _PostItemState();
}

class _PostItemState extends State<_PostItem> {
  late bool _hasLiked;
  late int _likesCount;

  @override
  void initState() {
    super.initState();
    _initializeLikes();
  }

  @override
  void didUpdateWidget(covariant _PostItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) {
      _initializeLikes();
    }
  }

  void _initializeLikes() {
    final likesList = (widget.data['forum_likes'] as List?);
    _likesCount = likesList?.length ?? 0;
    _hasLiked = likesList?.any((l) => l['user_id'] == widget.currentUser?.id) ?? false;
  }

  // ✅ Helper för att se om URL är video
  bool _isVideo(String url) {
    final u = url.toLowerCase();
    return u.contains('.mp4') || u.contains('.mov') || u.contains('.avi') || u.contains('forum_vid');
  }

  // ✅ Öppna galleri
  void _openGallery(BuildContext context, List<dynamic> urls, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenGallery(urls: urls, initialIndex: initialIndex),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.data['profiles'] ?? {};
    final mediaUrls = (widget.data['image_urls'] as List?) ?? [];
    final isOwner = widget.currentUser?.id == widget.data['user_id'];

    final date = DateTime.parse(widget.data['created_at']);
    final dateStr = timeago.format(date, locale: 'sv');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade300, width: 0.5),
          bottom: BorderSide(color: Colors.grey.shade300, width: 0.5),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  if (user['id'] != null) Navigator.push(context, MaterialPageRoute(builder: (_) => PublicProfileScreen(userId: user['id'], userName: user['name'])));
                },
                child: CircleAvatar(
                  radius: 18,
                  backgroundImage: user['profile_picture_url'] != null ? NetworkImage(user['profile_picture_url']) : null,
                  child: user['profile_picture_url'] == null ? Text((user['name'] ?? '?')[0]) : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user['name'] ?? 'Anonym', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    // ✅ KIRURGISK FIX: Ändrat Row till Wrap för att förhindra overflow på Admin/Datum
                    Wrap(
                      children: [
                        if (user['is_admin'] == true)
                          const Text('Admin • ', style: TextStyle(fontSize: 11, color: Colors.teal, fontWeight: FontWeight.bold)),
                        Text(dateStr, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
              ),

              IconButton(
                icon: const Icon(Icons.format_quote, size: 20, color: Colors.grey),
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
                tooltip: 'Citera',
                onPressed: () => widget.onQuote(widget.data['content'] as String, user['name'] ?? 'Anonym'),
              ),
              const SizedBox(width: 16),

              // ✅ MENY MED REDIGERA
              PopupMenuButton(
                icon: const Icon(Icons.more_horiz, size: 20, color: Colors.grey),
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
                itemBuilder: (context) => [
                  if (isOwner) const PopupMenuItem(value: 'edit', child: Text('Redigera')),
                  if (isOwner || widget.isAdmin) const PopupMenuItem(value: 'delete', child: Text('Radera', style: TextStyle(color: Colors.red))),
                  if (!isOwner) const PopupMenuItem(value: 'report', child: Text('Rapportera')),
                ],
                onSelected: (val) async {
                  // ✅ HANTERA REDIGERING
                  if (val == 'edit') {
                    await showDialog(
                      context: context,
                      builder: (_) => _EditPostDialog(
                        isThread: widget.isThread,
                        initialContent: widget.data['content'],
                        initialTitle: widget.isThread ? widget.data['title'] : null,
                        threadId: widget.isThread ? widget.data['id'] : null,
                        replyId: widget.isThread ? null : widget.data['id'],
                      ),
                    );
                    widget.onEdit(); // Uppdatera vyn
                  }

                  if (val == 'delete') {
                    final confirm = await showDialog(context: context, builder: (c) => AlertDialog(title: const Text('Radera?'), actions: [TextButton(onPressed: ()=>Navigator.pop(c, true), child: const Text('Ja'))]));
                    if (confirm == true) {
                      if (widget.isThread) {
                        await locator<ForumRepository>().deleteThread(widget.data['id'], mediaUrls);
                      } else {
                        await locator<ForumRepository>().deleteReply(widget.data['id'], mediaUrls);
                      }
                      widget.onDelete();
                    }
                  }
                  if (val == 'report') {
                    final reasonCtrl = TextEditingController();
                    await showDialog(context: context, builder: (c) => AlertDialog(
                      title: const Text('Rapportera inlägg'),
                      content: TextField(controller: reasonCtrl, decoration: const InputDecoration(hintText: 'Orsak?')),
                      actions: [TextButton(onPressed: () async {
                        if (reasonCtrl.text.isNotEmpty) {
                          await locator<ForumRepository>().reportContent(reporterId: widget.currentUser.id, reason: reasonCtrl.text, threadId: widget.isThread ? widget.data['id'] : null, replyId: widget.isThread ? null : widget.data['id']);
                          Navigator.pop(c);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rapporterat.')));
                        }
                      }, child: const Text('Skicka'))],
                    ));
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (widget.isThread)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(widget.data['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ),

          _QuoteContentWidget(content: widget.data['content']),

          // ✅ MEDIA GALLERI
          if (mediaUrls.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: mediaUrls.length,
                itemBuilder: (ctx, i) {
                  final url = mediaUrls[i] as String;
                  final isVid = _isVideo(url);

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        if (isVid) {
                          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                        } else {
                          _openGallery(context, mediaUrls, i);
                        }
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: isVid
                            ? Container(
                          width: 200, color: Colors.black87,
                          child: const Center(child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.play_circle_fill, color: Colors.white, size: 40),
                              SizedBox(height: 8),
                              Text('Spela video', style: TextStyle(color: Colors.white, fontSize: 12))
                            ],
                          )),
                        )
                            : Image.network(url, fit: BoxFit.cover, width: 200),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 12),
          // Actions
          Row(
            children: [
              InkWell(
                onTap: () async {
                  if (widget.currentUser == null) return;
                  setState(() {
                    _hasLiked = !_hasLiked;
                    _likesCount += _hasLiked ? 1 : -1;
                  });
                  await locator<ForumRepository>().toggleLike(userId: widget.currentUser.id, threadId: widget.isThread ? widget.data['id'] : null, replyId: widget.isThread ? null : widget.data['id']);
                },
                child: Row(
                  children: [
                    Icon(_hasLiked ? Icons.thumb_up : Icons.thumb_up_alt_outlined, size: 18, color: _hasLiked ? Colors.teal : Colors.grey),
                    const SizedBox(width: 6),
                    Text(_likesCount > 0 ? '$_likesCount Gilla' : 'Gilla', style: TextStyle(fontSize: 13, color: _hasLiked ? Colors.teal : Colors.grey, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ✅ NY DIALOG FÖR ATT REDIGERA INLÄGG
class _EditPostDialog extends StatefulWidget {
  final bool isThread;
  final String initialContent;
  final String? initialTitle;
  final String? threadId;
  final String? replyId;

  const _EditPostDialog({
    required this.isThread,
    required this.initialContent,
    this.initialTitle,
    this.threadId,
    this.replyId,
  });

  @override
  State<_EditPostDialog> createState() => _EditPostDialogState();
}

class _EditPostDialogState extends State<_EditPostDialog> {
  late TextEditingController _contentCtrl;
  late TextEditingController _titleCtrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _contentCtrl = TextEditingController(text: widget.initialContent);
    _titleCtrl = TextEditingController(text: widget.initialTitle ?? '');
  }

  Future<void> _save() async {
    if (_contentCtrl.text.trim().isEmpty) return;
    if (widget.isThread && _titleCtrl.text.trim().isEmpty) return;

    setState(() => _isLoading = true);
    try {
      final repo = locator<ForumRepository>();

      if (widget.isThread && widget.threadId != null) {
        // Förutsätter att du har updateThread i din repo
        await repo.updateThread(
            threadId: widget.threadId!,
            title: _titleCtrl.text.trim(),
            content: _contentCtrl.text.trim()
        );
      } else if (!widget.isThread && widget.replyId != null) {
        // Förutsätter att du har updateReply i din repo
        await repo.updateReply(
            replyId: widget.replyId!,
            content: _contentCtrl.text.trim()
        );
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fel vid uppdatering: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.isThread ? 'Redigera Tråd' : 'Redigera Svar',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            if (widget.isThread) ...[
              TextField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                  labelText: 'Rubrik',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(height: 16),
            ],

            TextField(
              controller: _contentCtrl,
              maxLines: 5,
              minLines: 3,
              decoration: InputDecoration(
                labelText: 'Innehåll',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Avbryt', style: TextStyle(color: Colors.grey)),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Spara'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

// ✅ HELSKÄRMS-GALLERI MED FÖRE/EFTER-SLIDER
class _FullScreenGallery extends StatefulWidget {
  final List<dynamic> urls;
  final int initialIndex;
  const _FullScreenGallery({required this.urls, required this.initialIndex});

  @override
  State<_FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<_FullScreenGallery> {
  late PageController _pageCtrl;
  late int _currentIndex;
  bool _isCompareMode = false; // Aktiverar slidern

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageCtrl = PageController(initialPage: widget.initialIndex);
  }

  bool _isVideo(String url) {
    final u = url.toLowerCase();
    return u.contains('.mp4') || u.contains('.mov') || u.contains('.avi') || u.contains('forum_vid');
  }

  @override
  Widget build(BuildContext context) {
    // För jämförelse behöver vi minst 2 bilder och att nuvarande inte är sista
    final canCompare = widget.urls.length >= 2 && _currentIndex < widget.urls.length - 1 && !_isVideo(widget.urls[_currentIndex]) && !_isVideo(widget.urls[_currentIndex + 1]);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. INNEHÅLL (Slider eller vanlig bild)
          Center(
            child: _isCompareMode && canCompare
                ? BeforeAfterSlider(
              beforeImage: Image.network(widget.urls[_currentIndex], fit: BoxFit.contain),
              afterImage: Image.network(widget.urls[_currentIndex + 1], fit: BoxFit.contain),
            )
                : PageView.builder(
              controller: _pageCtrl,
              itemCount: widget.urls.length,
              onPageChanged: (i) => setState(() {
                _currentIndex = i;
                _isCompareMode = false; // Återställ vid swipe
              }),
              itemBuilder: (ctx, index) {
                final url = widget.urls[index];
                if (_isVideo(url)) {
                  return Center(
                    child: GestureDetector(
                      onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
                      child: const Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.play_circle_fill, color: Colors.white, size: 64),
                        SizedBox(height: 16),
                        Text('Tryck för att spela upp', style: TextStyle(color: Colors.white))
                      ]),
                    ),
                  );
                }
                return InteractiveViewer(child: Image.network(url, fit: BoxFit.contain));
              },
            ),
          ),

          // 2. KRYSS FÖR ATT STÄNGA (Alltid synligt)
          Positioned(
            top: 40,
            left: 20,
            child: CircleAvatar(
              radius: 22,
              backgroundColor: Colors.black.withOpacity(0.6),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.close, color: Colors.white, size: 26),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // 3. JÄMFÖR-KNAPP (Om möjligt)
          if (canCompare)
            Positioned(
              top: 40,
              right: 20,
              child: GestureDetector(
                onTap: () => setState(() => _isCompareMode = !_isCompareMode),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: _isCompareMode ? Colors.teal : Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(_isCompareMode ? Icons.view_carousel : Icons.compare, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        _isCompareMode ? 'Visa separat' : 'Jämför (Före/Efter)',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // 4. INDIKATOR (Antal bilder)
          if (!_isCompareMode)
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                  child: Text('${_currentIndex + 1} / ${widget.urls.length}', style: const TextStyle(color: Colors.white)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ✅ BEFORE/AFTER SLIDER
class BeforeAfterSlider extends StatefulWidget {
  final Widget beforeImage;
  final Widget afterImage;

  const BeforeAfterSlider({
    super.key,
    required this.beforeImage,
    required this.afterImage,
  });

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _sliderValue = 0.5;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            children: [
              // 1. EFTER-BILD (Ligger underst)
              Positioned.fill(child: widget.afterImage),

              // 2. FÖRE-BILD (Ligger överst, men klippt)
              Positioned.fill(
                child: ClipRect(
                  clipper: _SliderClipper(_sliderValue),
                  child: widget.beforeImage,
                ),
              ),

              // 3. HANDTAGET
              Positioned(
                left: width * _sliderValue - 1.5,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragUpdate: (details) {
                    setState(() {
                      final box = context.findRenderObject() as RenderBox;
                      final localPos = box.globalToLocal(details.globalPosition);
                      _sliderValue = (localPos.dx / width).clamp(0.0, 1.0);
                    });
                  },
                  child: Container(
                    width: 40, // Stor touch-yta
                    color: Colors.transparent,
                    child: Center(
                      child: Container(
                        width: 3,
                        color: Colors.white,
                        child: const Center(
                          child: CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.code, size: 16, color: Colors.teal),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 4. ETIKETTER
              Positioned(
                top: 10,
                left: 10,
                child: Opacity(
                  opacity: _sliderValue > 0.1 ? 1.0 : 0.0,
                  child: Container(padding: const EdgeInsets.all(4), color: Colors.black54, child: const Text("FÖRE", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Opacity(
                  opacity: _sliderValue < 0.9 ? 1.0 : 0.0,
                  child: Container(padding: const EdgeInsets.all(4), color: Colors.black54, child: const Text("EFTER", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SliderClipper extends CustomClipper<Rect> {
  final double value;
  _SliderClipper(this.value);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(0, 0, size.width * value, size.height);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Rect> oldClipper) => true;
}

class _QuoteContentWidget extends StatelessWidget {
  final String content;
  const _QuoteContentWidget({required this.content});

  @override
  Widget build(BuildContext context) {
    if (content.contains('> Ursprungligen postat av')) {
      final parts = content.split('\n');
      List<Widget> widgets = [];
      String currentQuote = '';
      String regularText = '';
      bool inQuote = false;

      for (var line in parts) {
        if (line.trim().startsWith('>')) {
          inQuote = true;
          currentQuote += '${line.replaceFirst('>', '').trim()}\n';
        } else {
          if (inQuote) {
            widgets.add(_buildQuoteBox(currentQuote));
            currentQuote = '';
            inQuote = false;
          }
          regularText += '$line\n';
        }
      }
      if (inQuote) widgets.add(_buildQuoteBox(currentQuote));
      if (regularText.isNotEmpty) widgets.add(_buildLinkableText(context, regularText));

      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: widgets);
    }
    return _buildLinkableText(context, content);
  }

  Widget _buildQuoteBox(String text) {
    String quoteBody = text;
    String? author;

    if (text.startsWith('Ursprungligen postat av')) {
      final split = text.split(':');
      if (split.length > 1) {
        author = split[0];
        quoteBody = text.substring(split[0].length + 1).trim();
      }
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (author != null)
            Text(author, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black54)),
          if (author != null) const SizedBox(height: 4),
          Text(quoteBody.trim(), style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildLinkableText(BuildContext context, String text) {
    return LinkableText(text: text.trim(), style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87));
  }
}

class _ReplyInput extends ConsumerStatefulWidget {
  final String threadId;
  final VoidCallback onReplied; // ✅ Callback för att veta när svar skickats
  const _ReplyInput({super.key, required this.threadId, required this.onReplied});

  @override
  ConsumerState<_ReplyInput> createState() => _ReplyInputState();
}

class _ReplyInputState extends ConsumerState<_ReplyInput> {
  final _ctrl = TextEditingController();
  final List<File> _images = [];
  bool _isSending = false;

  void insertQuote(String text, String author) {
    String cleanText = text.replaceAll(RegExp(r'^>.*', multiLine: true), '').trim();
    if (cleanText.length > 100) cleanText = '${cleanText.substring(0, 100)}...';

    final newText = '> Ursprungligen postat av $author:\n> $cleanText\n\n${_ctrl.text}';
    _ctrl.value = TextEditingValue(text: newText, selection: TextSelection.fromPosition(TextPosition(offset: newText.length)));
    FocusScope.of(context).requestFocus();
  }

  // ✅ Smarta väljare
  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickMultiImage();
    if (picked.isNotEmpty) setState(() => _images.addAll(picked.map((x) => File(x.path))));
  }

  Future<void> _pickVideo() async {
    final picked = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (picked != null) setState(() => _images.add(File(picked.path)));
  }

  Future<void> _pickBeforeAfter() async {
    final picked = await ImagePicker().pickMultiImage(limit: 2);
    if (picked.isNotEmpty) setState(() => _images.addAll(picked.map((x) => File(x.path))));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0,-2))]),
      child: SafeArea(
        child: Column(
          children: [
            if (_images.isNotEmpty)
              SizedBox(height: 60, child: ListView(scrollDirection: Axis.horizontal, children: _images.map((f) {
                final isVideo = lookupMimeType(f.path)?.startsWith('video') ?? false;

                return Padding(padding: const EdgeInsets.only(right:8), child: Stack(children: [
                  Container(
                    width: 60, height: 60,
                    decoration: BoxDecoration(
                        color: Colors.black12,
                        image: isVideo ? null : DecorationImage(image: FileImage(f), fit: BoxFit.cover)
                    ),
                    child: isVideo ? const Center(child: Icon(Icons.play_circle_fill, color: Colors.white)) : null,
                  ),
                  Positioned(right:0,child: GestureDetector(onTap:()=>setState(()=>_images.remove(f)),child:const Icon(Icons.cancel,color:Colors.white)))
                ]));
              }).toList())),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // ✅ Modern +Knapp
                PopupMenuButton<String>(
                  icon: const Icon(Icons.add_circle_outline, color: Colors.grey, size: 28),
                  onSelected: (val) {
                    if (val == 'img') _pickImage();
                    if (val == 'vid') _pickVideo();
                    if (val == 'ba') _pickBeforeAfter();
                  },
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(value: 'img', child: Row(children: [Icon(Icons.photo, color: Colors.grey), SizedBox(width:8), Text('Bilder')])),
                    const PopupMenuItem(value: 'vid', child: Row(children: [Icon(Icons.videocam, color: Colors.grey), SizedBox(width:8), Text('Video')])),
                    const PopupMenuItem(value: 'ba', child: Row(children: [Icon(Icons.compare, color: Colors.grey), SizedBox(width:8), Text('Före/Efter')])),
                  ],
                ),
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: const InputDecoration(hintText: 'Skriv ett svar...', border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                    maxLines: 4,
                    minLines: 1,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                IconButton(
                  icon: _isSending ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send, color: Colors.teal),
                  onPressed: _isSending ? null : () async {
                    if (_ctrl.text.trim().isEmpty && _images.isEmpty) return;
                    setState(() => _isSending = true);
                    try {
                      final user = ref.read(authProvider).user!;
                      await locator<ForumRepository>().createReply(threadId: widget.threadId, userId: user.id, content: _ctrl.text.trim(), images: _images);
                      _ctrl.clear();
                      setState(() => _images.clear());
                      FocusScope.of(context).unfocus();
                      widget.onReplied(); // ✅ Kallar på parent för refresh
                    } catch (e) {
                      // ✅ FIX: Fånga "Race Condition" om tråden raderas medan man skriver
                      if (e.toString().contains('foreign key') || e.toString().contains('violates foreign key')) {
                        if (mounted) {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (c) => AlertDialog(
                              title: const Text('Tråden borttagen'),
                              content: const Text('Det går inte att svara eftersom tråden har tagits bort av skaparen eller en administratör.'),
                              actions: [
                                TextButton(onPressed: () {
                                  Navigator.pop(c); // Stäng dialog
                                  Navigator.pop(context); // Gå tillbaka till listan
                                }, child: const Text('OK', style: TextStyle(color: Colors.teal))),
                              ],
                            ),
                          );
                        }
                      } else {
                        if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kunde inte skicka.')));
                      }
                    } finally {
                      if(mounted) setState(() => _isSending = false);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}