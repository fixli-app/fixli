// lib/presentation/widgets/emergency_dialog.dart

import 'dart:io';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/request_provider.dart';
import 'package:fixli_app/presentation/screens/map_picker_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void showEmergencyDialog(BuildContext context, WidgetRef ref) {
  showDialog(
    context: context,
    builder: (_) => const _EmergencyDialogContent(),
  );
}

class _EmergencyDialogContent extends ConsumerStatefulWidget {
  const _EmergencyDialogContent();

  @override
  ConsumerState<_EmergencyDialogContent> createState() => __EmergencyDialogContentState();
}

class __EmergencyDialogContentState extends ConsumerState<_EmergencyDialogContent> {
  final _descCtrl = TextEditingController();
  String? _selectedCategory;
  String? _address;
  double? _lat;
  double? _lng;
  bool _loading = false;

  final List<String> _emergencyCategories = [
    'Djur & Gårdshjälp',
    'El & Installation',
    'Event & Festhjälp',
    'Flytt, Transport & Leverans',
    'Fordon, Maskin & Reparation',
    'Glas & Fönster',
    'IT-support & Teknikhjälp',
    'Lås & Säkerhet',
    'Läxhjälp & Lektioner',
    'Marknadsföring & Sociala Medier',
    'Montering & Ihopsättning',
    'Måleri, Tapetsering & Textil',
    'Rörmokeri & VVS',
    'Sanering & Skadedjur',
    'Snickeri & Bygg',
    'Städ & Hemvård',
    'Trädgård & Utemiljö',
    'Diverse & Övriga tjänster'
  ];

  // ✅ VISAR KATEGORIER I ETT GRID
  Future<void> _showEmergencyCategoryPicker() async {
    FocusScope.of(context).unfocus();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 50, height: 5,
                    decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Vad har hänt?',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.red),
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      controller: controller,
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 0.85,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: _emergencyCategories.length,
                      itemBuilder: (context, index) {
                        final category = _emergencyCategories[index];
                        final isSelected = _selectedCategory == category;
                        final catStyle = _getCategoryStyle(category);

                        return InkWell(
                          onTap: () {
                            setState(() => _selectedCategory = category);
                            Navigator.pop(context);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.red.shade50 : Colors.white,
                              border: Border.all(
                                color: isSelected ? Colors.red : Colors.grey.shade200,
                                width: isSelected ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                if (!isSelected)
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 4, offset: const Offset(0, 2),
                                  )
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: isSelected ? Colors.red.shade100 : catStyle.color.withOpacity(0.1),
                                  child: Icon(catStyle.icon, color: isSelected ? Colors.red : catStyle.color, size: 28),
                                ),
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Text(
                                    category,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                      color: isSelected ? Colors.red.shade900 : Colors.black87,
                                    ),
                                    maxLines: 2, overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.red.shade50,
      title: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.red, size: 30),
          SizedBox(width: 10),
          Text('AKUT HJÄLP', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Akuta uppdrag matchas direkt mot företag i din närhet inom vald kategori.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 16),

            // 1. Kategori (Ersatt med knapp)
            InkWell(
              onTap: _showEmergencyCategoryPicker,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Vad har hänt?',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.arrow_drop_down),
                ),
                child: _selectedCategory == null
                    ? const Text('Välj kategori', style: TextStyle(color: Colors.black54))
                    : Text(_selectedCategory!, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 12),

            // 2. Beskrivning
            TextField(
              controller: _descCtrl,
              decoration: const InputDecoration(
                labelText: 'Beskriv problemet kort',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 12),

            // 3. Plats
            InkWell(
              onTap: () async {
                final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const MapPickerScreen()));
                if (res != null) {
                  setState(() {
                    _address = res.address;
                    _lat = res.coordinates.latitude;
                    _lng = res.coordinates.longitude;
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _address ?? 'Tryck för att välja plats *',
                        style: TextStyle(color: _address == null ? Colors.grey.shade700 : Colors.black),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Avbryt')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white))
              : const Text('LARM'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (_selectedCategory == null || _descCtrl.text.isEmpty || _lat == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fyll i alla fält.')));
      return;
    }

    setState(() => _loading = true);
    final user = ref.read(authProvider).user!;

    try {
      await ref.read(requestListProvider.notifier).addRequest(
        title: "AKUT: $_selectedCategory",
        body: _descCtrl.text,
        location: _address!,
        price: "Enl. överenskommelse",
        time: "NU",
        userId: user.id,
        category: _selectedCategory,
        latitude: _lat,
        longitude: _lng,
        type: 'seeking',
        contactPreference: 'Ring mig direkt!',
        isEmergency: true,
      );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Akut-larm skickat till fixare i närheten!'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ett fel inträffade: $e')));
      }
    }
  }
}

// ✅ HELPER FÖR STYLING (Återanvänds här också)
class CategoryStyle {
  final IconData icon;
  final Color color;
  CategoryStyle(this.icon, this.color);
}

CategoryStyle _getCategoryStyle(String category) {
  switch (category) {
    case 'Alla': return CategoryStyle(Icons.grid_view, Colors.teal);
    case 'Djur & Gårdshjälp': return CategoryStyle(Icons.pets, Colors.pink);
    case 'El & Installation': return CategoryStyle(Icons.bolt, Colors.orange);
    case 'Event & Festhjälp': return CategoryStyle(Icons.celebration, Colors.purpleAccent);
    case 'Flytt, Transport & Leverans': return CategoryStyle(Icons.local_shipping, Colors.blue);
    case 'Fordon, Maskin & Reparation': return CategoryStyle(Icons.car_repair, Colors.redAccent);
    case 'Glas & Fönster': return CategoryStyle(Icons.window, Colors.lightBlue);
    case 'IT-support & Teknikhjälp': return CategoryStyle(Icons.computer, Colors.deepPurple);
    case 'Lås & Säkerhet': return CategoryStyle(Icons.lock, Colors.blueGrey);
    case 'Läxhjälp & Lektioner': return CategoryStyle(Icons.school, Colors.brown);
    case 'Marknadsföring & Sociala Medier': return CategoryStyle(Icons.campaign, Colors.teal);
    case 'Montering & Ihopsättning': return CategoryStyle(Icons.build, Colors.amber.shade700);
    case 'Måleri, Tapetsering & Textil': return CategoryStyle(Icons.format_paint, Colors.purple);
    case 'Rörmokeri & VVS': return CategoryStyle(Icons.plumbing, Colors.cyan);
    case 'Sanering & Skadedjur': return CategoryStyle(Icons.pest_control, Colors.green.shade800);
    case 'Snickeri & Bygg': return CategoryStyle(Icons.handyman, Colors.brown.shade700);
    case 'Städ & Hemvård': return CategoryStyle(Icons.cleaning_services, Colors.lightBlueAccent);
    case 'Trädgård & Utemiljö': return CategoryStyle(Icons.grass, Colors.green);
    default: return CategoryStyle(Icons.category, Colors.grey);
  }
}