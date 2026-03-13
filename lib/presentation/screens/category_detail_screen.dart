// lib/presentation/screens/category_detail_screen.dart

import 'dart:io';
import 'package:fixli_app/data/datasources/app_database.dart';
import 'package:fixli_app/presentation/providers/ad_provider.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/rating_provider.dart'; // ✅ NY IMPORT
import 'package:fixli_app/presentation/screens/ad_radius_filter_screen.dart';
import 'package:fixli_app/presentation/widgets/detail_dialogs.dart';
import 'package:fixli_app/presentation/widgets/empty_state_widget.dart';
import 'package:fixli_app/presentation/widgets/shimmer_list_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategoryDetailScreen extends ConsumerStatefulWidget {
  final String categoryName;
  const CategoryDetailScreen({super.key, required this.categoryName});

  @override
  ConsumerState<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends ConsumerState<CategoryDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(adRadiusCenterProvider.notifier).state = null;
      ref.read(adSearchQueryProvider.notifier).state = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final adsAsync = ref.watch(adsByCategoryProvider(widget.categoryName));

    final user = ref.watch(authProvider).user;
    final isAdmin = user?.isAdmin ?? false;
    final radiusCenter = ref.watch(adRadiusCenterProvider);

    return Scaffold(
      appBar: AppBar(title: Text(widget.categoryName)),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(16.0),
              color: Theme.of(context).colorScheme.background,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    decoration: const InputDecoration(labelText: 'Sök på titel, stad, etc...', prefixIcon: Icon(Icons.search)),
                    onChanged: (value) { ref.read(adSearchQueryProvider.notifier).state = value; },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      ActionChip(
                        avatar: Icon(Icons.travel_explore, color: radiusCenter != null ? Colors.white : Colors.black54),
                        label: Text('Avstånd', style: TextStyle(color: radiusCenter != null ? Colors.white : Colors.black87)),
                        backgroundColor: radiusCenter != null ? Colors.teal : Colors.grey.shade300,
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => AdRadiusFilterScreen(categoryName: widget.categoryName)));
                        },
                      ),
                    ],
                  ),
                  if (radiusCenter != null)
                    TextButton(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, visualDensity: VisualDensity.compact),
                      child: const Text('Nollställ avståndsfilter'),
                      onPressed: () => ref.read(adRadiusCenterProvider.notifier).state = null,
                    ),
                ],
              ),
            ),
          ),

          adsAsync.when(
            loading: () => const SliverToBoxAdapter(child: ShimmerListPlaceholder()),
            error: (err, st) => SliverToBoxAdapter(child: Center(child: Text('Fel: $err'))),
            data: (ads) {
              if (ads.isEmpty) {
                return const SliverToBoxAdapter(
                  child: EmptyStateWidget(
                    title: 'Inga annonser',
                    subtitle: 'Det finns inga utvalda fixare i denna kategori just nu.',
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                      (ctx, index) {
                    final ad = ads[index];
                    return _SponsoredAdCard(ad: ad, isAdmin: isAdmin);
                  },
                  childCount: ads.length,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SponsoredAdCard extends ConsumerWidget {
  final Ad ad;
  final bool isAdmin;

  const _SponsoredAdCard({required this.ad, required this.isAdmin});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✅ HÄR BYTTE VI PROVIDER: Från adLikesProvider till adAverageRatingProvider
    final ratingAsync = ref.watch(adAverageRatingProvider(ad.id));

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => showAdDetailDialog(context, ad),
        child: SizedBox(
          height: 110,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 110,
                height: 110,
                child: ad.logoPath != null
                    ? Image.network(
                  ad.logoPath!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: Colors.grey.shade200, child: const Icon(Icons.business, color: Colors.grey)),
                )
                    : Container(color: Colors.grey.shade200, child: const Icon(Icons.business, color: Colors.grey)),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              ad.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.verified, color: Colors.teal, size: 16),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ad.city,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      if (isAdmin)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: InkWell(
                            onTap: () => ref.read(adListProvider.notifier).deleteAd(ad.id),
                            child: const Text("Radera", style: TextStyle(color: Colors.red, fontSize: 12)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // ✅ HÄR ÄR DEN NYA BETYGS-VISNINGEN ISTÄLLET FÖR TUMMEN
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ratingAsync.when(
                      data: (avg) => Column(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 24),
                          const SizedBox(height: 4),
                          Text(
                            avg.average > 0 ? avg.average.toString() : '-',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '(${avg.count})',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                          ),
                        ],
                      ),
                      loading: () => const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                      error: (_, __) => const Icon(Icons.star_border, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}