// lib/presentation/screens/forum/create_thread_screen.dart

import 'dart:io';
import 'package:fixli_app/data/repositories/forum_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/forum_provider.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart'; // ✅ För att kolla filtyp i preview

class CreateThreadScreen extends ConsumerStatefulWidget {
  final List<String> categories;
  const CreateThreadScreen({super.key, required this.categories});

  @override
  ConsumerState<CreateThreadScreen> createState() => _CreateThreadScreenState();
}

class _CreateThreadScreenState extends ConsumerState<CreateThreadScreen> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  String? _selectedCategory;
  final List<File> _images = []; // Vi behåller namnet _images men den kan hålla videos nu
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Välj nuvarande kategori som default om den inte är "Alla"
    final currentCat = ref.read(forumCategoryProvider);
    if (currentCat != 'Alla' && widget.categories.contains(currentCat)) {
      _selectedCategory = currentCat;
    } else {
      // Annars ta första riktiga kategorin
      _selectedCategory = widget.categories.firstWhere((c) => c != 'Alla');
    }
  }

  // ✅ Vanliga bilder
  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickMultiImage();
    if (picked.isNotEmpty) {
      setState(() => _images.addAll(picked.map((x) => File(x.path))));
    }
  }

  // ✅ Video
  Future<void> _pickVideo() async {
    final picked = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _images.add(File(picked.path)));
    }
  }

  // ✅ Före/Efter (Välj 2 bilder)
  Future<void> _pickBeforeAfter() async {
    final picked = await ImagePicker().pickMultiImage(limit: 2);
    if (picked.isNotEmpty) {
      setState(() => _images.addAll(picked.map((x) => File(x.path))));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Valde bilder för Före/Efter')));
    }
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().isEmpty || _contentCtrl.text.trim().isEmpty || _selectedCategory == null) return;

    setState(() => _isLoading = true);
    try {
      final user = ref.read(authProvider).user!;
      await locator<ForumRepository>().createThread(
        userId: user.id,
        category: _selectedCategory!,
        title: _titleCtrl.text.trim(),
        content: _contentCtrl.text.trim(),
        images: _images,
      );

      if (mounted) {
        ref.invalidate(forumThreadsProvider); // Uppdatera listan
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tråd skapad!')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fel: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filtrera bort "Alla" från listan man kan välja
    final selectableCats = widget.categories.where((c) => c != 'Alla').toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Skapa ny tråd')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: selectableCats.map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis))).toList(),
              onChanged: (val) => setState(() => _selectedCategory = val),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Rubrik', hintText: 'Vad handlar tråden om?'),
              textCapitalization: TextCapitalization.sentences,
              maxLength: 80,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _contentCtrl,
              decoration: const InputDecoration(
                labelText: 'Innehåll',
                hintText: 'Skriv ditt inlägg här...',
                alignLabelWithHint: true,
              ),
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),

            // ✅ Moderna knappar för mediaval
            const Text('Lägg till media:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 10),
            Row(
              children: [
                _MediaOptionBtn(icon: Icons.photo_library, label: 'Bilder', onTap: _pickImage),
                const SizedBox(width: 12),
                _MediaOptionBtn(icon: Icons.videocam, label: 'Video', onTap: _pickVideo),
                const SizedBox(width: 12),
                _MediaOptionBtn(icon: Icons.compare, label: 'Före/Efter', onTap: _pickBeforeAfter),
              ],
            ),
            const SizedBox(height: 16),

            // Bild/Video-väljare Preview
            if (_images.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _images.map((file) {
                    // Kolla om filen är video för att visa play-ikon
                    final isVideo = lookupMimeType(file.path)?.startsWith('video') ?? false;

                    return Stack(
                      children: [
                        Container(
                          width: 80, height: 80,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.black12,
                            // Visa bara bild om det inte är video
                            image: isVideo ? null : DecorationImage(image: FileImage(file), fit: BoxFit.cover),
                          ),
                          child: isVideo
                              ? const Center(child: Icon(Icons.play_circle_fill, color: Colors.white, size: 30))
                              : null,
                        ),
                        Positioned(
                          right: 10, top: 0,
                          child: GestureDetector(
                            onTap: () => setState(() => _images.remove(file)),
                            child: const CircleAvatar(radius: 10, backgroundColor: Colors.white, child: Icon(Icons.close, size: 14, color: Colors.red)),
                          ),
                        )
                      ],
                    );
                  }).toList(),
                ),
              ),

            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('PUBLICERA'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ✅ Hjälp-widget för knapparna
class _MediaOptionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MediaOptionBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: Colors.teal),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}