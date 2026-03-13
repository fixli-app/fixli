// lib/presentation/widgets/video_recorder_dialog.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class VideoRecorderDialog extends StatefulWidget {
  final String title;
  final String instructions;
  final bool isContract; // Om true, visa Fixli-stämpel

  const VideoRecorderDialog({
    super.key,
    required this.title,
    required this.instructions,
    this.isContract = false,
  });

  @override
  State<VideoRecorderDialog> createState() => _VideoRecorderDialogState();
}

class _VideoRecorderDialogState extends State<VideoRecorderDialog> {
  File? _videoFile;
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;

  Future<void> _pickVideo(ImageSource source) async {
    final picker = ImagePicker();
    // Begränsa längd om möjligt
    final picked = await picker.pickVideo(
      source: source,
      maxDuration: const Duration(seconds: 60),
      preferredCameraDevice: CameraDevice.front,
    );

    if (picked != null) {
      _initializePlayer(File(picked.path));
    }
  }

  Future<void> _initializePlayer(File file) async {
    _disposeControllers();
    _videoFile = file;

    _videoController = VideoPlayerController.file(file);
    await _videoController!.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoController!,
      autoPlay: true,
      looping: true,
      aspectRatio: _videoController!.value.aspectRatio,
      showControls: true,
    );

    if (mounted) setState(() {});
  }

  void _disposeControllers() {
    _videoController?.dispose();
    _chewieController?.dispose();
    _videoController = null;
    _chewieController = null;
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Hämta skärmhöjden för att göra videon responsiv
    final screenHeight = MediaQuery.of(context).size.height;

    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      // ✅ SingleChildScrollView förhindrar "Pixel Overload"
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // VIDEO AREA / PLACEHOLDER
            Container(
              constraints: BoxConstraints(
                maxHeight: screenHeight * 0.55, // Max 55% av skärmen
                minHeight: 300, // Minst 300 pixlar
              ),
              width: double.infinity,
              color: Colors.grey.shade900,
              child: _videoFile != null && _chewieController != null
                  ? ClipRRect(
                // Inga rundade hörn inuti spelaren om du vill, eller behåll noll
                borderRadius: BorderRadius.circular(0),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Chewie(controller: _chewieController!),
                    if (widget.isContract)
                      Positioned(
                        bottom: 20,
                        right: 20,
                        child: Opacity(
                          opacity: 0.8,
                          child: Image.asset(
                            'assets/fixli_logo.png',
                            width: 60,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              )
                  : Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.videocam_rounded, size: 48, color: Colors.white54),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      widget.instructions,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.4),
                    ),
                    const SizedBox(height: 40),

                    // ✅ STORA TYDLIGA KNAPPAR FÖR VAL
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionCard(
                            icon: Icons.camera_alt_rounded,
                            label: 'Spela in',
                            color: Colors.redAccent,
                            onTap: () => _pickVideo(ImageSource.camera),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildActionCard(
                            icon: Icons.photo_library_rounded,
                            label: 'Galleri',
                            color: Colors.blueGrey,
                            onTap: () => _pickVideo(ImageSource.gallery),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // FOOTER (Endast synlig när video är vald)
            if (_videoFile != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    // TA OM KNAPP
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _videoFile = null;
                            _disposeControllers();
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: const BorderSide(color: Colors.white24),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Ta om'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // ANVÄND VIDEO KNAPP
                    Expanded(
                      flex: 2, // Gör denna knapp dubbelt så bred för fokus
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context, _videoFile),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.check_circle, size: 20),
                        label: const Text(
                          'Använd Video',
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
    );
  }

  // Hjälpmetod för snygga val-knappar (Kamera/Galleri)
  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white10,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}