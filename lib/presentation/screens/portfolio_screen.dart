// lib/presentation/screens/portfolio_screen.dart

import 'dart:io';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';
import 'package:fixli_app/data/datasources/app_database.dart';
import 'package:fixli_app/data/repositories/ad_repository.dart';
import 'package:fixli_app/presentation/providers/ad_provider.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

// =============================================================================
// SKÄRM 1: LISTA MED PROJEKT (Mappar) & REDIGERA ANNONS
// =============================================================================
class PortfolioScreen extends ConsumerWidget {
  final Ad ad;
  final bool isOwner;

  const PortfolioScreen({super.key, required this.ad, required this.isOwner});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Lyssna på projekt-mappar
    final projectsAsync = ref.watch(adProjectsProvider(ad.id));

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text('${ad.title} Portfolio'),
        elevation: 0,
        actions: [
          if (isOwner)
            IconButton(
              icon: const Icon(Icons.edit_note, size: 28),
              tooltip: 'Redigera annonsinfo',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => _EditAdDialog(ad: ad),
                ).then((updated) {
                  if (updated == true) {
                    ref.refresh(adListProvider);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Annonsen uppdaterades!')),
                      );
                    }
                  }
                });
              },
            ),
        ],
      ),
      body: projectsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Fel: $e')),
        data: (projects) {
          if (projects.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_open, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    isOwner
                        ? 'Din portfolio är tom.\nSkapa din första projekt-mapp!'
                        : 'Inga projekt än.',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final project = projects[index];
              final int videoCount = project['video_count'] ?? 0;
              final int imageCount = project['image_count'] ?? 0;

              return Card(
                elevation: 2,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProjectDetailScreen(
                          adId: ad.id,
                          projectId: project['id'],
                          projectTitle: project['title'],
                          isOwner: isOwner,
                        ),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (project['cover_image'] != null)
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                child: Image.network(
                                  project['cover_image'],
                                  fit: BoxFit.cover,
                                  errorBuilder: (_,__,___) => Container(color: Colors.grey.shade200),
                                ),
                              )
                            else
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.teal.shade50,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                ),
                                child: const Icon(Icons.folder, size: 48, color: Colors.teal),
                              ),

                            if (isOwner)
                              Positioned(
                                top: 6,
                                right: 6,
                                child: GestureDetector(
                                  onTap: () async {
                                    final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: const Text('Radera projekt?'),
                                          content: const Text('Allt innehåll i mappen kommer raderas.'),
                                          actions: [
                                            TextButton(onPressed: ()=>Navigator.pop(ctx, false), child: const Text('Avbryt')),
                                            TextButton(onPressed: ()=>Navigator.pop(ctx, true), child: const Text('Radera', style: TextStyle(color: Colors.red))),
                                          ],
                                        )
                                    );
                                    if (confirm == true) {
                                      await locator<AdRepository>().deletePortfolioProject(project['id']);
                                      ref.refresh(adProjectsProvider(ad.id));
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.9),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project['title'] ?? 'Namnlöst Projekt',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(Icons.videocam, size: 14, color: Colors.grey.shade400),
                                const SizedBox(width: 4),
                                Text(
                                    '$videoCount',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500)
                                ),
                                const SizedBox(width: 12),
                                Icon(Icons.image, size: 14, color: Colors.grey.shade400),
                                const SizedBox(width: 4),
                                Text(
                                    '$imageCount',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500)
                                ),
                              ],
                            )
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
      floatingActionButton: isOwner
          ? FloatingActionButton.extended(
        onPressed: () => _showCreateProjectDialog(context, ref),
        label: const Text('Nytt Projekt'),
        icon: const Icon(Icons.create_new_folder),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      )
          : null,
    );
  }

  void _showCreateProjectDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => _CreateProjectDialog(adId: ad.id),
    ).then((_) => ref.refresh(adProjectsProvider(ad.id)));
  }
}

// =============================================================================
// SKÄRM 2: INNEHÅLL I ETT PROJEKT
// =============================================================================
class ProjectDetailScreen extends ConsumerWidget {
  final String adId;
  final String projectId;
  final String projectTitle;
  final bool isOwner;

  const ProjectDetailScreen({
    super.key,
    required this.adId,
    required this.projectId,
    required this.projectTitle,
    required this.isOwner,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(projectItemsProvider(projectId));

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(projectTitle),
        elevation: 0,
      ),
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Fel: $e')),
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text('Tomt här. Lägg till bilder eller video!', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              return _MediaItemCard(
                item: items[index],
                isOwner: isOwner,
                onDelete: () async {
                  final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Ta bort?'),
                        content: const Text('Är du säker på att du vill ta bort detta?'),
                        actions: [
                          TextButton(onPressed: ()=>Navigator.pop(ctx, false), child: const Text('Avbryt')),
                          TextButton(onPressed: ()=>Navigator.pop(ctx, true), child: const Text('Ta bort', style: TextStyle(color: Colors.red))),
                        ],
                      )
                  );
                  if (confirm == true) {
                    await locator<AdRepository>().deletePortfolioItem(
                      items[index]['id'],
                      items[index]['media_url'],
                      beforeUrl: items[index]['before_image_url'],
                    );
                    ref.refresh(projectItemsProvider(projectId));
                  }
                },
              );
            },
          );
        },
      ),
      floatingActionButton: isOwner
          ? FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => _AddMediaDialog(adId: adId, projectId: projectId),
          ).then((_) => ref.refresh(projectItemsProvider(projectId)));
        },
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add_photo_alternate, color: Colors.white),
      )
          : null,
    );
  }
}

// =============================================================================
// WIDGET: KORT FÖR BILD/VIDEO
// =============================================================================
class _MediaItemCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool isOwner;
  final VoidCallback onDelete;

  const _MediaItemCard({required this.item, required this.isOwner, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isVideo = item['media_type'] == 'video';
    final url = item['media_url'] ?? '';
    final beforeUrl = item['before_image_url'];
    final title = item['title'] ?? 'Inget namn';

    return GestureDetector(
      onTap: () {
        if (isVideo) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => InAppVideoPlayerScreen(videoUrl: url)),
          );
        } else if (beforeUrl != null) {
          showDialog(
            context: context,
            builder: (_) => Dialog(
              backgroundColor: Colors.black,
              insetPadding: EdgeInsets.zero,
              child: Stack(
                children: [
                  Center(
                    child: BeforeAfterSlider(
                      beforeImage: Image.network(beforeUrl),
                      afterImage: Image.network(url),
                    ),
                  ),
                  Positioned(
                    top: 20,
                    right: 20,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          showDialog(
            context: context,
            builder: (_) => Dialog(
              backgroundColor: Colors.transparent,
              child: InteractiveViewer(child: Image.network(url)),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                    child: isVideo
                        ? Container(
                      color: Colors.black87,
                      child: const Center(
                        child: Icon(Icons.play_circle_fill, color: Colors.white, size: 40),
                      ),
                    )
                        : Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          url,
                          fit: BoxFit.cover,
                          loadingBuilder: (ctx, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(color: Colors.grey.shade100);
                          },
                        ),
                        if (beforeUrl != null)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              color: Colors.black54,
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: const Text(
                                "Före & Efter",
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (isOwner)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: GestureDetector(
                        onTap: onDelete,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.delete_outline, color: Colors.red, size: 16),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        Icon(
                          isVideo ? Icons.videocam : (beforeUrl != null ? Icons.compare : Icons.image),
                          size: 14,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isVideo ? 'Video' : (beforeUrl != null ? 'Före/Efter' : 'Bild'),
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                      ],
                    )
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

class _CreateProjectDialog extends StatefulWidget {
  final String adId;
  const _CreateProjectDialog({required this.adId});

  @override
  State<_CreateProjectDialog> createState() => _CreateProjectDialogState();
}

class _CreateProjectDialogState extends State<_CreateProjectDialog> {
  final _titleCtrl = TextEditingController();
  File? _coverImage;
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nytt Projekt'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Projektnamn (t.ex. Altanbygge)')),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () async {
                final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
                if (picked != null) setState(() => _coverImage = File(picked.path));
              },
              child: Container(
                height: 100,
                width: double.infinity,
                color: Colors.grey.shade200,
                child: _coverImage != null
                    ? Image.file(_coverImage!, fit: BoxFit.cover)
                    : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.image), Text('Välj omslagsbild')]),
              ),
            )
          ],
        ),
      ),
      actions: [
        if (_loading) const CircularProgressIndicator()
        else ElevatedButton(
          onPressed: () async {
            if (_titleCtrl.text.isEmpty) return;
            setState(() => _loading = true);
            await locator<AdRepository>().createPortfolioProject(
                adId: widget.adId,
                title: _titleCtrl.text,
                coverImage: _coverImage
            );
            if (mounted) Navigator.pop(context);
          },
          child: const Text('Skapa'),
        )
      ],
    );
  }
}

// =============================================================================
// DIALOG: LÄGG TILL BILD/VIDEO (DESIGN-UPPDATERING)
// =============================================================================
class _AddMediaDialog extends StatefulWidget {
  final String adId;
  final String projectId;
  const _AddMediaDialog({required this.adId, required this.projectId});

  @override
  State<_AddMediaDialog> createState() => _AddMediaDialogState();
}

class _AddMediaDialogState extends State<_AddMediaDialog> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  // State
  List<File> _files = [];
  String _type = 'image'; // 'image' | 'video'
  bool _isBeforeAfter = false;
  File? _beforeImage;
  File? _afterImage;
  bool _loading = false;

  // Hjälpmetod för att välja fil
  Future<void> _pickFile({required bool isVideo, required bool isMulti}) async {
    final picker = ImagePicker();
    if (isVideo) {
      final picked = await picker.pickVideo(source: ImageSource.gallery);
      if (picked != null) {
        setState(() {
          _files = [File(picked.path)];
          _type = 'video';
        });
      }
    } else {
      if (isMulti) {
        final picked = await picker.pickMultiImage(imageQuality: 80);
        if (picked.isNotEmpty) {
          setState(() {
            _files = picked.map((e) => File(e.path)).toList();
            _type = 'image';
          });
        }
      } else {
        // Enstaka bild (används ej i nuvarande logik men bra att ha)
        final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
        if (picked != null) {
          setState(() {
            _files = [File(picked.path)];
            _type = 'image';
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Lägg till innehåll', textAlign: TextAlign.center),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. KATEGORI-VÄLJARE (Snygga flikar)
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    _buildTab('Bilder', Icons.image, !_isBeforeAfter && _type == 'image', () {
                      setState(() { _type = 'image'; _isBeforeAfter = false; _files = []; });
                    }),
                    _buildTab('Video', Icons.videocam, _type == 'video', () {
                      setState(() { _type = 'video'; _isBeforeAfter = false; _files = []; });
                    }),
                    _buildTab('Före/Efter', Icons.compare, _isBeforeAfter, () {
                      setState(() { _type = 'image'; _isBeforeAfter = true; _files = []; });
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 2. UPLOAD ZONE (Detta ändras baserat på val)
              if (_isBeforeAfter)
                Row(
                  children: [
                    Expanded(child: _buildUploadBox(
                      label: 'Före-bild',
                      file: _beforeImage,
                      onTap: () async {
                        final p = await ImagePicker().pickImage(source: ImageSource.gallery);
                        if (p != null) setState(() => _beforeImage = File(p.path));
                      },
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: _buildUploadBox(
                      label: 'Efter-bild',
                      file: _afterImage,
                      onTap: () async {
                        final p = await ImagePicker().pickImage(source: ImageSource.gallery);
                        if (p != null) setState(() => _afterImage = File(p.path));
                      },
                    )),
                  ],
                )
              else
                _buildUploadBox(
                  label: _type == 'video'
                      ? (_files.isNotEmpty ? 'Video vald' : 'Klicka för att välja video')
                      : (_files.isNotEmpty ? '${_files.length} bilder valda' : 'Klicka för att välja bilder'),
                  icon: _type == 'video' ? Icons.movie_creation_outlined : Icons.add_photo_alternate_outlined,
                  file: _files.isNotEmpty ? _files.first : null, // Visar första som preview
                  isVideo: _type == 'video',
                  isMulti: _type == 'image' && _files.length > 1,
                  onTap: () => _pickFile(isVideo: _type == 'video', isMulti: true),
                ),

              const SizedBox(height: 20),

              // 3. TEXTFÄLT
              TextField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                  labelText: 'Titel (valfri)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descCtrl,
                decoration: InputDecoration(
                  labelText: 'Beskrivning (valfri)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.all(20),
      actions: [
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  foregroundColor: Colors.grey.shade600,
                ),
                child: const Text('Avbryt'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _loading ? null : _upload,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: _loading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Ladda upp', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // --- HJÄLPWIDGETS FÖR UI ---

  Widget _buildTab(String text, IconData icon, bool isActive, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isActive ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : [],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: isActive ? Colors.teal : Colors.grey),
              const SizedBox(height: 4),
              Text(
                text,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  color: isActive ? Colors.teal : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadBox({
    required String label,
    IconData? icon,
    File? file,
    required VoidCallback onTap,
    bool isVideo = false,
    bool isMulti = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: file != null ? Colors.teal : Colors.grey.shade300,
            width: 2,
            style: file != null ? BorderStyle.solid : BorderStyle.none,
          ),
          boxShadow: [
            if (file == null)
              BoxShadow(color: Colors.grey.shade200, spreadRadius: 2)
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (file != null)
                isVideo
                    ? Container(color: Colors.black87, child: const Icon(Icons.play_circle, color: Colors.white, size: 48))
                    : Image.file(file, fit: BoxFit.cover)
              else
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon ?? Icons.cloud_upload_outlined, size: 40, color: Colors.teal),
                    const SizedBox(height: 8),
                    Text(label, style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
                  ],
                ),

              if (isMulti)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.copy, color: Colors.white, size: 14),
                  ),
                ),

              if (file != null)
                Positioned.fill(
                  child: Container(
                    color: Colors.black12,
                    child: const Center(
                      child: Icon(Icons.edit, color: Colors.white70, size: 32),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _upload() async {
    setState(() => _loading = true);
    final repo = locator<AdRepository>();

    try {
      if (_isBeforeAfter) {
        if (_beforeImage == null || _afterImage == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Välj både före- och efterbild.')));
          setState(() => _loading = false);
          return;
        }
        await repo.addPortfolioItemToProject(
          projectId: widget.projectId,
          adId: widget.adId,
          title: _titleCtrl.text,
          description: _descCtrl.text,
          mediaFile: _afterImage!,
          beforeFile: _beforeImage,
          mediaType: 'image',
        );
      } else {
        if (_files.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingen fil vald.')));
          setState(() => _loading = false);
          return;
        }
        for (var f in _files) {
          await repo.addPortfolioItemToProject(
            projectId: widget.projectId,
            adId: widget.adId,
            title: _titleCtrl.text,
            description: _descCtrl.text,
            mediaFile: f,
            mediaType: _type,
          );
        }
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fel vid uppladdning: $e')));
      }
    }
  }
}

// =============================================================================
// ✅ UPPDATERAD DESIGN: REDIGERA ANNONS DIALOG
// =============================================================================
class _EditAdDialog extends StatefulWidget {
  final Ad ad;
  const _EditAdDialog({required this.ad});

  @override
  State<_EditAdDialog> createState() => _EditAdDialogState();
}

class _EditAdDialogState extends State<_EditAdDialog> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  final _webCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl.text = widget.ad.title;
    _bodyCtrl.text = widget.ad.body;
    _webCtrl.text = widget.ad.website ?? '';
    _phoneCtrl.text = widget.ad.phone ?? '';
    _emailCtrl.text = widget.ad.email ?? '';
  }

  @override
  Widget build(BuildContext context) {
    // Modern "Create Request"-liknande dialog
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // HEADER
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Redigera Annons',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context, false),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                    child: const Icon(Icons.close, size: 20, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // SCROLLABLE FORM
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('Grundläggande Info'),
                  const SizedBox(height: 12),
                  _buildModernField(
                    controller: _titleCtrl,
                    label: 'Företagsnamn / Rubrik',
                    icon: Icons.business,
                  ),
                  const SizedBox(height: 16),
                  _buildModernField(
                    controller: _bodyCtrl,
                    label: 'Beskrivning av tjänster',
                    icon: Icons.notes,
                    maxLines: 4,
                    minLines: 3,
                  ),

                  const SizedBox(height: 24),
                  _buildSectionHeader('Kontakt & Webb'),
                  const SizedBox(height: 12),
                  _buildModernField(
                    controller: _webCtrl,
                    label: 'Hemsida (URL)',
                    icon: Icons.language,
                    keyboardType: TextInputType.url,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildModernField(
                          controller: _phoneCtrl,
                          label: 'Telefon',
                          icon: Icons.phone_android,
                          keyboardType: TextInputType.phone,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildModernField(
                          controller: _emailCtrl,
                          label: 'E-post',
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // FOOTER / ACTION BUTTON
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _loading
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Spara ändringar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Hjälpmetod för rubriker
  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        color: Colors.grey.shade600,
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.0,
      ),
    );
  }

  // Hjälpmetod för input-fält (Styling inspirerad av "Create Request")
  Widget _buildModernField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    int? minLines,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      minLines: minLines,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 15, color: Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        alignLabelWithHint: true,
        filled: true,
        fillColor: Colors.grey.shade50,
        prefixIcon: Icon(icon, color: Colors.teal, size: 22),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none, // Ingen border i viloläge för renare look
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.teal, width: 2),
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _loading = true);
    try {
      await locator<AdRepository>().updateAd(
        adId: widget.ad.id,
        title: _titleCtrl.text.trim(),
        body: _bodyCtrl.text.trim(),
        website: _webCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fel: $e')));
      }
    }
  }
}

class BeforeAfterSlider extends StatefulWidget {
  final Widget beforeImage;
  final Widget afterImage;

  const BeforeAfterSlider({
    super.key,
    required this.beforeImage,
    required this.afterImage,
  });

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _sliderValue = 0.5;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight != double.infinity ? constraints.maxHeight : width * 0.75; // 4:3 default

        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            children: [
              // 1. EFTER-BILD (Ligger underst)
              Positioned.fill(child: widget.afterImage),

              // 2. FÖRE-BILD (Ligger överst, men klippt)
              Positioned.fill(
                child: ClipRect(
                  clipper: _SliderClipper(_sliderValue),
                  child: widget.beforeImage,
                ),
              ),

              // 3. HANDTAGET
              Positioned(
                left: width * _sliderValue - 1.5, // Centrera linjen
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent, // Fånga drag över hela linjen
                  onHorizontalDragUpdate: (details) {
                    setState(() {
                      // Räkna ut ny position (0.0 till 1.0)
                      _sliderValue = (details.localPosition.dx / width).clamp(0.0, 1.0);

                      // Eftersom localPosition är relativt till handtaget i en Stack,
                      // måste vi vara lite smarta. Enklare är att låta stacken hantera gesten.
                      // Men vi kör en global update istället:
                      final box = context.findRenderObject() as RenderBox;
                      final localPos = box.globalToLocal(details.globalPosition);
                      _sliderValue = (localPos.dx / width).clamp(0.0, 1.0);
                    });
                  },
                  child: Container(
                    width: 40, // Bredare touch-yta
                    color: Colors.transparent,
                    child: Center(
                      child: Container(
                        width: 3,
                        color: Colors.white,
                        child: const Center(
                          child: CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.code, size: 16, color: Colors.teal),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 4. Etiketter (Före / Efter)
              Positioned(
                top: 10,
                left: 10,
                child: Opacity(
                  opacity: _sliderValue > 0.1 ? 1.0 : 0.0,
                  child: Container(padding: const EdgeInsets.all(4), color: Colors.black54, child: const Text("FÖRE", style: TextStyle(color: Colors.white))),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Opacity(
                  opacity: _sliderValue < 0.9 ? 1.0 : 0.0,
                  child: Container(padding: const EdgeInsets.all(4), color: Colors.black54, child: const Text("EFTER", style: TextStyle(color: Colors.white))),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SliderClipper extends CustomClipper<Rect> {
  final double value;
  _SliderClipper(this.value);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(0, 0, size.width * value, size.height);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Rect> oldClipper) => true;
}