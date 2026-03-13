// lib/presentation/screens/home_screen.dart

import 'dart:async';
import 'dart:math';
import 'package:fixli_app/data/remote/supa_database_service.dart';
import 'package:fixli_app/data/repositories/rating_repository.dart';
import 'package:fixli_app/data/repositories/request_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/chat_provider.dart';
import 'package:fixli_app/presentation/providers/notification_provider.dart';
import 'package:fixli_app/presentation/providers/request_provider.dart';
import 'package:fixli_app/presentation/providers/subscription_provider.dart';
import 'package:fixli_app/presentation/screens/ads_screen.dart';
import 'package:fixli_app/presentation/screens/chat_screens.dart';
import 'package:fixli_app/presentation/screens/create_request_screen.dart';
import 'package:fixli_app/presentation/screens/faq_screen.dart';
import 'package:fixli_app/presentation/screens/notifications_screen.dart';
import 'package:fixli_app/presentation/screens/profile_screen.dart';
import 'package:fixli_app/presentation/screens/subscription_screen.dart';
import 'package:fixli_app/presentation/screens/tasks_screen.dart';
import 'package:fixli_app/presentation/widgets/detail_dialogs.dart';
import 'package:fixli_app/presentation/widgets/emergency_dialog.dart';
import 'package:fixli_app/presentation/widgets/empty_state_widget.dart';
import 'package:fixli_app/presentation/widgets/shimmer_list_placeholder.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixli_app/presentation/screens/news_screen.dart';
import 'package:fixli_app/presentation/screens/forum/forum_home_screen.dart';
import 'package:fixli_app/presentation/screens/admin_news_screen.dart';
import 'package:url_launcher/url_launcher.dart'; // ✅ För banner-länkar

// ✅ PROVIDER FÖR BANNERS
final appBannersProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final db = locator<SupaDatabaseService>();
  return await db.getAppBanners();
});

// ✅ UPPDATERAD PROVIDER: Filtrerar bort slutförda uppdrag om man redan betygsatt
final myInvolvedRequestsProvider = FutureProvider.autoDispose<List<RequestWithUser>>((ref) async {
  final user = ref.watch(authProvider).user;
  if (user == null) return [];

  final requestRepo = locator<RequestRepository>();
  final ratingRepo = locator<RatingRepository>();

  // Hämta alla uppdrag
  final allRequests = await requestRepo.getRequests();

  final filteredList = <RequestWithUser>[];

  for (final reqWithUser in allRequests) {
    final r = reqWithUser.request;
    final isMyRequest = r.uploadedBy == user.id;
    final amIHelper = r.fixerId == user.id;

    // 1. Är jag involverad?
    if (!isMyRequest && !amIHelper) continue;

    // 2. Om pågående -> Visa alltid
    if (r.status == 'in_progress') {
      filteredList.add(reqWithUser);
      continue;
    }

    // 3. Om slutfört -> Visa BARA om jag INTE har betygsatt än
    if (r.status == 'completed') {
      final hasRated = await ratingRepo.hasUserRatedRequest(
          requestId: r.id,
          raterUserId: user.id
      );

      // Om jag INTE har betygsatt, lägg till i listan (då ska det stå "Betygsätt")
      // Om jag HAR betygsatt, strunta i det (försvinner från listan)
      if (!hasRated) {
        filteredList.add(reqWithUser);
      }
    }
  }

  return filteredList;
});

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late PageController _pageController;
  Timer? _timer;
  int _currentPage = 0;

  List<Map<String, String>> bannerData = [
    {
      'title': 'Har du ett projekt på gång?',
      'subtitle': 'Lägg upp ett uppdrag på några minuter och få hjälp av duktiga Fixare i ditt område.',
      'image': 'assets/Project.png',
    },
    {
      'title': 'Få det fixat, helt enkelt.',
      'subtitle': 'Lägg ut din att-göra-lista och låt någon annan ta hand om jobbet.',
      'image': 'assets/Checklist.png',
    },
    {
      'title': 'Från montering till trädgårdsarbete.',
      'subtitle': 'Oavsett vad du behöver hjälp med, finns det en Fixare för just ditt uppdrag.',
      'image': 'assets/Gardening.png',
    },
    {
      'title': 'Anlita med förtroende.',
      'subtitle': 'Se betyg och tidigare omdömen för att hitta den perfekta Fixaren för dig.',
      'image': 'assets/Review.png',
    },
    {
      'title': 'Vad behöver du hjälp med idag?',
      'subtitle': 'Tryck på plus-knappen och beskriv ditt uppdrag. Hjälpen är närmare än du tror.',
      'image': 'assets/Help.png',
    },
    {
      'title': 'Tjäna extra pengar på din talang.',
      'subtitle': 'Hitta uppdrag nära dig och få betalt för det du är bra på.',
      'image': 'assets/Money.png',
    },
    {
      'title': 'Dina kunskaper är efterfrågade.',
      'subtitle': 'Oavsett om du är expert eller bara händig, finns det någon som behöver just din hjälp.',
      'image': 'assets/Skills.png',
    },
    {
      'title': 'Jobba när det passar dig.',
      'subtitle': 'Sök bland lokala uppdrag och välj de som passar ditt schema.',
      'image': 'assets/Schedule.png',
    },
    {
      'title': 'Bli en lokal hjälte.',
      'subtitle': 'Hjälp en granne och tjäna en slant på samma gång.',
      'image': 'assets/Hero.png',
    },
    {
      'title': 'Din lokala hjälp, ett klick bort.',
      'subtitle': 'Fixli kopplar ihop grannar som behöver hjälp med de som kan hjälpa till.',
      'image': 'assets/Neighbours.png',
    },
  ];

  @override
  void initState() {
    super.initState();
    _shuffleBannerData();
    _currentPage = (10000 ~/ 2) - ((10000 ~/ 2) % bannerData.length);
    _pageController = PageController(initialPage: _currentPage);
    _startAutoScroll();
  }

  void _shuffleBannerData() {
    final random = Random();
    bannerData.shuffle(random);
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 300), (Timer timer) {
      if (_pageController.hasClients) {
        _currentPage++;
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeIn,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _showGuestDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logga in krävs'),
        content: const Text('För att se ytterligare detaljer så var vänlig och logga in.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final isGuest = authState.isGuest;

    final latestRequestsAsync = ref.watch(latestRequestsProvider);
    final myInvolvedAsync = ref.watch(myInvolvedRequestsProvider);
    final bannersAsync = ref.watch(appBannersProvider); // ✅ Lyssna på banners

    if (user != null) {
      ref.watch(notificationRepositoryProvider);
      ref.watch(unreadChatCountProvider);
    }

    if (user == null && !isGuest) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isAdmin = user?.isAdmin ?? false;
    final displayName = user?.name ?? 'Gäst';
    final displayEmail = user?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fixli'),
        actions: [
          IconButton(
            icon: const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            tooltip: 'SKAPA AKUT UPPDRAG',
            onPressed: () {
              if (isGuest) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logga in för att skapa akuta uppdrag.')));
                return;
              }
              showEmergencyDialog(context, ref);
            },
          ),
          const _ChatBell(),
          const _NotificationBell(),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logga ut',
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(displayName),
              accountEmail: Text(displayEmail),
              decoration: const BoxDecoration(color: Colors.teal),
              currentAccountPicture: GestureDetector(
                onTap: () {
                  if (isGuest) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logga in för att se din profil.')));
                    return;
                  }
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                },
                child: CircleAvatar(
                  backgroundImage: user?.profilePicturePath != null && user!.profilePicturePath!.startsWith('http')
                      ? NetworkImage(user.profilePicturePath!)
                      : null,
                  child: (user?.profilePicturePath == null || !user!.profilePicturePath!.startsWith('http'))
                      ? Text(
                    displayName.isNotEmpty ? displayName[0].toUpperCase() : '?',
                    style: const TextStyle(fontSize: 40.0),
                  )
                      : null,
                ),
              ),
            ),
            ListTile(
                leading: const Icon(Icons.list_alt),
                title: const Text('Alla uppdrag'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const TasksScreen()));
                }),
            Consumer(
                builder: (context, ref, child) {
                  final hasSub = ref.watch(subscriptionProvider).asData?.value != null;
                  return ListTile(
                      leading: Icon(
                        hasSub ? Icons.favorite : Icons.favorite_border,
                        color: hasSub ? Colors.redAccent : Colors.grey.shade700,
                      ),
                      title: const Text('Jobbevakning'),
                      onTap: () {
                        if (isGuest) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logga in för att bevaka jobb.')));
                          return;
                        }
                        Navigator.pop(context);
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const SubscriptionScreen()));
                      });
                }
            ),
            ListTile(
                leading: const Icon(Icons.campaign_outlined),
                title: const Text('Utvalda fixare'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AdsScreen()));
                }),
            ListTile(
                leading: const Icon(Icons.article_outlined),
                title: const Text('Nyheter'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const NewsScreen()));
                }),
            ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Min profil'),
                onTap: () {
                  if (isGuest) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logga in för att se din profil.')));
                    return;
                  }
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                }),
            const Divider(),
            ListTile(
                leading: const Icon(Icons.help_outline),
                title: const Text('Vanliga frågor (FAQ)'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const FaqScreen()));
                }),
            ListTile(
                leading: const Icon(Icons.forum_outlined),
                title: const Text('Forum & Community'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ForumHomeScreen()));
                }),
            if (isAdmin) ...[
              const Divider(),
              ListTile(
                leading: const Icon(Icons.edit_note_outlined),
                title: const Text('Administrationsvy'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminNewsScreen()));
                },
              ),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (isGuest) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Du måste logga in för att skapa uppdrag.')));
            return;
          }
          Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateRequestScreen()));
        },
        tooltip: 'Skapa nytt uppdrag',
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(latestRequestsProvider);
          ref.invalidate(myInvolvedRequestsProvider);
          ref.invalidate(requestListProvider);
          ref.invalidate(appBannersProvider); // ✅ Refresh banners också
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Välkommen, $displayName!', style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Colors.teal.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Här i Fixli kan du enkelt hitta hjälp med vardagssysslor eller erbjuda dina egna tjänster till andra i ditt område. Skapa ett uppdrag med plusknappen eller utforska de senaste uppdragen nedan.',
                        style: TextStyle(fontSize: 16, height: 1.5),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: MediaQuery.of(context).size.width / (16 / 9),
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: 10000,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final actualIndex = index % bannerData.length;
                          final item = bannerData[actualIndex];
                          return Container(
                            width: MediaQuery.of(context).size.width,
                            margin: const EdgeInsets.symmetric(horizontal: 5.0),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                              image: DecorationImage(
                                image: AssetImage(item['image']!),
                                fit: BoxFit.cover,
                                colorFilter: ColorFilter.mode(
                                  Colors.black.withOpacity(0.3),
                                  BlendMode.darken,
                                ),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['title']!,
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.left,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    item['subtitle']!,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.left,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Senast upplagda uppdragen',
                            style: Theme.of(context).textTheme.titleLarge,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        TextButton(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const TasksScreen()));
                            },
                            child: const Text('Visa alla')),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            latestRequestsAsync.when(
              loading: () => const SliverToBoxAdapter(child: ShimmerListPlaceholder(itemCount: 1)),
              error: (err, stack) => SliverToBoxAdapter(child: Center(child: Text('Fel: $err'))),
              data: (requests) {
                if (requests.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: EmptyStateWidget(title: 'Inga uppdrag just nu', subtitle: 'Var den första att skapa ett uppdrag via plus-knappen!'),
                    ),
                  );
                }

                return SliverToBoxAdapter(
                  child: SizedBox(
                    height: 260,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final requestWithUser = requests[index];
                        final request = requestWithUser.request;
                        final isOffering = request.type == 'offering';
                        final isEmergency = request.isEmergency;

                        final isInProgress = request.status == 'in_progress';
                        final isCompleted = request.status == 'completed';
                        final isArchived = request.status == 'archived';
                        final showStatusOverlay = isInProgress || isCompleted || isArchived;

                        return Container(
                          width: 180,
                          margin: const EdgeInsets.only(right: 12),
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(
                                color: isEmergency
                                    ? Colors.red.shade700
                                    : (isOffering ? Colors.blue.shade200 : Colors.red.shade200),
                                width: isEmergency ? 3 : 2,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: InkWell(
                              onTap: () {
                                if (isGuest) {
                                  _showGuestDialog();
                                } else {
                                  showRequestDetailDialog(context, requestWithUser, ref);
                                }
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Stack(
                                      children: [
                                        isEmergency
                                            ? Container(
                                          width: double.infinity,
                                          color: Colors.red.shade50,
                                          child: const Center(
                                            child: Icon(Icons.warning_amber_rounded, size: 60, color: Colors.red),
                                          ),
                                        )
                                            : Container(
                                          width: double.infinity,
                                          color: Colors.grey.shade200,
                                          child: request.imagePath != null
                                              ? Image.network(
                                            request.imagePath!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.grey),
                                          )
                                              : Icon(
                                            isOffering ? Icons.handyman : Icons.help_outline,
                                            size: 40,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        if (isEmergency)
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                  color: Colors.red,
                                                  borderRadius: BorderRadius.circular(8),
                                                  boxShadow: [
                                                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)
                                                  ]
                                              ),
                                              child: const Text('AKUT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                                            ),
                                          ),

                                        if (showStatusOverlay)
                                          Positioned(
                                            top: 8,
                                            left: 8,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: isInProgress ? Colors.orange : Colors.grey.shade700,
                                                borderRadius: BorderRadius.circular(8),
                                                boxShadow: [
                                                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
                                                ],
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    isInProgress ? Icons.loop : Icons.check_circle_outline,
                                                    color: Colors.white,
                                                    size: 12,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    isInProgress
                                                        ? 'Pågående'
                                                        : (isCompleted ? 'Slutfört' : 'Arkiverat'),
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ],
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
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              if (!isEmergency)
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  margin: const EdgeInsets.only(bottom: 4),
                                                  decoration: BoxDecoration(
                                                    color: isOffering ? Colors.blue.shade100 : Colors.red.shade100,
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    isOffering ? 'ERBJUDES' : 'SÖKES',
                                                    style: TextStyle(
                                                      color: isOffering ? Colors.blue.shade900 : Colors.red.shade900,
                                                      fontSize: 8,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              Text(
                                                request.title,
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 14,
                                                    color: isEmergency ? Colors.red.shade900 : Colors.black
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                          Text(
                                            '${request.price} kr',
                                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),

            myInvolvedAsync.when(
              data: (activeRequests) {
                if (activeRequests.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

                return SliverList(
                  delegate: SliverChildListDelegate([
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                      child: Text('Mina aktiviteter', style: Theme.of(context).textTheme.titleLarge),
                    ),
                    SizedBox(
                      height: 260,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: activeRequests.length,
                        itemBuilder: (context, index) {
                          final requestWithUser = activeRequests[index];
                          final request = requestWithUser.request;
                          final isPendingRating = request.status == 'completed';

                          return Container(
                            width: 180,
                            margin: const EdgeInsets.only(right: 12),
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              shape: RoundedRectangleBorder(
                                side: BorderSide(
                                  color: isPendingRating ? Colors.deepPurpleAccent.shade200 : Colors.orange.shade300,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: InkWell(
                                onTap: () => showRequestDetailDialog(context, requestWithUser, ref),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Stack(
                                        children: [
                                          Container(
                                            width: double.infinity,
                                            height: double.infinity,
                                            color: Colors.grey.shade200,
                                            child: request.imagePath != null
                                                ? Image.network(
                                              request.imagePath!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.grey),
                                            )
                                                : const Icon(Icons.work_outline, size: 40, color: Colors.grey),
                                          ),
                                          Positioned(
                                            top: 8,
                                            left: 8,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: isPendingRating ? Colors.deepPurpleAccent : Colors.orange,
                                                borderRadius: BorderRadius.circular(12),
                                                boxShadow: [
                                                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
                                                ],
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    isPendingRating ? Icons.star : Icons.loop,
                                                    color: Colors.white,
                                                    size: 12,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Flexible(
                                                    child: Text(
                                                      isPendingRating ? 'Betygsätt' : 'Pågående',
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.bold,
                                                      ),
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
                                    Expanded(
                                      flex: 2,
                                      child: Padding(
                                        padding: const EdgeInsets.all(10.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              request.title,
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              '${request.price} kr',
                                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ]),
                );
              },
              loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
              error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
            ),

            // ✅ HÄR LÄGGER VI ANNONS-BANNERN LÄNGST NER
            bannersAsync.when(
              loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
              error: (e,s) => const SliverToBoxAdapter(child: SizedBox.shrink()),
              data: (banners) {
                if (banners.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: _AdBannerFooter(banners: banners),
                  ),
                );
              },
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 20.0, bottom: 10.0),
                child: Column(
                  children: [
                    const Divider(),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Flexible(
                          child: Text(
                            '© 2025 Fixli. Alla rättigheter förbehållna.',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Image.asset(
                          'assets/Sweden.png',
                          width: 20,
                          height: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SliverPadding(
              padding: EdgeInsets.only(bottom: 30.0),
            ),
          ],
        ),
      ),
    );
  }
}

// ✅ WIDGET FÖR DEN ROTERANDE BANNERN
class _AdBannerFooter extends StatefulWidget {
  final List<Map<String, dynamic>> banners;
  const _AdBannerFooter({required this.banners});

  @override
  State<_AdBannerFooter> createState() => _AdBannerFooterState();
}

class _AdBannerFooterState extends State<_AdBannerFooter> {
  late PageController _bannerController;
  Timer? _bannerTimer;
  int _currentBannerIndex = 0;

  @override
  void initState() {
    super.initState();
    // Vi börjar på ett högt nummer så att man kan scrolla bakåt direkt ("Infinite scroll illusion")
    _currentBannerIndex = (10000 ~/ 2) - ((10000 ~/ 2) % widget.banners.length);
    _bannerController = PageController(initialPage: _currentBannerIndex);
    _startBannerTimer();
  }

  void _startBannerTimer() {
    _bannerTimer = Timer.periodic(const Duration(seconds: 8), (timer) {
      if (_bannerController.hasClients) {
        _currentBannerIndex++;
        _bannerController.animateToPage(
          _currentBannerIndex,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  Future<void> _launchURL(String? urlString) async {
    if (urlString == null || urlString.isEmpty) return;
    try {
      final uri = Uri.parse(!urlString.startsWith('http') ? 'https://$urlString' : urlString);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    // Om bara en banner, visa den statiskt
    if (widget.banners.length == 1) {
      final banner = widget.banners[0];
      return _buildSingleBanner(banner);
    }

    return AspectRatio(
      aspectRatio: 320 / 65, // Standard banner size ratio (ca 5:1)
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            PageView.builder(
              controller: _bannerController,
              itemBuilder: (context, index) {
                final banner = widget.banners[index % widget.banners.length];
                return _buildSingleBanner(banner);
              },
            ),
            // Indikator (dots) om man vill, men kanske renare utan.
          ],
        ),
      ),
    );
  }

  Widget _buildSingleBanner(Map<String, dynamic> banner) {
    return GestureDetector(
      onTap: () => _launchURL(banner['link_url']),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8), // För singel-vy
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            banner['image_url'],
            fit: BoxFit.cover, // ✅ Cover fyller ut snyggt utan att förvränga
            errorBuilder: (c, e, s) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
          ),
        ),
      ),
    );
  }
}

class _NotificationBell extends ConsumerWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    if (user == null) {
      return IconButton(
        icon: const Icon(Icons.notifications_outlined),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logga in för att se notiser.')));
        },
      );
    }

    final unreadCount = ref.watch(unreadNotificationCountProvider).asData?.value ?? 0;

    return IconButton(
      icon: Badge(
        label: Text(unreadCount.toString()),
        isLabelVisible: unreadCount > 0,
        child: const Icon(Icons.notifications_outlined),
      ),
      onPressed: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
      },
      tooltip: 'Aviseringar',
    );
  }
}

class _ChatBell extends ConsumerWidget {
  const _ChatBell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    if (user == null) return const SizedBox();

    final unreadCount = ref.watch(unreadChatCountProvider);

    return IconButton(
      icon: Badge(
        label: Text(unreadCount.toString()),
        isLabelVisible: unreadCount > 0,
        backgroundColor: Colors.red,
        child: const Icon(Icons.chat_bubble_outline),
      ),
      onPressed: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatListScreen()));
      },
      tooltip: 'Mina meddelanden',
    );
  }
}