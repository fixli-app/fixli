// lib/presentation/screens/create_ad_screen.dart

import 'dart:io';
import 'package:fixli_app/presentation/providers/ad_provider.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/screens/ads_screen.dart'; // För adCategories
import 'package:fixli_app/presentation/screens/map_picker_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';

class CreateAdScreen extends ConsumerStatefulWidget {
  const CreateAdScreen({super.key});

  @override
  ConsumerState<CreateAdScreen> createState() => _CreateAdScreenState();
}

class _CreateAdScreenState extends ConsumerState<CreateAdScreen> {
  // Controllers
  final _titleController = TextEditingController();
  final _orgNumberController = TextEditingController();
  final _bodyController = TextEditingController();
  final _locationController = TextEditingController();
  final _websiteController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  File? _selectedLogo;
  double? _selectedLatitude;
  double? _selectedLongitude;
  String? _selectedCategory;

  // ✅ Prenumerationsval
  bool _subscribeToJobs = false;
  double _notificationRadius = 30; // Default 30 km

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    if (user != null) {
      _emailController.text = user.email;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _orgNumberController.dispose();
    _bodyController.dispose();
    _locationController.dispose();
    _websiteController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _openMapPicker() async {
    FocusScope.of(context).unfocus();
    final result = await Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(builder: (ctx) => const MapPickerScreen()),
    );
    if (result != null) {
      setState(() {
        _locationController.text = result.address;
        _selectedLatitude = result.coordinates.latitude;
        _selectedLongitude = result.coordinates.longitude;
      });
    }
  }

  Future<void> _pickLogo() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 600,
      );
      if (pickedFile == null) return;

      final cropped = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Beskär logotyp',
            toolbarColor: Colors.teal,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
            activeControlsWidgetColor: Colors.teal,
            hideBottomControls: false,
          ),
          IOSUiSettings(
            title: 'Beskär logotyp',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
          ),
        ],
      );

      if (cropped != null) {
        setState(() {
          _selectedLogo = File(cropped.path);
        });
      }
    } catch (e) {
      debugPrint('Fel vid val av logotyp: $e');
    }
  }

  Future<void> _showCategoryPicker() async {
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
                  Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Välj Bransch/Kategori', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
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
                      itemCount: adCategories.length,
                      itemBuilder: (context, index) {
                        final categoryObj = adCategories[index];
                        final isSelected = _selectedCategory == categoryObj.name;

                        final style = _getCategoryStyle(categoryObj.name);

                        return InkWell(
                          onTap: () {
                            setState(() => _selectedCategory = categoryObj.name);
                            Navigator.pop(context);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected ? style.color.withOpacity(0.1) : Colors.white,
                              border: Border.all(color: isSelected ? style.color : Colors.grey.shade200, width: isSelected ? 2 : 1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: style.color.withOpacity(0.1),
                                  child: Icon(style.icon, color: style.color, size: 28),
                                ),
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Text(
                                    categoryObj.name,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                      color: Colors.black87,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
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

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Välj en kategori')));
      return;
    }

    final user = ref.read(authProvider).user;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Du måste vara inloggad.')));
      return;
    }

    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));

    final success = await ref.read(adListProvider.notifier).addAd(
      title: _titleController.text.trim(),
      body: _bodyController.text.trim(),
      city: _locationController.text.trim(),
      category: _selectedCategory!,
      userId: user.id,
      ownerEmail: user.email,
      orgNumber: _orgNumberController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      website: _websiteController.text.trim(),
      latitude: _selectedLatitude,
      longitude: _selectedLongitude,
      logoFile: _selectedLogo,
      // Skicka med prenumerationsval
      subscribeToJobs: _subscribeToJobs,
      notificationRadiusKm: _subscribeToJobs ? _notificationRadius.round() : null,
    );

    if (!mounted) return;
    Navigator.pop(context);

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Något gick fel. Försök igen.'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Skapa Företagsprofil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.teal.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified_user, color: Colors.teal.shade800),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Din annons granskas manuellt. Se till att ange korrekt organisationsnummer.',
                        style: TextStyle(color: Colors.teal.shade900, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Center(
                child: GestureDetector(
                  onTap: _pickLogo,
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey.shade300),
                          image: _selectedLogo != null ? DecorationImage(image: FileImage(_selectedLogo!), fit: BoxFit.cover) : null,
                        ),
                        child: _selectedLogo == null ? const Icon(Icons.add_a_photo, size: 40, color: Colors.grey) : null,
                      ),
                      const SizedBox(height: 8),
                      const Text('Ladda upp Logotyp', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Företagsnamn / Rubrik', prefixIcon: Icon(Icons.business)),
                validator: (val) => (val?.isEmpty ?? true) ? 'Ange företagsnamn' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _orgNumberController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Organisationsnummer', prefixIcon: Icon(Icons.badge_outlined), helperText: 'Format: 556677-8899'),
                validator: (val) => (val?.isEmpty ?? true) ? 'Ange organisationsnummer' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _bodyController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Beskrivning av tjänster', alignLabelWithHint: true),
                validator: (val) => (val?.isEmpty ?? true) ? 'Beskriv verksamheten' : null,
              ),
              const SizedBox(height: 16),

              InkWell(
                onTap: _showCategoryPicker,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Bransch / Kategori', border: OutlineInputBorder(), prefixIcon: Icon(Icons.category_outlined), suffixIcon: Icon(Icons.arrow_drop_down)),
                  child: Text(_selectedCategory ?? 'Välj kategori', style: TextStyle(color: _selectedCategory == null ? Colors.black54 : Colors.black87, fontWeight: _selectedCategory == null ? FontWeight.normal : FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _locationController,
                readOnly: true,
                onTap: _openMapPicker,
                decoration: const InputDecoration(labelText: 'Säte / Stad', prefixIcon: Icon(Icons.map_outlined)),
                validator: (val) => (val?.isEmpty ?? true) ? 'Välj plats' : null,
              ),

              const SizedBox(height: 24),
              const Text('Kontaktuppgifter (Synliga för kunder)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'E-post', prefixIcon: Icon(Icons.email_outlined)),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Telefon', prefixIcon: Icon(Icons.phone_outlined)),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _websiteController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(labelText: 'Hemsida (valfritt)', prefixIcon: Icon(Icons.language)),
              ),

              // ✅ SEKTION: Jobbnotiser
              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 16),
              const Text('Jobbaviseringar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Vill du prenumerera på alla relevanta uppdrag inom ditt område?', style: TextStyle(fontSize: 14)),
                value: _subscribeToJobs,
                onChanged: (val) {
                  setState(() => _subscribeToJobs = val);
                },
                activeColor: Colors.teal,
              ),
              if (_subscribeToJobs) ...[
                const SizedBox(height: 16),
                Text('Radie: ${_notificationRadius.round()} km', style: const TextStyle(fontWeight: FontWeight.bold)),
                Slider(
                  value: _notificationRadius,
                  min: 5,
                  max: 100,
                  divisions: 19,
                  label: '${_notificationRadius.round()} km',
                  activeColor: Colors.teal,
                  onChanged: (val) {
                    setState(() => _notificationRadius = val);
                  },
                ),
                // ✅ UPPDATERAD TEXT-LOGIK HÄR:
                Text(
                  _selectedCategory == 'Allt i allo'
                      ? 'Som "Allt i allo"-fixare får du notiser om nya uppdrag inom ALLA kategorier inom ${_notificationRadius.round()} km från din valda plats.'
                      : 'Du får notiser om nya uppdrag inom kategorin "${_selectedCategory ?? 'din kategori'}" inom ${_notificationRadius.round()} km från din valda plats.',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Skicka in för granskning', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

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
    case 'Allt i allo': return CategoryStyle(Icons.handyman_outlined, Colors.blueGrey);
    default: return CategoryStyle(Icons.category, Colors.grey);
  }
}