// lib/presentation/screens/chat_screens.dart

import 'dart:io';
import 'package:fixli_app/data/repositories/chat_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/chat_provider.dart';
import 'package:fixli_app/presentation/providers/request_provider.dart';
import 'package:fixli_app/presentation/screens/public_profile_screen.dart';
import 'package:fixli_app/presentation/widgets/detail_dialogs.dart';
import 'package:fixli_app/presentation/widgets/empty_state_widget.dart';
import 'package:fixli_app/data/remote/supa_storage_service.dart';
// ✅ VIDEO-IMPORTS
import 'package:fixli_app/presentation/widgets/video_recorder_dialog.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
//
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_view/photo_view.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // ✅ Behövs för att hitta Admin
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';
import 'package:fixli_app/data/repositories/request_repository.dart';
import 'package:fixli_app/service_locator.dart';

// -------------------- SKÄRM 1: CHATTÖVERSIKT --------------------
class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  // --- 🛠️ START NY KUNDTJÄNST-LOGIK 🛠️ ---

  Future<void> _contactSupport(BuildContext context, WidgetRef ref, String issueType) async {
    // 1. Visa laddning
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final client = Supabase.instance.client;

      // 2. Hitta Admin-användaren baserat på e-post
      final adminRes = await client
          .from('profiles')
          .select('id')
          .eq('email', 'fixli-konto@outlook.com')
          .maybeSingle();

      if (adminRes == null) {
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kunde inte nå kundtjänst just nu (Admin hittades ej).')),
          );
        }
        return;
      }

      final String adminId = adminRes['id'];
      final String myId = client.auth.currentUser!.id;

      if (adminId == myId) {
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Du är inloggad som admin.')),
          );
        }
        return;
      }

      final chatRepo = ref.read(chatRepositoryProvider);

      // 3. Skapa rum med ID 'SUPPORT'
      final roomId = await chatRepo.getOrCreateChatRoom('SUPPORT', adminId);

      // 4. Skicka startmeddelande
      await chatRepo.sendMessage(
        roomId: roomId,
        content: '👋 Hej! Jag behöver hjälp med: $issueType',
        receiverId: adminId,
      );

      if (context.mounted) {
        Navigator.pop(context); // Stäng laddning
        Navigator.pop(context); // Stäng menyn

        // 5. Gå till chatten
        Navigator.push(context, MaterialPageRoute(
            builder: (_) => ChatScreen(
              roomId: roomId,
              requestId: 'SUPPORT',
              isCompleted: false,
            )
        ));
      }

    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ett fel uppstod: $e')));
      }
    }
  }

  void _showSupportOptions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // ✅ Låter sheetet ta mer plats om det behövs
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        // ✅ WRAP MED SingleChildScrollView FÖR ATT FÖRHINDRA PIXEL OVERFLOW
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.support_agent, color: Colors.teal, size: 28),
                    const SizedBox(width: 12),
                    Text(
                      'Fixli Kundtjänst',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Vad kan vi hjälpa dig med idag?', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 24),
                _supportOption(context, ref, icon: Icons.bug_report_outlined, label: 'Tekniska problem', onTap: () => _contactSupport(context, ref, 'Tekniska problem')),
                _supportOption(context, ref, icon: Icons.payment_outlined, label: 'Frågor om betalning/priser', onTap: () => _contactSupport(context, ref, 'Betalning & Priser')),
                _supportOption(context, ref, icon: Icons.gavel_outlined, label: 'Rapportera användare/uppdrag', onTap: () => _contactSupport(context, ref, 'Rapportera något')),
                _supportOption(context, ref, icon: Icons.help_outline, label: 'Hur fungerar appen?', onTap: () => _contactSupport(context, ref, 'Hur appen fungerar')),
                _supportOption(context, ref, icon: Icons.chat_bubble_outline, label: 'Övriga frågor', onTap: () => _contactSupport(context, ref, 'Övriga frågor')),
                // Lägg till extra utrymme för safe area
                SizedBox(height: MediaQuery.of(context).padding.bottom),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _supportOption(BuildContext context, WidgetRef ref, {required IconData icon, required String label, required VoidCallback onTap}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: Colors.teal),
      ),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
    );
  }
  // --- 🛠️ SLUT PÅ KUNDTJÄNST-LOGIK 🛠️ ---

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatsAsync = ref.watch(myChatsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mina meddelanden')),
      // ✅ FAB: KUNDTJÄNST
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSupportOptions(context, ref),
        backgroundColor: Colors.teal.shade800,
        icon: const Icon(Icons.support_agent, color: Colors.white),
        label: const Text('Kundtjänst', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: chatsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Fel: $err')),
        data: (rooms) {
          if (rooms.isEmpty) {
            return const EmptyStateWidget(
                title: 'Inga meddelanden',
                subtitle: 'Starta en chatt från ett uppdrag för att komma igång.'
            );
          }

          return ListView.builder(
            // Lägg till padding i botten så FAB inte täcker sista chatten
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: rooms.length,
            itemBuilder: (context, index) {
              final room = rooms[index];
              final requestId = room['request_id'];

              return Consumer(
                  builder: (context, ref, _) {
                    // ✅ SPECIALHANTERING: Visa Support-chatten snyggt i listan
                    if (requestId == 'SUPPORT') {
                      return ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.black87,
                          child: Icon(Icons.support_agent, color: Colors.white),
                        ),
                        title: const Text('Fixli Kundtjänst', style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          room['last_message'] ?? '',
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.black87),
                        ),
                        trailing: Text(
                          timeago.format(DateTime.parse(room['last_message_at']), locale: 'sv'),
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                roomId: room['id'],
                                requestId: requestId,
                                isCompleted: false,
                              )
                          ));
                        },
                      );
                    }

                    final partnerAsync = ref.watch(chatPartnerProvider(room['id']));
                    final reqAsync = ref.watch(requestByIdProvider(requestId));

                    return reqAsync.when(
                      data: (reqData) {
                        final title = reqData?.request.title ??
                            partnerAsync.value?['name'] ??
                            'Okänd chatt';

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.teal.shade100,
                            child: const Icon(Icons.chat_bubble_outline, color: Colors.teal),
                          ),
                          title: Text(
                            title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            room['last_message'] ?? '',
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.black87),
                          ),
                          trailing: Text(
                            timeago.format(DateTime.parse(room['last_message_at']), locale: 'sv'),
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(
                                builder: (_) => ChatScreen(
                                  roomId: room['id'],
                                  requestId: requestId,
                                  isCompleted: reqData?.request.status == 'completed',
                                )
                            ));
                          },
                        );
                      },
                      loading: () => const ListTile(title: Text('Laddar...')),
                      error: (_,__) => const SizedBox(),
                    );
                  }
              );
            },
          );
        },
      ),
    );
  }
}

// -------------------- SKÄRM 2: CHATTFÖNSTER --------------------
class ChatScreen extends ConsumerStatefulWidget {
  final String roomId;
  final String requestId;
  final bool isCompleted;

  const ChatScreen({
    super.key,
    required this.roomId,
    required this.requestId,
    required this.isCompleted,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  bool _isSending = false;
  bool _isDeletingLocally = false;
  File? _pendingImage;

  final List<String> _blackList = [
    // ... Din långa lista av ord ...
    'drogforsaljning', 'narkotikabrott', 'narkotikaforsaljning', 'knarkdeal', 'knarkare', 'knarksalj', 'dopningsmedel', 'steroidhandel', 'anabola', 'anabolasteroider', 'testosteronmissbruk', 'svartpiller', 'svartapotek', 'tablettforsaljning', 'pillerhandel', 'knarkkurir', 'drogkurir', 'knark', 'drog', 'drugs', 'drugz', 'droger', 'cannabis', 'hasch', 'weed', 'marijuana', 'kokain', 'ladd', 'tjack', 'amfetamin', 'tramadol', 'oxy', 'oxykodon', 'lustgas', 'ecstasy', 'mdma', 'lsd', 'ketamin', 'heroin', 'spice', 'xanor', 'benso', 'benzodiazepin', 'diazepam', 'kodein', 'lean', 'piller', 'snus', 'cigg', 'cigaretter', 'vape', 'fentanyl', 'morfin', 'metadon', 'ghb', 'gbl', 'rohypnol', 'benzozor', 'crack', 'crystal', 'meth', 'metamfetamin', 'partyknark', 'nätdrog', 'koks', 'röka', 'grönt', 'brunt', 'jonk', 'häst', 'eva', 'molly', 'tjackis', 'blåbär',
    'snusk', 'sexannonser', 'porrannonser', 'porrhandel', 'porrforsaljning', 'sexchatt', 'sexcam', 'webbcamsex', 'privatshow', 'erotiskmassage', 'sexmassage', 'horverksamhet', 'kopasex', 'saljasex', 'sexarbete', 'sexslav', 'pornografiskt', 'pornografiskaannonser', 'escort', 'eskort', 'incall', 'outcall', 'naken', 'trosor', 'kåt', 'sug', 'avsugning', 'blowjob', 'happy ending', 'sexsälj', 'sexköp', 'hora', 'hor', 'prostitution', 'sexvideo', 'sexvideos', 'sexvideon', 'strip', 'stripping', 'sexvideochat', 'röv', 'rumpa', 'pussy', 'fitta', 'kuk', 'snopp', 'penis', 'knulla', 'onanera', 'runka', 'sexvideoannonser', 'sexvideohandel', 'sexvideo­försäljning', 'sexvideo­köp',
    'målvakt', 'målis', 'terror', 'spranga', 'sabotera', 'terrorism', 'terrorist', 'isrekrytering', 'extremism', 'radikalisering', 'hatbrott', 'dodsdom', 'avrattning', 'gisslantagande', 'bedrageri', 'bedragare', 'bluffannons', 'falskannons', 'kortbedrageri', 'idkapning', 'identitetsstold', 'phishing', 'scam', 'scammer', 'svartjobb', 'penningtvatt', 'tjanstefiffel', 'svartforsaljning', 'falskbetalning', 'vapenhandel', 'vapenforsaljning', 'skjutvapenforsaljning', 'olagligtvapen', 'automatvapen', 'halvautomatvapen', 'handgranat', 'sprangladdning', 'hemmagjordbomb', 'terrorhandling', 'terrorhot', 'masskjutning', 'mordforsok', 'grovmisshandel', 'livshot', 'dodslistor', 'vapen', 'pistol', 'revolver', 'gevär', 'hagelgevär', 'ammunition', 'skjutvapen', 'machete', 'batong', 'armborst', 'bomb', 'sprängmedel', 'granat', 'döda', 'mörda', 'misshandel', 'skjuta', 'knivhugga', 'slå ihjäl', 'överfall', 'rån', 'hot', 'hota', 'våldtäkt', 'spränga', 'attentat', 'gisslan', 'kidnappa', 'kidnappning', 'avrätta', 'tortera', 'misshandla', 'skada', 'bränna ner', 'sabotage'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // ✅ FIX: Kontrollera mounted innan vi använder ref
      if (!mounted) return;
      ref.read(chatRepositoryProvider).markMessagesAsRead(widget.roomId);
      ref.refresh(unreadChatCountProvider);
    });
  }

  bool _containsRestrictedWords(String text) {
    final lowerText = text.toLowerCase();
    for (final badWord in _blackList) {
      if (lowerText.contains(badWord.toLowerCase())) {
        return true;
      }
    }
    return false;
  }

  bool _isChatLocked(dynamic req, String? myId, Map<String, dynamic>? roomData) {
    // 1. Om rummet är flaggat som låst i DB, då är det låst för ALLA.
    if (roomData != null && roomData['is_locked'] == true) {
      return true;
    }
    // ✅ NYTT: Support-chatten är ALDRIG låst
    if (widget.requestId == 'SUPPORT') return false;

    if (req == null || myId == null) return false;

    // 2. Om uppdraget är 'open' (och ingen 'is_locked' flagga), kan man chatta.
    if (req.status == 'open') return false;

    // 3. Om status är in_progress eller completed, måste man vara owner eller fixer
    final isOwner = req.uploadedBy == myId;
    final isFixer = req.fixerId == myId;

    if (!isOwner && !isFixer) return true; // Låst för tredje part

    return false;
  }

  Future<void> _createVideoContract(String receiverId) async {
    final File? contractVideo = await showDialog(
      context: context,
      builder: (_) => const VideoRecorderDialog(
        title: 'Skapa Videoavtal',
        instructions: 'Säg tydligt:\n1. Vad som ska göras\n2. Pris och betalning\n3. När det ska vara klart\n\nDetta blir ert bindande avtal.',
        isContract: true,
      ),
    );

    if (contractVideo != null) {
      setState(() => _isSending = true);
      try {
        await ref.read(chatRepositoryProvider).sendContractMessage(
          roomId: widget.roomId,
          videoFile: contractVideo,
          receiverId: receiverId,
        );
      } catch (e) {
        if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kunde inte skicka avtal.')));
      } finally {
        if(mounted) setState(() => _isSending = false);
      }
    }
  }

  Future<void> _sendMessage({String? text, File? img}) async {
    final imageToSend = img ?? _pendingImage;
    if ((text == null || text.trim().isEmpty) && imageToSend == null) return;

    if (text != null && _containsRestrictedWords(text)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ditt meddelande innehåller otillåtna ord eller uttryck och kunde inte skickas.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 4),
          ),
        );
      }
      return;
    }

    final partnerData = ref.read(chatPartnerProvider(widget.roomId)).asData?.value;
    final receiverId = partnerData?['id'];

    if (receiverId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kunde inte hitta mottagaren (kanske raderad?).')));
      return;
    }

    setState(() => _isSending = true);
    final textToSend = _controller.text;
    _controller.clear();

    try {
      await ref.read(chatRepositoryProvider).sendMessage(
        roomId: widget.roomId,
        content: textToSend,
        imageFile: imageToSend,
        receiverId: receiverId,
      );

      setState(() {
        _pendingImage = null;
      });

    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kunde inte skicka.')));
    } finally {
      if(mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 70);
    if (picked != null) {
      setState(() {
        _pendingImage = File(picked.path);
      });
    }
  }

  void _viewPendingImage() {
    if (_pendingImage == null) return;
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              child: Image.file(_pendingImage!),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('Ta bort chatt?'),
        content: const Text('Detta tar bort historiken permanent för båda parter. Är du säker?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Avbryt')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              _isDeletingLocally = true;
              await ref.read(chatRepositoryProvider).deleteChat(widget.roomId);
              if (mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Ta bort', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _reportUser(Map<String, dynamic> partnerData, dynamic reqData) async {
    final reportController = TextEditingController();
    File? reportImage;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            scrollable: true,
            title: Text('Rapportera ${partnerData['name']}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Varför vill du anmäla denna användare?'),
                const SizedBox(height: 12),
                TextField(
                  controller: reportController,
                  decoration: const InputDecoration(
                    hintText: 'T.ex. otrevligt beteende, bedrägeri...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                if (reportImage == null)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.add_a_photo),
                    label: const Text('Bifoga bildbevis (valfritt)'),
                    onPressed: () async {
                      final picker = ImagePicker();
                      final picked = await picker.pickImage(source: ImageSource.gallery);
                      if (picked != null) {
                        setDialogState(() {
                          reportImage = File(picked.path);
                        });
                      }
                    },
                  )
                else
                  Stack(
                    alignment: Alignment.topRight,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(reportImage!, height: 150, width: double.maxFinite, fit: BoxFit.cover),
                      ),
                      IconButton(
                        icon: const CircleAvatar(backgroundColor: Colors.white, radius: 12, child: Icon(Icons.close, size: 16, color: Colors.black)),
                        onPressed: () {
                          setDialogState(() {
                            reportImage = null;
                          });
                        },
                      ),
                    ],
                  ),
              ],
            ),
            actionsAlignment: MainAxisAlignment.end,
            actionsOverflowButtonSpacing: 8,
            actions: [
              TextButton(onPressed: ()=>Navigator.pop(ctx), child: const Text('Avbryt')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                onPressed: () async {
                  if (reportController.text.isEmpty) return;
                  Navigator.pop(ctx);

                  if (!mounted) return;
                  final myId = ref.read(authProvider).user?.id;
                  if (myId == null) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Anmälan är nu skickad'), duration: Duration(seconds: 10)),
                  );

                  try {
                    String? imageUrl;
                    if (reportImage != null) {
                      imageUrl = await locator<SupaStorageService>().uploadReportImage(uid: myId, file: reportImage!);
                    }

                    if (!mounted) return;

                    await locator<RequestRepository>().reportUser(
                      reportedUserId: partnerData['id'],
                      reporterId: myId,
                      reason: reportController.text.trim(),
                      relatedRequestId: reqData?.request.id,
                      proofImagePath: imageUrl,
                    );

                    if (!mounted) return;
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    await showDialog(
                      context: context,
                      builder: (newCtx) => AlertDialog(
                        title: const Text('Rapport mottagen'),
                        content: const Text('Tack för din anmälan. Vi kommer att granska ärendet och bilden snarast.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(newCtx),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    );

                  } catch (e) {
                    debugPrint('Report error: $e');
                    if (mounted) {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Kunde inte skicka anmälan.'), backgroundColor: Colors.red),
                      );
                    }
                  }
                },
                child: const Text('Skicka anmälan'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(singleChatRoomStreamProvider(widget.roomId), (previous, next) {
      if (!_isDeletingLocally && previous?.value != null && next.value == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Chatten har raderats av motparten.'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
          Navigator.of(context).pop();
        }
      }
    });

    final messagesAsync = ref.watch(chatMessagesStreamProvider(widget.roomId));
    final chatPartnerAsync = ref.watch(chatPartnerProvider(widget.roomId));
    final requestAsync = ref.watch(requestByIdProvider(widget.requestId));
    final roomAsync = ref.watch(singleChatRoomStreamProvider(widget.roomId));

    final myId = ref.watch(authProvider).user?.id;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Consumer(
          builder: (context, ref, _) {
            // ✅ NYTT: Om det är support, visa snygg titel
            if (widget.requestId == 'SUPPORT') {
              return Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                      child: const Icon(Icons.support_agent, color: Colors.teal),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Fixli Kundtjänst',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              );
            }

            final partnerData = chatPartnerAsync.value;
            final reqData = requestAsync.value;

            if (partnerData == null) {
              return const Text('Laddar...', style: TextStyle(fontSize: 16));
            }

            return Row(
              children: [
                InkWell(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(
                        builder: (_) => PublicProfileScreen(
                          userId: partnerData['id'],
                          userName: partnerData['name'] ?? 'Användare',
                        )
                    ));
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundImage: partnerData['profile_picture_url'] != null
                          ? NetworkImage(partnerData['profile_picture_url'])
                          : null,
                      child: partnerData['profile_picture_url'] == null
                          ? Text((partnerData['name'] ?? '?')[0].toUpperCase())
                          : null,
                    ),
                  ),
                ),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(
                              builder: (_) => PublicProfileScreen(
                                userId: partnerData['id'],
                                userName: partnerData['name'] ?? 'Användare',
                              )
                          ));
                        },
                        child: Text(
                          partnerData['name'] ?? 'Användare',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          if (reqData != null) showRequestDetailDialog(context, reqData, ref);
                        },
                        child: Row(
                          children: [
                            const Icon(Icons.description_outlined, size: 12, color: Colors.white70),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                reqData?.request.title ?? 'Uppdraget',
                                style: const TextStyle(fontSize: 12, color: Colors.white70),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          Consumer(
            builder: (context, ref, child) {
              final partnerData = chatPartnerAsync.value;
              final reqData = requestAsync.value;
              final roomData = roomAsync.asData?.value;
              final isLocked = _isChatLocked(reqData?.request, myId, roomData);

              // ✅ DÖLJ ALLA KNAPPAR OM DET ÄR SUPPORT
              if (widget.requestId == 'SUPPORT') return const SizedBox();

              // ✅ KOLLA OM DET REDAN FINNS ETT AVTAL
              bool hasActiveContract = false;
              final messages = ref.watch(chatMessagesStreamProvider(widget.roomId)).asData?.value;
              if (messages != null) {
                hasActiveContract = messages.any((msg) =>
                msg['message_type'] == 'contract' &&
                    msg['is_contract_rejected'] != true
                );
              }

              // ✅ KOLLA OM JAG ÄR ÄGAREN TILL UPPDRAGET (SEEKER)
              final isCreator = reqData?.request.uploadedBy == myId;

              // ✅ NY CHECK: Om uppdraget är "in_progress", dölj avtalsknappen
              final isInProgress = reqData?.request.status == 'in_progress';

              return Row(
                children: [
                  // ✅ VISA "SKAPA AVTAL" KNAPP OM:
                  // 1. EJ LÅST
                  // 2. INGET AKTIVT AVTAL FINNS
                  // 3. JAG ÄR FIXAREN (EJ SKAPARE)
                  // 4. UPPDRAGET ÄR INTE REDAN IGÅNG (in_progress)
                  if (!isLocked && !hasActiveContract && !isCreator && !isInProgress)
                    IconButton(
                      icon: const Icon(Icons.handshake_outlined),
                      tooltip: 'Skapa videoavtal',
                      onPressed: () {
                        if (partnerData != null) _createVideoContract(partnerData['id']);
                      },
                    ),

                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'delete') {
                        _confirmDelete();
                      } else if (value == 'report' && partnerData != null) {
                        _reportUser(partnerData, reqData);
                      }
                    },
                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                      const PopupMenuItem<String>(
                        value: 'report',
                        child: Row(
                          children: [
                            Icon(Icons.flag_outlined, color: Colors.black87),
                            SizedBox(width: 8),
                            Text('Rapportera användare'),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Ta bort chatt', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: requestAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_,__) {
          // ✅ FIX: Om det är support, låt det passera även om request saknas
          if (widget.requestId == 'SUPPORT') return _buildChatBody(messagesAsync, roomAsync, myId, {}, false);
          return const SizedBox();
        },
        data: (reqData) {
          final roomData = roomAsync.asData?.value;
          final isLocked = _isChatLocked(reqData?.request, myId, roomData);
          return _buildChatBody(messagesAsync, roomAsync, myId, roomData, isLocked);
        },
      ),
    );
  }

  // ✅ EXTRAHERAD CHATT-BODY (För att undvika duplicering)
  Widget _buildChatBody(AsyncValue<List<Map<String, dynamic>>> messagesAsync, AsyncValue<Map<String, dynamic>?> roomAsync, String? myId, Map<String, dynamic>? roomData, bool isLocked) {
    return Column(
      children: [
        if (_isSending) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: messagesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Kunde inte ladda meddelanden')),
            data: (messages) {
              if (messages.isEmpty) {
                return const Center(child: Text('Inga meddelanden än. Säg hej! 👋'));
              }

              final reversedMessages = messages.reversed.toList();

              return ListView.builder(
                reverse: true,
                padding: const EdgeInsets.all(16),
                itemCount: reversedMessages.length,
                itemBuilder: (context, index) {
                  final msg = reversedMessages[index];
                  final isMe = msg['sender_id'] == myId;
                  final hasImage = msg['image_url'] != null;
                  final isRead = msg['is_read'] == true;

                  if (msg['message_type'] == 'contract') {
                    final isRejected = msg['is_contract_rejected'] == true;

                    return _ContractBubble(
                        videoUrl: msg['video_url'],
                        isAccepted: msg['is_contract_accepted'] == true,
                        isRejected: isRejected,
                        isMe: isMe,
                        onAccept: () async {
                          if (!isMe) {
                            if (widget.requestId != 'SUPPORT') {
                              final requestRepo = ref.read(requestByIdProvider(widget.requestId)).asData?.value;
                              if (requestRepo != null) {
                                final senderIsFixer = msg['sender_id'] != requestRepo.request.uploadedBy;
                                final fixId = senderIsFixer ? msg['sender_id'] : myId;

                                await locator<ChatRepository>().acceptContract(
                                    messageId: msg['id'],
                                    requestId: widget.requestId,
                                    fixerId: fixId
                                );
                                ref.refresh(requestByIdProvider(widget.requestId));
                              }
                            }
                          }
                        },
                        onReject: () async {
                          await locator<ChatRepository>().rejectContract(messageId: msg['id']);
                        }
                    );
                  }

                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isMe ? Colors.teal : Colors.grey.shade200,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(12),
                          topRight: const Radius.circular(12),
                          bottomLeft: isMe ? const Radius.circular(12) : Radius.zero,
                          bottomRight: isMe ? Radius.zero : const Radius.circular(12),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (hasImage)
                            GestureDetector(
                              onTap: () {
                                Navigator.push(context, MaterialPageRoute(
                                    builder: (_) => PhotoViewerScreen(imagePath: msg['image_url'])
                                ));
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxHeight: 200,
                                    maxWidth: 250,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      msg['image_url'],
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      loadingBuilder: (context, child, loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return Container(
                                          height: 150, width: 200, color: Colors.black12,
                                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (msg['content'] != null && msg['content'].toString().isNotEmpty && msg['content'] != '📷 Bild')
                            _LinkableText(
                              text: msg['content'],
                              textColor: isMe ? Colors.white : Colors.black87,
                            ),
                          if (isMe)
                            Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Icon(
                                    isRead ? Icons.done_all : Icons.check,
                                    size: 16,
                                    color: isRead ? Colors.lightBlueAccent : Colors.white70,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),

        if (!widget.isCompleted && !isLocked)
          Column(
            children: [
              if (_pendingImage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: Colors.grey.shade100,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: _viewPendingImage,
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                _pendingImage!,
                                height: 80,
                                width: 80,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _pendingImage = null;
                                  });
                                },
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Bild vald',
                        style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.image_outlined, color: Colors.teal),
                      onPressed: _pickImage,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Skriv ett meddelande...',
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(30))),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FloatingActionButton(
                      mini: true,
                      onPressed: () => _sendMessage(text: _controller.text),
                      child: const Icon(Icons.send, size: 20),
                    ),
                  ],
                ),
              ),
            ],
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            color: Colors.grey.shade200,
            child: Text(
                isLocked
                    ? (roomData?['is_locked'] == true
                    ? 'Chatten är låst för att båda parter har betygsatt varandra.'
                    : 'Denna chatt är låst eftersom uppdraget pågår med en annan fixare.')
                    : 'Denna chatt är låst eftersom uppdraget är slutfört.',
                textAlign: TextAlign.center
            ),
          ),
      ],
    );
  }
}

// ... _ContractBubble, InAppVideoPlayerScreen, etc. (Oförändrade)
class _ContractBubble extends StatelessWidget {
  final String videoUrl;
  final bool isAccepted;
  final bool isRejected;
  final bool isMe;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _ContractBubble({
    required this.videoUrl,
    required this.isAccepted,
    required this.isRejected,
    required this.isMe,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor = Colors.orange;
    String statusText = 'FÖRSLAG TILL AVTAL';
    IconData statusIcon = Icons.handshake;

    if (isAccepted) {
      statusColor = Colors.green;
      statusText = 'AVTAL GODKÄNT';
      statusIcon = Icons.check_circle;
    } else if (isRejected) {
      statusColor = Colors.red;
      statusText = 'AVTAL NEKAT';
      statusIcon = Icons.cancel;
    }

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        width: 280,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: statusColor, width: 2),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0,2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
              ),
              child: Row(
                children: [
                  Icon(statusIcon, color: statusColor, size: 20),
                  const SizedBox(width: 8),
                  Text(statusText, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: statusColor)),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => InAppVideoPlayerScreen(videoUrl: videoUrl)));
              },
              child: Container(
                height: 140,
                color: Colors.black87,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const Center(child: Icon(Icons.play_circle_fill, color: Colors.white, size: 48)),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(4)),
                        child: const Text('Spela upp videoavtal', style: TextStyle(color: Colors.white, fontSize: 10)),
                      ),
                    )
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  if (!isAccepted && !isRejected) ...[
                    if (!isMe) ...[
                      const Text('Genom att godkänna detta startar ni uppdraget baserat på videons innehåll.', style: TextStyle(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: onReject,
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                              child: const Text('Neka'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: onAccept,
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                              child: const Text('Godkänn'),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      const Text('Inväntar svar från motparten...', style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12, color: Colors.grey)),
                      TextButton(
                        onPressed: onReject,
                        child: const Text('Ångra/Ta bort förslag', style: TextStyle(color: Colors.red, fontSize: 11)),
                      )
                    ]
                  ] else if (isAccepted) ...[
                    const Text('Ni är överens! Uppdraget är igång.', style: TextStyle(fontSize: 12, color: Colors.green), textAlign: TextAlign.center),
                  ] else if (isRejected) ...[
                    const Text('Detta avtalsförslag avvisades.', style: TextStyle(fontSize: 12, color: Colors.red), textAlign: TextAlign.center),
                  ],

                  const SizedBox(height: 8),
                  TextButton.icon(
                    icon: const Icon(Icons.download, size: 16),
                    label: const Text('Spara avtal till mobil'),
                    onPressed: () {
                      launchUrl(Uri.parse(videoUrl), mode: LaunchMode.externalApplication);
                    },
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class InAppVideoPlayerScreen extends StatefulWidget {
  final String videoUrl;
  const InAppVideoPlayerScreen({super.key, required this.videoUrl});

  @override
  State<InAppVideoPlayerScreen> createState() => _InAppVideoPlayerScreenState();
}

class _InAppVideoPlayerScreenState extends State<InAppVideoPlayerScreen> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    await _videoPlayerController.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController,
      autoPlay: true,
      looping: false,
      aspectRatio: _videoPlayerController.value.aspectRatio,
    );
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white)),
      body: Center(
        child: _chewieController != null && _videoPlayerController.value.isInitialized
            ? Chewie(controller: _chewieController!)
            : const CircularProgressIndicator(color: Colors.white),
      ),
    );
  }
}

class _LinkableText extends StatelessWidget {
  final String text;
  final Color textColor;
  const _LinkableText({required this.text, required this.textColor});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(!url.startsWith('http') ? 'https://$url' : url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Kunde inte öppna länk: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final RegExp linkRegExp = RegExp(
      r'((https?:www\.)|(https?:\/\/)|(www\.))[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9]{1,6}(\/[-a-zA-Z0-9()@:%_\+.~#?&\/=]*)?',
      caseSensitive: false,
    );

    final List<InlineSpan> spans = [];

    text.splitMapJoin(
      linkRegExp,
      onMatch: (Match match) {
        final String url = match[0]!;
        spans.add(
          TextSpan(
            text: url,
            style: TextStyle(
              color: textColor == Colors.white ? Colors.blue.shade100 : Colors.blue,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()..onTap = () => _launchURL(url),
          ),
        );
        return '';
      },
      onNonMatch: (String nonUrlText) {
        spans.add(TextSpan(text: nonUrlText, style: TextStyle(color: textColor)));
        return '';
      },
    );

    return RichText(text: TextSpan(children: spans, style: const TextStyle(fontSize: 16)));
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