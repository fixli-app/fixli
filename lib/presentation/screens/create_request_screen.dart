// lib/presentation/screens/create_request_screen.dart

import 'dart:io';
import 'package:fixli_app/data/repositories/request_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/request_provider.dart';
import 'package:fixli_app/presentation/screens/map_picker_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class CreateRequestScreen extends ConsumerStatefulWidget {
  const CreateRequestScreen({super.key});
  @override
  ConsumerState<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends ConsumerState<CreateRequestScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _locationController = TextEditingController();
  final _timeController = TextEditingController();
  final _priceController = TextEditingController();
  final _contactPrefController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  File? _selectedImage;
  double? _selectedLatitude;
  double? _selectedLongitude;
  String? _selectedCategory;

  String _requestType = 'seeking';
  String? _averagePriceTip;

  final List<String> _blackList = [
    'drogforsaljning', 'narkotikabrott', 'narkotikaforsaljning', 'knarkdeal', 'knarkare', 'knarksalj', 'dopningsmedel', 'steroidhandel', 'anabola', 'anabolasteroider', 'testosteronmissbruk', 'svartpiller', 'svartapotek', 'tablettforsaljning', 'pillerhandel', 'knarkkurir', 'drogkurir', 'knark', 'drog', 'drugs', 'drugz', 'droger', 'cannabis', 'hasch', 'weed', 'marijuana', 'kokain', 'ladd', 'tjack', 'amfetamin', 'tramadol', 'oxy', 'oxykodon', 'lustgas', 'ecstasy', 'mdma', 'lsd', 'ketamin', 'heroin', 'spice', 'xanor', 'benso', 'benzodiazepin', 'diazepam', 'kodein', 'lean', 'piller', 'snus', 'cigg', 'cigaretter', 'vape', 'fentanyl', 'morfin', 'metadon', 'ghb', 'gbl', 'rohypnol', 'benzozor', 'crack', 'crystal', 'meth', 'metamfetamin', 'partyknark', 'nätdrog',
    'snusk', 'sexannonser', 'porrannonser', 'porrhandel', 'porrforsaljning', 'sexchatt', 'sexcam', 'webbcamsex', 'privatshow', 'erotiskmassage', 'sexmassage', 'horverksamhet', 'kopasex', 'saljasex', 'sexarbete', 'sexslav', 'pornografiskt', 'pornografiskaannonser', 'escort', 'eskort', 'incall', 'outcall', 'naken', 'trosor', 'kåt', 'sug', 'avsugning', 'blowjob', 'happy ending', 'sexsälj', 'sexköp', 'hora', 'hor', 'prostitution', 'sexvideo', 'sexvideos', 'sexvideon', 'strip', 'stripping', 'sexvideochat', 'röv', 'rumpa', 'pussy', 'fitta', 'kuk', 'snopp', 'penis', 'knulla', 'onanera', 'runka', 'sexvideoannonser', 'sexvideohandel', 'sexvideo­försäljning', 'sexvideo­köp',
    'målvakt', 'målis', 'terror', 'spranga', 'sabotera', 'terrorism', 'terrorist', 'isrekrytering', 'extremism', 'radikalisering', 'hatbrott', 'dodsdom', 'avrattning', 'gisslantagande', 'bedrageri', 'bedragare', 'bluffannons', 'falskannons', 'kortbedrageri', 'idkapning', 'identitetsstold', 'phishing', 'scam', 'scammer', 'svartjobb', 'penningtvatt', 'tjanstefiffel', 'svartforsaljning', 'falskbetalning', 'vapenhandel', 'vapenforsaljning', 'skjutvapenforsaljning', 'olagligtvapen', 'automatvapen', 'halvautomatvapen', 'handgranat', 'sprangladdning', 'hemmagjordbomb', 'terrorhandling', 'terrorhot', 'masskjutning', 'mordforsok', 'grovmisshandel', 'livshot', 'dodslistor', 'vapen', 'pistol', 'revolver', 'gevär', 'hagelgevär', 'ammunition', 'skjutvapen', 'machete', 'batong', 'armborst', 'bomb', 'sprängmedel', 'granat', 'döda', 'mörda', 'misshandel', 'skjuta', 'knivhugga', 'slå ihjäl', 'överfall', 'rån', 'hot', 'hota', 'våldtäkt', 'spränga', 'attentat', 'gisslan', 'kidnappa', 'kidnappning', 'avrätta', 'tortera', 'misshandla', 'skada', 'bränna ner', 'sabotage'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showTypeSelectionDialog();
    });
  }

  bool _containsInappropriateContent(String text) {
    final lowerText = text.toLowerCase();
    for (final badWord in _blackList) {
      if (lowerText.contains(badWord)) {
        return true;
      }
    }
    return false;
  }

  void _calculateAveragePrice(String category) {
    final requestsAsync = ref.read(requestListProvider);

    requestsAsync.whenData((requests) {
      final categoryRequests = requests.where((r) => r.request.category == category).toList();

      if (categoryRequests.isEmpty) {
        setState(() => _averagePriceTip = null);
        return;
      }

      double total = 0;
      int count = 0;

      for (var r in categoryRequests) {
        final cleanPrice = r.request.price.replaceAll(RegExp(r'[^0-9]'), '');
        final price = double.tryParse(cleanPrice);
        if (price != null && price > 0) {
          total += price;
          count++;
        }
      }

      if (count > 0) {
        final average = (total / count).round();
        setState(() {
          _averagePriceTip = "$average kr";
        });
      } else {
        setState(() => _averagePriceTip = null);
      }
    });
  }

  Future<void> _showTypeSelectionDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Vad vill du göra?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.red),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListTile(
                title: const Text('Jag behöver hjälp'),
                subtitle: const Text('Lägg ut ett uppdrag som fixare kan söka.'),
                onTap: () {
                  setState(() => _requestType = 'seeking');
                  Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListTile(
                title: const Text('Jag erbjuder hjälp'),
                subtitle: const Text('Annonsera dina tjänster till andra.'),
                onTap: () {
                  setState(() => _requestType = 'offering');
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _locationController.dispose();
    _timeController.dispose();
    _priceController.dispose();
    _contactPrefController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      locale: const Locale('sv', 'SE'),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (pickedTime == null) return;

    final fullDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
    _timeController.text = DateFormat('yyyy-MM-dd HH:mm', 'sv_SE').format(fullDateTime);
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

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 50,
        maxWidth: 800,
      );
      if (pickedFile == null) return;

      if (!mounted) return;
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    } on PlatformException catch (e) {
      debugPrint('Fel vid val av bild (PlatformException): $e');
    } catch (e) {
      debugPrint('Fel vid val av bild: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kunde inte välja bilden.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ✅ NY MODAL: Grid-baserad kategoriväljare
  Future<void> _showCategoryPicker() async {
    FocusScope.of(context).unfocus(); // Stäng tangentbord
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
                  // Handtag
                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Välj Kategori',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      controller: controller,
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3, // 3 i bredd
                        childAspectRatio: 0.85, // Lite högre än breda för att få plats med text
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: requestCategories.length,
                      itemBuilder: (context, index) {
                        final category = requestCategories[index];
                        final isSelected = _selectedCategory == category;
                        final catStyle = _getCategoryStyle(category);

                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedCategory = category;
                            });
                            _calculateAveragePrice(category);
                            Navigator.pop(context);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.teal.shade50 : Colors.white,
                              border: Border.all(
                                color: isSelected ? Colors.teal : Colors.grey.shade200,
                                width: isSelected ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                if (!isSelected)
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  )
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: catStyle.color.withOpacity(0.1),
                                  child: Icon(catStyle.icon, color: catStyle.color, size: 28),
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
                                      color: isSelected ? Colors.teal.shade900 : Colors.black87,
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

    if (_containsInappropriateContent(_titleController.text) ||
        _containsInappropriateContent(_bodyController.text)) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Otillåtet innehåll'),
          content: const Text(
              'Ditt inlägg verkar innehålla ord som inte är tillåtna på Fixli (t.ex. relaterat till droger, vapen eller sexuella tjänster).\n\nVänligen ta bort dessa ord för att publicera.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Okej'),
            ),
          ],
        ),
      );
      return;
    }

    final userId = ref.read(authProvider).user?.id;

    if (userId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kunde inte hitta ditt användar-ID. Vänligen logga in igen.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final success = await ref.read(requestListProvider.notifier).addRequest(
      title: _titleController.text.trim(),
      location: _locationController.text.trim(),
      time: _timeController.text.trim(),
      price: _priceController.text.trim(),
      userId: userId,
      body: _bodyController.text.trim(),
      contactPreference: _contactPrefController.text.trim(),
      imageFile: _selectedImage,
      latitude: _selectedLatitude,
      longitude: _selectedLongitude,
      category: _selectedCategory,
      type: _requestType,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Uppdraget har skapats!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kunde inte skapa uppdraget.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOffering = _requestType == 'offering';
    final titleText = isOffering ? 'Skapa erbjudande' : 'Skapa uppdrag';
    final priceLabel = isOffering ? 'Pris (ex: 500 kr/tim)' : 'Vad erbjuder du? (ex: 100 kr)';

    return Scaffold(
      appBar: AppBar(title: Text(titleText)),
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
                  color: isOffering ? Colors.blue.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isOffering ? Colors.blue.shade200 : Colors.red.shade200),
                ),
                child: Text(
                  isOffering ? 'Du erbjuder hjälp' : 'Du behöver hjälp',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isOffering ? Colors.blue.shade900 : Colors.red.shade900,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              if (_selectedImage != null)
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _selectedImage!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    IconButton(
                      icon: const CircleAvatar(
                        backgroundColor: Colors.black54,
                        child: Icon(Icons.close, color: Colors.white),
                      ),
                      onPressed: () => setState(() => _selectedImage = null),
                    ),
                  ],
                )
              else
                OutlinedButton.icon(
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Välj en bild (valfritt)'),
                  onPressed: _pickImage,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    side: BorderSide(color: Colors.grey.shade400),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

              const SizedBox(height: 24),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Titel (kort, ex: "Montera TV")'),
                validator: (val) => (val?.isEmpty ?? true) ? 'Fältet får inte vara tomt' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _bodyController,
                decoration: const InputDecoration(labelText: 'Beskrivning'),
                maxLines: 4,
                validator: (val) => (val?.isEmpty ?? true) ? 'Fältet får inte vara tomt' : null,
              ),
              const SizedBox(height: 15),

              // ✅ ERSATT DROPDOWN MED KATEGORIVÄLJARE
              InkWell(
                onTap: _showCategoryPicker,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Kategori (valfritt)',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                  ),
                  child: _selectedCategory == null
                      ? const Text('Välj kategori', style: TextStyle(color: Colors.black54))
                      : Row(
                    children: [
                      Icon(
                        _getCategoryStyle(_selectedCategory!).icon,
                        size: 20,
                        color: _getCategoryStyle(_selectedCategory!).color,
                      ),
                      const SizedBox(width: 10),
                      Text(_selectedCategory!),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: _locationController,
                readOnly: true,
                onTap: _openMapPicker,
                decoration: const InputDecoration(
                  labelText: 'Plats',
                  suffixIcon: Icon(Icons.map_outlined),
                ),
                validator: (val) => (val?.isEmpty ?? true) ? 'Du måste välja en plats' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _timeController,
                readOnly: true,
                onTap: _pickDateTime,
                decoration: const InputDecoration(
                  labelText: 'När? (datum och tid)',
                  suffixIcon: Icon(Icons.calendar_month_outlined),
                ),
                validator: (val) => (val?.isEmpty ?? true) ? 'Välj en tidpunkt' : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _priceController,
                decoration: InputDecoration(labelText: priceLabel),
                keyboardType: TextInputType.number,
                validator: (val) => (val?.isEmpty ?? true) ? 'Fältet får inte vara tomt' : null,
              ),

              // ✅ AI-PRISGUIDEN (VISAS OM VI HITTADE ETT PRIS)
              if (_averagePriceTip != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0, left: 4.0),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb_outline, color: Colors.orange, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        'AI-tips: Snittpriset i Fixli för detta är ca $_averagePriceTip',
                        style: TextStyle(
                          color: Colors.orange.shade800,
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 15),
              TextFormField(
                controller: _contactPrefController,
                decoration: const InputDecoration(
                  labelText: 'Kontaktönskemål (ex: "Skriv ett meddelande")',
                ),
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isOffering ? Colors.blue : Colors.teal,
                ),
                child: Text(isOffering ? 'Publicera erbjudande' : 'Lägg upp uppdrag'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ✅ HELPER: STYLING FÖR KATEGORIER (Ikon + Färg)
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