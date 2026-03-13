// lib/service_locator.dart

import 'package:fixli_app/data/datasources/app_database.dart';
import 'package:fixli_app/data/remote/supa_auth_service.dart';
import 'package:fixli_app/data/remote/supa_database_service.dart';
import 'package:fixli_app/data/remote/supa_storage_service.dart';
import 'package:fixli_app/data/repositories/ad_repository.dart';
import 'package:fixli_app/data/repositories/auth_repository.dart';
import 'package:fixli_app/data/repositories/job_application_repository.dart';
import 'package:fixli_app/data/repositories/news_repository.dart';
import 'package:fixli_app/data/repositories/notification_repository.dart';
import 'package:fixli_app/data/repositories/rating_repository.dart';
import 'package:fixli_app/data/repositories/request_repository.dart';
import 'package:fixli_app/services/push_notification_service.dart'; // ✅ TILLAGD IMPORT
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fixli_app/data/repositories/chat_repository.dart';
import 'package:fixli_app/data/repositories/forum_repository.dart';

final locator = GetIt.instance;

void setupLocator() {
  // === DATAKÄLLOR OCH EXTERNA TJÄNSTER ===
  locator.registerSingleton<AppDatabase>(AppDatabase());
  locator.registerSingleton<SupabaseClient>(Supabase.instance.client);
  locator.registerLazySingleton(() => SupaAuthService());
  locator.registerLazySingleton(() => SupaStorageService());
  locator.registerLazySingleton(() => SupaDatabaseService());

  // ✅ TILLAGD REGISTRERING
  locator.registerLazySingleton(() => PushNotificationService());
  locator.registerLazySingleton<ChatRepository>(() => ChatRepository(locator()));

  // === REPOSITORIES ===
  locator.registerLazySingleton(() => AuthRepository(
    locator<AppDatabase>(),
    locator<SupaAuthService>(),
    locator<SupaStorageService>(),
    locator<SupabaseClient>(),
  ));

  locator.registerLazySingleton(() => ForumRepository(
    locator<SupaDatabaseService>(),
    locator<SupaStorageService>(),
  ));

  locator.registerLazySingleton(() => RequestRepository(
    locator<AppDatabase>(),
    locator<SupaStorageService>(),
    locator<SupaDatabaseService>(),
  ));

  locator.registerLazySingleton(() => JobApplicationRepository(
    locator<AppDatabase>(),
    locator<SupaDatabaseService>(),
  ));

  locator.registerLazySingleton(() => RatingRepository(
    locator<AppDatabase>(),
    locator<SupaDatabaseService>(),
  ));

  locator.registerLazySingleton(() => AdRepository(
    locator<AppDatabase>(),
    locator<SupaDatabaseService>(),
    locator<SupaStorageService>(),
  ));

  locator.registerLazySingleton(() => NotificationRepository(
    locator<AppDatabase>(),
    locator<SupabaseClient>(),
  ));

  locator.registerLazySingleton(() => NewsRepository(
    locator<AppDatabase>(),
    locator<SupaDatabaseService>(),
    locator<SupaStorageService>(),
  ));
}
