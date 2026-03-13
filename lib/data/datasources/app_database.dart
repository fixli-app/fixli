// lib/data/datasources/app_database.dart

import 'dart:io';
import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();
  @override
  List<String> fromSql(String fromDb) {
    if (fromDb.isEmpty) return [];
    try {
      return List<String>.from(json.decode(fromDb));
    } catch (_) {
      return [];
    }
  }
  @override
  String toSql(List<String> value) => json.encode(value);
}

@DataClassName('User')
class Users extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get email => text()();
  TextColumn get hashedPassword => text()();
  TextColumn get location => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get profilePicturePath => text().nullable()();
  TextColumn get bio => text().nullable()();
  BoolColumn get isAdmin => boolean().withDefault(const Constant(false))();
  DateTimeColumn get bannedUntil => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Request')
class Requests extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get body => text().nullable()();
  TextColumn get location => text()();
  TextColumn get price => text()();
  TextColumn get uploadedBy => text().references(Users, #id)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  BoolColumn get isSponsored => boolean().withDefault(const Constant(false))();
  TextColumn get contactPreference => text().nullable()();
  TextColumn get imagePath => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('open'))();
  TextColumn get fixerId => text().nullable().references(Users, #id)();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get category => text().nullable()();
  TextColumn get type => text().withDefault(const Constant('seeking'))();
  BoolColumn get isEmergency => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Ad')
class SponsoredAds extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get city => text()();
  TextColumn get email => text().nullable()();
  TextColumn get phone => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get expiresAt => dateTime()();
  TextColumn get category => text().withDefault(const Constant('Övrigt'))();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get logoPath => text().nullable()();
  TextColumn get website => text().nullable()();
  TextColumn get ownerEmail => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get orgNumber => text().nullable()();
  TextColumn get userId => text().nullable().references(Users, #id)();
  TextColumn get approvedBy => text().nullable().references(Users, #id)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('NewsArticle')
class NewsArticles extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get authorId => text().references(Users, #id)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Rating')
class Ratings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get requestId => text().references(Requests, #id)();
  IntColumn get ratingValue => integer()();
  TextColumn get comment => text().nullable()();
  TextColumn get ratedUserId => text().references(Users, #id)();
  TextColumn get raterUserId => text().references(Users, #id)();
  DateTimeColumn get createdAt => dateTime()();

  TextColumn get imagePaths => text().map(const StringListConverter()).withDefault(const Constant('[]'))();
  TextColumn get replyText => text().nullable()();
  DateTimeColumn get replyAt => dateTime().nullable()();
}

@DataClassName('AdRating')
class AdRatings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get adId => text().references(SponsoredAds, #id)();
  IntColumn get ratingValue => integer()();
  TextColumn get comment => text().nullable()();
  TextColumn get raterUserId => text().references(Users, #id)();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get imagePaths => text().map(const StringListConverter()).withDefault(const Constant('[]'))();
  TextColumn get replyText => text().nullable()();
  DateTimeColumn get replyAt => dateTime().nullable()();
  IntColumn get ratingQuality => integer().nullable()();
  IntColumn get ratingTime => integer().nullable()();
  IntColumn get ratingCommunication => integer().nullable()();
  IntColumn get ratingTotalExp => integer().nullable()();
}

@DataClassName('JobApplication')
class JobApplications extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get requestId => text().references(Requests, #id)();
  TextColumn get applicantId => text().references(Users, #id)();
  TextColumn get message => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get videoUrl => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('Notification')
class Notifications extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get requestId => text().nullable().references(Requests, #id)();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get articleId => text().nullable().references(NewsArticles, #id)();
  // ✅ NY KOLUMN: För att länka notisen till en forumtråd
  TextColumn get threadId => text().nullable()();
}

@DataClassName('ChatRoom')
class ChatRooms extends Table {
  TextColumn get id => text()();
  TextColumn get requestId => text()();
  TextColumn get userA => text()();
  TextColumn get userB => text()();
  TextColumn get lastMessage => text().nullable()();
  DateTimeColumn get lastMessageAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ChatMessage')
class ChatMessages extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get supabaseId => text().nullable()();
  TextColumn get roomId => text().references(ChatRooms, #id)();
  TextColumn get senderId => text()();
  TextColumn get content => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get videoUrl => text().nullable()();
  TextColumn get messageType => text().withDefault(const Constant('text'))();
  BoolColumn get isContractAccepted => boolean().withDefault(const Constant(false))();
  // ✅ NY KOLUMN
  BoolColumn get isContractRejected => boolean().withDefault(const Constant(false))();

  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('Report')
class Reports extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get requestId => text().nullable()();
  TextColumn get reporterId => text()();
  TextColumn get reportedUserId => text().nullable()();
  // ✅ NYA KOLUMNER FÖR FORUM (Kirurgiskt tillagt)
  TextColumn get forumThreadId => text().nullable()();
  TextColumn get forumReplyId => text().nullable()();

  TextColumn get reason => text()();
  TextColumn get status => text().withDefault(const Constant('open'))();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(tables: [
  Users,
  Requests,
  SponsoredAds,
  Ratings,
  AdRatings,
  JobApplications,
  Notifications,
  NewsArticles,
  ChatRooms,
  ChatMessages,
  Reports,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  // ✅ BUMP TILL 34 (För threadId-kolumnen)
  @override
  int get schemaVersion => 34;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (migrator, from, to) async {
      // ✅ NY MIGRATION TILL 34: Lägg till threadId i Notifications
      if (from < 34) {
        await migrator.addColumn(notifications, notifications.threadId);
      }

      // GAMLA MIGRATIONER (Oförändrade)
      if (from < 33) {
        await migrator.addColumn(reports, reports.forumThreadId);
        await migrator.addColumn(reports, reports.forumReplyId);
      }
      if (from < 32) {
        await migrator.addColumn(chatMessages, chatMessages.isContractRejected);
      }
      if (from < 31) {
        await migrator.addColumn(jobApplications, jobApplications.videoUrl);
        await migrator.addColumn(chatMessages, chatMessages.videoUrl);
        await migrator.addColumn(chatMessages, chatMessages.messageType);
        await migrator.addColumn(chatMessages, chatMessages.isContractAccepted);
      }
      if (from < 30) {
        await migrator.addColumn(adRatings, adRatings.ratingQuality);
        await migrator.addColumn(adRatings, adRatings.ratingTime);
        await migrator.addColumn(adRatings, adRatings.ratingCommunication);
        await migrator.addColumn(adRatings, adRatings.ratingTotalExp);
      }
      if (from < 29) {
        await migrator.addColumn(ratings, ratings.imagePaths);
        await migrator.addColumn(ratings, ratings.replyText);
        await migrator.addColumn(ratings, ratings.replyAt);
        await migrator.addColumn(adRatings, adRatings.imagePaths);
        await migrator.addColumn(adRatings, adRatings.replyText);
        await migrator.addColumn(adRatings, adRatings.replyAt);
      }
      if (from < 28) {
        await migrator.createTable(reports);
        await migrator.addColumn(users, users.bannedUntil);
      }
      if (from < 27) {
        await migrator.addColumn(sponsoredAds, sponsoredAds.status);
        await migrator.addColumn(sponsoredAds, sponsoredAds.orgNumber);
        await migrator.addColumn(sponsoredAds, sponsoredAds.userId);
        await migrator.addColumn(sponsoredAds, sponsoredAds.approvedBy);
      }
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'fixli_db.sqlite'));
    return NativeDatabase(file);
  });
}