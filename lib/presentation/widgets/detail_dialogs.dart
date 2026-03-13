// lib/presentation/widgets/detail_dialogs.dart

import 'dart:io';
import 'dart:ui'; // ✅ Behövs för ImageFilter.blur
import 'package:fixli_app/data/datasources/app_database.dart';
import 'package:fixli_app/data/repositories/job_application_repository.dart';
import 'package:fixli_app/data/repositories/rating_repository.dart';
import 'package:fixli_app/data/repositories/request_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/rating_provider.dart';
import 'package:fixli_app/presentation/providers/request_provider.dart';
import 'package:fixli_app/presentation/screens/applicants_screen.dart';
import 'package:fixli_app/presentation/screens/public_profile_screen.dart';
import 'package:fixli_app/presentation/screens/portfolio_screen.dart';
import 'package:fixli_app/presentation/screens/ad_reviews_screen.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';
import 'package:photo_view/photo_view.dart';
import 'package:fixli_app/data/repositories/chat_repository.dart';
import 'package:fixli_app/presentation/screens/chat_screens.dart';
// ✅ NY IMPORT: För videoinspelning
import 'package:fixli_app/presentation/widgets/video_recorder_dialog.dart';

void showGuestLoginWall(BuildContext context, WidgetRef ref) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Du måste logga in för att gilla en annons.'),
      duration: Duration(seconds: 3),
    ),
  );
}

void showRequestDetailDialog(
    BuildContext context,
    RequestWithUser requestWithUser,
    WidgetRef ref,
    ) {
  showDialog(
    context: context,
    builder: (_) => ProviderScope(
      parent: ProviderScope.containerOf(context),
      child: RequestDialog(requestWithUser: requestWithUser),
    ),
  );
}

void _copyToClipboard(BuildContext context, String text, String label) {
  Clipboard.setData(ClipboardData(text: text));
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('$label har kopierats!'),
      backgroundColor: Colors.green,
    ),
  );
}

Future<void> _launchWebsite(BuildContext context, String url) async {
  String finalUrl = url;
  if (!url.startsWith('http://') && !url.startsWith('https://')) {
    finalUrl = 'https://$url';
  }

  final Uri uri = Uri.parse(finalUrl);

  try {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $uri';
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kunde inte öppna webbplatsen.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

Future<void> _launchMaps(BuildContext context, String address) async {
  final encodedAddress = Uri.encodeComponent(address);
  final Uri mapUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encodedAddress');

  try {
    if (await canLaunchUrl(mapUri)) {
      await launchUrl(mapUri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $mapUri';
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kunde inte öppna kart-appen.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

void showAdDetailDialog(BuildContext context, Ad ad) {
  showDialog(
    context: context,
    builder: (_) => Consumer(
        builder: (context, ref, _) {
          final currentUser = ref.watch(authProvider).user;
          final isOwner = currentUser != null && currentUser.email == ad.ownerEmail;

          return _CustomDialog(
            header: _DialogHeader(
              isSponsored: true,
              imagePath: ad.logoPath,
            ),
            content: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      ad.title,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.verified, color: Colors.teal, size: 24),
                ],
              ),
              const SizedBox(height: 24),
              if (ad.body.isNotEmpty) ...[
                _InfoCard(
                  title: 'Beskrivning',
                  children: [Text(ad.body, style: Theme.of(context).textTheme.bodyLarge)],
                ),
                const SizedBox(height: 16),
              ],

              // ✅ PORTFOLIO-KNAPP (CENTRERAD FIX)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.teal,
                    elevation: 2,
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                    side: const BorderSide(color: Colors.teal, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PortfolioScreen(ad: ad, isOwner: isOwner),
                      ),
                    );
                  },
                  // Vi bygger raden manuellt istället för .icon för bättre kontroll
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.grid_view_rounded),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Se vår portfolio & tidigare projekt',
                          style: TextStyle(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ✅ BETYGSÄTT-KNAPP (CENTRERAD FIX + isOwner skickas med)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.amber.shade900,
                    side: BorderSide(color: Colors.amber.shade700),
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdReviewsScreen(
                          adId: ad.id,
                          adTitle: ad.title,
                          isAdOwner: isOwner, // ✅ VIKTIGT: Skickar med ägarstatus
                        ),
                      ),
                    );
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star_outline),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Betygsätt den här utvalda fixaren',
                          style: TextStyle(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _InfoCard(
                title: 'Kontaktinformation',
                children: [
                  if (ad.website?.isNotEmpty ?? false)
                    InkWell(
                      onTap: () => _launchWebsite(context, ad.website!),
                      child: _DetailRow(
                        icon: Icons.language,
                        title: 'Hemsida (tryck för att besöka)',
                        subtitle: ad.website!,
                      ),
                    ),
                  InkWell(
                    onTap: () => _launchMaps(context, ad.city),
                    child: _DetailRow(
                      icon: Icons.pin_drop_outlined,
                      title: 'Plats (tryck för att visa på kartan)',
                      subtitle: ad.city,
                    ),
                  ),
                  if (ad.phone?.isNotEmpty ?? false)
                    InkWell(
                      onTap: () => _copyToClipboard(context, ad.phone!, 'Telefonnummer'),
                      child: _DetailRow(
                        icon: Icons.phone_outlined,
                        title: 'Telefon (tryck för att kopiera)',
                        subtitle: ad.phone!,
                      ),
                    ),
                  if (ad.email?.isNotEmpty ?? false)
                    InkWell(
                      onTap: () => _copyToClipboard(context, ad.email!, 'E-postadress'),
                      child: _DetailRow(
                        icon: Icons.email_outlined,
                        title: 'E-post (tryck för att kopiera)',
                        subtitle: ad.email!,
                      ),
                    ),
                ],
              ),
            ],
            actions: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
                onPressed: () {
                  final shareText = '''
Sponsrad annons från Fixli:
${ad.title}

${ad.body}

Stad: ${ad.city}
Hemsida: ${ad.website ?? '-'}
E-post: ${ad.email ?? '-'}
Telefon: ${ad.phone ?? '-'}
''';
                  Share.share(shareText.trim());
                },
                icon: const Icon(Icons.share, size: 18),
                label: const Text('Dela annons'),
              ),
            ],
          );
        }
    ),
  );
}

class RequestDialog extends ConsumerStatefulWidget {
  final RequestWithUser requestWithUser;
  const RequestDialog({super.key, required this.requestWithUser});

  @override
  ConsumerState<RequestDialog> createState() => _RequestDialogState();
}

class _RequestDialogState extends ConsumerState<RequestDialog> {
  late Request _request;
  late User _user;
  // ✅ STATE FÖR VIDEO
  File? _applicationVideo;

  @override
  void initState() {
    super.initState();
    _request = widget.requestWithUser.request;
    _user = widget.requestWithUser.user;
  }

  Future<void> _applyForJob() async {
    final currentUser = ref.read(authProvider).user;
    if (currentUser == null) return;

    final repo = locator<JobApplicationRepository>();
    final hasApplied = await repo.hasUserApplied(_request.id, currentUser.id);
    if (hasApplied) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Du har redan sökt detta uppdrag.')),
        );
      }
      return;
    }

    final messageController = TextEditingController();

    // ✅ UPPDATERAD DIALOG: Med StatefulBuilder för videoknappens state
    final bool? shouldApply = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            scrollable: true,
            title: const Text('Anmäl intresse'),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Ditt meddelande till uppdragsgivaren:',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: messageController,
                  decoration: const InputDecoration(
                    hintText: 'Hej! Jag kan hjälpa till...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                  autofocus: true,
                ),
                const SizedBox(height: 16),

                // ✅ VIDEO-KNAPP (Inlagd här i dialogen)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(
                          color: _applicationVideo == null ? Colors.grey : Colors.green
                      ),
                    ),
                    icon: Icon(
                      _applicationVideo == null ? Icons.videocam_outlined : Icons.check_circle,
                      color: _applicationVideo == null ? Colors.grey : Colors.green,
                    ),
                    label: Text(
                      _applicationVideo == null
                          ? 'Lägg till videohälsning (valfritt)'
                          : 'Video bifogad!',
                      style: TextStyle(
                          color: _applicationVideo == null ? Colors.black87 : Colors.green,
                          fontWeight: _applicationVideo == null ? FontWeight.normal : FontWeight.bold
                      ),
                    ),
                    onPressed: () async {
                      final File? vid = await showDialog(
                          context: context,
                          builder: (_) => const VideoRecorderDialog(
                            title: 'Videohälsning',
                            instructions: 'Presentera dig själv kort och berätta varför du är rätt person för jobbet. Max 1 minut.',
                          )
                      );
                      if (vid != null) {
                        setDialogState(() => _applicationVideo = vid);
                      }
                    },
                  ),
                )
              ],
            ),
            actionsAlignment: MainAxisAlignment.end,
            actionsOverflowButtonSpacing: 8,
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Avbryt'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Skicka ansökan'),
              ),
            ],
          );
        },
      ),
    );

    if (shouldApply == true) {
      // ✅ SKICKA VIDEO OM DEN FINNS
      await repo.applyForJob(
        requestId: _request.id,
        applicantId: currentUser.id,
        message: messageController.text.trim(),
        videoFile: _applicationVideo, // Skickas med
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Din intresseanmälan är skickad!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _markAsCompletedByCreator() async {
    final repo = locator<RequestRepository>();
    await repo.markRequestAsCompleted(requestId: _request.id);

    ref.invalidate(requestListProvider);
    ref.invalidate(latestRequestsProvider);
    ref.invalidate(myRequestsProvider);

    if (mounted) Navigator.of(context).pop();
  }

  void _showRatingDialog({
    required String ratedUserId,
    required String ratedUserName,
  }) {
    final ratingRepo = locator<RatingRepository>();
    final currentUserId = ref.read(authProvider).user!.id;
    int ratingValue = 3;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Betygsätt $ratedUserName'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              const Text('Hur nöjd är du? (1-5 stjärnor)'),
              StatefulBuilder(
                builder: (context, setDialogState) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      5,
                          (index) => IconButton(
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          index < ratingValue ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 30,
                        ),
                        onPressed: () => setDialogState(() => ratingValue = index + 1),
                      ),
                    ),
                  );
                },
              ),
              TextField(
                controller: commentController,
                decoration: const InputDecoration(labelText: 'Kommentar (valfri)'),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Avbryt')),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style:
                    ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24)),
                    onPressed: () async {
                      await ratingRepo.submitRating(
                        requestId: _request.id,
                        ratingValue: ratingValue,
                        comment: commentController.text,
                        ratedUserId: ratedUserId,
                        raterUserId: currentUserId,
                      );
                      ref.invalidate(hasRatedProvider(_request.id));
                      ref.invalidate(userRatingProvider(ratedUserId));
                      if (mounted) Navigator.of(ctx).pop();
                      if (mounted) Navigator.of(context).pop();
                    },
                    child: const Text('Skicka betyg'),
                  )
                ],
              ),
            ],
          ),
        ),
        actions: const [],
      ),
    );
  }

  Future<void> _reportRequest() async {
    final reportController = TextEditingController();

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('Rapportera uppdrag'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Varför vill du anmäla detta uppdrag?'),
            const SizedBox(height: 12),
            TextField(
              controller: reportController,
              decoration: const InputDecoration(
                hintText: 'T.ex. olämpligt innehåll, spam...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.end,
        actionsOverflowButtonSpacing: 8,
        actions: [
          TextButton(onPressed: ()=>Navigator.pop(ctx, false), child: const Text('Avbryt')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            onPressed: ()=>Navigator.pop(ctx, true),
            child: const Text('Skicka anmälan'),
          ),
        ],
      ),
    );

    if (confirmed == true && reportController.text.isNotEmpty) {
      final currentUser = ref.read(authProvider).user;
      if (currentUser == null) return;

      try {
        await locator<RequestRepository>().reportRequest(
          requestId: _request.id,
          reporterId: currentUser.id,
          reason: reportController.text.trim(),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tack! Din anmälan har skickats till admin.'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kunde inte skicka anmälan.'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  // ✅ HJÄLPMETOD FÖR ATT BYGGA DEN BLURRADE KONTAKTINFON
  Widget _buildBlurredContactInfo() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Riktiga innehållet som ska blurras (visar dummudata för att ge rätt form)
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow(icon: Icons.phone_outlined, title: 'Telefon', subtitle: '070-123 45 67'),
              _DetailRow(icon: Icons.email_outlined, title: 'E-post', subtitle: 'exempel@epost.se'),
            ],
          ),
        ),
        // Overlay med lås och text
        Positioned.fill(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Kontaktuppgifter visas endast när ni har ett aktivt uppdrag ihop.'),
                    backgroundColor: Colors.orange,
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3), // Ljus toning över blur
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_outline, size: 32, color: Colors.teal),
                    SizedBox(height: 8),
                    Text(
                      'Informationen är dold',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(authProvider).user;
    if (currentUser == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final isCreator = currentUser.id == _request.uploadedBy;
    final isFixer = currentUser.id == _request.fixerId;
    final hasAlreadyRated = ref.watch(hasRatedProvider(_request.id)).asData?.value ?? true;
    final isGuest = ref.read(authProvider).isGuest;

    final type = _request.type ?? 'seeking';
    final isOffering = type == 'offering';

    // ✅ CHECK STATUS FÖR ATT VISA I DIALOGEN OCH LÅSA KNAPPEN
    final isInProgress = _request.status == 'in_progress';
    final isCompleted = _request.status == 'completed';
    final isArchived = _request.status == 'archived';

    // ✅ LOGIK FÖR KONTAKTINFO: Endast synlig om man är inblandad OCH uppdraget är aktivt/klart
    final canSeeContactInfo = (isCreator || isFixer) && (isInProgress || isCompleted);

    // ✅ HÄR ÄR ÄNDRINGEN: Nu är knappen även låst om status är 'archived'
    final showStatusWarning = (isInProgress || isCompleted || isArchived) && (!isCreator && !isFixer);
    // För de inblandade (Creator/Fixer) vill vi också låsa chatten om den är arkiverad
    final isChatDisabled = isArchived || showStatusWarning;

    return _CustomDialog(
      header: _DialogHeader(imagePath: _request.imagePath),
      content: [
        // ✅ VISA Tydlig VARNING OM UPPDRAGET INTE ÄR TILLGÄNGLIGT
        if (showStatusWarning)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.shade300),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.orange.shade800),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isArchived
                        ? 'Detta uppdrag är arkiverat och stängt.'
                        : (isCompleted
                        ? 'Detta uppdrag är slutfört och tar inte emot fler ansökningar.'
                        : 'Detta uppdrag pågår just nu med en annan fixare.'),
                    style: TextStyle(color: Colors.orange.shade900, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),

        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
              color: isOffering ? Colors.blue.shade50 : Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: isOffering ? Colors.blue.shade200 : Colors.red.shade200)
          ),
          child: Text(
            isOffering ? 'ANVÄNDAREN ERBJUDER DENNA TJÄNST' : 'ANVÄNDAREN SÖKER DENNA TJÄNST',
            style: TextStyle(
              color: isOffering ? Colors.blue.shade900 : Colors.red.shade900,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ),

        Text(
          _request.title,
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        if (_request.body?.isNotEmpty ?? false) ...[
          _InfoCard(
            title: 'Beskrivning',
            children: [Text(_request.body!, style: Theme.of(context).textTheme.bodyLarge)],
          ),
          const SizedBox(height: 16),
        ],
        _InfoCard(
          title: 'Uppdragsinformation',
          children: [
            InkWell(
              onTap: () => _launchMaps(context, _request.location),
              child: _DetailRow(
                icon: Icons.pin_drop_outlined,
                title: 'Plats (tryck för att visa på kartan)',
                subtitle: _request.location,
              ),
            ),
            _DetailRow(
              icon: Icons.sell_outlined,
              title: 'Pris / Ersättning',
              subtitle: '${_request.price} kr',
            ),
            _DetailRow(
              icon: Icons.calendar_today_outlined,
              title: 'Skapat',
              subtitle: timeago.format(_request.createdAt, locale: 'sv'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _InfoCard(
          title: 'Kontaktinformation',
          children: [
            InkWell(
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PublicProfileScreen(
                      userId: _user.id,
                      userName: _user.name,
                    ),
                  ),
                );
              },
              child: _DetailRow(
                icon: Icons.person_outline,
                title: 'Namn (Klicka för att se profil)',
                subtitle: _user.name,
              ),
            ),

            // ✅ BLUR ELLER VISA KONTAKTINFO
            if (canSeeContactInfo) ...[
              if (_user.phone?.isNotEmpty ?? false)
                InkWell(
                  onTap: () => _copyToClipboard(context, _user.phone!, 'Telefonnummer'),
                  child: _DetailRow(
                    icon: Icons.phone_outlined,
                    title: 'Telefon (tryck för att kopiera)',
                    subtitle: _user.phone!,
                  ),
                ),
              if (_user.email.isNotEmpty)
                InkWell(
                  onTap: () => _copyToClipboard(context, _user.email, 'E-postadress'),
                  child: _DetailRow(
                    icon: Icons.email_outlined,
                    title: 'E-post (tryck för att kopiera)',
                    subtitle: _user.email,
                  ),
                ),
            ] else ...[
              // Visa den maskerade versionen om man inte har tillgång
              _buildBlurredContactInfo(),
            ],

            if (_request.contactPreference?.isNotEmpty ?? false)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: _DetailRow(
                  icon: Icons.chat_bubble_outline,
                  title: 'Önskemål',
                  subtitle: _request.contactPreference!,
                ),
              ),
          ],
        ),
      ],
      actions: [
        if (!isCreator && !isGuest)
        // ✅ KNAPPEN LÅSES NU OM isChatDisabled (inkluderar archived)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: isChatDisabled ? Colors.grey : Colors.teal.shade700,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            icon: Icon(isChatDisabled ? Icons.lock : Icons.chat),
            label: Text(isChatDisabled ? 'Låst' : 'Chatta'),
            onPressed: isChatDisabled
                ? null // Disables button
                : () async {
              final chatRepo = locator<ChatRepository>();

              showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));

              try {
                final otherUserId = _request.uploadedBy;
                final roomId = await chatRepo.getOrCreateChatRoom(_request.id, otherUserId);

                if (mounted) {
                  Navigator.pop(context);
                  Navigator.pop(context);

                  Navigator.push(context, MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        roomId: roomId,
                        requestId: _request.id,
                        isCompleted: _request.status == 'completed',
                      )
                  ));
                }
              } catch (e) {
                if(mounted) Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Kunde inte starta chatt: $e')));
              }
            },
          ),

        // ✅ DÖLJ "ANMÄL INTRESSE" OM LÅST ELLER ARKIVERAD
        if (!isCreator && _request.status == 'open' && !isOffering && !isChatDisabled)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: _applyForJob,
            icon: const Icon(Icons.handyman_outlined, size: 18),
            label: const Text('Anmäl intresse'),
          ),

        if (!isCreator && isOffering)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              backgroundColor: Colors.blue,
            ),
            onPressed: () {
              if (_user.phone != null) {
                _copyToClipboard(context, _user.phone!, 'Nummer');
              } else {
                _copyToClipboard(context, _user.email, 'Email');
              }
            },
            icon: const Icon(Icons.contact_phone, size: 18),
            label: const Text('Kopiera kontaktinfo'),
          ),

        if (isCreator && _request.status == 'open' && !isOffering)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ApplicantsScreen(requestId: _request.id),
                ),
              );
            },
            icon: const Icon(Icons.people_outline, size: 18),
            label: const Text('Visa sökande'),
          ),
        if (isCreator && _request.status == 'in_progress' && !isOffering)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: _markAsCompletedByCreator,
            icon: const Icon(Icons.check_circle_outline, size: 18),
            label: const Text('Markera som slutförd'),
          ),

        if (_request.status == 'completed' &&
            isCreator &&
            _request.fixerId != null &&
            !hasAlreadyRated)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: () => _showRatingDialog(
              ratedUserId: _request.fixerId!,
              ratedUserName: "Fixaren",
            ),
            icon: const Icon(Icons.star_outline, size: 18),
            label: const Text('Betygsätt Fixaren'),
          ),
        if (_request.status == 'completed' && isFixer && !hasAlreadyRated)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: () => _showRatingDialog(
              ratedUserId: _request.uploadedBy,
              ratedUserName: _user.name,
            ),
            icon: const Icon(Icons.star_outline, size: 18),
            label: const Text('Betygsätt Skaparen'),
          ),
        // ✅ ÄVEN DELA KNAPPEN LÅSES OM ARKIVERAD
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            backgroundColor: isChatDisabled
                ? Colors.grey.shade300
                : Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.1),
            foregroundColor: isChatDisabled
                ? Colors.grey.shade600
                : Theme.of(context).textTheme.bodyLarge?.color,
          ),
          onPressed: isChatDisabled ? null : () {
            final text = '''
Uppdrag från Fixli: ${_request.title}

${_request.body ?? ''}

Upplagt av: ${_user.name}
Plats: ${_request.location}
Pris: ${_request.price} kr
Kontakt: ${_user.email} / ${_user.phone ?? ''}
Kontaktönskemål: ${_request.contactPreference ?? 'Inga'}
''';
            Share.share(text.trim());
          },
          icon: const Icon(Icons.share, size: 18),
          label: const Text('Dela uppdrag'),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: Colors.red.shade700,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          onPressed: _reportRequest,
          icon: const Icon(Icons.flag_outlined, size: 18),
          label: const Text('Rapportera uppdrag'),
        ),
      ],
    );
  }
}

class _CustomDialog extends StatelessWidget {
  final Widget header;
  final List<Widget> content;
  final List<Widget> actions;
  const _CustomDialog({required this.header, required this.content, required this.actions});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: ConstrainedBox(
          constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...content,
                      const SizedBox(height: 24),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: actions,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogHeader extends StatelessWidget {
  final String? title;
  final bool isSponsored;
  final String? imagePath;
  const _DialogHeader({this.title, this.isSponsored = false, this.imagePath});

  @override
  Widget build(BuildContext context) {
    // ✅ FIX: Sätt en säker höjd även om bilden saknas
    final double headerHeight = imagePath != null ? 180 : 130;

    ImageProvider? headerImage;
    if (imagePath != null) {
      if (imagePath!.startsWith('http')) {
        headerImage = NetworkImage(imagePath!);
      } else {
        headerImage = FileImage(File(imagePath!));
      }
    }

    return GestureDetector(
      onTap: imagePath != null
          ? () {
        Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(
            builder: (_) => PhotoViewerScreen(imagePath: imagePath!),
          ),
        );
      }
          : null,
      child: Container(
        height: headerHeight,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          image: headerImage != null
              ? DecorationImage(
            image: headerImage,
            fit: BoxFit.cover,
            colorFilter:
            ColorFilter.mode(Colors.black.withOpacity(0.5), BlendMode.darken),
          )
              : null,
          color: Colors.teal,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Center(
              // ✅ FIX: Lägg Column i en Center/Container som inte bråkar om plats
              child: Column(
                mainAxisSize: MainAxisSize.min, // Viktigt!
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/fixli_logo.png', height: 50, color: Colors.white),
                  if (isSponsored) ...[
                    const SizedBox(height: 8),
                    // ✅ FIX: Flexible runt texten ifall den blir för lång
                    Flexible(
                      child: Text(
                        'Utvald fixare',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: Colors.white70),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ]
                ],
              ),
            ),
            if (imagePath != null)
              Positioned(
                bottom: 1,
                right: 1,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.zoom_in, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text('Tryck för att zooma',
                          style: TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _InfoCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const Divider(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _DetailRow({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.teal, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Colors.black54)),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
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
    ImageProvider imageProvider;
    if (imagePath.startsWith('http')) {
      imageProvider = NetworkImage(imagePath);
    } else {
      imageProvider = FileImage(File(imagePath));
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: PhotoView(
        imageProvider: imageProvider,
        minScale: PhotoViewComputedScale.contained,
        maxScale: PhotoViewComputedScale.covered * 2,
        heroAttributes: PhotoViewHeroAttributes(tag: imagePath),
      ),
    );
  }
}