import 'dart:io';
import 'package:fixli_app/data/repositories/rating_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/rating_provider.dart';
import 'package:fixli_app/presentation/widgets/detail_dialogs.dart'; // För PhotoViewerScreen
import 'package:fixli_app/presentation/screens/public_profile_screen.dart'; // ✅ Navigering
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:timeago/timeago.dart' as timeago;

class AdReviewsScreen extends ConsumerStatefulWidget {
  final String adId;
  final String adTitle;
  final bool isAdOwner;

  const AdReviewsScreen({
    super.key,
    required this.adId,
    required this.adTitle,
    this.isAdOwner = false,
  });

  @override
  ConsumerState<AdReviewsScreen> createState() => _AdReviewsScreenState();
}

class _AdReviewsScreenState extends ConsumerState<AdReviewsScreen> {

  // ✅ UPPDATERAD: Nu med GULA stjärnor (Colors.amber)
  Widget _buildSummaryRow(String label, double value) {
    // Om värdet är 0 eller lägre, visa ett streck
    final displayValue = value > 0 ? value.toString() : '-';
    final textColor = value > 0 ? Colors.black87 : Colors.grey;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0), // Lite mer luft
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Rubrik (Vänster)
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.black54, fontSize: 14, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Stjärnor + Siffra (Höger)
          Row(
            children: [
              // Generera 5 små stjärnor
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (index) {
                  // Fyll i stjärnan om indexet är mindre än det avrundade värdet
                  final isFilled = value > 0 && index < value.round();
                  return Icon(
                    isFilled ? Icons.star : Icons.star_border,
                    size: 18,
                    // ✅ ÄNDRAD FÄRG HÄR: Colors.amber istället för Colors.teal
                    color: isFilled ? Colors.amber : Colors.grey.shade300,
                  );
                }),
              ),
              const SizedBox(width: 8),
              // Siffran sist
              SizedBox(
                width: 24, // Fast bredd så att siffrorna linjerar snyggt vertikalt
                child: Text(
                    displayValue,
                    textAlign: TextAlign.end,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor)
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ✅ NY DIALOGLOGIK
  void _showAddReviewDialog(BuildContext parentContext, WidgetRef ref) async {
    final user = ref.read(authProvider).user;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(parentContext).showSnackBar(
          const SnackBar(content: Text('Du måste logga in för att lämna ett betyg.')),
        );
      }
      return;
    }

    final repo = locator<RatingRepository>();
    final nextAllowedDate = await repo.getNextAllowedRatingDate(widget.adId, user.id);

    if (nextAllowedDate != null && mounted) {
      final daysLeft = nextAllowedDate.difference(DateTime.now()).inDays;
      final displayDays = daysLeft == 0 ? "mindre än en dag" : "$daysLeft dagar";
      ScaffoldMessenger.of(parentContext).showSnackBar(
        SnackBar(content: Text('Du har nyligen betygsatt denna annons. Du kan lämna ett nytt omdöme om $displayDays.'), backgroundColor: Colors.orange),
      );
      return;
    }

    if (!mounted) return;

    // ✅ State variabler för de 4 kriterierna (Startar på 5)
    int qRating = 5; // Kvalitet
    int tRating = 5; // Tid
    int cRating = 5; // Kommunikation
    int oRating = 5; // Total upplevelse

    final commentController = TextEditingController();
    List<File> selectedImages = [];

    await showDialog(
      context: parentContext,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.0)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        insetPadding: const EdgeInsets.all(16), // Maximerar bredd på mindre skärmar
        child: StatefulBuilder(
          builder: (context, setDialogState) {

            Future<void> pickImages() async {
              final picker = ImagePicker();
              try {
                final List<XFile> images = await picker.pickMultiImage();
                if (images.isNotEmpty) {
                  if (context.mounted) {
                    setDialogState(() {
                      selectedImages.addAll(images.map((x) => File(x.path)));
                    });
                  }
                }
              } catch (e) {
                debugPrint('Kunde inte välja bilder: $e');
              }
            }

            // ✅ Beräkna medelvärdet live för feedback
            double currentAverage = (qRating + tRating + cRating + oRating) / 4.0;

            return SizedBox(
              width: double.maxFinite, // Säkerställ full bredd
              child: SingleChildScrollView( // Förhindra pixel overflow
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Lämna ett omdöme',
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ditt betyg hjälper andra att välja rätt.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // ✅ 1. KVALITET
                      _buildCriteriaRow(
                        context: context,
                        label: 'Kvalitet',
                        infoText: 'Hur var kvaliteten på det utförda arbetet? Var det fackmannamässigt utfört?',
                        value: qRating,
                        onChanged: (v) => setDialogState(() => qRating = v),
                      ),
                      const Divider(height: 24),

                      // ✅ 2. TID & AVTAL
                      _buildCriteriaRow(
                        context: context,
                        label: 'Tid & Avtal',
                        infoText: 'Hölls överenskomna tider? Blev jobbet klart när det skulle?',
                        value: tRating,
                        onChanged: (v) => setDialogState(() => tRating = v),
                      ),
                      const Divider(height: 24),

                      // ✅ 3. KOMMUNIKATION
                      _buildCriteriaRow(
                        context: context,
                        label: 'Kommunikation',
                        infoText: 'Var det lätt att få tag på fixaren? Fick du tydliga svar?',
                        value: cRating,
                        onChanged: (v) => setDialogState(() => cRating = v),
                      ),
                      const Divider(height: 24),

                      // ✅ 4. TOTAL UPPLEVELSE
                      _buildCriteriaRow(
                        context: context,
                        label: 'Total upplevelse',
                        infoText: 'Hur nöjd är du totalt sett med hela uppdraget?',
                        value: oRating,
                        onChanged: (v) => setDialogState(() => oRating = v),
                      ),

                      const SizedBox(height: 16),
                      // Visa det uträknade snittet
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.teal.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.teal.shade100),
                          ),
                          child: Text(
                            'Ditt snittbetyg: ${currentAverage.toStringAsFixed(1)} / 5.0',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      TextField(
                        controller: commentController,
                        decoration: const InputDecoration(
                          labelText: 'Skriv en kommentar (valfritt)',
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),

                      OutlinedButton.icon(
                        onPressed: pickImages,
                        icon: const Icon(Icons.add_a_photo),
                        label: const Text('Lägg till bilder'),
                      ),

                      if (selectedImages.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 80,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: selectedImages.length,
                            itemBuilder: (ctx, i) {
                              return Stack(
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      image: DecorationImage(image: FileImage(selectedImages[i]), fit: BoxFit.cover),
                                      border: Border.all(color: Colors.grey.shade300),
                                    ),
                                  ),
                                  Positioned(
                                    right: 4,
                                    top: 4,
                                    child: GestureDetector(
                                      onTap: () {
                                        setDialogState(() {
                                          selectedImages.removeAt(i);
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.close, color: Colors.white, size: 16),
                                      ),
                                    ),
                                  )
                                ],
                              );
                            },
                          ),
                        )
                      ],

                      const SizedBox(height: 24),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('Avbryt'),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () async {
                              Navigator.pop(dialogContext);

                              if (!mounted) return;
                              ScaffoldMessenger.of(parentContext).showSnackBar(
                                const SnackBar(content: Text('Sparar omdöme och laddar upp bilder...'), duration: Duration(seconds: 2)),
                              );

                              try {
                                // ✅ Skicka med alla 4 värden
                                await repo.submitAdRating(
                                  adId: widget.adId,
                                  quality: qRating,
                                  time: tRating,
                                  communication: cRating,
                                  totalExp: oRating,
                                  comment: commentController.text.trim(),
                                  raterUserId: user.id,
                                  images: selectedImages,
                                );

                                ref.invalidate(adReviewsListProvider(widget.adId));
                                ref.invalidate(adAverageRatingProvider(widget.adId));

                                if (mounted) {
                                  ScaffoldMessenger.of(parentContext).hideCurrentSnackBar();
                                  ScaffoldMessenger.of(parentContext).showSnackBar(
                                    const SnackBar(content: Text('Tack för ditt omdöme!'), backgroundColor: Colors.green),
                                  );
                                }
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(parentContext).hideCurrentSnackBar();
                                  ScaffoldMessenger.of(parentContext).showSnackBar(
                                    const SnackBar(content: Text('Kunde inte spara omdöme.'), backgroundColor: Colors.red),
                                  );
                                }
                              }
                            },
                            child: const Text('Skicka'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ✅ HJÄLPWIDGET FÖR ATT BYGGA EN BETYGSRAD MED INFO
  Widget _buildCriteriaRow({
    required BuildContext context,
    required String label,
    required String infoText,
    required int value,
    required Function(int) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(width: 4),
            // Info icon med dialog
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: Text(label),
                    content: Text(infoText),
                    actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
                  ),
                );
              },
              child: const Icon(Icons.info_outline, size: 18, color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(5, (index) {
            final starIndex = index + 1;
            return GestureDetector(
              onTap: () => onChanged(starIndex),
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Icon(
                  starIndex <= value ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 32, // Tillräckligt stort för touch
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  void _showReplyDialog(BuildContext context, int ratingId, String reviewerName) {
    final replyController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Svara till $reviewerName'),
        content: TextField(
          controller: replyController,
          decoration: const InputDecoration(hintText: 'Skriv ditt svar här...', border: OutlineInputBorder()),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Avbryt')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await locator<RatingRepository>().replyToAdRating(ratingId: ratingId, replyText: replyController.text.trim());
                ref.invalidate(adReviewsListProvider(widget.adId));
              } catch (e) {
              }
            },
            child: const Text('Svara'),
          )
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, int ratingId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ta bort omdöme'),
        content: const Text('Är du säker? Om du har laddat upp bilder raderas de också.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Avbryt')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Ta bort', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await locator<RatingRepository>().deleteAdRating(ratingId);
      ref.invalidate(adReviewsListProvider(widget.adId));
      ref.invalidate(adAverageRatingProvider(widget.adId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final reviewsAsync = ref.watch(adReviewsListProvider(widget.adId));
    final averageAsync = ref.watch(adAverageRatingProvider(widget.adId));
    final currentUser = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(title: Text('Omdömen: ${widget.adTitle}')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddReviewDialog(context, ref),
        label: const Text('Lämna omdöme'),
        icon: const Icon(Icons.rate_review),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              color: Colors.teal.shade50,
              child: averageAsync.when(
                data: (avg) => Column(
                  children: [
                    // ✅ NYTT: "Totalt snittbetyg"
                    const Text('Totalt snittbetyg', style: TextStyle(fontSize: 16, color: Colors.teal, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),

                    // Stora totalbetyget
                    Text(avg.average.toString(), style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.teal)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) => Icon(index < avg.average.round() ? Icons.star : Icons.star_border, color: Colors.amber, size: 28)),
                    ),
                    const SizedBox(height: 8),
                    Text('${avg.count} omdömen', style: const TextStyle(color: Colors.grey)),

                    const SizedBox(height: 24),

                    // ✅ UPPDATERAD: Detaljerad breakdown visas alltid
                    Container(
                      constraints: const BoxConstraints(maxWidth: 400),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.teal.shade100),
                      ),
                      child: Column(
                        children: [
                          _buildSummaryRow("Kvalitet på arbete", avg.avgQuality),
                          _buildSummaryRow("Tid & Överenskommelse", avg.avgTime),
                          _buildSummaryRow("Kommunikation", avg.avgCommunication),
                          _buildSummaryRow("Total upplevelse", avg.avgTotalExp),
                        ],
                      ),
                    ),
                  ],
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_,__) => const SizedBox(),
              ),
            ),
          ),
          reviewsAsync.when(
            data: (reviews) {
              if (reviews.isEmpty) {
                return const SliverFillRemaining(child: Center(child: Text('Inga omdömen än. Var den första!')));
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final review = reviews[index];
                    final isMe = currentUser != null && currentUser.id == review.rating.raterUserId;
                    final hasReply = review.rating.replyText != null;

                    ImageProvider? raterImageProvider;
                    final raterPic = review.rater.profilePicturePath;
                    if (raterPic != null && raterPic.isNotEmpty) {
                      if (raterPic.startsWith('http')) {
                        raterImageProvider = NetworkImage(raterPic);
                      } else {
                        raterImageProvider = FileImage(File(raterPic));
                      }
                    }

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PublicProfileScreen(
                                      userId: review.rater.id,
                                      userName: review.rater.name,
                                    ),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundImage: raterImageProvider,
                                    backgroundColor: Colors.grey.shade200,
                                    child: raterImageProvider == null
                                        ? Text(review.rater.name.isNotEmpty ? review.rater.name[0] : '?')
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          review.rater.name + (isMe ? ' (Du)' : ''),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            decoration: TextDecoration.underline,
                                            decorationColor: Colors.grey.shade400,
                                          ),
                                        ),
                                        Row(children: List.generate(5, (i) => Icon(i < review.rating.ratingValue ? Icons.star : Icons.star_border, size: 14, color: Colors.amber))),
                                      ],
                                    ),
                                  ),
                                  if (isMe)
                                    IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20), onPressed: () => _confirmDelete(context, ref, review.rating.id))
                                  else
                                    Text(timeago.format(review.rating.createdAt, locale: 'sv'), style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                ],
                              ),
                            ),

                            if (review.rating.comment != null && review.rating.comment!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(review.rating.comment!),
                            ],

                            if (review.rating.imagePaths.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 60,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: review.rating.imagePaths.length,
                                  itemBuilder: (ctx, imgIndex) {
                                    final imgPath = review.rating.imagePaths[imgIndex];
                                    return GestureDetector(
                                      onTap: () {
                                        Navigator.push(context, MaterialPageRoute(builder: (_) => PhotoViewerScreen(imagePath: imgPath)));
                                      },
                                      child: Container(
                                        width: 60,
                                        margin: const EdgeInsets.only(right: 8),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(6),
                                          image: DecorationImage(image: NetworkImage(imgPath), fit: BoxFit.cover),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              )
                            ],

                            if (hasReply) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8), border: Border(left: BorderSide(color: Colors.teal.shade300, width: 3))),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Svar från fixaren:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.teal)),
                                    const SizedBox(height: 4),
                                    Text(review.rating.replyText!, style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic)),
                                  ],
                                ),
                              )
                            ] else if (widget.isAdOwner && !hasReply) ...[
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => _showReplyDialog(context, review.rating.id, review.rater.name),
                                  icon: const Icon(Icons.reply, size: 16),
                                  label: const Text('Svara'),
                                ),
                              )
                            ]
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: reviews.length,
                ),
              );
            },
            loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
            error: (e, s) => SliverFillRemaining(child: Center(child: Text('Fel: $e'))),
          ),
        ],
      ),
    );
  }
}