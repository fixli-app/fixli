// lib/presentation/screens/public_profile_screen.dart

import 'dart:io';
import 'dart:ui'; // ✅ Behövs för blur
import 'package:fixli_app/presentation/providers/auth_provider.dart'; // ✅ Behövs för att se vem inloggad är
import 'package:fixli_app/presentation/providers/rating_provider.dart';
import 'package:fixli_app/presentation/providers/request_provider.dart';
import 'package:fixli_app/presentation/screens/forum/thread_detail_screen.dart'; // ✅ Importerad för navigering
import 'package:fixli_app/presentation/widgets/detail_dialogs.dart';
import 'package:fixli_app/presentation/widgets/shimmer_list_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // ✅ Behövs för att hämta forumdata
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago; // ✅ För snygga datum

// ✅ PROIVDER: Hämta användarens startade trådar
final publicUserThreadsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, userId) async {
  final supabase = Supabase.instance.client;
  final response = await supabase
      .from('forum_threads')
      .select('*, _count_replies:forum_replies(count)') // Hämta antal svar också om möjligt, annars ta bort count delen
      .eq('user_id', userId)
      .order('created_at', ascending: false);
  return List<Map<String, dynamic>>.from(response);
});

// ✅ PROIVDER: Hämta användarens svar (och vilken tråd det hör till)
final publicUserRepliesProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, userId) async {
  final supabase = Supabase.instance.client;
  // Vi hämtar svaren och joinar med tråd-tabellen för att få trådens titel
  final response = await supabase
      .from('forum_replies')
      .select('*, thread:thread_id(*)')
      .eq('user_id', userId)
      .order('created_at', ascending: false)
      .limit(20); // Begränsa till senaste 20 för prestanda
  return List<Map<String, dynamic>>.from(response);
});

// ✅ NY PROVIDER: Kollar om användaren är en "Utvald Fixare" (har en godkänd annons)
final isFeaturedFixerProvider = FutureProvider.family<Map<String, dynamic>?, String>((ref, userId) async {
  final supabase = Supabase.instance.client;
  try {
    // Hämtar första godkända annonsen för denna användare
    final response = await supabase
        .from('sponsored_ads')
        .select('title, category')
        .eq('user_id', userId)
        .eq('status', 'approved')
        .maybeSingle();
    return response; // Returnerar null om ingen hittas, annars annonsdata (företagsnamn etc)
  } catch (e) {
    return null;
  }
});

class PublicProfileScreen extends ConsumerWidget {
  final String userId;
  final String userName;

  const PublicProfileScreen({super.key, required this.userId, required this.userName});

  Future<void> _launchUrl(String urlScheme, BuildContext context) async {
    final Uri uri = Uri.parse(urlScheme);
    if (!await launchUrl(uri)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kunde inte öppna $urlScheme'), backgroundColor: Colors.red),
      );
    }
  }

  // ✅ HJÄLPMETOD FÖR ATT BYGGA DEN BLURRADE KONTAKTINFON
  Widget _buildBlurredContactCard(BuildContext context) {
    return Card(
      child: Stack(
        alignment: Alignment.center,
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.phone_outlined, color: Colors.teal),
                  title: const Text('Telefonnummer'),
                  subtitle: const Text('070-123 45 67'),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.email_outlined, color: Colors.teal),
                  title: const Text('E-post'),
                  subtitle: const Text('exempel@epost.se'),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: const Column(
              children: [
                Icon(Icons.lock_outline, size: 30, color: Colors.teal),
                SizedBox(height: 8),
                Text(
                  'Informationen är dold',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                ),
                Text(
                  'Visas vid aktivt uppdrag ihop',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(publicUserProfileProvider(userId));
    final userRequestsAsync = ref.watch(userRequestsProvider(userId));

    // ✅ Lyssna på forum-data
    final userThreadsAsync = ref.watch(publicUserThreadsProvider(userId));
    final userRepliesAsync = ref.watch(publicUserRepliesProvider(userId));

    // ✅ Lyssna på "Utvald Fixare"-status
    final featuredFixerAsync = ref.watch(isFeaturedFixerProvider(userId));

    // ✅ HÄMTA INLOGGAD ANVÄNDARE FÖR ATT KOLLA RELATION
    final currentUserId = ref.watch(authProvider).user?.id;

    return Scaffold(
      appBar: AppBar(title: Text(userName)),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text('Fel: $err')),
        data: (profile) {
          final user = profile.user;
          final rating = profile.averageRating;
          final reviews = profile.allRatings;

          // ✅ LOGIK FÖR KONTAKTINFO:
          // 1. Är det min egen profil? -> Visa.
          // 2. Finns det ett pågående eller slutfört uppdrag där båda är inblandade? -> Visa.
          final isOwnProfile = currentUserId == userId;
          final requests = userRequestsAsync.asData?.value ?? [];
          final hasActiveAssignment = requests.any((r) =>
          (r.request.uploadedBy == currentUserId || r.request.fixerId == currentUserId) &&
              (r.request.status == 'in_progress' || r.request.status == 'completed')
          );
          final canSeeContact = isOwnProfile || hasActiveAssignment;

          ImageProvider? profileImage;
          if (user.profilePicturePath != null) {
            if(user.profilePicturePath!.startsWith('http')) {
              profileImage = NetworkImage(user.profilePicturePath!);
            } else {
              profileImage = FileImage(File(user.profilePicturePath!));
            }
          }

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundImage: profileImage,
                        child: profileImage == null ? const Icon(Icons.person, size: 40) : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, style: Theme.of(context).textTheme.headlineSmall),

                            if (user.location != null && user.location!.isNotEmpty)
                              Text(user.location!, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade600)),

                            // Visa Medlem sedan
                            if (user.createdAt != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2.0),
                                child: Text(
                                  'Medlem sedan ${DateFormat.yMMMM('sv_SE').format(user.createdAt!)}',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey.shade500,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),

                            _StarRatingDisplay(rating: rating.average, count: rating.count, showText: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              if (user.bio != null && user.bio!.isNotEmpty) ...[
                _SectionHeader('Om mig'),
                const SizedBox(height: 8),
                Text(user.bio!, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5)),
                const SizedBox(height: 24),
              ],

              _SectionHeader('Kontakt'),
              const SizedBox(height: 8),
              if (canSeeContact)
                Card(
                  child: Column(
                    children: [
                      if (user.phone != null && user.phone!.isNotEmpty)
                        ListTile(
                          leading: const Icon(Icons.phone_outlined, color: Colors.teal),
                          title: const Text('Telefonnummer'),
                          subtitle: Text(user.phone!),
                          onTap: () => _launchUrl('tel:${user.phone}', context),
                        ),
                      if (user.phone != null && user.phone!.isNotEmpty) const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.email_outlined, color: Colors.teal),
                        title: const Text('E-post'),
                        subtitle: Text(user.email),
                        onTap: () => _launchUrl('mailto:${user.email}', context),
                      ),
                    ],
                  ),
                )
              else
                _buildBlurredContactCard(context),

              const SizedBox(height: 24),

              // 1. OMDÖMEN
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: _SectionHeader('Omdömen (${reviews.length})'),
                  children: [
                    if (reviews.isEmpty)
                      const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 24.0), child: Text('Användaren har inga omdömen än.')))
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: reviews.length,
                        itemBuilder: (ctx, index) {
                          final ratingDetails = reviews[index];

                          // ✅ Hämta bild för den som recenserar
                          ImageProvider? raterImage;
                          final raterPic = ratingDetails.rater.profilePicturePath;
                          if (raterPic != null && raterPic.isNotEmpty) {
                            if (raterPic.startsWith('http')) {
                              raterImage = NetworkImage(raterPic);
                            } else {
                              raterImage = FileImage(File(raterPic));
                            }
                          }

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // ✅ KLICKBAR HEADER: Bild + Namn
                                  InkWell(
                                    onTap: () {
                                      // Navigera till recensentens profil
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => PublicProfileScreen(
                                            userId: ratingDetails.rater.id,
                                            userName: ratingDetails.rater.name,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 18,
                                          backgroundImage: raterImage,
                                          child: raterImage == null
                                              ? Text(ratingDetails.rater.name.isNotEmpty ? ratingDetails.rater.name[0] : '?', style: const TextStyle(fontWeight: FontWeight.bold))
                                              : null,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                  ratingDetails.rater.name,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                    decoration: TextDecoration.underline,
                                                    decorationColor: Colors.grey,
                                                  )
                                              ),
                                              Text(
                                                DateFormat('yyyy-MM-dd').format(ratingDetails.rating.createdAt),
                                                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            Text(ratingDetails.rating.ratingValue.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                            const SizedBox(width: 4),
                                            const Icon(Icons.star, color: Colors.amber, size: 20),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  // Uppdragstitel
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'Uppdrag: ${ratingDetails.requestTitle}',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey.shade700, fontStyle: FontStyle.italic),
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  // Kommentar
                                  if (ratingDetails.rating.comment != null && ratingDetails.rating.comment!.isNotEmpty)
                                    Text(
                                      ratingDetails.rating.comment!,
                                      style: const TextStyle(height: 1.4),
                                    )
                                  else
                                    const Text('Inget omdöme lämnat.', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8), // Mindre avstånd

              // 2. ANVÄNDARENS TIDIGARE UPPDRAG
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: _SectionHeader('Användarens tidigare uppdrag'),
                  children: [
                    userRequestsAsync.when(
                      loading: () => const ShimmerListPlaceholder(itemCount: 2),
                      error: (err, st) => const Text('Kunde inte ladda användarens uppdrag.'),
                      data: (requests) {
                        if (requests.isEmpty) {
                          return Center(child: Padding(padding: const EdgeInsets.symmetric(vertical: 24.0), child: Text('${user.name} har inga synliga uppdrag just nu.')));
                        }
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: requests.length,
                          itemBuilder: (ctx, index) {
                            final requestWithUser = requests[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              child: ListTile(
                                title: Text(requestWithUser.request.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text(requestWithUser.request.location),
                                trailing: _StatusDisplay(status: requestWithUser.request.status),
                                onTap: () => showRequestDetailDialog(context, requestWithUser, ref),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8), // Mindre avstånd

              // 3. STARTADE FORUMTRÅDAR
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: _SectionHeader('Startade forumtrådar'),
                  children: [
                    userThreadsAsync.when(
                      loading: () => const ShimmerListPlaceholder(itemCount: 1),
                      error: (e, s) => const SizedBox(),
                      data: (threads) {
                        if (threads.isEmpty) {
                          return const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Text('Inga startade trådar.')));
                        }
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: threads.length,
                          itemBuilder: (ctx, index) {
                            final thread = threads[index];
                            final date = DateTime.tryParse(thread['created_at'].toString()) ?? DateTime.now();
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              child: ListTile(
                                leading: const CircleAvatar(backgroundColor: Color(0xFFE0F2F1), child: Icon(Icons.article_outlined, color: Colors.teal)),
                                title: Text(
                                  thread['title'] ?? 'Rubrik saknas',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                subtitle: Text(
                                  '${thread['category'] ?? 'Allmänt'} • ${timeago.format(date, locale: 'sv')}',
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                ),
                                trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                                onTap: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => ThreadDetailScreen(threadId: thread['id'])));
                                },
                              ),
                            );
                          },
                        );
                      },
                    )
                  ],
                ),
              ),

              // 4. SENASTE FORUMSVAR (Sist)
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: _SectionHeader('Senaste forumsvar'),
                  children: [
                    userRepliesAsync.when(
                      loading: () => const ShimmerListPlaceholder(itemCount: 1),
                      error: (e, s) => const SizedBox(),
                      data: (replies) {
                        if (replies.isEmpty) {
                          return const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Text('Inga skrivna inlägg.')));
                        }
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: replies.length,
                          itemBuilder: (ctx, index) {
                            final reply = replies[index];
                            final thread = reply['thread'] ?? {};
                            final date = DateTime.tryParse(reply['created_at'].toString()) ?? DateTime.now();

                            String preview = reply['content'] ?? '';
                            preview = preview.replaceAll(RegExp(r'>.*', multiLine: true), '').trim();
                            if (preview.length > 50) preview = '${preview.substring(0, 50)}...';

                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              child: ListTile(
                                leading: const CircleAvatar(backgroundColor: Color(0xFFF3E5F5), child: Icon(Icons.reply, color: Colors.purple)),
                                title: Text(
                                  'Svarade i: ${thread['title'] ?? 'Okänd tråd'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('"$preview"', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontStyle: FontStyle.italic)),
                                    Text(timeago.format(date, locale: 'sv'), style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                                  ],
                                ),
                                onTap: () {
                                  if (thread['id'] != null) {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => ThreadDetailScreen(threadId: thread['id'])));
                                  }
                                },
                              ),
                            );
                          },
                        );
                      },
                    )
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 8.0),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _StarRatingDisplay extends StatelessWidget {
  final double rating;
  final int count;
  final bool showText;
  const _StarRatingDisplay({required this.rating, required this.count, this.showText = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...List.generate(5, (index) {
            return Icon(
              index < rating.round() ? Icons.star : Icons.star_border,
              color: Colors.amber,
              size: 20,
            );
          }),
          if (showText) ...[
            const SizedBox(width: 8),
            Text('$rating ($count)', style: Theme.of(context).textTheme.bodyMedium),
          ]
        ],
      ),
    );
  }
}

class _StatusDisplay extends StatelessWidget {
  final String status;
  const _StatusDisplay({required this.status});

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    String label;
    switch (status) {
      case 'in_progress':
        backgroundColor = Colors.orange.shade100;
        textColor = Colors.orange.shade900;
        label = 'Pågående';
        break;
      case 'completed':
        backgroundColor = Colors.blue.shade100;
        textColor = Colors.blue.shade900;
        label = 'Slutförd';
        break;
      case 'archived':
        backgroundColor = Colors.grey.shade200;
        textColor = Colors.grey.shade800;
        label = 'Arkiverad';
        break;
      default:
        backgroundColor = Colors.green.shade100;
        textColor = Colors.green.shade900;
        label = 'Öppen';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}