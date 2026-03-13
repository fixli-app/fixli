// lib/presentation/screens/news_screen.dart

import 'dart:io';
import 'package:fixli_app/presentation/providers/news_provider.dart';
import 'package:fixli_app/presentation/widgets/empty_state_widget.dart';
import 'package:fixli_app/presentation/widgets/shimmer_list_placeholder.dart';
import 'package:flutter/gestures.dart'; // ✅ Behövs för klickbara länkar
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart'; // ✅ Behövs för att öppna länkar

// ✅ NY WIDGET: Helskärmsvisare för bilder
class _ImageViewerScreen extends StatelessWidget {
  final ImageProvider imageProvider;
  final String? heroTag;

  const _ImageViewerScreen({required this.imageProvider, this.heroTag});

  @override
  Widget build(BuildContext context) {
    Widget image = Image(
      image: imageProvider,
      fit: BoxFit.contain,
    );

    if (heroTag != null) {
      image = Hero(tag: heroTag!, child: image);
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Center(
        child: InteractiveViewer(
          panEnabled: true,
          minScale: 0.5,
          maxScale: 4.0,
          child: image,
        ),
      ),
    );
  }
}

// ✅ HJÄLPFUNKTION: Gör länkar klickbara i text
class _LinkableArticleText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const _LinkableArticleText({required this.text, required this.style});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(!url.startsWith('http') ? 'https://$url' : url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Kunde inte öppna länk: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Regex för att hitta URL:er
    final RegExp linkRegExp = RegExp(
      r'((https?:www\.)|(https?:\/\/)|(www\.))[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9]{1,6}(\/[-a-zA-Z0-9()@:%_\+.~#?&\/=]*)?',
      caseSensitive: false,
    );

    final List<InlineSpan> spans = [];

    text.splitMapJoin(
      linkRegExp,
      onMatch: (Match match) {
        final String url = match[0]!;
        spans.add(
          TextSpan(
            text: url,
            style: style.copyWith(color: Colors.blue, decoration: TextDecoration.underline),
            recognizer: TapGestureRecognizer()..onTap = () => _launchURL(url),
          ),
        );
        return '';
      },
      onNonMatch: (String nonUrlText) {
        spans.add(TextSpan(text: nonUrlText, style: style));
        return '';
      },
    );

    return RichText(text: TextSpan(children: spans));
  }
}

ImageProvider _getImageProvider(String imageUrl) {
  if (imageUrl.startsWith('http')) {
    return NetworkImage(imageUrl);
  } else {
    return FileImage(File(imageUrl));
  }
}

class NewsScreen extends ConsumerWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newsAsyncValue = ref.watch(newsListProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Nyheter'),
        elevation: 0,
      ),
      body: newsAsyncValue.when(
        loading: () => const ShimmerListPlaceholder(itemCount: 5),
        error: (error, _) => Center(child: Text('Kunde inte ladda nyheter: $error')),
        data: (articles) {
          if (articles.isEmpty) {
            return const EmptyStateWidget(
              title: 'Inga nyheter just nu',
              subtitle: 'Här kommer vi publicera spännande uppdateringar från Fixli!',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            itemCount: articles.length,
            itemBuilder: (context, index) {
              final article = articles[index];
              final dateStr = DateFormat('d MMM yyyy', 'sv').format(article.createdAt);
              final heroTag = 'news_img_${article.id}';

              return Container(
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ArticleDetailScreen(articleId: article.id, heroTag: heroTag),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (article.imageUrl != null)
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                            child: Hero(
                              tag: heroTag,
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    // ✅ ÄNDRING: Vit bakgrund gör att tomrummet smälter in med bilden
                                    color: Colors.white,
                                    image: DecorationImage(
                                      image: _getImageProvider(article.imageUrl!),
                                      // ✅ ÄNDRING: Contain visar HELA bilden (ingen zoom/crop)
                                      fit: BoxFit.contain,
                                      alignment: Alignment.center,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.teal.shade50,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'NYHET',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal.shade800,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    dateStr,
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                article.title,
                                style: GoogleFonts.merriweather(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.black87,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                article.content,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.openSans(
                                  fontSize: 15,
                                  color: Colors.grey.shade700,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Text(
                                    'Läs hela artikeln',
                                    style: TextStyle(
                                      color: Colors.teal.shade700,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.teal.shade700),
                                ],
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class ArticleDetailScreen extends ConsumerWidget {
  final String articleId;
  final String? heroTag;

  const ArticleDetailScreen({
    super.key,
    required this.articleId,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articleAsyncValue = ref.watch(singleArticleProvider(articleId));

    // ✅ DYNAMISK HÖJD: Sätter en maxhöjd för headern för att undvika att den tar upp hela skärmen på små bilder
    final double headerHeight = MediaQuery.of(context).size.width * 0.60;

    return Scaffold(
      backgroundColor: Colors.white,
      body: articleAsyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Kunde inte ladda artikel: $error')),
        data: (article) {
          if (article == null) return const Center(child: Text('Artikeln hittades inte.'));

          final published = DateFormat('d MMMM yyyy, HH:mm', 'sv').format(article.createdAt);

          // Bygg upp bilden
          Widget? headerContent;
          if (article.imageUrl != null) {
            Widget imgContainer = Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                // ✅ ÄNDRING: Vit bakgrund så att tomrummet smälter in
                color: Colors.white,
                image: DecorationImage(
                  image: _getImageProvider(article.imageUrl!),
                  // ✅ ÄNDRING: Contain visar HELA bilden
                  fit: BoxFit.contain,
                  alignment: Alignment.center,
                ),
              ),
            );

            if (heroTag != null) {
              imgContainer = Hero(
                  tag: heroTag!,
                  child: Material(type: MaterialType.transparency, child: imgContainer)
              );
            }

            headerContent = GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => _ImageViewerScreen(
                      imageProvider: _getImageProvider(article.imageUrl!),
                      heroTag: heroTag,
                    ),
                  ),
                );
              },
              child: imgContainer,
            );
          } else {
            headerContent = Container(
                color: Colors.teal.shade50,
                child: const Center(child: Icon(Icons.article, size: 60, color: Colors.teal))
            );
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: headerHeight,
                pinned: true,
                backgroundColor: Colors.white,
                elevation: 0,
                // Svart pil för bättre kontrast mot vit bakgrund
                iconTheme: const IconThemeData(color: Colors.black),
                flexibleSpace: FlexibleSpaceBar(
                  background: headerContent,
                  // Stäng av zoom-effekt då den kan skapa konstiga crop-effekter med contain
                  stretchModes: const [],
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        published.toUpperCase(),
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 12),

                      Text(
                        article.title,
                        style: GoogleFonts.merriweather(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                          height: 1.2,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ✅ ANVÄND LINKABLE TEXT HÄR
                      _LinkableArticleText(
                        text: article.content,
                        style: GoogleFonts.openSans(
                          fontSize: 17,
                          height: 1.7,
                          color: Colors.black87,
                        ),
                      ),

                      const SizedBox(height: 40),
                      Divider(color: Colors.grey.shade200),
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text("Fixli - Din lokala hjälpapp", style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}