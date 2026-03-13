import 'dart:io';
import 'package:fixli_app/data/repositories/auth_repository.dart';
import 'package:fixli_app/data/repositories/request_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/rating_provider.dart';
import 'package:fixli_app/presentation/providers/request_provider.dart';
import 'package:fixli_app/presentation/screens/create_ad_screen.dart'; // ✅ För att redigera annons
import 'package:fixli_app/presentation/screens/edit_request_screen.dart';
import 'package:fixli_app/presentation/screens/forum/thread_detail_screen.dart';
import 'package:fixli_app/presentation/screens/reset_password_screen.dart';
import 'package:fixli_app/presentation/screens/login_screen.dart';
import 'package:fixli_app/presentation/widgets/detail_dialogs.dart';
import 'package:fixli_app/presentation/widgets/shimmer_list_placeholder.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timeago/timeago.dart' as timeago;

// ✅ PROVIDER: Hämta mina startade trådar (Nu med autoDispose för att inte cacha gammalt)
final myProfileThreadsProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String>((ref, userId) async {
  final supabase = Supabase.instance.client;
  final response = await supabase
      .from('forum_threads')
      .select('*, _count_replies:forum_replies(count)')
      .eq('user_id', userId)
      .order('created_at', ascending: false);
  return List<Map<String, dynamic>>.from(response);
});

// ✅ PROVIDER: Hämta mina svar (Nu med autoDispose)
final myProfileRepliesProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String>((ref, userId) async {
  final supabase = Supabase.instance.client;
  final response = await supabase
      .from('forum_replies')
      .select('*, thread:thread_id(*)')
      .eq('user_id', userId)
      .order('created_at', ascending: false)
      .limit(20);
  return List<Map<String, dynamic>>.from(response);
});

// ✅ NY PROVIDER: Kollar om JAG är en "Utvald Fixare" (har en godkänd annons)
final myFeaturedFixerStatusProvider = FutureProvider.autoDispose.family<Map<String, dynamic>?, String>((ref, userId) async {
  final supabase = Supabase.instance.client;
  try {
    // Hämtar första godkända annonsen för mig
    final response = await supabase
        .from('sponsored_ads')
        .select('id, title, category') // ✅ Hämtar även ID för navigering
        .eq('user_id', userId)
        .eq('status', 'approved')
        .maybeSingle();
    return response;
  } catch (e) {
    return null;
  }
});

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> with SingleTickerProviderStateMixin {
  late TextEditingController _locationController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;
  File? _selectedImage;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _locationController = TextEditingController(text: user?.location ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _bioController = TextEditingController(text: user?.bio ?? '');
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _locationController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 50,
        maxWidth: 600,
      );
      if (pickedFile == null) return;

      File file = File(pickedFile.path);
      final cropped = await ImageCropper().cropImage(
        sourcePath: file.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Beskär profilbild',
            toolbarColor: Colors.teal,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
            activeControlsWidgetColor: Colors.teal,
            hideBottomControls: false,
            cropStyle: CropStyle.circle,
          ),
          IOSUiSettings(
            title: 'Beskär profilbild',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            rotateButtonsHidden: true,
            cropStyle: CropStyle.circle,
          ),
        ],
      );

      if (cropped != null) {
        file = File(cropped.path);
      }

      if (!mounted) return;
      setState(() {
        _selectedImage = file;
      });
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Kunde inte välja/beskära bilden.', isError: true);
    }
  }

  Future<void> _updateProfile() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    try {
      final updatedUser = await locator<AuthRepository>().updateUserProfile(
        userId: user.id,
        email: user.email,
        newLocation: _locationController.text.trim(),
        newPhone: _phoneController.text.trim(),
        newBio: _bioController.text.trim(),
        newProfilePictureFile: _selectedImage,
      );
      ref.read(authProvider.notifier).updateUserState(updatedUser);
      _showSnackBar('Din profil har uppdaterats!', isError: false);
      FocusScope.of(context).unfocus();
      if (!mounted) return;
      setState(() {
        _selectedImage = null;
      });
    } catch (e) {
      _showSnackBar('Kunde inte uppdatera profilen.', isError: true);
    }
  }

  void _navigateToChangePassword() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (context) => const ResetPasswordScreen(isFromProfile: true),
    ));
  }

  Future<void> _deleteRequest(String requestId) async {
    try {
      await locator<RequestRepository>().deleteRequest(requestId);
      ref.invalidate(myRequestsProvider);
      ref.invalidate(requestListProvider);
      ref.invalidate(latestRequestsProvider);
      _showSnackBar('Uppdraget har raderats.', isError: false);
    } catch (e) {
      _showSnackBar('Kunde inte radera uppdraget.', isError: true);
    }
  }

  Future<void> _deleteAccount() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Radera konto'),
        content: const Text('Är du säker på att du vill radera ditt konto permanent? All data och alla uppdrag kommer att tas bort.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Avbryt')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Radera', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await locator<AuthRepository>().deleteAccount(user.id);
      ref.read(authProvider.notifier).logout();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
      );
      _showSnackBar('Konto raderat.', isError: false);
    } catch (e) {
      _showSnackBar('Kunde inte radera kontot.', isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: isError ? Colors.red : Colors.green),
    );
  }

  Future<bool> _showDeleteConfirmationDialog() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Radera uppdrag'),
        content: const Text('Är du säker på att du vill radera detta uppdrag permanent?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Avbryt')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Radera', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    if (user == null) return const Scaffold(body: Center(child: Text("Ingen användare inloggad.")));

    // ✅ Lyssna på "Utvald Fixare"-status för mig
    final myFeaturedStatusAsync = ref.watch(myFeaturedFixerStatusProvider(user.id));

    ImageProvider? profileImage;
    if (_selectedImage != null) {
      profileImage = FileImage(_selectedImage!);
    } else if (user.profilePicturePath != null) {
      profileImage = NetworkImage(user.profilePicturePath!);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Min Profil')),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Center(
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundImage: profileImage,
                            child: profileImage == null ? const Icon(Icons.person, size: 50) : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.teal,
                              child: IconButton(
                                icon: const Icon(Icons.edit, color: Colors.white, size: 18),
                                onPressed: _pickImage,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Kom ihåg att spara profiländringar under Inställningar\nför att de ska gå igenom.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Center(child: Text(user.name, style: Theme.of(context).textTheme.headlineSmall)),

                    const SizedBox(height: 8),
                    Center(
                      child: ref.watch(userRatingProvider(user.id)).when(
                        data: (profile) => _StarRatingDisplay(
                          rating: profile.averageRating.average,
                          count: profile.averageRating.count,
                        ),
                        loading: () => const SizedBox(height: 20),
                        error: (e, st) => const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabs: const [
                    Tab(text: 'Mina Uppdrag'),
                    Tab(text: 'Mina Jobb'),
                    Tab(text: 'Ansökningar'),
                    Tab(text: 'Omdömen'),
                    Tab(text: 'Forum'),
                    Tab(text: 'Inställningar'),
                  ],
                ),
              ),
              pinned: true,
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _MyRequestsList(onDelete: _deleteRequest, onConfirmDelete: _showDeleteConfirmationDialog),
            _MyFixerJobsList(),
            _MyApplicationsList(),
            _MyReviewsList(userId: user.id),
            _ForumActivityList(userId: user.id), // ✅ Uppdaterad: Skickar med userId
            _SettingsView(
              locationController: _locationController,
              phoneController: _phoneController,
              bioController: _bioController,
              onUpdateProfile: _updateProfile,
              onSendPasswordReset: _navigateToChangePassword,
              onDeleteAccount: _deleteAccount,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsView extends StatelessWidget {
  final TextEditingController locationController;
  final TextEditingController phoneController;
  final TextEditingController bioController;
  final VoidCallback onUpdateProfile;
  final VoidCallback onSendPasswordReset;
  final VoidCallback onDeleteAccount;

  const _SettingsView({
    required this.locationController,
    required this.phoneController,
    required this.bioController,
    required this.onUpdateProfile,
    required this.onSendPasswordReset,
    required this.onDeleteAccount,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader('Redigera profilinformation'),
          const SizedBox(height: 16),
          TextFormField(
            controller: bioController,
            decoration: const InputDecoration(labelText: 'Om mig (en kort beskrivning)'),
            maxLines: 3,
          ),
          const SizedBox(height: 10),
          TextField(controller: locationController, decoration: const InputDecoration(labelText: 'Ort')),
          const SizedBox(height: 10),
          TextField(
            controller: phoneController,
            decoration: const InputDecoration(labelText: 'Telefon'),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: onUpdateProfile, child: const Text('Spara profiländringar')),
          ),
          const SizedBox(height: 30),
          _SectionHeader('Säkerhet'),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(onPressed: onSendPasswordReset, child: const Text('Byt lösenord i appen')),
          ),
          const SizedBox(height: 30),
          _SectionHeader('Konto'),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onDeleteAccount,
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Radera konto permanent'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MyRequestsList extends ConsumerWidget {
  final Future<void> Function(String) onDelete;
  final Future<bool> Function() onConfirmDelete;
  const _MyRequestsList({required this.onDelete, required this.onConfirmDelete});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myRequestsAsync = ref.watch(myRequestsProvider);
    return myRequestsAsync.when(
      loading: () => const ShimmerListPlaceholder(),
      error: (e, st) => Text('Fel: $e'),
      data: (requests) {
        if (requests.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24.0),
              child: Text('Du har inte skapat några uppdrag än.'),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: requests.length,
          itemBuilder: (ctx, index) {
            final requestWithUser = requests[index];
            final req = requestWithUser.request;
            return Slidable(
              key: ValueKey(req.id),
              endActionPane: ActionPane(
                motion: const StretchMotion(),
                children: [
                  SlidableAction(
                    onPressed: (context) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => EditRequestScreen(requestToEdit: requestWithUser)),
                      );
                    },
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    icon: Icons.edit,
                    label: 'Redigera',
                  ),
                  if (req.status != 'archived' && req.status != 'completed')
                    SlidableAction(
                      onPressed: (context) async {
                        final confirmed = await onConfirmDelete();
                        if (confirmed) {
                          onDelete(req.id);
                        }
                      },
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      icon: Icons.delete,
                      label: 'Radera',
                    ),
                ],
              ),
              child: Card(
                child: ListTile(
                  leading: StatusDisplay(status: req.status),
                  title: Text(req.title),
                  subtitle: Text(req.location),
                  onTap: () => showRequestDetailDialog(context, requestWithUser, ref),
                  trailing: const Icon(Icons.swipe_left_outlined, color: Colors.grey),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _MyFixerJobsList extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myFixerJobsAsync = ref.watch(myFixerJobsProvider);
    return myFixerJobsAsync.when(
      loading: () => const ShimmerListPlaceholder(),
      error: (e, st) => Text('Fel: $e'),
      data: (requests) {
        if (requests.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24.0),
              child: Text('Du har inte blivit vald till några uppdrag än.'),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: requests.length,
          itemBuilder: (ctx, index) {
            final requestWithUser = requests[index];
            final req = requestWithUser.request;
            return Card(
              child: ListTile(
                leading: StatusDisplay(status: req.status),
                title: Text(req.title),
                subtitle: Text(req.location),
                onTap: () => showRequestDetailDialog(context, requestWithUser, ref),
              ),
            );
          },
        );
      },
    );
  }
}

class _MyApplicationsList extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myApplicationsAsync = ref.watch(myApplicationsProvider);
    return myApplicationsAsync.when(
      loading: () => const ShimmerListPlaceholder(),
      error: (e, st) => Text('Fel: $e'),
      data: (requests) {
        if (requests.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24.0),
              child: Text('Du har inte ansökt till några uppdrag än.'),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: requests.length,
          itemBuilder: (ctx, index) {
            final requestWithUser = requests[index];
            final req = requestWithUser.request;
            return Card(
              child: ListTile(
                leading: StatusDisplay(status: req.status),
                title: Text(req.title),
                subtitle: Text(req.location),
                onTap: () => showRequestDetailDialog(context, requestWithUser, ref),
              ),
            );
          },
        );
      },
    );
  }
}

class _MyReviewsList extends ConsumerWidget {
  final String userId;
  const _MyReviewsList({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ratingProfileAsync = ref.watch(userRatingProvider(userId));
    return ratingProfileAsync.when(
      loading: () => const ShimmerListPlaceholder(itemCount: 3),
      error: (e, st) => const Text('Kunde inte ladda omdömen.'),
      data: (profile) {
        if (profile.allRatings.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24.0),
              child: Text('Du har inte fått några omdömen än.'),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: profile.allRatings.length,
          itemBuilder: (ctx, index) {
            final ratingDetails = profile.allRatings[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ListTile(
                  leading: CircleAvatar(child: Text(ratingDetails.rater.name.substring(0, 1).toUpperCase())),
                  title: Text('"${ratingDetails.rating.comment ?? 'Inget omdöme'}"'),
                  subtitle: Text('Från ${ratingDetails.rater.name} för uppdraget "${ratingDetails.requestTitle}"'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(ratingDetails.rating.ratingValue.toString()),
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ForumActivityList extends ConsumerWidget {
  final String userId;
  const _ForumActivityList({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myThreadsAsync = ref.watch(myProfileThreadsProvider(userId));
    final myRepliesAsync = ref.watch(myProfileRepliesProvider(userId));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(myProfileThreadsProvider(userId));
        ref.invalidate(myProfileRepliesProvider(userId));
      },
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _SectionHeader('Startade trådar'),
          myThreadsAsync.when(
            loading: () => const ShimmerListPlaceholder(itemCount: 1),
            error: (e, s) => const Text('Kunde inte ladda trådar.'),
            data: (threads) {
              if (threads.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Du har inte startat några trådar än.', style: TextStyle(color: Colors.grey)),
                );
              }
              return Column(
                children: threads.map((thread) {
                  final date = DateTime.tryParse(thread['created_at'].toString()) ?? DateTime.now();
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE0F2F1),
                        child: Icon(Icons.article_outlined, color: Colors.teal),
                      ),
                      title: Text(
                        thread['title'] ?? 'Rubrik saknas',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      subtitle: Text(
                        '${thread['category'] ?? 'Allmänt'} • ${timeago.format(date, locale: 'sv')}',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                      onTap: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ThreadDetailScreen(threadId: thread['id']))
                        );
                        ref.invalidate(myProfileThreadsProvider(userId));
                        ref.invalidate(myProfileRepliesProvider(userId));
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 24),

          _SectionHeader('Mina senaste svar'),
          myRepliesAsync.when(
            loading: () => const ShimmerListPlaceholder(itemCount: 1),
            error: (e, s) => const Text('Kunde inte ladda svar.'),
            data: (replies) {
              if (replies.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Du har inte skrivit några inlägg än.', style: TextStyle(color: Colors.grey)),
                );
              }
              return Column(
                children: replies.map((reply) {
                  final thread = reply['thread'] ?? {};
                  final date = DateTime.tryParse(reply['created_at'].toString()) ?? DateTime.now();

                  String preview = reply['content'] ?? '';
                  preview = preview.replaceAll(RegExp(r'>.*', multiLine: true), '').trim();
                  if (preview.length > 50) preview = '${preview.substring(0, 50)}...';

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFF3E5F5),
                        child: Icon(Icons.reply, color: Colors.purple),
                      ),
                      title: Text(
                        'Svarade i: ${thread['title'] ?? 'Okänd tråd'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('"$preview"', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontStyle: FontStyle.italic)),
                          Text(timeago.format(date, locale: 'sv'), style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                        ],
                      ),
                      onTap: () async {
                        if (thread['id'] != null) {
                          await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ThreadDetailScreen(threadId: thread['id']))
                          );
                          ref.invalidate(myProfileThreadsProvider(userId));
                          ref.invalidate(myProfileRepliesProvider(userId));
                        }
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);
  final TabBar _tabBar;
  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: Theme.of(context).scaffoldBackgroundColor, child: _tabBar);
  }
  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}

class _StarRatingDisplay extends StatelessWidget {
  final double rating;
  final int count;
  const _StarRatingDisplay({required this.rating, required this.count});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ...List.generate(5, (index) {
          return Icon(index < rating.round() ? Icons.star : Icons.star_border, color: Colors.amber);
        }),
        const SizedBox(width: 8),
        Text('$rating ($count omdömen)', style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class StatusDisplay extends StatelessWidget {
  final String status;
  const StatusDisplay({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    String label;
    switch (status) {
      case 'in_progress':
        backgroundColor = Colors.orange.shade100;
        textColor = Colors.orange.shade900;
        label = 'Pågående';
        break;
      case 'completed':
        backgroundColor = Colors.blue.shade100;
        textColor = Colors.blue.shade900;
        label = 'Slutförd';
        break;
      case 'archived':
        backgroundColor = Colors.grey.shade200;
        textColor = Colors.grey.shade800;
        label = 'Arkiverad';
        break;
      default: // 'open'
        backgroundColor = Colors.green.shade100;
        textColor = Colors.green.shade900;
        label = 'Öppen';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14),
        textAlign: TextAlign.center,
      ),
    );
  }
}