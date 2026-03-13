// lib/presentation/screens/ads_screen.dart

import 'dart:io';
import 'package:fixli_app/presentation/providers/ad_provider.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/rating_provider.dart';
import 'package:fixli_app/presentation/screens/ad_radius_filter_screen.dart';
import 'package:fixli_app/presentation/screens/category_detail_screen.dart';
import 'package:fixli_app/presentation/screens/create_ad_screen.dart';
import 'package:fixli_app/presentation/screens/map_picker_screen.dart';
import 'package:fixli_app/presentation/widgets/detail_dialogs.dart';
import 'package:fixli_app/presentation/widgets/empty_state_widget.dart';
import 'package:fixli_app/presentation/widgets/shimmer_list_placeholder.dart';
import 'package:fixli_app/data/datasources/app_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

class AdCategory {
  final String name;
  final IconData icon;
  final Color color;
  final String imagePath;
  const AdCategory(this.name, this.icon, this.color, this.imagePath);
}

// Lista på kategorier
final List<AdCategory> adCategories = [
  const AdCategory('Allt i allo', Icons.handyman_outlined, Colors.deepOrange, 'assets/handy.png'),
  const AdCategory('Djur & Gårdshjälp', Icons.pets_outlined, Colors.deepOrange, 'assets/Djur & Husdjurspassning.png'),
  const AdCategory('El & Installation', Icons.electrical_services_outlined, Colors.orange, 'assets/El & Installation.png'),
  const AdCategory('Event & Festhjälp', Icons.more_horiz_outlined, Colors.grey, 'assets/party.png'),
  const AdCategory('Flytt, Transport & Leverans', Icons.local_shipping_outlined, Colors.indigo, 'assets/Flytt & Transport.png'),
  const AdCategory('Fordon, Maskin & Reparation', Icons.car_repair_outlined, Colors.blueGrey, 'assets/Fordon & Maskin.png'),
  const AdCategory('Glas & Fönster', Icons.more_horiz_outlined, Colors.grey, 'assets/fonster.png'),
  const AdCategory('IT-support & Teknikhjälp', Icons.computer_outlined, Colors.deepPurple, 'assets/IT-support & Teknikhjälp.png'),
  const AdCategory('Lås & Säkerhet', Icons.more_horiz_outlined, Colors.grey, 'assets/sakerhet.png'),
  const AdCategory('Läxhjälp & Lektioner', Icons.school_outlined, Colors.indigoAccent, 'assets/Läxhjälp & Lektioner.png'),
  const AdCategory('Marknadsföring & Sociala Medier', Icons.more_horiz_outlined, Colors.grey, 'assets/socialmedia.png'),
  const AdCategory('Montering & Ihopsättning', Icons.build_outlined, Colors.blueGrey, 'assets/Montering & Ihopsättning.png'),
  const AdCategory('Måleri, Tapetsering & Textil', Icons.format_paint_outlined, Colors.purple, 'assets/Måleri & Tapetsering.png'),
  const AdCategory('Rörmokeri & VVS', Icons.plumbing_outlined, Colors.blue, 'assets/Rörmokeri & VVS.png'),
  const AdCategory('Sanering & Skadedjur', Icons.more_horiz_outlined, Colors.grey, 'assets/skadedjur.png'),
  const AdCategory('Snickeri & Bygg', Icons.carpenter_outlined, Colors.brown, 'assets/Snickeri & Bygg.png'),
  const AdCategory('Städ & Hemvård', Icons.cleaning_services_outlined, Colors.lightBlue, 'assets/Städ & Hemvård.png'),
  const AdCategory('Trädgård & Utemiljö', Icons.grass_outlined, Colors.green, 'assets/Trädgård & Utemiljö.png'),
  const AdCategory('Diverse & Övriga tjänster', Icons.more_horiz_outlined, Colors.grey, 'assets/Diverse & Övriga tjänster.png'),
];

class AdsScreen extends ConsumerStatefulWidget {
  const AdsScreen({super.key});

  @override
  ConsumerState<AdsScreen> createState() => _AdsScreenState();
}

class _AdsScreenState extends ConsumerState<AdsScreen> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(title: const Text('Utforska tjänster')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),

              // ✅ NY DESIGNAD BANNER
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00695C), Color(0xFF004D40)], // Mörk teal
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: Stack(
                    children: [
                      // Dekorativ cirkel bakom texten
                      Positioned(
                        right: -30,
                        top: -30,
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.storefront_outlined, color: Colors.white, size: 30),
                                ),
                                const SizedBox(width: 16),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Är du en Fixare?',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 6),
                                      Text(
                                        'Skapa en företagsprofil och nå ut till fler kunder i ditt område.',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (user == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logga in för att skapa annons.')));
                                  } else {
                                    // ✅ HÄR VÄNTAR VI PÅ RESULTATET FRÅN CREATE_AD_SCREEN
                                    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateAdScreen()));

                                    // Om result är true (inskickat), visa dialogen HÄR på AdsScreen
                                    if (result == true && mounted) {
                                      showDialog(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: const Text('Tack!'),
                                          content: const Text('Din annons har skickats in. Den granskas nu av en administratör och blir synlig så fort den godkänts.'),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(ctx),
                                              child: const Text('OK'),
                                            )
                                          ],
                                        ),
                                      );
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF004D40),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  'Skapa Annons',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
              Text('Alla tjänster', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const Divider(),
              const SizedBox(height: 16),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: adCategories.length,
                itemBuilder: (context, index) {
                  final category = adCategories[index];
                  return _CategoryListItem(category: category);
                },
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryListItem extends ConsumerWidget {
  final AdCategory category;
  const _CategoryListItem({required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CategoryDetailScreen(categoryName: category.name),
            ),
          );
        },
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(category.imagePath),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.4),
                BlendMode.darken,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Align(
              alignment: Alignment.center,
              child: Text(
                category.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      blurRadius: 4.0,
                      color: Colors.black,
                      offset: Offset(2.0, 2.0),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}