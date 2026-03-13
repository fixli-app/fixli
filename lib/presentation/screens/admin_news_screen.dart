// lib/presentation/screens/admin_news_screen.dart

import 'dart:io';
import 'package:fixli_app/data/models/article_model.dart';
import 'package:fixli_app/data/remote/supa_database_service.dart';
import 'package:fixli_app/data/remote/supa_storage_service.dart';
import 'package:fixli_app/data/repositories/forum_repository.dart';
import 'package:fixli_app/data/repositories/request_repository.dart';
import 'package:fixli_app/presentation/providers/ad_provider.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/forum_provider.dart';
import 'package:fixli_app/presentation/providers/news_provider.dart';
import 'package:fixli_app/presentation/providers/request_provider.dart';
import 'package:fixli_app/presentation/screens/forum/thread_detail_screen.dart';
import 'package:fixli_app/presentation/screens/home_screen.dart'; // För att refresha banners
import 'package:fixli_app/presentation/screens/public_profile_screen.dart';
import 'package:fixli_app/presentation/widgets/detail_dialogs.dart';
import 'package:fixli_app/presentation/widgets/empty_state_widget.dart';
import 'package:fixli_app/presentation/widgets/shimmer_list_placeholder.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

// ✅ Helper för bilder
Widget _buildImage(String? imageUrl, {double? height, double? width}) {
  if (imageUrl == null) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8)),
      child: const Icon(Icons.article, color: Colors.grey, size: 40),
    );
  }
  if (imageUrl.startsWith('http')) {
    return ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(imageUrl, height: height, width: width, fit: BoxFit.cover));
  } else {
    return ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(imageUrl), height: height, width: width, fit: BoxFit.cover));
  }
}

// ✅ HUVUDKLASSEN: Admin Dashboard
class AdminNewsScreen extends StatelessWidget {
  const AdminNewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4, // ✅ ÖKAT TILL 4 FLIKAR
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          title: const Text('Administrationsvy'),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            isScrollable: true, // För att få plats med 4 flikar snyggt
            tabs: [
              Tab(text: 'Förfrågningar', icon: Icon(Icons.verified_user_outlined)),
              Tab(text: 'Rapporter', icon: Icon(Icons.report_problem_outlined)),
              Tab(text: 'Nyheter', icon: Icon(Icons.newspaper)),
              Tab(text: 'Banners', icon: Icon(Icons.view_carousel)), // ✅ NY FLIK
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _AdRequestsTab(),
            _ReportsTab(),
            _NewsTab(),
            _AppBannersTab(), // ✅ NY TAB-VIEW
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// ✅ FLIK 4: APP BANNERS (NYTT)
// ============================================================================
class _AppBannersTab extends ConsumerWidget {
  const _AppBannersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bannersAsync = ref.watch(appBannersProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBannerUploadDialog(context, ref),
        icon: const Icon(Icons.add_photo_alternate, color: Colors.white),
        label: const Text('Ny Banner', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
      ),
      body: bannersAsync.when(
        loading: () => const ShimmerListPlaceholder(itemCount: 3),
        error: (e, s) => Center(child: Text('Fel: $e')),
        data: (banners) {
          if (banners.isEmpty) {
            return const EmptyStateWidget(
              title: 'Inga aktiva banners',
              subtitle: 'Lägg till en banner för att visa reklam.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: banners.length,
            itemBuilder: (context, index) {
              final banner = banners[index];
              final expires = DateTime.parse(banner['expires_at']);
              final timeLeft = expires.difference(DateTime.now()).inDays;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bannerbild
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      child: AspectRatio(
                        aspectRatio: 320 / 65, // Samma ratio som i Home
                        child: Image.network(
                          banner['image_url'],
                          fit: BoxFit.cover,
                          errorBuilder: (_,__,___) => Container(color: Colors.grey.shade300, child: const Icon(Icons.broken_image)),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (banner['link_url'] != null)
                                  Text(
                                    banner['link_url'],
                                    style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline, fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  )
                                else
                                  const Text('Ingen länk', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.timer, size: 14, color: timeLeft < 3 ? Colors.red : Colors.green),
                                    const SizedBox(width: 4),
                                    Text(
                                      timeLeft < 0 ? 'Utgången' : '$timeLeft dagar kvar',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: timeLeft < 3 ? Colors.red : Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (c) => AlertDialog(
                                  title: const Text('Ta bort banner?'),
                                  actions: [
                                    TextButton(onPressed: ()=>Navigator.pop(c, false), child: const Text('Avbryt')),
                                    TextButton(onPressed: ()=>Navigator.pop(c, true), child: const Text('Ta bort', style: TextStyle(color: Colors.red))),
                                  ],
                                ),
                              );

                              if (confirm == true) {
                                final db = locator<SupaDatabaseService>();
                                final storage = locator<SupaStorageService>();

                                // Radera bild från storage och rad från DB
                                await storage.deleteBannerImage(banner['image_url']);
                                await db.deleteAppBanner(banner['id']);

                                ref.invalidate(appBannersProvider);
                              }
                            },
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showBannerUploadDialog(BuildContext context, WidgetRef ref) {
    File? selectedImage;
    final linkController = TextEditingController();
    final daysController = TextEditingController(text: '30');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Ladda upp ny banner', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),

                GestureDetector(
                  onTap: () async {
                    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
                    if (picked != null) {
                      setModalState(() => selectedImage = File(picked.path));
                    }
                  },
                  child: Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                      image: selectedImage != null ? DecorationImage(image: FileImage(selectedImage!), fit: BoxFit.cover) : null,
                    ),
                    child: selectedImage == null
                        ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_photo_alternate, size: 30), Text('Välj Bild')]))
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Tips: Använd en bred bild (ca 5:1 ratio) för bästa resultat.', style: TextStyle(fontSize: 11, color: Colors.grey)),
                const SizedBox(height: 16),

                TextField(
                  controller: linkController,
                  decoration: const InputDecoration(labelText: 'Länk (valfritt)', prefixIcon: Icon(Icons.link), border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: daysController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Antal dagar aktiv', prefixIcon: Icon(Icons.calendar_today), border: OutlineInputBorder()),
                ),
                const SizedBox(height: 24),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, padding: const EdgeInsets.symmetric(vertical: 16)),
                  onPressed: () async {
                    if (selectedImage == null) return;

                    try {
                      Navigator.pop(context); // Stäng direkt
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Laddar upp banner...')));

                      final storage = locator<SupaStorageService>();
                      final db = locator<SupaDatabaseService>();

                      // 1. Ladda upp bild
                      final publicUrl = await storage.uploadBannerImage(file: selectedImage!);

                      // 2. Skapa post i DB
                      final days = int.tryParse(daysController.text) ?? 30;
                      await db.createAppBanner(
                        imageUrl: publicUrl,
                        linkUrl: linkController.text.trim().isEmpty ? null : linkController.text.trim(),
                        daysActive: days,
                      );

                      ref.invalidate(appBannersProvider); // Refresh
                      if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Banner publicerad!'), backgroundColor: Colors.green));

                    } catch (e) {
                      if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fel: $e'), backgroundColor: Colors.red));
                    }
                  },
                  child: const Text('Publicera Banner', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// ✅ FLIK 2: RAPPORTER (Uppdaterad för Forum)
// ============================================================================
class _ReportsTab extends ConsumerWidget {
  const _ReportsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(adminReportsProvider);

    return reportsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Fel: $e')),
      data: (reports) {
        if (reports.isEmpty) {
          return const EmptyStateWidget(
            title: 'Inga rapporter',
            subtitle: 'Allt verkar lugnt just nu.',
          );
        }

        return ListView.builder(
          itemCount: reports.length,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          itemBuilder: (context, index) {
            return _ExpandableReportCard(report: reports[index]);
          },
        );
      },
    );
  }
}

// ✅ Expanderbart kort för Rapporter
class _ExpandableReportCard extends ConsumerStatefulWidget {
  final Map<String, dynamic> report;
  const _ExpandableReportCard({required this.report});

  @override
  ConsumerState<_ExpandableReportCard> createState() => _ExpandableReportCardState();
}

class _ExpandableReportCardState extends ConsumerState<_ExpandableReportCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final requestData = report['requests'];
    final reportedUser = report['reported_user'];

    // ✅ NYTT: Forum-data
    final forumThreadId = report['forum_thread_id'];
    final forumReplyId = report['forum_reply_id'];

    final isUserReport = reportedUser != null;
    final isForumReport = forumThreadId != null || forumReplyId != null;

    final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.parse(report['created_at']));
    final proofImage = report['proof_image_path'];

    Color iconColor;
    Color bgColor;
    IconData iconData;
    String headerText;

    if (isUserReport) {
      iconColor = Colors.red;
      bgColor = Colors.red.shade50;
      iconData = Icons.person_off_outlined;
      headerText = 'RAPPORTERAD ANVÄNDARE';
    } else if (isForumReport) {
      iconColor = Colors.blue;
      bgColor = Colors.blue.shade50;
      iconData = Icons.forum_outlined;
      headerText = 'RAPPORTERAT FORUM-INLÄGG';
    } else {
      iconColor = Colors.orange.shade800;
      bgColor = Colors.orange.shade50;
      iconData = Icons.flag_outlined;
      headerText = 'RAPPORTERAT UPPDRAG';
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: Column(
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: iconColor.withOpacity(0.3)),
                      ),
                      child: Icon(iconData, color: iconColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            headerText,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: iconColor
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(dateStr, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade100,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text('Open', style: TextStyle(fontSize: 10, color: Colors.red.shade900, fontWeight: FontWeight.bold)),
                              ),
                              if (proofImage != null) ...[
                                const SizedBox(width: 8),
                                const Icon(Icons.image, size: 14, color: Colors.blueGrey),
                              ]
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(_isExpanded ? Icons.expand_less : Icons.expand_more, color: Colors.grey),
                  ],
                ),
              ),
            ),

            if (_isExpanded) ...[
              const Divider(height: 1),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                color: bgColor,
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, size: 16, color: iconColor),
                    const SizedBox(width: 8),
                    const Expanded(child: Text("Denna rapport kräver din uppmärksamhet.", style: TextStyle(fontSize: 12))),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Anledning:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text(
                      report['reason'] ?? 'Ingen orsak angiven',
                      style: const TextStyle(fontSize: 15, height: 1.4),
                    ),
                    const SizedBox(height: 20),

                    if (proofImage != null) ...[
                      const Text('BILDBEVIS:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(
                              builder: (_) => PhotoViewerScreen(imagePath: proofImage)
                          ));
                        },
                        child: Container(
                          height: 150,
                          width: double.infinity,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                              image: DecorationImage(
                                  image: NetworkImage(proofImage),
                                  fit: BoxFit.cover
                              )
                          ),
                          child: Container(
                            color: Colors.black26,
                            child: const Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.zoom_in, color: Colors.white),
                                  SizedBox(width: 8),
                                  Text('Klicka för att förstora', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // --- ANVÄNDAR-RAPPORT ---
                    if (isUserReport) ...[
                      _ReportTargetCard(
                        title: reportedUser['name'] ?? 'Okänd Användare',
                        subtitle: reportedUser['email'] ?? 'Ingen e-post',
                        imageUrl: reportedUser['profile_picture_url'],
                        icon: Icons.person,
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(
                              builder: (_) => PublicProfileScreen(
                                  userId: reportedUser['id'],
                                  userName: reportedUser['name'] ?? 'Användare'
                              )
                          ));
                        },
                      ),
                      const SizedBox(height: 12),
                      _BanButton(userId: reportedUser['id'], userName: reportedUser['name'], reportId: report['id']),
                    ],

                    // --- UPPDRAGS-RAPPORT ---
                    if (requestData != null) ...[
                      if (isUserReport) const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Center(child: Icon(Icons.arrow_downward, size: 16, color: Colors.grey))),

                      Consumer(
                          builder: (context, ref, _) {
                            return _ReportTargetCard(
                              title: requestData['title'] ?? 'Okänd titel',
                              subtitle: requestData['body'] ?? 'Ingen beskrivning',
                              imageUrl: requestData['image_path'],
                              icon: Icons.assignment,
                              isRequest: true,
                              onTap: () async {
                                final reqWithUser = await ref.read(requestByIdProvider(requestData['id']).future);
                                if (reqWithUser != null && context.mounted) {
                                  showRequestDetailDialog(context, reqWithUser, ref);
                                } else if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kunde inte ladda uppdraget (kanske raderat?)')));
                                }
                              },
                            );
                          }
                      ),
                    ],

                    // --- FORUM-RAPPORT (✅ NYTT) ---
                    if (isForumReport) ...[
                      const Padding(padding: EdgeInsets.only(bottom: 8), child: Text('Kopplat till forumet:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey))),
                      Consumer(
                          builder: (context, ref, _) {
                            final repo = locator<ForumRepository>();
                            final future = forumThreadId != null
                                ? repo.getThreadDetails(forumThreadId)
                                : Future.value(<String, dynamic>{});

                            return FutureBuilder<Map<String, dynamic>>(
                                future: future,
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState == ConnectionState.waiting) return const LinearProgressIndicator();
                                  if (snapshot.hasError) return const Text('Kunde inte ladda forumdata (kanske raderat?)', style: TextStyle(color: Colors.red));

                                  final data = snapshot.data ?? {};
                                  final title = data['title'] ?? 'Inlägg';
                                  final content = data['content'] ?? '...';
                                  final author = data['profiles'] != null ? data['profiles']['name'] : 'Okänd';

                                  return _ReportTargetCard(
                                    title: forumThreadId != null ? 'Tråd: $title' : 'Svar i forumet',
                                    subtitle: '"$content" \nAv: $author',
                                    icon: Icons.forum,
                                    onTap: () {
                                      if (forumThreadId != null) {
                                        Navigator.push(context, MaterialPageRoute(builder: (_) => ThreadDetailScreen(threadId: forumThreadId)));
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kan inte navigera till enskilda svar direkt än.')));
                                      }
                                    },
                                  );
                                }
                            );
                          }
                      ),
                      const SizedBox(height: 12),

                      OutlinedButton.icon(
                        icon: const Icon(Icons.delete_forever, size: 18),
                        label: Text(forumThreadId != null ? 'Radera Tråd' : 'Radera Svar'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                        onPressed: () async {
                          final confirm = await _showConfirmDialog(
                              context,
                              'Radera innehåll?',
                              'Detta tar bort inlägget permanent.',
                              confirmText: 'Radera',
                              isDestructive: true
                          );

                          if (confirm == true) {
                            try {
                              if (forumThreadId != null) {
                                await locator<ForumRepository>().deleteThread(forumThreadId, []);
                              } else if (forumReplyId != null) {
                                await locator<ForumRepository>().deleteReply(forumReplyId, []);
                              }

                              await locator<RequestRepository>().resolveReport(report['id']);
                              ref.invalidate(adminReportsProvider);

                              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Innehåll raderat.')));
                            } catch (e) {
                              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kunde inte radera (redan borta?).')));
                            }
                          }
                        },
                      ),
                    ],

                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.end,
                      children: [
                        if (!isUserReport && requestData != null)
                          OutlinedButton.icon(
                            icon: const Icon(Icons.delete_forever, size: 18),
                            label: const Text('Radera Uppdrag'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                            ),
                            onPressed: () async {
                              final confirm = await _showConfirmDialog(
                                  context,
                                  'Radera uppdrag?',
                                  'Detta tar bort uppdraget permanent.',
                                  confirmText: 'Radera',
                                  isDestructive: true
                              );

                              if (confirm == true) {
                                await locator<RequestRepository>().deleteRequest(requestData['id']);
                                await locator<RequestRepository>().resolveReport(report['id']);
                                ref.invalidate(adminReportsProvider);
                                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Uppdrag raderat.')));
                              }
                            },
                          ),

                        ElevatedButton.icon(
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text('Markera som löst'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            elevation: 1,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                          onPressed: () async {
                            await locator<RequestRepository>().resolveReport(report['id']);
                            ref.invalidate(adminReportsProvider);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<bool?> _showConfirmDialog(BuildContext context, String title, String content, {required String confirmText, bool isDestructive = false}) {
    return showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(onPressed: ()=>Navigator.pop(ctx, false), child: const Text('Avbryt')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: isDestructive ? Colors.red : Colors.teal),
              onPressed: ()=>Navigator.pop(ctx, true),
              child: Text(confirmText, style: const TextStyle(color: Colors.white)),
            ),
          ],
        )
    );
  }
}

class _BanButton extends ConsumerWidget {
  final String userId;
  final String? userName;
  final int reportId;

  const _BanButton({required this.userId, this.userName, required this.reportId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () async {
          final confirm = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Banna användare?'),
                content: Text('Vill du stänga av ${userName ?? 'användaren'} i 30 dagar?'),
                actions: [
                  TextButton(onPressed: ()=>Navigator.pop(ctx, false), child: const Text('Avbryt')),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: ()=>Navigator.pop(ctx, true),
                    child: const Text('Banna', style: TextStyle(color: Colors.white)),
                  ),
                ],
              )
          );

          if (confirm == true) {
            try {
              await locator<RequestRepository>().banUser(userId);
              await locator<RequestRepository>().resolveReport(reportId);
              ref.invalidate(adminReportsProvider);
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Användare bannad och utloggad.')));
            } catch (e) {
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kunde inte banna. Kontrollera rättigheter.'), backgroundColor: Colors.red));
            }
          }
        },
        icon: const Icon(Icons.block, size: 18),
        label: const Text('Banna Användare (30 dagar)'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red.shade50,
          foregroundColor: Colors.red,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 12),
          side: BorderSide(color: Colors.red.shade200),
        ),
      ),
    );
  }
}

class _ReportTargetCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? imageUrl;
  final IconData icon;
  final VoidCallback? onTap;
  final bool isRequest;

  const _ReportTargetCard({
    required this.title,
    required this.subtitle,
    this.imageUrl,
    required this.icon,
    this.onTap,
    this.isRequest = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.grey.shade50,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                  image: imageUrl != null ? DecorationImage(image: NetworkImage(imageUrl!), fit: BoxFit.cover) : null,
                ),
                child: imageUrl == null ? Icon(icon, color: Colors.grey) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isRequest)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 2),
                        child: Text('KOPPLAT TILL UPPDRAG', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.blueGrey, letterSpacing: 0.5)),
                      ),
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.black54), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdRequestsTab extends ConsumerWidget {
  const _AdRequestsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAdsAsync = ref.watch(pendingAdsProvider);
    final currentUser = ref.watch(authProvider).user;

    return pendingAdsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Fel: $e')),
      data: (ads) {
        if (ads.isEmpty) {
          return const EmptyStateWidget(
            title: 'Allt klart!',
            subtitle: 'Inga nya förfrågningar att granska just nu.',
          );
        }

        return ListView.builder(
          itemCount: ads.length,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          itemBuilder: (context, index) {
            final ad = ads[index];
            return _ExpandableAdCard(ad: ad, currentUser: currentUser);
          },
        );
      },
    );
  }
}

class _ExpandableAdCard extends ConsumerStatefulWidget {
  final Map<String, dynamic> ad;
  final dynamic currentUser;

  const _ExpandableAdCard({required this.ad, required this.currentUser});

  @override
  ConsumerState<_ExpandableAdCard> createState() => _ExpandableAdCardState();
}

class _ExpandableAdCardState extends ConsumerState<_ExpandableAdCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final ad = widget.ad;
    final dateStr = ad['created_at'] != null
        ? DateFormat('yyyy-MM-dd').format(DateTime.parse(ad['created_at']))
        : '';

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: Column(
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                        image: ad['logo_path'] != null
                            ? DecorationImage(image: NetworkImage(ad['logo_path']), fit: BoxFit.cover)
                            : null,
                      ),
                      child: ad['logo_path'] == null
                          ? const Icon(Icons.business, color: Colors.grey, size: 24)
                          : null,
                    ),
                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ad['title'] ?? 'Namnlöst',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(dateStr, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade100,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text('Pending', style: TextStyle(fontSize: 10, color: Colors.orange.shade900, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    Icon(_isExpanded ? Icons.expand_less : Icons.expand_more, color: Colors.grey),
                  ],
                ),
              ),
            ),

            if (_isExpanded) ...[
              const Divider(height: 1),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                color: Colors.orange.shade50,
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, size: 16, color: Colors.orange),
                    const SizedBox(width: 8),
                    const Expanded(child: Text("Granska uppgifterna noga innan godkännande.", style: TextStyle(fontSize: 12, color: Colors.deepOrange))),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailRow(icon: Icons.category, label: 'Kategori', value: ad['category']),
                    const SizedBox(height: 16),

                    const Text('Beskrivning:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Text(
                        ad['body'] ?? 'Ingen beskrivning.',
                        style: const TextStyle(fontSize: 14, height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          _DetailRow(icon: Icons.badge_outlined, label: 'Org.nummer', value: ad['org_number']),
                          const Divider(height: 20),
                          _DetailRow(icon: Icons.location_on_outlined, label: 'Stad', value: ad['city']),
                          const Divider(height: 20),
                          _DetailRow(icon: Icons.email_outlined, label: 'Email', value: ad['email']),
                          const Divider(height: 20),
                          _DetailRow(icon: Icons.phone_outlined, label: 'Telefon', value: ad['phone']),
                          const Divider(height: 20),
                          _DetailRow(icon: Icons.language, label: 'Hemsida', value: ad['website']),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Neka annons?'),
                                    content: const Text('Vill du ta bort denna förfrågan?'),
                                    actions: [
                                      TextButton(onPressed: ()=>Navigator.pop(ctx, false), child: const Text('Avbryt')),
                                      TextButton(onPressed: ()=>Navigator.pop(ctx, true), child: const Text('Neka', style: TextStyle(color: Colors.red))),
                                    ],
                                  )
                              );
                              if (confirm == true) {
                                await ref.read(adminAdActionsProvider).reject(ad['id']);
                                ref.invalidate(pendingAdsProvider);
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.close, size: 18),
                            label: const Text('Neka'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              if (widget.currentUser != null) {
                                await ref.read(adminAdActionsProvider).approve(ad['id'], widget.currentUser.id);
                                ref.invalidate(pendingAdsProvider);
                                ref.invalidate(adListProvider);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Godkänd!'), backgroundColor: Colors.green));
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              elevation: 1,
                            ),
                            icon: const Icon(Icons.check, size: 18),
                            label: const Text('Godkänn'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;

  const _DetailRow({required this.icon, required this.label, this.value});

  @override
  Widget build(BuildContext context) {
    final displayValue = (value == null || value!.isEmpty) ? '-' : value!;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.blueGrey),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(), style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(displayValue, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis, maxLines: 2),
            ],
          ),
        )
      ],
    );
  }
}

// ============================================================================
// ✅ FLIK 3: NYHETER
// ============================================================================
class _NewsTab extends ConsumerWidget {
  const _NewsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newsAsyncValue = ref.watch(newsListProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showArticleForm(context, ref),
        icon: const Icon(Icons.edit_note, color: Colors.white),
        label: const Text('Ny Artikel', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
      ),
      body: newsAsyncValue.when(
        loading: () => const ShimmerListPlaceholder(itemCount: 5),
        error: (error, _) => Center(child: Text('Fel vid laddning: $error')),
        data: (articles) {
          if (articles.isEmpty) {
            return const EmptyStateWidget(
              title: 'Inga nyheter att visa',
              subtitle: 'Klicka på knappen för att skriva en nyhet.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: articles.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final article = articles[index];
              return Material(
                elevation: 1,
                borderRadius: BorderRadius.circular(12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  leading: _buildImage(article.imageUrl, width: 60, height: 60),
                  title: Text(article.title, style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Publicerad: ${DateFormat('yyyy-MM-dd').format(article.createdAt)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Colors.blueGrey),
                        tooltip: 'Redigera',
                        onPressed: () => _showArticleForm(context, ref, article: article),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        tooltip: 'Radera',
                        onPressed: () => _confirmDelete(context, ref, article),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showArticleForm(BuildContext context, WidgetRef ref, {ArticleModel? article}) {
    final titleController = TextEditingController(text: article?.title);
    final contentController = TextEditingController(text: article?.content);
    File? selectedImage;
    bool deleteExistingImage = false;
    String? currentImageUrl = article?.imageUrl;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(0))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) => Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
              leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              title: Text(article == null ? 'Skapa Nyhet' : 'Redigera Nyhet', style: GoogleFonts.roboto(fontWeight: FontWeight.bold)),
              actions: [
                TextButton(
                  onPressed: () async {
                    final title = titleController.text.trim();
                    final content = contentController.text.trim();
                    if (title.isEmpty || content.isEmpty) return;

                    final notifier = ref.read(newsListProvider.notifier);
                    bool success;
                    if (article == null) {
                      success = await notifier.createArticle(title: title, content: content, imageFile: selectedImage);
                    } else {
                      success = await notifier.updateArticle(id: article.id, title: title, content: content, imageUrl: currentImageUrl, imageFile: selectedImage, deleteExistingImage: deleteExistingImage);
                    }
                    if (context.mounted) { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? 'Artikel sparad!' : 'Kunde inte spara.'))); }
                  },
                  child: const Text("SPARA", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                )
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () async {
                      final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
                      if (pickedFile != null) { setModalState(() { selectedImage = File(pickedFile.path); deleteExistingImage = false; }); }
                    },
                    child: Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                        image: (selectedImage != null)
                            ? DecorationImage(image: FileImage(selectedImage!), fit: BoxFit.cover)
                            : (currentImageUrl != null && !deleteExistingImage)
                            ? DecorationImage(image: NetworkImage(currentImageUrl!), fit: BoxFit.cover)
                            : null,
                      ),
                      child: (selectedImage == null && (currentImageUrl == null || deleteExistingImage))
                          ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined, size: 48, color: Colors.grey.shade400),
                          const SizedBox(height: 8),
                          Text("Lägg till omslagsbild", style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
                        ],
                      )
                          : Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                          icon: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.delete, color: Colors.red, size: 20)),
                          onPressed: () {
                            setModalState(() {
                              selectedImage = null;
                              deleteExistingImage = true;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  TextField(
                    controller: titleController,
                    style: GoogleFonts.merriweather(fontSize: 24, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      hintText: 'Skriv en rubrik...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: Colors.black26),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const Divider(thickness: 1, height: 30),

                  TextField(
                    controller: contentController,
                    style: GoogleFonts.openSans(fontSize: 16, height: 1.5),
                    maxLines: null,
                    minLines: 10,
                    decoration: const InputDecoration(
                      hintText: 'Börja skriva din artikel här...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: Colors.black26),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                  ),

                  SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 50),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, ArticleModel article) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Radera artikel?'),
        content: Text('Vill du ta bort "${article.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Avbryt')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(newsListProvider.notifier).deleteArticle(article.id);
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Artikel raderad!')));
            },
            child: const Text('Radera', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class PhotoViewerScreen extends StatelessWidget {
  final String imagePath;
  const PhotoViewerScreen({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: InteractiveViewer(
          child: Image.network(imagePath),
        ),
      ),
    );
  }
}