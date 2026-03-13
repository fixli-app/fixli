// lib/presentation/providers/forum_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:fixli_app/data/repositories/forum_repository.dart';
import 'package:equatable/equatable.dart';

// State för vald kategori
final forumCategoryProvider = StateProvider<String>((ref) => 'Alla');

// State för sökning
final forumSearchProvider = StateProvider<String>((ref) => '');

// Hämta trådar (Huvudlistan för kategorier och sökresultat)
final forumThreadsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final category = ref.watch(forumCategoryProvider);
  final search = ref.watch(forumSearchProvider);
  final repo = locator<ForumRepository>();

  // Om vi har ett sökord, ignorera kategorin och sök i allt
  final categoryToUse = (search.isNotEmpty) ? null : category;

  // DB sköter sorteringen (nålade först)
  return await repo.getThreads(category: categoryToUse, searchQuery: search);
});

// ✅ UPPDATERAD: Hämta de senaste aktiva trådarna MEN INTE NÅLADE
final latestActiveThreadsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final repo = locator<ForumRepository>();
  // Hämtar alla trådar men exkluderar nålade
  final allThreads = await repo.getThreads(category: 'Alla', excludePinned: true);
  return allThreads.take(5).toList(); // Returnera topp 5
});

// Hämta detaljer för en specifik tråd
final threadDetailsProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>((ref, threadId) async {
  return await locator<ForumRepository>().getThreadDetails(threadId);
});

// ✅ NY PARAMETER KLASS FÖR PAGINERING
class ThreadPageParams extends Equatable {
  final String threadId;
  final int page;
  const ThreadPageParams({required this.threadId, required this.page});

  @override
  List<Object?> get props => [threadId, page];
}

// ✅ UPPDATERAD: Hämta svar till en tråd (Sidindelad)
final threadRepliesPagedProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, ThreadPageParams>((ref, params) async {
  // Max 20 inlägg per sida
  return await locator<ForumRepository>().getThreadReplies(params.threadId, page: params.page, pageSize: 20);
});

// ✅ NY: Hämta totalt antal svar (för att räkna ut sidor)
final threadReplyCountProvider = FutureProvider.autoDispose.family<int, String>((ref, threadId) async {
  return await locator<ForumRepository>().getThreadReplyCount(threadId);
});