// lib/presentation/screens/applicants_screen.dart

import 'package:fixli_app/data/repositories/job_application_repository.dart';
import 'package:fixli_app/presentation/providers/application_provider.dart';
import 'package:fixli_app/presentation/providers/request_provider.dart';
import 'package:fixli_app/presentation/screens/public_profile_screen.dart';
// ✅ IMPORT FÖR VIDEOSPELAREN (Ligger i chat_screens enligt din struktur)
import 'package:fixli_app/presentation/screens/chat_screens.dart';
import 'package:fixli_app/presentation/widgets/empty_state_widget.dart';
import 'package:fixli_app/presentation/widgets/shimmer_list_placeholder.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ApplicantsScreen extends ConsumerWidget {
  final String requestId;
  const ApplicantsScreen({super.key, required this.requestId});

  Future<void> _accept(BuildContext context, WidgetRef ref, ApplicantWithDetails applicant) async {
    // ✅ KORRIGERING: 'applicantId' behövs inte längre här.
    await locator<JobApplicationRepository>().acceptApplicant(
      applicationId: applicant.application.id,
      requestId: requestId,
    );

    // Invalidera alla providers som kan påverkas av ändringen
    ref.invalidate(applicantsProvider(requestId));
    ref.invalidate(requestListProvider);
    ref.invalidate(latestRequestsProvider);
    ref.invalidate(myRequestsProvider);

    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applicantsAsync = ref.watch(applicantsProvider(requestId));

    return Scaffold(
      backgroundColor: Colors.grey.shade50, // Lite mjukare bakgrund
      appBar: AppBar(
        title: const Text('Sökande till uppdraget'),
        elevation: 0,
      ),
      body: applicantsAsync.when(
        loading: () => const ShimmerListPlaceholder(),
        error: (err, st) => Center(child: Text('Fel: $err')),
        data: (applicants) {
          if (applicants.isEmpty) {
            return const EmptyStateWidget(
                title: 'Inga sökande',
                subtitle: 'Ingen har anmält intresse för detta uppdrag än.'
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16.0), // Mer padding för luftigare design
            itemCount: applicants.length,
            itemBuilder: (ctx, index) {
              final applicantDetails = applicants[index];
              final applicant = applicantDetails.applicant;
              final application = applicantDetails.application;
              final rating = applicantDetails.averageRating;

              // ✅ Hämta video-URL från ansökan
              final videoUrl = application.videoUrl;

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- HEADER: PROFIL & KNAPP ---
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => PublicProfileScreen(
                                  userId: applicant.id,
                                  userName: applicant.name,
                                ),
                              ));
                            },
                            child: CircleAvatar(
                              radius: 28,
                              backgroundColor: Colors.grey.shade200,
                              backgroundImage: applicant.profilePicturePath != null
                                  ? NetworkImage(applicant.profilePicturePath!)
                                  : null,
                              child: applicant.profilePicturePath == null
                                  ? Text(
                                  applicant.name.substring(0, 1).toUpperCase(),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black54)
                              )
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    applicant.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.star, color: Colors.amber, size: 16),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${rating.average} (${rating.count} omdömen)',
                                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () => _accept(context, ref, applicantDetails),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            ),
                            child: const Text('Välj', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),

                    const Divider(height: 1, thickness: 1, color: Color(0xFFF0F0F0)),

                    // --- BODY: MEDDELANDE & VIDEO ---
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (application.message.isNotEmpty) ...[
                            Text(
                                "Ansökan:",
                                style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5
                                )
                            ),
                            const SizedBox(height: 6),
                            Text(
                              application.message,
                              style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // ✅ VIDEO-KNAPP (Visas bara om video finns)
                          if (videoUrl != null && videoUrl.isNotEmpty)
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.black87,
                                  backgroundColor: Colors.grey.shade50,
                                  side: BorderSide(color: Colors.grey.shade300),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: const Icon(Icons.play_circle_fill, color: Colors.red, size: 24),
                                label: const Text(
                                  'Se videoansökan',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      // Vi återanvänder videospelaren vi skapade för chatten
                                      builder: (_) => InAppVideoPlayerScreen(videoUrl: videoUrl),
                                    ),
                                  );
                                },
                              ),
                            ),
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
}