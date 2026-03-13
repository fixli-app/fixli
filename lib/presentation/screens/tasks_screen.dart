// lib/presentation/screens/tasks_screen.dart

import 'dart:io';
import 'package:fixli_app/data/repositories/request_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:fixli_app/presentation/providers/request_provider.dart';
import 'package:fixli_app/presentation/providers/subscription_provider.dart';
import 'package:fixli_app/presentation/screens/edit_request_screen.dart';
import 'package:fixli_app/presentation/screens/radius_filter_screen.dart';
import 'package:fixli_app/presentation/screens/subscription_screen.dart';
import 'package:fixli_app/presentation/widgets/detail_dialogs.dart';
import 'package:fixli_app/presentation/widgets/empty_state_widget.dart';
import 'package:fixli_app/presentation/widgets/shimmer_list_placeholder.dart';
import 'package:fixli_app/presentation/screens/create_request_screen.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:intl/intl.dart';

// ✅ Vi återanvänder helpern från CreateRequest (kopierad längst ner för att hålla filen fristående)

Future<void> _deleteRequest(WidgetRef ref, String requestId) async {
  try {
    await locator<RequestRepository>().deleteRequest(requestId);
    ref.invalidate(requestListProvider);
    ref.invalidate(latestRequestsProvider);
    ref.invalidate(myRequestsProvider);
  } catch (e) {
    // Hantera fel om det behövs
  }
}

Future<bool> _showDeleteConfirmationDialog(BuildContext context) async {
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

final sortOptionProvider = StateProvider<String>((ref) => 'Nyast först');
final isFilterVisibleProvider = StateProvider<bool>((ref) => false);

final typeFilterProvider = StateProvider<String>((ref) => 'Alla');
final isOnlyOpenProvider = StateProvider<bool>((ref) => true);
final isEmergencyFilterProvider = StateProvider<bool>((ref) => false);

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsyncValue = ref.watch(filteredRequestsProvider);
    final currentUser = ref.watch(authProvider).user;
    final isGuest = ref.watch(authProvider).isGuest;

    final radiusCenter = ref.watch(radiusCenterProvider);
    final selectedSort = ref.watch(sortOptionProvider);
    final selectedCategory = ref.watch(requestCategoryFilterProvider);
    final isFilterVisible = ref.watch(isFilterVisibleProvider);
    final isOnlyOpen = ref.watch(isOnlyOpenProvider);
    final selectedType = ref.watch(typeFilterProvider);
    final isEmergencyFilter = ref.watch(isEmergencyFilterProvider);

    final bool isPriceSort = selectedSort.contains('ersättning');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alla uppdrag'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
              ),
              icon: Icon(
                isFilterVisible ? Icons.filter_list_off : Icons.filter_list,
                size: 22,
              ),
              label: const Text(
                'Filter',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              onPressed: () {
                ref.read(isFilterVisibleProvider.notifier).state = !isFilterVisible;
              },
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(requestListProvider);
        },
        child: CustomScrollView(
          slivers: [
            if (isFilterVisible)
              SliverToBoxAdapter(
                child: _FilterPanel(
                  selectedCategory: selectedCategory,
                  selectedSort: selectedSort,
                  radiusCenter: radiusCenter,
                  isOnlyOpen: isOnlyOpen,
                  selectedType: selectedType,
                  isEmergencyFilter: isEmergencyFilter,
                  onSearch: (value) {
                    ref.read(searchQueryProvider.notifier).state = value;
                  },
                  onCategoryChanged: (value) {
                    if (value != null) {
                      ref.read(requestCategoryFilterProvider.notifier).state = value;
                    }
                  },
                  onSortChanged: (value) {
                    if (value != null) {
                      ref.read(sortOptionProvider.notifier).state = value;
                    }
                  },
                  onOnlyOpenChanged: (value) {
                    ref.read(isOnlyOpenProvider.notifier).state = value;
                  },
                  onTypeChanged: (value) {
                    if (value != null) {
                      ref.read(typeFilterProvider.notifier).state = value;
                    }
                  },
                  onEmergencyChanged: (value) {
                    ref.read(isEmergencyFilterProvider.notifier).state = value;
                  },
                  onDistancePressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RadiusFilterScreen()),
                    );
                  },
                  onResetAll: () {
                    ref.read(radiusCenterProvider.notifier).state = null;
                    ref.read(requestCategoryFilterProvider.notifier).state = 'Alla';
                    ref.read(sortOptionProvider.notifier).state = 'Nyast först';
                    ref.read(searchQueryProvider.notifier).state = '';
                    ref.read(isOnlyOpenProvider.notifier).state = true;
                    ref.read(typeFilterProvider.notifier).state = 'Alla';
                    ref.read(isEmergencyFilterProvider.notifier).state = false;
                  },
                ),
              ),

            requestsAsyncValue.when(
              loading: () => const SliverToBoxAdapter(child: ShimmerListPlaceholder()),
              error: (err, stack) => SliverToBoxAdapter(child: Center(child: Text('Fel: $err'))),
              data: (requests) {
                List<RequestWithUser> filteredRequests = requests.where((r) {
                  if (selectedType != 'Alla') {
                    final type = r.request.type ?? 'seeking';
                    if (type != selectedType) return false;
                  }
                  if (selectedType != 'offering' && isOnlyOpen) {
                    final type = r.request.type ?? 'seeking';
                    if (type == 'seeking' && r.request.status != 'open') return false;
                  }
                  if (isEmergencyFilter) {
                    if (!r.request.isEmergency) return false;
                  }
                  return true;
                }).toList();

                List<RequestWithUser> sortedRequests = [...filteredRequests];

                switch (selectedSort) {
                  case 'Äldst först':
                    sortedRequests.sort((a, b) => a.request.createdAt.compareTo(b.request.createdAt));
                    break;
                  case 'Högst ersättning först':
                    sortedRequests.sort((a, b) => double.parse(b.request.price.replaceAll(' ', '')).compareTo(double.parse(a.request.price.replaceAll(' ', ''))));
                    break;
                  case 'Lägst ersättning först':
                    sortedRequests.sort((a, b) => double.parse(a.request.price.replaceAll(' ', '')).compareTo(double.parse(b.request.price.replaceAll(' ', ''))));
                    break;
                  default:
                    sortedRequests.sort((a, b) => b.request.createdAt.compareTo(a.request.createdAt));
                }

                if (sortedRequests.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 50),
                      child: EmptyStateWidget(
                        title: 'Inga träffar',
                        subtitle: 'Prova en annan sökning eller ändra ditt filter.',
                      ),
                    ),
                  );
                }

                if (isPriceSort) {
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final element = sortedRequests[index];
                        final request = element.request;
                        final isAdmin = currentUser?.email == 'fixli-konto@outlook.com';
                        final isMyOwnPost = currentUser?.id == request.uploadedBy || isAdmin;

                        return _RequestCard(
                          element: element,
                          isMyOwnPost: isMyOwnPost,
                          onDelete: () async {
                            final confirmed = await _showDeleteConfirmationDialog(context);
                            if (confirmed) await _deleteRequest(ref, request.id);
                          },
                        );
                      },
                      childCount: sortedRequests.length,
                    ),
                  );
                } else {
                  Map<DateTime, List<RequestWithUser>> groupedData = {};
                  for (var req in sortedRequests) {
                    final date = DateTime(req.request.createdAt.year, req.request.createdAt.month, req.request.createdAt.day);
                    if (!groupedData.containsKey(date)) {
                      groupedData[date] = [];
                    }
                    groupedData[date]!.add(req);
                  }

                  var sortedKeys = groupedData.keys.toList();
                  if (selectedSort == 'Äldst först') {
                    sortedKeys.sort((a, b) => a.compareTo(b));
                  } else {
                    sortedKeys.sort((a, b) => b.compareTo(a));
                  }

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final date = sortedKeys[index];
                        final requestsForDate = groupedData[date]!;

                        String formattedDate = DateFormat.yMMMMd('sv_SE').format(date);
                        final today = DateTime.now();
                        final yesterday = today.subtract(const Duration(days: 1));
                        if (date.year == today.year && date.month == today.month && date.day == today.day) {
                          formattedDate = 'Idag';
                        } else if (date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day) {
                          formattedDate = 'Igår';
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                              child: Text(
                                formattedDate,
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ),
                            ...requestsForDate.map((element) {
                              final request = element.request;
                              final isAdmin = currentUser?.email == 'fixli-konto@outlook.com';
                              final isMyOwnPost = currentUser?.id == request.uploadedBy || isAdmin;
                              return _RequestCard(
                                element: element,
                                isMyOwnPost: isMyOwnPost,
                                onDelete: () async {
                                  final confirmed = await _showDeleteConfirmationDialog(context);
                                  if (confirmed) await _deleteRequest(ref, request.id);
                                },
                              );
                            }),
                          ],
                        );
                      },
                      childCount: sortedKeys.length,
                    ),
                  );
                }
              },
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (isGuest) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logga in för att skapa uppdrag.')));
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateRequestScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FilterPanel extends StatefulWidget {
  final String selectedCategory;
  final String selectedSort;
  final String selectedType;
  final Object? radiusCenter;
  final bool isOnlyOpen;
  final bool isEmergencyFilter;
  final Function(String) onSearch;
  final Function(String?) onCategoryChanged;
  final Function(String?) onSortChanged;
  final Function(String?) onTypeChanged;
  final Function(bool) onOnlyOpenChanged;
  final Function(bool) onEmergencyChanged;
  final VoidCallback onDistancePressed;
  final VoidCallback onResetAll;

  const _FilterPanel({
    required this.selectedCategory,
    required this.selectedSort,
    required this.selectedType,
    required this.radiusCenter,
    required this.isOnlyOpen,
    required this.isEmergencyFilter,
    required this.onSearch,
    required this.onCategoryChanged,
    required this.onSortChanged,
    required this.onTypeChanged,
    required this.onOnlyOpenChanged,
    required this.onEmergencyChanged,
    required this.onDistancePressed,
    required this.onResetAll,
  });

  @override
  State<_FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<_FilterPanel> {
  final TextEditingController _searchController = TextEditingController();

  // ✅ VISAR KATEGORIFILTER I GRID
  Future<void> _showCategoryFilterPicker() async {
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
            final List<String> filterCategories = ['Alla', ...requestCategories];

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
                      'Filtrera på Kategori',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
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
                      itemCount: filterCategories.length,
                      itemBuilder: (context, index) {
                        final category = filterCategories[index];
                        final isSelected = widget.selectedCategory == category;
                        final catStyle = _getCategoryStyle(category);

                        return InkWell(
                          onTap: () {
                            widget.onCategoryChanged(category);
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
                                    blurRadius: 4, offset: const Offset(0, 2),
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
    final bool hasActiveFilters =
        widget.selectedCategory != 'Alla' ||
            widget.selectedSort != 'Nyast först' ||
            widget.selectedType != 'Alla' ||
            widget.radiusCenter != null ||
            widget.isOnlyOpen != true ||
            widget.isEmergencyFilter ||
            _searchController.text.isNotEmpty;

    return Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: 'Sök på titel, plats, namn...',
                  prefixIcon: const Icon(Icons.search),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      widget.onSearch('');
                      setState(() {});
                    },
                  )
                      : null,
                ),
                onChanged: (value) {
                  widget.onSearch(value);
                  setState(() {});
                },
              ),
              const SizedBox(height: 16),

              Text('Typ av uppdrag', style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    _buildTypeButton('Alla', widget.selectedType),
                    _buildTypeButton('Sökes', widget.selectedType, 'seeking'),
                    _buildTypeButton('Erbjudes', widget.selectedType, 'offering'),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              if (widget.selectedType != 'offering') ...[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Visa endast öppna', style: TextStyle(fontWeight: FontWeight.w500)),
                  value: widget.isOnlyOpen,
                  activeColor: Colors.teal,
                  onChanged: widget.onOnlyOpenChanged,
                ),
              ],

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Row(
                  children: [
                    Text('Visa endast akuta ', style: TextStyle(fontWeight: FontWeight.w500)),
                    Text('🚨', style: TextStyle(fontSize: 18)),
                  ],
                ),
                value: widget.isEmergencyFilter,
                activeColor: Colors.red,
                onChanged: widget.onEmergencyChanged,
              ),

              const SizedBox(height: 8),

              Text('Kategori', style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 6),
              // ✅ ANROP TILL NY KATEGORIVÄLJARE
              InkWell(
                onTap: _showCategoryFilterPicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _getCategoryStyle(widget.selectedCategory).icon,
                            size: 20,
                            color: _getCategoryStyle(widget.selectedCategory).color,
                          ),
                          const SizedBox(width: 10),
                          Text(widget.selectedCategory, style: const TextStyle(fontWeight: FontWeight.w500)),
                        ],
                      ),
                      const Icon(Icons.grid_view_rounded, color: Colors.grey),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Text('Sortering', style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 6),
              _CleanDropdown(
                value: widget.selectedSort,
                items: const [
                  'Nyast först',
                  'Äldst först',
                  'Högst ersättning först',
                  'Lägst ersättning först'
                ],
                onChanged: widget.onSortChanged,
              ),

              const SizedBox(height: 16),

              Text('Avstånd', style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 6),

              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: widget.onDistancePressed,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: widget.radiusCenter != null ? Colors.teal : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.travel_explore,
                              color: widget.radiusCenter != null ? Colors.white : Colors.black54,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Välj avstånd',
                              style: TextStyle(
                                color: widget.radiusCenter != null ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              if (hasActiveFilters) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () {
                      _searchController.clear();
                      widget.onResetAll();
                      setState(() {});
                    },
                    icon: const Icon(Icons.refresh, color: Colors.red),
                    label: const Text('Rensa alla filter', style: TextStyle(color: Colors.red)),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        )
    );
  }

  Widget _buildTypeButton(String label, String current, [String? value]) {
    final val = value ?? label; // Om inget value, använd label (för "Alla")
    final isSelected = current == val;
    return Expanded(
      child: GestureDetector(
        onTap: () => widget.onTypeChanged(val),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.teal.shade50 : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.teal : Colors.black87,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

class _CleanDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final Function(String?) onChanged;

  const _CleanDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down),
          items: items
              .map((cat) => DropdownMenuItem(
            value: cat,
            child: Text(cat, overflow: TextOverflow.ellipsis),
          ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _RequestCard extends ConsumerWidget {
  final RequestWithUser element;
  final bool isMyOwnPost;
  final VoidCallback onDelete;

  const _RequestCard({
    required this.element,
    required this.isMyOwnPost,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final request = element.request;
    final type = request.type ?? 'seeking';
    final isOffering = type == 'offering';
    final isEmergency = request.isEmergency;
    final isGuest = ref.read(authProvider).isGuest;

    return Slidable(
      key: ValueKey(request.id),
      enabled: isMyOwnPost && !isGuest,
      endActionPane: ActionPane(
        motion: const StretchMotion(),
        children: [
          SlidableAction(
            onPressed: (context) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditRequestScreen(requestToEdit: element),
                ),
              );
            },
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'Redigera',
          ),
          SlidableAction(
            onPressed: (context) => onDelete(),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Radera',
          ),
        ],
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
            side: BorderSide(
                color: isEmergency
                    ? Colors.red.shade700
                    : (isOffering ? Colors.blue.shade200 : Colors.red.shade200),
                width: isEmergency ? 3 : 2
            ),
            borderRadius: BorderRadius.circular(12)
        ),
        child: InkWell(
          onTap: () {
            if (isGuest) {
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
            } else {
              showRequestDetailDialog(context, element, ref);
            }
          },
          child: Row(
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: isEmergency
                    ? Container(
                  color: Colors.red.shade50,
                  child: const Center(
                    child: Icon(Icons.warning_amber_rounded, size: 40, color: Colors.red),
                  ),
                )
                    : (request.imagePath != null
                    ? Image.network(
                  request.imagePath!,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) =>
                  loadingProgress == null
                      ? child
                      : const Center(
                      child: CircularProgressIndicator()),
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.broken_image_outlined,
                        color: Colors.grey, size: 40),
                  ),
                )
                    : Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.image_outlined,
                      color: Colors.grey, size: 40),
                )),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (!isEmergency)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: isOffering ? Colors.blue.shade100 : Colors.red.shade100,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                isOffering ? 'ERBJUDES' : 'SÖKES',
                                style: TextStyle(
                                  color: isOffering ? Colors.blue.shade900 : Colors.red.shade900,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          if (isEmergency)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'AKUT',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          if (request.category != null && request.category!.isNotEmpty)
                            Flexible(
                              child: Text(
                                request.category!.toUpperCase(),
                                style: TextStyle(
                                  color: Colors.teal.shade700,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        request.title,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isEmergency ? Colors.red.shade900 : Colors.black
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${request.location} • ${request.price} kr',
                        style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: isMyOwnPost
                            ? const Icon(Icons.swipe_left_outlined,
                            color: Colors.grey, size: 20)
                            : isOffering
                            ? const SizedBox()
                            : StatusDisplay(status: request.status),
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
      default:
        backgroundColor = Colors.green.shade100;
        textColor = Colors.green.shade900;
        label = 'Öppen';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: textColor, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}

// ✅ HELPER: STYLING FÖR KATEGORIER (Duplicerad för att hålla Tasks självständig)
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