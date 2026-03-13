// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _hashedPasswordMeta =
      const VerificationMeta('hashedPassword');
  @override
  late final GeneratedColumn<String> hashedPassword = GeneratedColumn<String>(
      'hashed_password', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _locationMeta =
      const VerificationMeta('location');
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
      'location', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _profilePicturePathMeta =
      const VerificationMeta('profilePicturePath');
  @override
  late final GeneratedColumn<String> profilePicturePath =
      GeneratedColumn<String>('profile_picture_path', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  @override
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
      'bio', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isAdminMeta =
      const VerificationMeta('isAdmin');
  @override
  late final GeneratedColumn<bool> isAdmin = GeneratedColumn<bool>(
      'is_admin', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_admin" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _bannedUntilMeta =
      const VerificationMeta('bannedUntil');
  @override
  late final GeneratedColumn<DateTime> bannedUntil = GeneratedColumn<DateTime>(
      'banned_until', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        email,
        hashedPassword,
        location,
        phone,
        profilePicturePath,
        bio,
        isAdmin,
        bannedUntil,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(Insertable<User> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('hashed_password')) {
      context.handle(
          _hashedPasswordMeta,
          hashedPassword.isAcceptableOrUnknown(
              data['hashed_password']!, _hashedPasswordMeta));
    } else if (isInserting) {
      context.missing(_hashedPasswordMeta);
    }
    if (data.containsKey('location')) {
      context.handle(_locationMeta,
          location.isAcceptableOrUnknown(data['location']!, _locationMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('profile_picture_path')) {
      context.handle(
          _profilePicturePathMeta,
          profilePicturePath.isAcceptableOrUnknown(
              data['profile_picture_path']!, _profilePicturePathMeta));
    }
    if (data.containsKey('bio')) {
      context.handle(
          _bioMeta, bio.isAcceptableOrUnknown(data['bio']!, _bioMeta));
    }
    if (data.containsKey('is_admin')) {
      context.handle(_isAdminMeta,
          isAdmin.isAcceptableOrUnknown(data['is_admin']!, _isAdminMeta));
    }
    if (data.containsKey('banned_until')) {
      context.handle(
          _bannedUntilMeta,
          bannedUntil.isAcceptableOrUnknown(
              data['banned_until']!, _bannedUntilMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email'])!,
      hashedPassword: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}hashed_password'])!,
      location: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}location']),
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      profilePicturePath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}profile_picture_path']),
      bio: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bio']),
      isAdmin: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_admin'])!,
      bannedUntil: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}banned_until']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at']),
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final String id;
  final String name;
  final String email;
  final String hashedPassword;
  final String? location;
  final String? phone;
  final String? profilePicturePath;
  final String? bio;
  final bool isAdmin;
  final DateTime? bannedUntil;
  final DateTime? createdAt;
  const User(
      {required this.id,
      required this.name,
      required this.email,
      required this.hashedPassword,
      this.location,
      this.phone,
      this.profilePicturePath,
      this.bio,
      required this.isAdmin,
      this.bannedUntil,
      this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['email'] = Variable<String>(email);
    map['hashed_password'] = Variable<String>(hashedPassword);
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || profilePicturePath != null) {
      map['profile_picture_path'] = Variable<String>(profilePicturePath);
    }
    if (!nullToAbsent || bio != null) {
      map['bio'] = Variable<String>(bio);
    }
    map['is_admin'] = Variable<bool>(isAdmin);
    if (!nullToAbsent || bannedUntil != null) {
      map['banned_until'] = Variable<DateTime>(bannedUntil);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      name: Value(name),
      email: Value(email),
      hashedPassword: Value(hashedPassword),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      profilePicturePath: profilePicturePath == null && nullToAbsent
          ? const Value.absent()
          : Value(profilePicturePath),
      bio: bio == null && nullToAbsent ? const Value.absent() : Value(bio),
      isAdmin: Value(isAdmin),
      bannedUntil: bannedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(bannedUntil),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
    );
  }

  factory User.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      email: serializer.fromJson<String>(json['email']),
      hashedPassword: serializer.fromJson<String>(json['hashedPassword']),
      location: serializer.fromJson<String?>(json['location']),
      phone: serializer.fromJson<String?>(json['phone']),
      profilePicturePath:
          serializer.fromJson<String?>(json['profilePicturePath']),
      bio: serializer.fromJson<String?>(json['bio']),
      isAdmin: serializer.fromJson<bool>(json['isAdmin']),
      bannedUntil: serializer.fromJson<DateTime?>(json['bannedUntil']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'email': serializer.toJson<String>(email),
      'hashedPassword': serializer.toJson<String>(hashedPassword),
      'location': serializer.toJson<String?>(location),
      'phone': serializer.toJson<String?>(phone),
      'profilePicturePath': serializer.toJson<String?>(profilePicturePath),
      'bio': serializer.toJson<String?>(bio),
      'isAdmin': serializer.toJson<bool>(isAdmin),
      'bannedUntil': serializer.toJson<DateTime?>(bannedUntil),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
    };
  }

  User copyWith(
          {String? id,
          String? name,
          String? email,
          String? hashedPassword,
          Value<String?> location = const Value.absent(),
          Value<String?> phone = const Value.absent(),
          Value<String?> profilePicturePath = const Value.absent(),
          Value<String?> bio = const Value.absent(),
          bool? isAdmin,
          Value<DateTime?> bannedUntil = const Value.absent(),
          Value<DateTime?> createdAt = const Value.absent()}) =>
      User(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        hashedPassword: hashedPassword ?? this.hashedPassword,
        location: location.present ? location.value : this.location,
        phone: phone.present ? phone.value : this.phone,
        profilePicturePath: profilePicturePath.present
            ? profilePicturePath.value
            : this.profilePicturePath,
        bio: bio.present ? bio.value : this.bio,
        isAdmin: isAdmin ?? this.isAdmin,
        bannedUntil: bannedUntil.present ? bannedUntil.value : this.bannedUntil,
        createdAt: createdAt.present ? createdAt.value : this.createdAt,
      );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      email: data.email.present ? data.email.value : this.email,
      hashedPassword: data.hashedPassword.present
          ? data.hashedPassword.value
          : this.hashedPassword,
      location: data.location.present ? data.location.value : this.location,
      phone: data.phone.present ? data.phone.value : this.phone,
      profilePicturePath: data.profilePicturePath.present
          ? data.profilePicturePath.value
          : this.profilePicturePath,
      bio: data.bio.present ? data.bio.value : this.bio,
      isAdmin: data.isAdmin.present ? data.isAdmin.value : this.isAdmin,
      bannedUntil:
          data.bannedUntil.present ? data.bannedUntil.value : this.bannedUntil,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('hashedPassword: $hashedPassword, ')
          ..write('location: $location, ')
          ..write('phone: $phone, ')
          ..write('profilePicturePath: $profilePicturePath, ')
          ..write('bio: $bio, ')
          ..write('isAdmin: $isAdmin, ')
          ..write('bannedUntil: $bannedUntil, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, email, hashedPassword, location,
      phone, profilePicturePath, bio, isAdmin, bannedUntil, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.name == this.name &&
          other.email == this.email &&
          other.hashedPassword == this.hashedPassword &&
          other.location == this.location &&
          other.phone == this.phone &&
          other.profilePicturePath == this.profilePicturePath &&
          other.bio == this.bio &&
          other.isAdmin == this.isAdmin &&
          other.bannedUntil == this.bannedUntil &&
          other.createdAt == this.createdAt);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> email;
  final Value<String> hashedPassword;
  final Value<String?> location;
  final Value<String?> phone;
  final Value<String?> profilePicturePath;
  final Value<String?> bio;
  final Value<bool> isAdmin;
  final Value<DateTime?> bannedUntil;
  final Value<DateTime?> createdAt;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.hashedPassword = const Value.absent(),
    this.location = const Value.absent(),
    this.phone = const Value.absent(),
    this.profilePicturePath = const Value.absent(),
    this.bio = const Value.absent(),
    this.isAdmin = const Value.absent(),
    this.bannedUntil = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    required String name,
    required String email,
    required String hashedPassword,
    this.location = const Value.absent(),
    this.phone = const Value.absent(),
    this.profilePicturePath = const Value.absent(),
    this.bio = const Value.absent(),
    this.isAdmin = const Value.absent(),
    this.bannedUntil = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        email = Value(email),
        hashedPassword = Value(hashedPassword);
  static Insertable<User> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? email,
    Expression<String>? hashedPassword,
    Expression<String>? location,
    Expression<String>? phone,
    Expression<String>? profilePicturePath,
    Expression<String>? bio,
    Expression<bool>? isAdmin,
    Expression<DateTime>? bannedUntil,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (hashedPassword != null) 'hashed_password': hashedPassword,
      if (location != null) 'location': location,
      if (phone != null) 'phone': phone,
      if (profilePicturePath != null)
        'profile_picture_path': profilePicturePath,
      if (bio != null) 'bio': bio,
      if (isAdmin != null) 'is_admin': isAdmin,
      if (bannedUntil != null) 'banned_until': bannedUntil,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? email,
      Value<String>? hashedPassword,
      Value<String?>? location,
      Value<String?>? phone,
      Value<String?>? profilePicturePath,
      Value<String?>? bio,
      Value<bool>? isAdmin,
      Value<DateTime?>? bannedUntil,
      Value<DateTime?>? createdAt,
      Value<int>? rowid}) {
    return UsersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      hashedPassword: hashedPassword ?? this.hashedPassword,
      location: location ?? this.location,
      phone: phone ?? this.phone,
      profilePicturePath: profilePicturePath ?? this.profilePicturePath,
      bio: bio ?? this.bio,
      isAdmin: isAdmin ?? this.isAdmin,
      bannedUntil: bannedUntil ?? this.bannedUntil,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (hashedPassword.present) {
      map['hashed_password'] = Variable<String>(hashedPassword.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (profilePicturePath.present) {
      map['profile_picture_path'] = Variable<String>(profilePicturePath.value);
    }
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    if (isAdmin.present) {
      map['is_admin'] = Variable<bool>(isAdmin.value);
    }
    if (bannedUntil.present) {
      map['banned_until'] = Variable<DateTime>(bannedUntil.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('hashedPassword: $hashedPassword, ')
          ..write('location: $location, ')
          ..write('phone: $phone, ')
          ..write('profilePicturePath: $profilePicturePath, ')
          ..write('bio: $bio, ')
          ..write('isAdmin: $isAdmin, ')
          ..write('bannedUntil: $bannedUntil, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RequestsTable extends Requests with TableInfo<$RequestsTable, Request> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _locationMeta =
      const VerificationMeta('location');
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
      'location', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<String> price = GeneratedColumn<String>(
      'price', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _uploadedByMeta =
      const VerificationMeta('uploadedBy');
  @override
  late final GeneratedColumn<String> uploadedBy = GeneratedColumn<String>(
      'uploaded_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _expiresAtMeta =
      const VerificationMeta('expiresAt');
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
      'expires_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _isSponsoredMeta =
      const VerificationMeta('isSponsored');
  @override
  late final GeneratedColumn<bool> isSponsored = GeneratedColumn<bool>(
      'is_sponsored', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_sponsored" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _contactPreferenceMeta =
      const VerificationMeta('contactPreference');
  @override
  late final GeneratedColumn<String> contactPreference =
      GeneratedColumn<String>('contact_preference', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _imagePathMeta =
      const VerificationMeta('imagePath');
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
      'image_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('open'));
  static const VerificationMeta _fixerIdMeta =
      const VerificationMeta('fixerId');
  @override
  late final GeneratedColumn<String> fixerId = GeneratedColumn<String>(
      'fixer_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _latitudeMeta =
      const VerificationMeta('latitude');
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
      'latitude', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _longitudeMeta =
      const VerificationMeta('longitude');
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
      'longitude', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('seeking'));
  static const VerificationMeta _isEmergencyMeta =
      const VerificationMeta('isEmergency');
  @override
  late final GeneratedColumn<bool> isEmergency = GeneratedColumn<bool>(
      'is_emergency', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_emergency" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        body,
        location,
        price,
        uploadedBy,
        createdAt,
        expiresAt,
        isSponsored,
        contactPreference,
        imagePath,
        status,
        fixerId,
        latitude,
        longitude,
        category,
        type,
        isEmergency
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'requests';
  @override
  VerificationContext validateIntegrity(Insertable<Request> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    }
    if (data.containsKey('location')) {
      context.handle(_locationMeta,
          location.isAcceptableOrUnknown(data['location']!, _locationMeta));
    } else if (isInserting) {
      context.missing(_locationMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
          _priceMeta, price.isAcceptableOrUnknown(data['price']!, _priceMeta));
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('uploaded_by')) {
      context.handle(
          _uploadedByMeta,
          uploadedBy.isAcceptableOrUnknown(
              data['uploaded_by']!, _uploadedByMeta));
    } else if (isInserting) {
      context.missing(_uploadedByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(_expiresAtMeta,
          expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta));
    }
    if (data.containsKey('is_sponsored')) {
      context.handle(
          _isSponsoredMeta,
          isSponsored.isAcceptableOrUnknown(
              data['is_sponsored']!, _isSponsoredMeta));
    }
    if (data.containsKey('contact_preference')) {
      context.handle(
          _contactPreferenceMeta,
          contactPreference.isAcceptableOrUnknown(
              data['contact_preference']!, _contactPreferenceMeta));
    }
    if (data.containsKey('image_path')) {
      context.handle(_imagePathMeta,
          imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('fixer_id')) {
      context.handle(_fixerIdMeta,
          fixerId.isAcceptableOrUnknown(data['fixer_id']!, _fixerIdMeta));
    }
    if (data.containsKey('latitude')) {
      context.handle(_latitudeMeta,
          latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta));
    }
    if (data.containsKey('longitude')) {
      context.handle(_longitudeMeta,
          longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta));
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    }
    if (data.containsKey('is_emergency')) {
      context.handle(
          _isEmergencyMeta,
          isEmergency.isAcceptableOrUnknown(
              data['is_emergency']!, _isEmergencyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Request map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Request(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body']),
      location: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}location'])!,
      price: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}price'])!,
      uploadedBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}uploaded_by'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      expiresAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}expires_at']),
      isSponsored: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_sponsored'])!,
      contactPreference: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}contact_preference']),
      imagePath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_path']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      fixerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fixer_id']),
      latitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}latitude']),
      longitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}longitude']),
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category']),
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      isEmergency: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_emergency'])!,
    );
  }

  @override
  $RequestsTable createAlias(String alias) {
    return $RequestsTable(attachedDatabase, alias);
  }
}

class Request extends DataClass implements Insertable<Request> {
  final String id;
  final String title;
  final String? body;
  final String location;
  final String price;
  final String uploadedBy;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final bool isSponsored;
  final String? contactPreference;
  final String? imagePath;
  final String status;
  final String? fixerId;
  final double? latitude;
  final double? longitude;
  final String? category;
  final String type;
  final bool isEmergency;
  const Request(
      {required this.id,
      required this.title,
      this.body,
      required this.location,
      required this.price,
      required this.uploadedBy,
      required this.createdAt,
      this.expiresAt,
      required this.isSponsored,
      this.contactPreference,
      this.imagePath,
      required this.status,
      this.fixerId,
      this.latitude,
      this.longitude,
      this.category,
      required this.type,
      required this.isEmergency});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || body != null) {
      map['body'] = Variable<String>(body);
    }
    map['location'] = Variable<String>(location);
    map['price'] = Variable<String>(price);
    map['uploaded_by'] = Variable<String>(uploadedBy);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    map['is_sponsored'] = Variable<bool>(isSponsored);
    if (!nullToAbsent || contactPreference != null) {
      map['contact_preference'] = Variable<String>(contactPreference);
    }
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || fixerId != null) {
      map['fixer_id'] = Variable<String>(fixerId);
    }
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['type'] = Variable<String>(type);
    map['is_emergency'] = Variable<bool>(isEmergency);
    return map;
  }

  RequestsCompanion toCompanion(bool nullToAbsent) {
    return RequestsCompanion(
      id: Value(id),
      title: Value(title),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      location: Value(location),
      price: Value(price),
      uploadedBy: Value(uploadedBy),
      createdAt: Value(createdAt),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      isSponsored: Value(isSponsored),
      contactPreference: contactPreference == null && nullToAbsent
          ? const Value.absent()
          : Value(contactPreference),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      status: Value(status),
      fixerId: fixerId == null && nullToAbsent
          ? const Value.absent()
          : Value(fixerId),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      type: Value(type),
      isEmergency: Value(isEmergency),
    );
  }

  factory Request.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Request(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String?>(json['body']),
      location: serializer.fromJson<String>(json['location']),
      price: serializer.fromJson<String>(json['price']),
      uploadedBy: serializer.fromJson<String>(json['uploadedBy']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      isSponsored: serializer.fromJson<bool>(json['isSponsored']),
      contactPreference:
          serializer.fromJson<String?>(json['contactPreference']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      status: serializer.fromJson<String>(json['status']),
      fixerId: serializer.fromJson<String?>(json['fixerId']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      category: serializer.fromJson<String?>(json['category']),
      type: serializer.fromJson<String>(json['type']),
      isEmergency: serializer.fromJson<bool>(json['isEmergency']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String?>(body),
      'location': serializer.toJson<String>(location),
      'price': serializer.toJson<String>(price),
      'uploadedBy': serializer.toJson<String>(uploadedBy),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'isSponsored': serializer.toJson<bool>(isSponsored),
      'contactPreference': serializer.toJson<String?>(contactPreference),
      'imagePath': serializer.toJson<String?>(imagePath),
      'status': serializer.toJson<String>(status),
      'fixerId': serializer.toJson<String?>(fixerId),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'category': serializer.toJson<String?>(category),
      'type': serializer.toJson<String>(type),
      'isEmergency': serializer.toJson<bool>(isEmergency),
    };
  }

  Request copyWith(
          {String? id,
          String? title,
          Value<String?> body = const Value.absent(),
          String? location,
          String? price,
          String? uploadedBy,
          DateTime? createdAt,
          Value<DateTime?> expiresAt = const Value.absent(),
          bool? isSponsored,
          Value<String?> contactPreference = const Value.absent(),
          Value<String?> imagePath = const Value.absent(),
          String? status,
          Value<String?> fixerId = const Value.absent(),
          Value<double?> latitude = const Value.absent(),
          Value<double?> longitude = const Value.absent(),
          Value<String?> category = const Value.absent(),
          String? type,
          bool? isEmergency}) =>
      Request(
        id: id ?? this.id,
        title: title ?? this.title,
        body: body.present ? body.value : this.body,
        location: location ?? this.location,
        price: price ?? this.price,
        uploadedBy: uploadedBy ?? this.uploadedBy,
        createdAt: createdAt ?? this.createdAt,
        expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
        isSponsored: isSponsored ?? this.isSponsored,
        contactPreference: contactPreference.present
            ? contactPreference.value
            : this.contactPreference,
        imagePath: imagePath.present ? imagePath.value : this.imagePath,
        status: status ?? this.status,
        fixerId: fixerId.present ? fixerId.value : this.fixerId,
        latitude: latitude.present ? latitude.value : this.latitude,
        longitude: longitude.present ? longitude.value : this.longitude,
        category: category.present ? category.value : this.category,
        type: type ?? this.type,
        isEmergency: isEmergency ?? this.isEmergency,
      );
  Request copyWithCompanion(RequestsCompanion data) {
    return Request(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      location: data.location.present ? data.location.value : this.location,
      price: data.price.present ? data.price.value : this.price,
      uploadedBy:
          data.uploadedBy.present ? data.uploadedBy.value : this.uploadedBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      isSponsored:
          data.isSponsored.present ? data.isSponsored.value : this.isSponsored,
      contactPreference: data.contactPreference.present
          ? data.contactPreference.value
          : this.contactPreference,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      status: data.status.present ? data.status.value : this.status,
      fixerId: data.fixerId.present ? data.fixerId.value : this.fixerId,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      category: data.category.present ? data.category.value : this.category,
      type: data.type.present ? data.type.value : this.type,
      isEmergency:
          data.isEmergency.present ? data.isEmergency.value : this.isEmergency,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Request(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('location: $location, ')
          ..write('price: $price, ')
          ..write('uploadedBy: $uploadedBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('isSponsored: $isSponsored, ')
          ..write('contactPreference: $contactPreference, ')
          ..write('imagePath: $imagePath, ')
          ..write('status: $status, ')
          ..write('fixerId: $fixerId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('category: $category, ')
          ..write('type: $type, ')
          ..write('isEmergency: $isEmergency')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      title,
      body,
      location,
      price,
      uploadedBy,
      createdAt,
      expiresAt,
      isSponsored,
      contactPreference,
      imagePath,
      status,
      fixerId,
      latitude,
      longitude,
      category,
      type,
      isEmergency);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Request &&
          other.id == this.id &&
          other.title == this.title &&
          other.body == this.body &&
          other.location == this.location &&
          other.price == this.price &&
          other.uploadedBy == this.uploadedBy &&
          other.createdAt == this.createdAt &&
          other.expiresAt == this.expiresAt &&
          other.isSponsored == this.isSponsored &&
          other.contactPreference == this.contactPreference &&
          other.imagePath == this.imagePath &&
          other.status == this.status &&
          other.fixerId == this.fixerId &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.category == this.category &&
          other.type == this.type &&
          other.isEmergency == this.isEmergency);
}

class RequestsCompanion extends UpdateCompanion<Request> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> body;
  final Value<String> location;
  final Value<String> price;
  final Value<String> uploadedBy;
  final Value<DateTime> createdAt;
  final Value<DateTime?> expiresAt;
  final Value<bool> isSponsored;
  final Value<String?> contactPreference;
  final Value<String?> imagePath;
  final Value<String> status;
  final Value<String?> fixerId;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<String?> category;
  final Value<String> type;
  final Value<bool> isEmergency;
  final Value<int> rowid;
  const RequestsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.location = const Value.absent(),
    this.price = const Value.absent(),
    this.uploadedBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.isSponsored = const Value.absent(),
    this.contactPreference = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.status = const Value.absent(),
    this.fixerId = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.category = const Value.absent(),
    this.type = const Value.absent(),
    this.isEmergency = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RequestsCompanion.insert({
    required String id,
    required String title,
    this.body = const Value.absent(),
    required String location,
    required String price,
    required String uploadedBy,
    required DateTime createdAt,
    this.expiresAt = const Value.absent(),
    this.isSponsored = const Value.absent(),
    this.contactPreference = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.status = const Value.absent(),
    this.fixerId = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.category = const Value.absent(),
    this.type = const Value.absent(),
    this.isEmergency = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        location = Value(location),
        price = Value(price),
        uploadedBy = Value(uploadedBy),
        createdAt = Value(createdAt);
  static Insertable<Request> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? location,
    Expression<String>? price,
    Expression<String>? uploadedBy,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? expiresAt,
    Expression<bool>? isSponsored,
    Expression<String>? contactPreference,
    Expression<String>? imagePath,
    Expression<String>? status,
    Expression<String>? fixerId,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? category,
    Expression<String>? type,
    Expression<bool>? isEmergency,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (location != null) 'location': location,
      if (price != null) 'price': price,
      if (uploadedBy != null) 'uploaded_by': uploadedBy,
      if (createdAt != null) 'created_at': createdAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (isSponsored != null) 'is_sponsored': isSponsored,
      if (contactPreference != null) 'contact_preference': contactPreference,
      if (imagePath != null) 'image_path': imagePath,
      if (status != null) 'status': status,
      if (fixerId != null) 'fixer_id': fixerId,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (category != null) 'category': category,
      if (type != null) 'type': type,
      if (isEmergency != null) 'is_emergency': isEmergency,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RequestsCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String?>? body,
      Value<String>? location,
      Value<String>? price,
      Value<String>? uploadedBy,
      Value<DateTime>? createdAt,
      Value<DateTime?>? expiresAt,
      Value<bool>? isSponsored,
      Value<String?>? contactPreference,
      Value<String?>? imagePath,
      Value<String>? status,
      Value<String?>? fixerId,
      Value<double?>? latitude,
      Value<double?>? longitude,
      Value<String?>? category,
      Value<String>? type,
      Value<bool>? isEmergency,
      Value<int>? rowid}) {
    return RequestsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      location: location ?? this.location,
      price: price ?? this.price,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isSponsored: isSponsored ?? this.isSponsored,
      contactPreference: contactPreference ?? this.contactPreference,
      imagePath: imagePath ?? this.imagePath,
      status: status ?? this.status,
      fixerId: fixerId ?? this.fixerId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      category: category ?? this.category,
      type: type ?? this.type,
      isEmergency: isEmergency ?? this.isEmergency,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (price.present) {
      map['price'] = Variable<String>(price.value);
    }
    if (uploadedBy.present) {
      map['uploaded_by'] = Variable<String>(uploadedBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (isSponsored.present) {
      map['is_sponsored'] = Variable<bool>(isSponsored.value);
    }
    if (contactPreference.present) {
      map['contact_preference'] = Variable<String>(contactPreference.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (fixerId.present) {
      map['fixer_id'] = Variable<String>(fixerId.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (isEmergency.present) {
      map['is_emergency'] = Variable<bool>(isEmergency.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RequestsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('location: $location, ')
          ..write('price: $price, ')
          ..write('uploadedBy: $uploadedBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('isSponsored: $isSponsored, ')
          ..write('contactPreference: $contactPreference, ')
          ..write('imagePath: $imagePath, ')
          ..write('status: $status, ')
          ..write('fixerId: $fixerId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('category: $category, ')
          ..write('type: $type, ')
          ..write('isEmergency: $isEmergency, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SponsoredAdsTable extends SponsoredAds
    with TableInfo<$SponsoredAdsTable, Ad> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SponsoredAdsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
      'city', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _expiresAtMeta =
      const VerificationMeta('expiresAt');
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
      'expires_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Övrigt'));
  static const VerificationMeta _latitudeMeta =
      const VerificationMeta('latitude');
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
      'latitude', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _longitudeMeta =
      const VerificationMeta('longitude');
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
      'longitude', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _logoPathMeta =
      const VerificationMeta('logoPath');
  @override
  late final GeneratedColumn<String> logoPath = GeneratedColumn<String>(
      'logo_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _websiteMeta =
      const VerificationMeta('website');
  @override
  late final GeneratedColumn<String> website = GeneratedColumn<String>(
      'website', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _ownerEmailMeta =
      const VerificationMeta('ownerEmail');
  @override
  late final GeneratedColumn<String> ownerEmail = GeneratedColumn<String>(
      'owner_email', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _orgNumberMeta =
      const VerificationMeta('orgNumber');
  @override
  late final GeneratedColumn<String> orgNumber = GeneratedColumn<String>(
      'org_number', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _approvedByMeta =
      const VerificationMeta('approvedBy');
  @override
  late final GeneratedColumn<String> approvedBy = GeneratedColumn<String>(
      'approved_by', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        body,
        city,
        email,
        phone,
        createdAt,
        expiresAt,
        category,
        latitude,
        longitude,
        logoPath,
        website,
        ownerEmail,
        status,
        orgNumber,
        userId,
        approvedBy
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sponsored_ads';
  @override
  VerificationContext validateIntegrity(Insertable<Ad> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('city')) {
      context.handle(
          _cityMeta, city.isAcceptableOrUnknown(data['city']!, _cityMeta));
    } else if (isInserting) {
      context.missing(_cityMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(_expiresAtMeta,
          expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta));
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    }
    if (data.containsKey('latitude')) {
      context.handle(_latitudeMeta,
          latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta));
    }
    if (data.containsKey('longitude')) {
      context.handle(_longitudeMeta,
          longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta));
    }
    if (data.containsKey('logo_path')) {
      context.handle(_logoPathMeta,
          logoPath.isAcceptableOrUnknown(data['logo_path']!, _logoPathMeta));
    }
    if (data.containsKey('website')) {
      context.handle(_websiteMeta,
          website.isAcceptableOrUnknown(data['website']!, _websiteMeta));
    }
    if (data.containsKey('owner_email')) {
      context.handle(
          _ownerEmailMeta,
          ownerEmail.isAcceptableOrUnknown(
              data['owner_email']!, _ownerEmailMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('org_number')) {
      context.handle(_orgNumberMeta,
          orgNumber.isAcceptableOrUnknown(data['org_number']!, _orgNumberMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    }
    if (data.containsKey('approved_by')) {
      context.handle(
          _approvedByMeta,
          approvedBy.isAcceptableOrUnknown(
              data['approved_by']!, _approvedByMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Ad map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ad(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      city: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}city'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email']),
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      expiresAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}expires_at'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      latitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}latitude']),
      longitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}longitude']),
      logoPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}logo_path']),
      website: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}website']),
      ownerEmail: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_email']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      orgNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}org_number']),
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id']),
      approvedBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}approved_by']),
    );
  }

  @override
  $SponsoredAdsTable createAlias(String alias) {
    return $SponsoredAdsTable(attachedDatabase, alias);
  }
}

class Ad extends DataClass implements Insertable<Ad> {
  final String id;
  final String title;
  final String body;
  final String city;
  final String? email;
  final String? phone;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String category;
  final double? latitude;
  final double? longitude;
  final String? logoPath;
  final String? website;
  final String? ownerEmail;
  final String status;
  final String? orgNumber;
  final String? userId;
  final String? approvedBy;
  const Ad(
      {required this.id,
      required this.title,
      required this.body,
      required this.city,
      this.email,
      this.phone,
      required this.createdAt,
      required this.expiresAt,
      required this.category,
      this.latitude,
      this.longitude,
      this.logoPath,
      this.website,
      this.ownerEmail,
      required this.status,
      this.orgNumber,
      this.userId,
      this.approvedBy});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['city'] = Variable<String>(city);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['expires_at'] = Variable<DateTime>(expiresAt);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || logoPath != null) {
      map['logo_path'] = Variable<String>(logoPath);
    }
    if (!nullToAbsent || website != null) {
      map['website'] = Variable<String>(website);
    }
    if (!nullToAbsent || ownerEmail != null) {
      map['owner_email'] = Variable<String>(ownerEmail);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || orgNumber != null) {
      map['org_number'] = Variable<String>(orgNumber);
    }
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    if (!nullToAbsent || approvedBy != null) {
      map['approved_by'] = Variable<String>(approvedBy);
    }
    return map;
  }

  SponsoredAdsCompanion toCompanion(bool nullToAbsent) {
    return SponsoredAdsCompanion(
      id: Value(id),
      title: Value(title),
      body: Value(body),
      city: Value(city),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      createdAt: Value(createdAt),
      expiresAt: Value(expiresAt),
      category: Value(category),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      logoPath: logoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(logoPath),
      website: website == null && nullToAbsent
          ? const Value.absent()
          : Value(website),
      ownerEmail: ownerEmail == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerEmail),
      status: Value(status),
      orgNumber: orgNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(orgNumber),
      userId:
          userId == null && nullToAbsent ? const Value.absent() : Value(userId),
      approvedBy: approvedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(approvedBy),
    );
  }

  factory Ad.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ad(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      city: serializer.fromJson<String>(json['city']),
      email: serializer.fromJson<String?>(json['email']),
      phone: serializer.fromJson<String?>(json['phone']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      expiresAt: serializer.fromJson<DateTime>(json['expiresAt']),
      category: serializer.fromJson<String>(json['category']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      logoPath: serializer.fromJson<String?>(json['logoPath']),
      website: serializer.fromJson<String?>(json['website']),
      ownerEmail: serializer.fromJson<String?>(json['ownerEmail']),
      status: serializer.fromJson<String>(json['status']),
      orgNumber: serializer.fromJson<String?>(json['orgNumber']),
      userId: serializer.fromJson<String?>(json['userId']),
      approvedBy: serializer.fromJson<String?>(json['approvedBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'city': serializer.toJson<String>(city),
      'email': serializer.toJson<String?>(email),
      'phone': serializer.toJson<String?>(phone),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'expiresAt': serializer.toJson<DateTime>(expiresAt),
      'category': serializer.toJson<String>(category),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'logoPath': serializer.toJson<String?>(logoPath),
      'website': serializer.toJson<String?>(website),
      'ownerEmail': serializer.toJson<String?>(ownerEmail),
      'status': serializer.toJson<String>(status),
      'orgNumber': serializer.toJson<String?>(orgNumber),
      'userId': serializer.toJson<String?>(userId),
      'approvedBy': serializer.toJson<String?>(approvedBy),
    };
  }

  Ad copyWith(
          {String? id,
          String? title,
          String? body,
          String? city,
          Value<String?> email = const Value.absent(),
          Value<String?> phone = const Value.absent(),
          DateTime? createdAt,
          DateTime? expiresAt,
          String? category,
          Value<double?> latitude = const Value.absent(),
          Value<double?> longitude = const Value.absent(),
          Value<String?> logoPath = const Value.absent(),
          Value<String?> website = const Value.absent(),
          Value<String?> ownerEmail = const Value.absent(),
          String? status,
          Value<String?> orgNumber = const Value.absent(),
          Value<String?> userId = const Value.absent(),
          Value<String?> approvedBy = const Value.absent()}) =>
      Ad(
        id: id ?? this.id,
        title: title ?? this.title,
        body: body ?? this.body,
        city: city ?? this.city,
        email: email.present ? email.value : this.email,
        phone: phone.present ? phone.value : this.phone,
        createdAt: createdAt ?? this.createdAt,
        expiresAt: expiresAt ?? this.expiresAt,
        category: category ?? this.category,
        latitude: latitude.present ? latitude.value : this.latitude,
        longitude: longitude.present ? longitude.value : this.longitude,
        logoPath: logoPath.present ? logoPath.value : this.logoPath,
        website: website.present ? website.value : this.website,
        ownerEmail: ownerEmail.present ? ownerEmail.value : this.ownerEmail,
        status: status ?? this.status,
        orgNumber: orgNumber.present ? orgNumber.value : this.orgNumber,
        userId: userId.present ? userId.value : this.userId,
        approvedBy: approvedBy.present ? approvedBy.value : this.approvedBy,
      );
  Ad copyWithCompanion(SponsoredAdsCompanion data) {
    return Ad(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      city: data.city.present ? data.city.value : this.city,
      email: data.email.present ? data.email.value : this.email,
      phone: data.phone.present ? data.phone.value : this.phone,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      category: data.category.present ? data.category.value : this.category,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      logoPath: data.logoPath.present ? data.logoPath.value : this.logoPath,
      website: data.website.present ? data.website.value : this.website,
      ownerEmail:
          data.ownerEmail.present ? data.ownerEmail.value : this.ownerEmail,
      status: data.status.present ? data.status.value : this.status,
      orgNumber: data.orgNumber.present ? data.orgNumber.value : this.orgNumber,
      userId: data.userId.present ? data.userId.value : this.userId,
      approvedBy:
          data.approvedBy.present ? data.approvedBy.value : this.approvedBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ad(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('city: $city, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('category: $category, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('logoPath: $logoPath, ')
          ..write('website: $website, ')
          ..write('ownerEmail: $ownerEmail, ')
          ..write('status: $status, ')
          ..write('orgNumber: $orgNumber, ')
          ..write('userId: $userId, ')
          ..write('approvedBy: $approvedBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      title,
      body,
      city,
      email,
      phone,
      createdAt,
      expiresAt,
      category,
      latitude,
      longitude,
      logoPath,
      website,
      ownerEmail,
      status,
      orgNumber,
      userId,
      approvedBy);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ad &&
          other.id == this.id &&
          other.title == this.title &&
          other.body == this.body &&
          other.city == this.city &&
          other.email == this.email &&
          other.phone == this.phone &&
          other.createdAt == this.createdAt &&
          other.expiresAt == this.expiresAt &&
          other.category == this.category &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.logoPath == this.logoPath &&
          other.website == this.website &&
          other.ownerEmail == this.ownerEmail &&
          other.status == this.status &&
          other.orgNumber == this.orgNumber &&
          other.userId == this.userId &&
          other.approvedBy == this.approvedBy);
}

class SponsoredAdsCompanion extends UpdateCompanion<Ad> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> body;
  final Value<String> city;
  final Value<String?> email;
  final Value<String?> phone;
  final Value<DateTime> createdAt;
  final Value<DateTime> expiresAt;
  final Value<String> category;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<String?> logoPath;
  final Value<String?> website;
  final Value<String?> ownerEmail;
  final Value<String> status;
  final Value<String?> orgNumber;
  final Value<String?> userId;
  final Value<String?> approvedBy;
  final Value<int> rowid;
  const SponsoredAdsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.city = const Value.absent(),
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.category = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.logoPath = const Value.absent(),
    this.website = const Value.absent(),
    this.ownerEmail = const Value.absent(),
    this.status = const Value.absent(),
    this.orgNumber = const Value.absent(),
    this.userId = const Value.absent(),
    this.approvedBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SponsoredAdsCompanion.insert({
    required String id,
    required String title,
    required String body,
    required String city,
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    required DateTime createdAt,
    required DateTime expiresAt,
    this.category = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.logoPath = const Value.absent(),
    this.website = const Value.absent(),
    this.ownerEmail = const Value.absent(),
    this.status = const Value.absent(),
    this.orgNumber = const Value.absent(),
    this.userId = const Value.absent(),
    this.approvedBy = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        body = Value(body),
        city = Value(city),
        createdAt = Value(createdAt),
        expiresAt = Value(expiresAt);
  static Insertable<Ad> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? city,
    Expression<String>? email,
    Expression<String>? phone,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? expiresAt,
    Expression<String>? category,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? logoPath,
    Expression<String>? website,
    Expression<String>? ownerEmail,
    Expression<String>? status,
    Expression<String>? orgNumber,
    Expression<String>? userId,
    Expression<String>? approvedBy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (city != null) 'city': city,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (createdAt != null) 'created_at': createdAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (category != null) 'category': category,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (logoPath != null) 'logo_path': logoPath,
      if (website != null) 'website': website,
      if (ownerEmail != null) 'owner_email': ownerEmail,
      if (status != null) 'status': status,
      if (orgNumber != null) 'org_number': orgNumber,
      if (userId != null) 'user_id': userId,
      if (approvedBy != null) 'approved_by': approvedBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SponsoredAdsCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String>? body,
      Value<String>? city,
      Value<String?>? email,
      Value<String?>? phone,
      Value<DateTime>? createdAt,
      Value<DateTime>? expiresAt,
      Value<String>? category,
      Value<double?>? latitude,
      Value<double?>? longitude,
      Value<String?>? logoPath,
      Value<String?>? website,
      Value<String?>? ownerEmail,
      Value<String>? status,
      Value<String?>? orgNumber,
      Value<String?>? userId,
      Value<String?>? approvedBy,
      Value<int>? rowid}) {
    return SponsoredAdsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      city: city ?? this.city,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      category: category ?? this.category,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      logoPath: logoPath ?? this.logoPath,
      website: website ?? this.website,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      status: status ?? this.status,
      orgNumber: orgNumber ?? this.orgNumber,
      userId: userId ?? this.userId,
      approvedBy: approvedBy ?? this.approvedBy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (logoPath.present) {
      map['logo_path'] = Variable<String>(logoPath.value);
    }
    if (website.present) {
      map['website'] = Variable<String>(website.value);
    }
    if (ownerEmail.present) {
      map['owner_email'] = Variable<String>(ownerEmail.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (orgNumber.present) {
      map['org_number'] = Variable<String>(orgNumber.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (approvedBy.present) {
      map['approved_by'] = Variable<String>(approvedBy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SponsoredAdsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('city: $city, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('category: $category, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('logoPath: $logoPath, ')
          ..write('website: $website, ')
          ..write('ownerEmail: $ownerEmail, ')
          ..write('status: $status, ')
          ..write('orgNumber: $orgNumber, ')
          ..write('userId: $userId, ')
          ..write('approvedBy: $approvedBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RatingsTable extends Ratings with TableInfo<$RatingsTable, Rating> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RatingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _requestIdMeta =
      const VerificationMeta('requestId');
  @override
  late final GeneratedColumn<String> requestId = GeneratedColumn<String>(
      'request_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES requests (id)'));
  static const VerificationMeta _ratingValueMeta =
      const VerificationMeta('ratingValue');
  @override
  late final GeneratedColumn<int> ratingValue = GeneratedColumn<int>(
      'rating_value', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _commentMeta =
      const VerificationMeta('comment');
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
      'comment', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _ratedUserIdMeta =
      const VerificationMeta('ratedUserId');
  @override
  late final GeneratedColumn<String> ratedUserId = GeneratedColumn<String>(
      'rated_user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _raterUserIdMeta =
      const VerificationMeta('raterUserId');
  @override
  late final GeneratedColumn<String> raterUserId = GeneratedColumn<String>(
      'rater_user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _imagePathsMeta =
      const VerificationMeta('imagePaths');
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> imagePaths =
      GeneratedColumn<String>('image_paths', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('[]'))
          .withConverter<List<String>>($RatingsTable.$converterimagePaths);
  static const VerificationMeta _replyTextMeta =
      const VerificationMeta('replyText');
  @override
  late final GeneratedColumn<String> replyText = GeneratedColumn<String>(
      'reply_text', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _replyAtMeta =
      const VerificationMeta('replyAt');
  @override
  late final GeneratedColumn<DateTime> replyAt = GeneratedColumn<DateTime>(
      'reply_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        requestId,
        ratingValue,
        comment,
        ratedUserId,
        raterUserId,
        createdAt,
        imagePaths,
        replyText,
        replyAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ratings';
  @override
  VerificationContext validateIntegrity(Insertable<Rating> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('request_id')) {
      context.handle(_requestIdMeta,
          requestId.isAcceptableOrUnknown(data['request_id']!, _requestIdMeta));
    } else if (isInserting) {
      context.missing(_requestIdMeta);
    }
    if (data.containsKey('rating_value')) {
      context.handle(
          _ratingValueMeta,
          ratingValue.isAcceptableOrUnknown(
              data['rating_value']!, _ratingValueMeta));
    } else if (isInserting) {
      context.missing(_ratingValueMeta);
    }
    if (data.containsKey('comment')) {
      context.handle(_commentMeta,
          comment.isAcceptableOrUnknown(data['comment']!, _commentMeta));
    }
    if (data.containsKey('rated_user_id')) {
      context.handle(
          _ratedUserIdMeta,
          ratedUserId.isAcceptableOrUnknown(
              data['rated_user_id']!, _ratedUserIdMeta));
    } else if (isInserting) {
      context.missing(_ratedUserIdMeta);
    }
    if (data.containsKey('rater_user_id')) {
      context.handle(
          _raterUserIdMeta,
          raterUserId.isAcceptableOrUnknown(
              data['rater_user_id']!, _raterUserIdMeta));
    } else if (isInserting) {
      context.missing(_raterUserIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    context.handle(_imagePathsMeta, const VerificationResult.success());
    if (data.containsKey('reply_text')) {
      context.handle(_replyTextMeta,
          replyText.isAcceptableOrUnknown(data['reply_text']!, _replyTextMeta));
    }
    if (data.containsKey('reply_at')) {
      context.handle(_replyAtMeta,
          replyAt.isAcceptableOrUnknown(data['reply_at']!, _replyAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Rating map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Rating(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      requestId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}request_id'])!,
      ratingValue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rating_value'])!,
      comment: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}comment']),
      ratedUserId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}rated_user_id'])!,
      raterUserId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}rater_user_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      imagePaths: $RatingsTable.$converterimagePaths.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_paths'])!),
      replyText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reply_text']),
      replyAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}reply_at']),
    );
  }

  @override
  $RatingsTable createAlias(String alias) {
    return $RatingsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterimagePaths =
      const StringListConverter();
}

class Rating extends DataClass implements Insertable<Rating> {
  final int id;
  final String requestId;
  final int ratingValue;
  final String? comment;
  final String ratedUserId;
  final String raterUserId;
  final DateTime createdAt;
  final List<String> imagePaths;
  final String? replyText;
  final DateTime? replyAt;
  const Rating(
      {required this.id,
      required this.requestId,
      required this.ratingValue,
      this.comment,
      required this.ratedUserId,
      required this.raterUserId,
      required this.createdAt,
      required this.imagePaths,
      this.replyText,
      this.replyAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['request_id'] = Variable<String>(requestId);
    map['rating_value'] = Variable<int>(ratingValue);
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    map['rated_user_id'] = Variable<String>(ratedUserId);
    map['rater_user_id'] = Variable<String>(raterUserId);
    map['created_at'] = Variable<DateTime>(createdAt);
    {
      map['image_paths'] = Variable<String>(
          $RatingsTable.$converterimagePaths.toSql(imagePaths));
    }
    if (!nullToAbsent || replyText != null) {
      map['reply_text'] = Variable<String>(replyText);
    }
    if (!nullToAbsent || replyAt != null) {
      map['reply_at'] = Variable<DateTime>(replyAt);
    }
    return map;
  }

  RatingsCompanion toCompanion(bool nullToAbsent) {
    return RatingsCompanion(
      id: Value(id),
      requestId: Value(requestId),
      ratingValue: Value(ratingValue),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
      ratedUserId: Value(ratedUserId),
      raterUserId: Value(raterUserId),
      createdAt: Value(createdAt),
      imagePaths: Value(imagePaths),
      replyText: replyText == null && nullToAbsent
          ? const Value.absent()
          : Value(replyText),
      replyAt: replyAt == null && nullToAbsent
          ? const Value.absent()
          : Value(replyAt),
    );
  }

  factory Rating.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Rating(
      id: serializer.fromJson<int>(json['id']),
      requestId: serializer.fromJson<String>(json['requestId']),
      ratingValue: serializer.fromJson<int>(json['ratingValue']),
      comment: serializer.fromJson<String?>(json['comment']),
      ratedUserId: serializer.fromJson<String>(json['ratedUserId']),
      raterUserId: serializer.fromJson<String>(json['raterUserId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      imagePaths: serializer.fromJson<List<String>>(json['imagePaths']),
      replyText: serializer.fromJson<String?>(json['replyText']),
      replyAt: serializer.fromJson<DateTime?>(json['replyAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'requestId': serializer.toJson<String>(requestId),
      'ratingValue': serializer.toJson<int>(ratingValue),
      'comment': serializer.toJson<String?>(comment),
      'ratedUserId': serializer.toJson<String>(ratedUserId),
      'raterUserId': serializer.toJson<String>(raterUserId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'imagePaths': serializer.toJson<List<String>>(imagePaths),
      'replyText': serializer.toJson<String?>(replyText),
      'replyAt': serializer.toJson<DateTime?>(replyAt),
    };
  }

  Rating copyWith(
          {int? id,
          String? requestId,
          int? ratingValue,
          Value<String?> comment = const Value.absent(),
          String? ratedUserId,
          String? raterUserId,
          DateTime? createdAt,
          List<String>? imagePaths,
          Value<String?> replyText = const Value.absent(),
          Value<DateTime?> replyAt = const Value.absent()}) =>
      Rating(
        id: id ?? this.id,
        requestId: requestId ?? this.requestId,
        ratingValue: ratingValue ?? this.ratingValue,
        comment: comment.present ? comment.value : this.comment,
        ratedUserId: ratedUserId ?? this.ratedUserId,
        raterUserId: raterUserId ?? this.raterUserId,
        createdAt: createdAt ?? this.createdAt,
        imagePaths: imagePaths ?? this.imagePaths,
        replyText: replyText.present ? replyText.value : this.replyText,
        replyAt: replyAt.present ? replyAt.value : this.replyAt,
      );
  Rating copyWithCompanion(RatingsCompanion data) {
    return Rating(
      id: data.id.present ? data.id.value : this.id,
      requestId: data.requestId.present ? data.requestId.value : this.requestId,
      ratingValue:
          data.ratingValue.present ? data.ratingValue.value : this.ratingValue,
      comment: data.comment.present ? data.comment.value : this.comment,
      ratedUserId:
          data.ratedUserId.present ? data.ratedUserId.value : this.ratedUserId,
      raterUserId:
          data.raterUserId.present ? data.raterUserId.value : this.raterUserId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      imagePaths:
          data.imagePaths.present ? data.imagePaths.value : this.imagePaths,
      replyText: data.replyText.present ? data.replyText.value : this.replyText,
      replyAt: data.replyAt.present ? data.replyAt.value : this.replyAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Rating(')
          ..write('id: $id, ')
          ..write('requestId: $requestId, ')
          ..write('ratingValue: $ratingValue, ')
          ..write('comment: $comment, ')
          ..write('ratedUserId: $ratedUserId, ')
          ..write('raterUserId: $raterUserId, ')
          ..write('createdAt: $createdAt, ')
          ..write('imagePaths: $imagePaths, ')
          ..write('replyText: $replyText, ')
          ..write('replyAt: $replyAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, requestId, ratingValue, comment,
      ratedUserId, raterUserId, createdAt, imagePaths, replyText, replyAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Rating &&
          other.id == this.id &&
          other.requestId == this.requestId &&
          other.ratingValue == this.ratingValue &&
          other.comment == this.comment &&
          other.ratedUserId == this.ratedUserId &&
          other.raterUserId == this.raterUserId &&
          other.createdAt == this.createdAt &&
          other.imagePaths == this.imagePaths &&
          other.replyText == this.replyText &&
          other.replyAt == this.replyAt);
}

class RatingsCompanion extends UpdateCompanion<Rating> {
  final Value<int> id;
  final Value<String> requestId;
  final Value<int> ratingValue;
  final Value<String?> comment;
  final Value<String> ratedUserId;
  final Value<String> raterUserId;
  final Value<DateTime> createdAt;
  final Value<List<String>> imagePaths;
  final Value<String?> replyText;
  final Value<DateTime?> replyAt;
  const RatingsCompanion({
    this.id = const Value.absent(),
    this.requestId = const Value.absent(),
    this.ratingValue = const Value.absent(),
    this.comment = const Value.absent(),
    this.ratedUserId = const Value.absent(),
    this.raterUserId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.imagePaths = const Value.absent(),
    this.replyText = const Value.absent(),
    this.replyAt = const Value.absent(),
  });
  RatingsCompanion.insert({
    this.id = const Value.absent(),
    required String requestId,
    required int ratingValue,
    this.comment = const Value.absent(),
    required String ratedUserId,
    required String raterUserId,
    required DateTime createdAt,
    this.imagePaths = const Value.absent(),
    this.replyText = const Value.absent(),
    this.replyAt = const Value.absent(),
  })  : requestId = Value(requestId),
        ratingValue = Value(ratingValue),
        ratedUserId = Value(ratedUserId),
        raterUserId = Value(raterUserId),
        createdAt = Value(createdAt);
  static Insertable<Rating> custom({
    Expression<int>? id,
    Expression<String>? requestId,
    Expression<int>? ratingValue,
    Expression<String>? comment,
    Expression<String>? ratedUserId,
    Expression<String>? raterUserId,
    Expression<DateTime>? createdAt,
    Expression<String>? imagePaths,
    Expression<String>? replyText,
    Expression<DateTime>? replyAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (requestId != null) 'request_id': requestId,
      if (ratingValue != null) 'rating_value': ratingValue,
      if (comment != null) 'comment': comment,
      if (ratedUserId != null) 'rated_user_id': ratedUserId,
      if (raterUserId != null) 'rater_user_id': raterUserId,
      if (createdAt != null) 'created_at': createdAt,
      if (imagePaths != null) 'image_paths': imagePaths,
      if (replyText != null) 'reply_text': replyText,
      if (replyAt != null) 'reply_at': replyAt,
    });
  }

  RatingsCompanion copyWith(
      {Value<int>? id,
      Value<String>? requestId,
      Value<int>? ratingValue,
      Value<String?>? comment,
      Value<String>? ratedUserId,
      Value<String>? raterUserId,
      Value<DateTime>? createdAt,
      Value<List<String>>? imagePaths,
      Value<String?>? replyText,
      Value<DateTime?>? replyAt}) {
    return RatingsCompanion(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      ratingValue: ratingValue ?? this.ratingValue,
      comment: comment ?? this.comment,
      ratedUserId: ratedUserId ?? this.ratedUserId,
      raterUserId: raterUserId ?? this.raterUserId,
      createdAt: createdAt ?? this.createdAt,
      imagePaths: imagePaths ?? this.imagePaths,
      replyText: replyText ?? this.replyText,
      replyAt: replyAt ?? this.replyAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (requestId.present) {
      map['request_id'] = Variable<String>(requestId.value);
    }
    if (ratingValue.present) {
      map['rating_value'] = Variable<int>(ratingValue.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    if (ratedUserId.present) {
      map['rated_user_id'] = Variable<String>(ratedUserId.value);
    }
    if (raterUserId.present) {
      map['rater_user_id'] = Variable<String>(raterUserId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (imagePaths.present) {
      map['image_paths'] = Variable<String>(
          $RatingsTable.$converterimagePaths.toSql(imagePaths.value));
    }
    if (replyText.present) {
      map['reply_text'] = Variable<String>(replyText.value);
    }
    if (replyAt.present) {
      map['reply_at'] = Variable<DateTime>(replyAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RatingsCompanion(')
          ..write('id: $id, ')
          ..write('requestId: $requestId, ')
          ..write('ratingValue: $ratingValue, ')
          ..write('comment: $comment, ')
          ..write('ratedUserId: $ratedUserId, ')
          ..write('raterUserId: $raterUserId, ')
          ..write('createdAt: $createdAt, ')
          ..write('imagePaths: $imagePaths, ')
          ..write('replyText: $replyText, ')
          ..write('replyAt: $replyAt')
          ..write(')'))
        .toString();
  }
}

class $AdRatingsTable extends AdRatings
    with TableInfo<$AdRatingsTable, AdRating> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdRatingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _adIdMeta = const VerificationMeta('adId');
  @override
  late final GeneratedColumn<String> adId = GeneratedColumn<String>(
      'ad_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES sponsored_ads (id)'));
  static const VerificationMeta _ratingValueMeta =
      const VerificationMeta('ratingValue');
  @override
  late final GeneratedColumn<int> ratingValue = GeneratedColumn<int>(
      'rating_value', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _commentMeta =
      const VerificationMeta('comment');
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
      'comment', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _raterUserIdMeta =
      const VerificationMeta('raterUserId');
  @override
  late final GeneratedColumn<String> raterUserId = GeneratedColumn<String>(
      'rater_user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _imagePathsMeta =
      const VerificationMeta('imagePaths');
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> imagePaths =
      GeneratedColumn<String>('image_paths', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('[]'))
          .withConverter<List<String>>($AdRatingsTable.$converterimagePaths);
  static const VerificationMeta _replyTextMeta =
      const VerificationMeta('replyText');
  @override
  late final GeneratedColumn<String> replyText = GeneratedColumn<String>(
      'reply_text', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _replyAtMeta =
      const VerificationMeta('replyAt');
  @override
  late final GeneratedColumn<DateTime> replyAt = GeneratedColumn<DateTime>(
      'reply_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _ratingQualityMeta =
      const VerificationMeta('ratingQuality');
  @override
  late final GeneratedColumn<int> ratingQuality = GeneratedColumn<int>(
      'rating_quality', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _ratingTimeMeta =
      const VerificationMeta('ratingTime');
  @override
  late final GeneratedColumn<int> ratingTime = GeneratedColumn<int>(
      'rating_time', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _ratingCommunicationMeta =
      const VerificationMeta('ratingCommunication');
  @override
  late final GeneratedColumn<int> ratingCommunication = GeneratedColumn<int>(
      'rating_communication', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _ratingTotalExpMeta =
      const VerificationMeta('ratingTotalExp');
  @override
  late final GeneratedColumn<int> ratingTotalExp = GeneratedColumn<int>(
      'rating_total_exp', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        adId,
        ratingValue,
        comment,
        raterUserId,
        createdAt,
        imagePaths,
        replyText,
        replyAt,
        ratingQuality,
        ratingTime,
        ratingCommunication,
        ratingTotalExp
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ad_ratings';
  @override
  VerificationContext validateIntegrity(Insertable<AdRating> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ad_id')) {
      context.handle(
          _adIdMeta, adId.isAcceptableOrUnknown(data['ad_id']!, _adIdMeta));
    } else if (isInserting) {
      context.missing(_adIdMeta);
    }
    if (data.containsKey('rating_value')) {
      context.handle(
          _ratingValueMeta,
          ratingValue.isAcceptableOrUnknown(
              data['rating_value']!, _ratingValueMeta));
    } else if (isInserting) {
      context.missing(_ratingValueMeta);
    }
    if (data.containsKey('comment')) {
      context.handle(_commentMeta,
          comment.isAcceptableOrUnknown(data['comment']!, _commentMeta));
    }
    if (data.containsKey('rater_user_id')) {
      context.handle(
          _raterUserIdMeta,
          raterUserId.isAcceptableOrUnknown(
              data['rater_user_id']!, _raterUserIdMeta));
    } else if (isInserting) {
      context.missing(_raterUserIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    context.handle(_imagePathsMeta, const VerificationResult.success());
    if (data.containsKey('reply_text')) {
      context.handle(_replyTextMeta,
          replyText.isAcceptableOrUnknown(data['reply_text']!, _replyTextMeta));
    }
    if (data.containsKey('reply_at')) {
      context.handle(_replyAtMeta,
          replyAt.isAcceptableOrUnknown(data['reply_at']!, _replyAtMeta));
    }
    if (data.containsKey('rating_quality')) {
      context.handle(
          _ratingQualityMeta,
          ratingQuality.isAcceptableOrUnknown(
              data['rating_quality']!, _ratingQualityMeta));
    }
    if (data.containsKey('rating_time')) {
      context.handle(
          _ratingTimeMeta,
          ratingTime.isAcceptableOrUnknown(
              data['rating_time']!, _ratingTimeMeta));
    }
    if (data.containsKey('rating_communication')) {
      context.handle(
          _ratingCommunicationMeta,
          ratingCommunication.isAcceptableOrUnknown(
              data['rating_communication']!, _ratingCommunicationMeta));
    }
    if (data.containsKey('rating_total_exp')) {
      context.handle(
          _ratingTotalExpMeta,
          ratingTotalExp.isAcceptableOrUnknown(
              data['rating_total_exp']!, _ratingTotalExpMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AdRating map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdRating(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      adId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ad_id'])!,
      ratingValue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rating_value'])!,
      comment: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}comment']),
      raterUserId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}rater_user_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      imagePaths: $AdRatingsTable.$converterimagePaths.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_paths'])!),
      replyText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reply_text']),
      replyAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}reply_at']),
      ratingQuality: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rating_quality']),
      ratingTime: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rating_time']),
      ratingCommunication: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}rating_communication']),
      ratingTotalExp: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rating_total_exp']),
    );
  }

  @override
  $AdRatingsTable createAlias(String alias) {
    return $AdRatingsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterimagePaths =
      const StringListConverter();
}

class AdRating extends DataClass implements Insertable<AdRating> {
  final int id;
  final String adId;
  final int ratingValue;
  final String? comment;
  final String raterUserId;
  final DateTime createdAt;
  final List<String> imagePaths;
  final String? replyText;
  final DateTime? replyAt;
  final int? ratingQuality;
  final int? ratingTime;
  final int? ratingCommunication;
  final int? ratingTotalExp;
  const AdRating(
      {required this.id,
      required this.adId,
      required this.ratingValue,
      this.comment,
      required this.raterUserId,
      required this.createdAt,
      required this.imagePaths,
      this.replyText,
      this.replyAt,
      this.ratingQuality,
      this.ratingTime,
      this.ratingCommunication,
      this.ratingTotalExp});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ad_id'] = Variable<String>(adId);
    map['rating_value'] = Variable<int>(ratingValue);
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    map['rater_user_id'] = Variable<String>(raterUserId);
    map['created_at'] = Variable<DateTime>(createdAt);
    {
      map['image_paths'] = Variable<String>(
          $AdRatingsTable.$converterimagePaths.toSql(imagePaths));
    }
    if (!nullToAbsent || replyText != null) {
      map['reply_text'] = Variable<String>(replyText);
    }
    if (!nullToAbsent || replyAt != null) {
      map['reply_at'] = Variable<DateTime>(replyAt);
    }
    if (!nullToAbsent || ratingQuality != null) {
      map['rating_quality'] = Variable<int>(ratingQuality);
    }
    if (!nullToAbsent || ratingTime != null) {
      map['rating_time'] = Variable<int>(ratingTime);
    }
    if (!nullToAbsent || ratingCommunication != null) {
      map['rating_communication'] = Variable<int>(ratingCommunication);
    }
    if (!nullToAbsent || ratingTotalExp != null) {
      map['rating_total_exp'] = Variable<int>(ratingTotalExp);
    }
    return map;
  }

  AdRatingsCompanion toCompanion(bool nullToAbsent) {
    return AdRatingsCompanion(
      id: Value(id),
      adId: Value(adId),
      ratingValue: Value(ratingValue),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
      raterUserId: Value(raterUserId),
      createdAt: Value(createdAt),
      imagePaths: Value(imagePaths),
      replyText: replyText == null && nullToAbsent
          ? const Value.absent()
          : Value(replyText),
      replyAt: replyAt == null && nullToAbsent
          ? const Value.absent()
          : Value(replyAt),
      ratingQuality: ratingQuality == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingQuality),
      ratingTime: ratingTime == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingTime),
      ratingCommunication: ratingCommunication == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingCommunication),
      ratingTotalExp: ratingTotalExp == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingTotalExp),
    );
  }

  factory AdRating.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdRating(
      id: serializer.fromJson<int>(json['id']),
      adId: serializer.fromJson<String>(json['adId']),
      ratingValue: serializer.fromJson<int>(json['ratingValue']),
      comment: serializer.fromJson<String?>(json['comment']),
      raterUserId: serializer.fromJson<String>(json['raterUserId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      imagePaths: serializer.fromJson<List<String>>(json['imagePaths']),
      replyText: serializer.fromJson<String?>(json['replyText']),
      replyAt: serializer.fromJson<DateTime?>(json['replyAt']),
      ratingQuality: serializer.fromJson<int?>(json['ratingQuality']),
      ratingTime: serializer.fromJson<int?>(json['ratingTime']),
      ratingCommunication:
          serializer.fromJson<int?>(json['ratingCommunication']),
      ratingTotalExp: serializer.fromJson<int?>(json['ratingTotalExp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'adId': serializer.toJson<String>(adId),
      'ratingValue': serializer.toJson<int>(ratingValue),
      'comment': serializer.toJson<String?>(comment),
      'raterUserId': serializer.toJson<String>(raterUserId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'imagePaths': serializer.toJson<List<String>>(imagePaths),
      'replyText': serializer.toJson<String?>(replyText),
      'replyAt': serializer.toJson<DateTime?>(replyAt),
      'ratingQuality': serializer.toJson<int?>(ratingQuality),
      'ratingTime': serializer.toJson<int?>(ratingTime),
      'ratingCommunication': serializer.toJson<int?>(ratingCommunication),
      'ratingTotalExp': serializer.toJson<int?>(ratingTotalExp),
    };
  }

  AdRating copyWith(
          {int? id,
          String? adId,
          int? ratingValue,
          Value<String?> comment = const Value.absent(),
          String? raterUserId,
          DateTime? createdAt,
          List<String>? imagePaths,
          Value<String?> replyText = const Value.absent(),
          Value<DateTime?> replyAt = const Value.absent(),
          Value<int?> ratingQuality = const Value.absent(),
          Value<int?> ratingTime = const Value.absent(),
          Value<int?> ratingCommunication = const Value.absent(),
          Value<int?> ratingTotalExp = const Value.absent()}) =>
      AdRating(
        id: id ?? this.id,
        adId: adId ?? this.adId,
        ratingValue: ratingValue ?? this.ratingValue,
        comment: comment.present ? comment.value : this.comment,
        raterUserId: raterUserId ?? this.raterUserId,
        createdAt: createdAt ?? this.createdAt,
        imagePaths: imagePaths ?? this.imagePaths,
        replyText: replyText.present ? replyText.value : this.replyText,
        replyAt: replyAt.present ? replyAt.value : this.replyAt,
        ratingQuality:
            ratingQuality.present ? ratingQuality.value : this.ratingQuality,
        ratingTime: ratingTime.present ? ratingTime.value : this.ratingTime,
        ratingCommunication: ratingCommunication.present
            ? ratingCommunication.value
            : this.ratingCommunication,
        ratingTotalExp:
            ratingTotalExp.present ? ratingTotalExp.value : this.ratingTotalExp,
      );
  AdRating copyWithCompanion(AdRatingsCompanion data) {
    return AdRating(
      id: data.id.present ? data.id.value : this.id,
      adId: data.adId.present ? data.adId.value : this.adId,
      ratingValue:
          data.ratingValue.present ? data.ratingValue.value : this.ratingValue,
      comment: data.comment.present ? data.comment.value : this.comment,
      raterUserId:
          data.raterUserId.present ? data.raterUserId.value : this.raterUserId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      imagePaths:
          data.imagePaths.present ? data.imagePaths.value : this.imagePaths,
      replyText: data.replyText.present ? data.replyText.value : this.replyText,
      replyAt: data.replyAt.present ? data.replyAt.value : this.replyAt,
      ratingQuality: data.ratingQuality.present
          ? data.ratingQuality.value
          : this.ratingQuality,
      ratingTime:
          data.ratingTime.present ? data.ratingTime.value : this.ratingTime,
      ratingCommunication: data.ratingCommunication.present
          ? data.ratingCommunication.value
          : this.ratingCommunication,
      ratingTotalExp: data.ratingTotalExp.present
          ? data.ratingTotalExp.value
          : this.ratingTotalExp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdRating(')
          ..write('id: $id, ')
          ..write('adId: $adId, ')
          ..write('ratingValue: $ratingValue, ')
          ..write('comment: $comment, ')
          ..write('raterUserId: $raterUserId, ')
          ..write('createdAt: $createdAt, ')
          ..write('imagePaths: $imagePaths, ')
          ..write('replyText: $replyText, ')
          ..write('replyAt: $replyAt, ')
          ..write('ratingQuality: $ratingQuality, ')
          ..write('ratingTime: $ratingTime, ')
          ..write('ratingCommunication: $ratingCommunication, ')
          ..write('ratingTotalExp: $ratingTotalExp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      adId,
      ratingValue,
      comment,
      raterUserId,
      createdAt,
      imagePaths,
      replyText,
      replyAt,
      ratingQuality,
      ratingTime,
      ratingCommunication,
      ratingTotalExp);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdRating &&
          other.id == this.id &&
          other.adId == this.adId &&
          other.ratingValue == this.ratingValue &&
          other.comment == this.comment &&
          other.raterUserId == this.raterUserId &&
          other.createdAt == this.createdAt &&
          other.imagePaths == this.imagePaths &&
          other.replyText == this.replyText &&
          other.replyAt == this.replyAt &&
          other.ratingQuality == this.ratingQuality &&
          other.ratingTime == this.ratingTime &&
          other.ratingCommunication == this.ratingCommunication &&
          other.ratingTotalExp == this.ratingTotalExp);
}

class AdRatingsCompanion extends UpdateCompanion<AdRating> {
  final Value<int> id;
  final Value<String> adId;
  final Value<int> ratingValue;
  final Value<String?> comment;
  final Value<String> raterUserId;
  final Value<DateTime> createdAt;
  final Value<List<String>> imagePaths;
  final Value<String?> replyText;
  final Value<DateTime?> replyAt;
  final Value<int?> ratingQuality;
  final Value<int?> ratingTime;
  final Value<int?> ratingCommunication;
  final Value<int?> ratingTotalExp;
  const AdRatingsCompanion({
    this.id = const Value.absent(),
    this.adId = const Value.absent(),
    this.ratingValue = const Value.absent(),
    this.comment = const Value.absent(),
    this.raterUserId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.imagePaths = const Value.absent(),
    this.replyText = const Value.absent(),
    this.replyAt = const Value.absent(),
    this.ratingQuality = const Value.absent(),
    this.ratingTime = const Value.absent(),
    this.ratingCommunication = const Value.absent(),
    this.ratingTotalExp = const Value.absent(),
  });
  AdRatingsCompanion.insert({
    this.id = const Value.absent(),
    required String adId,
    required int ratingValue,
    this.comment = const Value.absent(),
    required String raterUserId,
    required DateTime createdAt,
    this.imagePaths = const Value.absent(),
    this.replyText = const Value.absent(),
    this.replyAt = const Value.absent(),
    this.ratingQuality = const Value.absent(),
    this.ratingTime = const Value.absent(),
    this.ratingCommunication = const Value.absent(),
    this.ratingTotalExp = const Value.absent(),
  })  : adId = Value(adId),
        ratingValue = Value(ratingValue),
        raterUserId = Value(raterUserId),
        createdAt = Value(createdAt);
  static Insertable<AdRating> custom({
    Expression<int>? id,
    Expression<String>? adId,
    Expression<int>? ratingValue,
    Expression<String>? comment,
    Expression<String>? raterUserId,
    Expression<DateTime>? createdAt,
    Expression<String>? imagePaths,
    Expression<String>? replyText,
    Expression<DateTime>? replyAt,
    Expression<int>? ratingQuality,
    Expression<int>? ratingTime,
    Expression<int>? ratingCommunication,
    Expression<int>? ratingTotalExp,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (adId != null) 'ad_id': adId,
      if (ratingValue != null) 'rating_value': ratingValue,
      if (comment != null) 'comment': comment,
      if (raterUserId != null) 'rater_user_id': raterUserId,
      if (createdAt != null) 'created_at': createdAt,
      if (imagePaths != null) 'image_paths': imagePaths,
      if (replyText != null) 'reply_text': replyText,
      if (replyAt != null) 'reply_at': replyAt,
      if (ratingQuality != null) 'rating_quality': ratingQuality,
      if (ratingTime != null) 'rating_time': ratingTime,
      if (ratingCommunication != null)
        'rating_communication': ratingCommunication,
      if (ratingTotalExp != null) 'rating_total_exp': ratingTotalExp,
    });
  }

  AdRatingsCompanion copyWith(
      {Value<int>? id,
      Value<String>? adId,
      Value<int>? ratingValue,
      Value<String?>? comment,
      Value<String>? raterUserId,
      Value<DateTime>? createdAt,
      Value<List<String>>? imagePaths,
      Value<String?>? replyText,
      Value<DateTime?>? replyAt,
      Value<int?>? ratingQuality,
      Value<int?>? ratingTime,
      Value<int?>? ratingCommunication,
      Value<int?>? ratingTotalExp}) {
    return AdRatingsCompanion(
      id: id ?? this.id,
      adId: adId ?? this.adId,
      ratingValue: ratingValue ?? this.ratingValue,
      comment: comment ?? this.comment,
      raterUserId: raterUserId ?? this.raterUserId,
      createdAt: createdAt ?? this.createdAt,
      imagePaths: imagePaths ?? this.imagePaths,
      replyText: replyText ?? this.replyText,
      replyAt: replyAt ?? this.replyAt,
      ratingQuality: ratingQuality ?? this.ratingQuality,
      ratingTime: ratingTime ?? this.ratingTime,
      ratingCommunication: ratingCommunication ?? this.ratingCommunication,
      ratingTotalExp: ratingTotalExp ?? this.ratingTotalExp,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (adId.present) {
      map['ad_id'] = Variable<String>(adId.value);
    }
    if (ratingValue.present) {
      map['rating_value'] = Variable<int>(ratingValue.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    if (raterUserId.present) {
      map['rater_user_id'] = Variable<String>(raterUserId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (imagePaths.present) {
      map['image_paths'] = Variable<String>(
          $AdRatingsTable.$converterimagePaths.toSql(imagePaths.value));
    }
    if (replyText.present) {
      map['reply_text'] = Variable<String>(replyText.value);
    }
    if (replyAt.present) {
      map['reply_at'] = Variable<DateTime>(replyAt.value);
    }
    if (ratingQuality.present) {
      map['rating_quality'] = Variable<int>(ratingQuality.value);
    }
    if (ratingTime.present) {
      map['rating_time'] = Variable<int>(ratingTime.value);
    }
    if (ratingCommunication.present) {
      map['rating_communication'] = Variable<int>(ratingCommunication.value);
    }
    if (ratingTotalExp.present) {
      map['rating_total_exp'] = Variable<int>(ratingTotalExp.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdRatingsCompanion(')
          ..write('id: $id, ')
          ..write('adId: $adId, ')
          ..write('ratingValue: $ratingValue, ')
          ..write('comment: $comment, ')
          ..write('raterUserId: $raterUserId, ')
          ..write('createdAt: $createdAt, ')
          ..write('imagePaths: $imagePaths, ')
          ..write('replyText: $replyText, ')
          ..write('replyAt: $replyAt, ')
          ..write('ratingQuality: $ratingQuality, ')
          ..write('ratingTime: $ratingTime, ')
          ..write('ratingCommunication: $ratingCommunication, ')
          ..write('ratingTotalExp: $ratingTotalExp')
          ..write(')'))
        .toString();
  }
}

class $JobApplicationsTable extends JobApplications
    with TableInfo<$JobApplicationsTable, JobApplication> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JobApplicationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _requestIdMeta =
      const VerificationMeta('requestId');
  @override
  late final GeneratedColumn<String> requestId = GeneratedColumn<String>(
      'request_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES requests (id)'));
  static const VerificationMeta _applicantIdMeta =
      const VerificationMeta('applicantId');
  @override
  late final GeneratedColumn<String> applicantId = GeneratedColumn<String>(
      'applicant_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _messageMeta =
      const VerificationMeta('message');
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
      'message', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _videoUrlMeta =
      const VerificationMeta('videoUrl');
  @override
  late final GeneratedColumn<String> videoUrl = GeneratedColumn<String>(
      'video_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, requestId, applicantId, message, status, videoUrl, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'job_applications';
  @override
  VerificationContext validateIntegrity(Insertable<JobApplication> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('request_id')) {
      context.handle(_requestIdMeta,
          requestId.isAcceptableOrUnknown(data['request_id']!, _requestIdMeta));
    } else if (isInserting) {
      context.missing(_requestIdMeta);
    }
    if (data.containsKey('applicant_id')) {
      context.handle(
          _applicantIdMeta,
          applicantId.isAcceptableOrUnknown(
              data['applicant_id']!, _applicantIdMeta));
    } else if (isInserting) {
      context.missing(_applicantIdMeta);
    }
    if (data.containsKey('message')) {
      context.handle(_messageMeta,
          message.isAcceptableOrUnknown(data['message']!, _messageMeta));
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('video_url')) {
      context.handle(_videoUrlMeta,
          videoUrl.isAcceptableOrUnknown(data['video_url']!, _videoUrlMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JobApplication map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JobApplication(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      requestId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}request_id'])!,
      applicantId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}applicant_id'])!,
      message: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      videoUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}video_url']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $JobApplicationsTable createAlias(String alias) {
    return $JobApplicationsTable(attachedDatabase, alias);
  }
}

class JobApplication extends DataClass implements Insertable<JobApplication> {
  final int id;
  final String requestId;
  final String applicantId;
  final String message;
  final String status;
  final String? videoUrl;
  final DateTime createdAt;
  const JobApplication(
      {required this.id,
      required this.requestId,
      required this.applicantId,
      required this.message,
      required this.status,
      this.videoUrl,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['request_id'] = Variable<String>(requestId);
    map['applicant_id'] = Variable<String>(applicantId);
    map['message'] = Variable<String>(message);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || videoUrl != null) {
      map['video_url'] = Variable<String>(videoUrl);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  JobApplicationsCompanion toCompanion(bool nullToAbsent) {
    return JobApplicationsCompanion(
      id: Value(id),
      requestId: Value(requestId),
      applicantId: Value(applicantId),
      message: Value(message),
      status: Value(status),
      videoUrl: videoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(videoUrl),
      createdAt: Value(createdAt),
    );
  }

  factory JobApplication.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JobApplication(
      id: serializer.fromJson<int>(json['id']),
      requestId: serializer.fromJson<String>(json['requestId']),
      applicantId: serializer.fromJson<String>(json['applicantId']),
      message: serializer.fromJson<String>(json['message']),
      status: serializer.fromJson<String>(json['status']),
      videoUrl: serializer.fromJson<String?>(json['videoUrl']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'requestId': serializer.toJson<String>(requestId),
      'applicantId': serializer.toJson<String>(applicantId),
      'message': serializer.toJson<String>(message),
      'status': serializer.toJson<String>(status),
      'videoUrl': serializer.toJson<String?>(videoUrl),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  JobApplication copyWith(
          {int? id,
          String? requestId,
          String? applicantId,
          String? message,
          String? status,
          Value<String?> videoUrl = const Value.absent(),
          DateTime? createdAt}) =>
      JobApplication(
        id: id ?? this.id,
        requestId: requestId ?? this.requestId,
        applicantId: applicantId ?? this.applicantId,
        message: message ?? this.message,
        status: status ?? this.status,
        videoUrl: videoUrl.present ? videoUrl.value : this.videoUrl,
        createdAt: createdAt ?? this.createdAt,
      );
  JobApplication copyWithCompanion(JobApplicationsCompanion data) {
    return JobApplication(
      id: data.id.present ? data.id.value : this.id,
      requestId: data.requestId.present ? data.requestId.value : this.requestId,
      applicantId:
          data.applicantId.present ? data.applicantId.value : this.applicantId,
      message: data.message.present ? data.message.value : this.message,
      status: data.status.present ? data.status.value : this.status,
      videoUrl: data.videoUrl.present ? data.videoUrl.value : this.videoUrl,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JobApplication(')
          ..write('id: $id, ')
          ..write('requestId: $requestId, ')
          ..write('applicantId: $applicantId, ')
          ..write('message: $message, ')
          ..write('status: $status, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, requestId, applicantId, message, status, videoUrl, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JobApplication &&
          other.id == this.id &&
          other.requestId == this.requestId &&
          other.applicantId == this.applicantId &&
          other.message == this.message &&
          other.status == this.status &&
          other.videoUrl == this.videoUrl &&
          other.createdAt == this.createdAt);
}

class JobApplicationsCompanion extends UpdateCompanion<JobApplication> {
  final Value<int> id;
  final Value<String> requestId;
  final Value<String> applicantId;
  final Value<String> message;
  final Value<String> status;
  final Value<String?> videoUrl;
  final Value<DateTime> createdAt;
  const JobApplicationsCompanion({
    this.id = const Value.absent(),
    this.requestId = const Value.absent(),
    this.applicantId = const Value.absent(),
    this.message = const Value.absent(),
    this.status = const Value.absent(),
    this.videoUrl = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  JobApplicationsCompanion.insert({
    this.id = const Value.absent(),
    required String requestId,
    required String applicantId,
    required String message,
    this.status = const Value.absent(),
    this.videoUrl = const Value.absent(),
    required DateTime createdAt,
  })  : requestId = Value(requestId),
        applicantId = Value(applicantId),
        message = Value(message),
        createdAt = Value(createdAt);
  static Insertable<JobApplication> custom({
    Expression<int>? id,
    Expression<String>? requestId,
    Expression<String>? applicantId,
    Expression<String>? message,
    Expression<String>? status,
    Expression<String>? videoUrl,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (requestId != null) 'request_id': requestId,
      if (applicantId != null) 'applicant_id': applicantId,
      if (message != null) 'message': message,
      if (status != null) 'status': status,
      if (videoUrl != null) 'video_url': videoUrl,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  JobApplicationsCompanion copyWith(
      {Value<int>? id,
      Value<String>? requestId,
      Value<String>? applicantId,
      Value<String>? message,
      Value<String>? status,
      Value<String?>? videoUrl,
      Value<DateTime>? createdAt}) {
    return JobApplicationsCompanion(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      applicantId: applicantId ?? this.applicantId,
      message: message ?? this.message,
      status: status ?? this.status,
      videoUrl: videoUrl ?? this.videoUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (requestId.present) {
      map['request_id'] = Variable<String>(requestId.value);
    }
    if (applicantId.present) {
      map['applicant_id'] = Variable<String>(applicantId.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (videoUrl.present) {
      map['video_url'] = Variable<String>(videoUrl.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JobApplicationsCompanion(')
          ..write('id: $id, ')
          ..write('requestId: $requestId, ')
          ..write('applicantId: $applicantId, ')
          ..write('message: $message, ')
          ..write('status: $status, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $NewsArticlesTable extends NewsArticles
    with TableInfo<$NewsArticlesTable, NewsArticle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NewsArticlesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _imageUrlMeta =
      const VerificationMeta('imageUrl');
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
      'image_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _authorIdMeta =
      const VerificationMeta('authorId');
  @override
  late final GeneratedColumn<String> authorId = GeneratedColumn<String>(
      'author_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, title, content, imageUrl, authorId, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'news_articles';
  @override
  VerificationContext validateIntegrity(Insertable<NewsArticle> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(_imageUrlMeta,
          imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta));
    }
    if (data.containsKey('author_id')) {
      context.handle(_authorIdMeta,
          authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta));
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NewsArticle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NewsArticle(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      imageUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_url']),
      authorId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}author_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $NewsArticlesTable createAlias(String alias) {
    return $NewsArticlesTable(attachedDatabase, alias);
  }
}

class NewsArticle extends DataClass implements Insertable<NewsArticle> {
  final String id;
  final String title;
  final String content;
  final String? imageUrl;
  final String authorId;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const NewsArticle(
      {required this.id,
      required this.title,
      required this.content,
      this.imageUrl,
      required this.authorId,
      required this.createdAt,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['author_id'] = Variable<String>(authorId);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  NewsArticlesCompanion toCompanion(bool nullToAbsent) {
    return NewsArticlesCompanion(
      id: Value(id),
      title: Value(title),
      content: Value(content),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      authorId: Value(authorId),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory NewsArticle.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NewsArticle(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      authorId: serializer.fromJson<String>(json['authorId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'authorId': serializer.toJson<String>(authorId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  NewsArticle copyWith(
          {String? id,
          String? title,
          String? content,
          Value<String?> imageUrl = const Value.absent(),
          String? authorId,
          DateTime? createdAt,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      NewsArticle(
        id: id ?? this.id,
        title: title ?? this.title,
        content: content ?? this.content,
        imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
        authorId: authorId ?? this.authorId,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  NewsArticle copyWithCompanion(NewsArticlesCompanion data) {
    return NewsArticle(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NewsArticle(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('authorId: $authorId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, content, imageUrl, authorId, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NewsArticle &&
          other.id == this.id &&
          other.title == this.title &&
          other.content == this.content &&
          other.imageUrl == this.imageUrl &&
          other.authorId == this.authorId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class NewsArticlesCompanion extends UpdateCompanion<NewsArticle> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> content;
  final Value<String?> imageUrl;
  final Value<String> authorId;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const NewsArticlesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.authorId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NewsArticlesCompanion.insert({
    required String id,
    required String title,
    required String content,
    this.imageUrl = const Value.absent(),
    required String authorId,
    required DateTime createdAt,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        content = Value(content),
        authorId = Value(authorId),
        createdAt = Value(createdAt);
  static Insertable<NewsArticle> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? imageUrl,
    Expression<String>? authorId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (imageUrl != null) 'image_url': imageUrl,
      if (authorId != null) 'author_id': authorId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NewsArticlesCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String>? content,
      Value<String?>? imageUrl,
      Value<String>? authorId,
      Value<DateTime>? createdAt,
      Value<DateTime?>? updatedAt,
      Value<int>? rowid}) {
    return NewsArticlesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      authorId: authorId ?? this.authorId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<String>(authorId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NewsArticlesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('authorId: $authorId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationsTable extends Notifications
    with TableInfo<$NotificationsTable, Notification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES users (id)'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _requestIdMeta =
      const VerificationMeta('requestId');
  @override
  late final GeneratedColumn<String> requestId = GeneratedColumn<String>(
      'request_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES requests (id)'));
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
      'is_read', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_read" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _articleIdMeta =
      const VerificationMeta('articleId');
  @override
  late final GeneratedColumn<String> articleId = GeneratedColumn<String>(
      'article_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES news_articles (id)'));
  static const VerificationMeta _threadIdMeta =
      const VerificationMeta('threadId');
  @override
  late final GeneratedColumn<String> threadId = GeneratedColumn<String>(
      'thread_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        title,
        body,
        requestId,
        isRead,
        createdAt,
        articleId,
        threadId
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notifications';
  @override
  VerificationContext validateIntegrity(Insertable<Notification> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('request_id')) {
      context.handle(_requestIdMeta,
          requestId.isAcceptableOrUnknown(data['request_id']!, _requestIdMeta));
    }
    if (data.containsKey('is_read')) {
      context.handle(_isReadMeta,
          isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('article_id')) {
      context.handle(_articleIdMeta,
          articleId.isAcceptableOrUnknown(data['article_id']!, _articleIdMeta));
    }
    if (data.containsKey('thread_id')) {
      context.handle(_threadIdMeta,
          threadId.isAcceptableOrUnknown(data['thread_id']!, _threadIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Notification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Notification(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      requestId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}request_id']),
      isRead: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_read'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      articleId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}article_id']),
      threadId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}thread_id']),
    );
  }

  @override
  $NotificationsTable createAlias(String alias) {
    return $NotificationsTable(attachedDatabase, alias);
  }
}

class Notification extends DataClass implements Insertable<Notification> {
  final int id;
  final String userId;
  final String title;
  final String body;
  final String? requestId;
  final bool isRead;
  final DateTime createdAt;
  final String? articleId;
  final String? threadId;
  const Notification(
      {required this.id,
      required this.userId,
      required this.title,
      required this.body,
      this.requestId,
      required this.isRead,
      required this.createdAt,
      this.articleId,
      this.threadId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<String>(userId);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || requestId != null) {
      map['request_id'] = Variable<String>(requestId);
    }
    map['is_read'] = Variable<bool>(isRead);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || articleId != null) {
      map['article_id'] = Variable<String>(articleId);
    }
    if (!nullToAbsent || threadId != null) {
      map['thread_id'] = Variable<String>(threadId);
    }
    return map;
  }

  NotificationsCompanion toCompanion(bool nullToAbsent) {
    return NotificationsCompanion(
      id: Value(id),
      userId: Value(userId),
      title: Value(title),
      body: Value(body),
      requestId: requestId == null && nullToAbsent
          ? const Value.absent()
          : Value(requestId),
      isRead: Value(isRead),
      createdAt: Value(createdAt),
      articleId: articleId == null && nullToAbsent
          ? const Value.absent()
          : Value(articleId),
      threadId: threadId == null && nullToAbsent
          ? const Value.absent()
          : Value(threadId),
    );
  }

  factory Notification.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Notification(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      requestId: serializer.fromJson<String?>(json['requestId']),
      isRead: serializer.fromJson<bool>(json['isRead']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      articleId: serializer.fromJson<String?>(json['articleId']),
      threadId: serializer.fromJson<String?>(json['threadId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<String>(userId),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'requestId': serializer.toJson<String?>(requestId),
      'isRead': serializer.toJson<bool>(isRead),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'articleId': serializer.toJson<String?>(articleId),
      'threadId': serializer.toJson<String?>(threadId),
    };
  }

  Notification copyWith(
          {int? id,
          String? userId,
          String? title,
          String? body,
          Value<String?> requestId = const Value.absent(),
          bool? isRead,
          DateTime? createdAt,
          Value<String?> articleId = const Value.absent(),
          Value<String?> threadId = const Value.absent()}) =>
      Notification(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        title: title ?? this.title,
        body: body ?? this.body,
        requestId: requestId.present ? requestId.value : this.requestId,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt ?? this.createdAt,
        articleId: articleId.present ? articleId.value : this.articleId,
        threadId: threadId.present ? threadId.value : this.threadId,
      );
  Notification copyWithCompanion(NotificationsCompanion data) {
    return Notification(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      requestId: data.requestId.present ? data.requestId.value : this.requestId,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      articleId: data.articleId.present ? data.articleId.value : this.articleId,
      threadId: data.threadId.present ? data.threadId.value : this.threadId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Notification(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('requestId: $requestId, ')
          ..write('isRead: $isRead, ')
          ..write('createdAt: $createdAt, ')
          ..write('articleId: $articleId, ')
          ..write('threadId: $threadId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, title, body, requestId, isRead,
      createdAt, articleId, threadId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Notification &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.body == this.body &&
          other.requestId == this.requestId &&
          other.isRead == this.isRead &&
          other.createdAt == this.createdAt &&
          other.articleId == this.articleId &&
          other.threadId == this.threadId);
}

class NotificationsCompanion extends UpdateCompanion<Notification> {
  final Value<int> id;
  final Value<String> userId;
  final Value<String> title;
  final Value<String> body;
  final Value<String?> requestId;
  final Value<bool> isRead;
  final Value<DateTime> createdAt;
  final Value<String?> articleId;
  final Value<String?> threadId;
  const NotificationsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.requestId = const Value.absent(),
    this.isRead = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.articleId = const Value.absent(),
    this.threadId = const Value.absent(),
  });
  NotificationsCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required String title,
    required String body,
    this.requestId = const Value.absent(),
    this.isRead = const Value.absent(),
    required DateTime createdAt,
    this.articleId = const Value.absent(),
    this.threadId = const Value.absent(),
  })  : userId = Value(userId),
        title = Value(title),
        body = Value(body),
        createdAt = Value(createdAt);
  static Insertable<Notification> custom({
    Expression<int>? id,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? requestId,
    Expression<bool>? isRead,
    Expression<DateTime>? createdAt,
    Expression<String>? articleId,
    Expression<String>? threadId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (requestId != null) 'request_id': requestId,
      if (isRead != null) 'is_read': isRead,
      if (createdAt != null) 'created_at': createdAt,
      if (articleId != null) 'article_id': articleId,
      if (threadId != null) 'thread_id': threadId,
    });
  }

  NotificationsCompanion copyWith(
      {Value<int>? id,
      Value<String>? userId,
      Value<String>? title,
      Value<String>? body,
      Value<String?>? requestId,
      Value<bool>? isRead,
      Value<DateTime>? createdAt,
      Value<String?>? articleId,
      Value<String?>? threadId}) {
    return NotificationsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      requestId: requestId ?? this.requestId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      articleId: articleId ?? this.articleId,
      threadId: threadId ?? this.threadId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (requestId.present) {
      map['request_id'] = Variable<String>(requestId.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (articleId.present) {
      map['article_id'] = Variable<String>(articleId.value);
    }
    if (threadId.present) {
      map['thread_id'] = Variable<String>(threadId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('requestId: $requestId, ')
          ..write('isRead: $isRead, ')
          ..write('createdAt: $createdAt, ')
          ..write('articleId: $articleId, ')
          ..write('threadId: $threadId')
          ..write(')'))
        .toString();
  }
}

class $ChatRoomsTable extends ChatRooms
    with TableInfo<$ChatRoomsTable, ChatRoom> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatRoomsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _requestIdMeta =
      const VerificationMeta('requestId');
  @override
  late final GeneratedColumn<String> requestId = GeneratedColumn<String>(
      'request_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userAMeta = const VerificationMeta('userA');
  @override
  late final GeneratedColumn<String> userA = GeneratedColumn<String>(
      'user_a', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userBMeta = const VerificationMeta('userB');
  @override
  late final GeneratedColumn<String> userB = GeneratedColumn<String>(
      'user_b', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastMessageMeta =
      const VerificationMeta('lastMessage');
  @override
  late final GeneratedColumn<String> lastMessage = GeneratedColumn<String>(
      'last_message', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastMessageAtMeta =
      const VerificationMeta('lastMessageAt');
  @override
  late final GeneratedColumn<DateTime> lastMessageAt =
      GeneratedColumn<DateTime>('last_message_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, requestId, userA, userB, lastMessage, lastMessageAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_rooms';
  @override
  VerificationContext validateIntegrity(Insertable<ChatRoom> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('request_id')) {
      context.handle(_requestIdMeta,
          requestId.isAcceptableOrUnknown(data['request_id']!, _requestIdMeta));
    } else if (isInserting) {
      context.missing(_requestIdMeta);
    }
    if (data.containsKey('user_a')) {
      context.handle(
          _userAMeta, userA.isAcceptableOrUnknown(data['user_a']!, _userAMeta));
    } else if (isInserting) {
      context.missing(_userAMeta);
    }
    if (data.containsKey('user_b')) {
      context.handle(
          _userBMeta, userB.isAcceptableOrUnknown(data['user_b']!, _userBMeta));
    } else if (isInserting) {
      context.missing(_userBMeta);
    }
    if (data.containsKey('last_message')) {
      context.handle(
          _lastMessageMeta,
          lastMessage.isAcceptableOrUnknown(
              data['last_message']!, _lastMessageMeta));
    }
    if (data.containsKey('last_message_at')) {
      context.handle(
          _lastMessageAtMeta,
          lastMessageAt.isAcceptableOrUnknown(
              data['last_message_at']!, _lastMessageAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatRoom map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatRoom(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      requestId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}request_id'])!,
      userA: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_a'])!,
      userB: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_b'])!,
      lastMessage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_message']),
      lastMessageAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_message_at']),
    );
  }

  @override
  $ChatRoomsTable createAlias(String alias) {
    return $ChatRoomsTable(attachedDatabase, alias);
  }
}

class ChatRoom extends DataClass implements Insertable<ChatRoom> {
  final String id;
  final String requestId;
  final String userA;
  final String userB;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  const ChatRoom(
      {required this.id,
      required this.requestId,
      required this.userA,
      required this.userB,
      this.lastMessage,
      this.lastMessageAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['request_id'] = Variable<String>(requestId);
    map['user_a'] = Variable<String>(userA);
    map['user_b'] = Variable<String>(userB);
    if (!nullToAbsent || lastMessage != null) {
      map['last_message'] = Variable<String>(lastMessage);
    }
    if (!nullToAbsent || lastMessageAt != null) {
      map['last_message_at'] = Variable<DateTime>(lastMessageAt);
    }
    return map;
  }

  ChatRoomsCompanion toCompanion(bool nullToAbsent) {
    return ChatRoomsCompanion(
      id: Value(id),
      requestId: Value(requestId),
      userA: Value(userA),
      userB: Value(userB),
      lastMessage: lastMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMessage),
      lastMessageAt: lastMessageAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMessageAt),
    );
  }

  factory ChatRoom.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatRoom(
      id: serializer.fromJson<String>(json['id']),
      requestId: serializer.fromJson<String>(json['requestId']),
      userA: serializer.fromJson<String>(json['userA']),
      userB: serializer.fromJson<String>(json['userB']),
      lastMessage: serializer.fromJson<String?>(json['lastMessage']),
      lastMessageAt: serializer.fromJson<DateTime?>(json['lastMessageAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'requestId': serializer.toJson<String>(requestId),
      'userA': serializer.toJson<String>(userA),
      'userB': serializer.toJson<String>(userB),
      'lastMessage': serializer.toJson<String?>(lastMessage),
      'lastMessageAt': serializer.toJson<DateTime?>(lastMessageAt),
    };
  }

  ChatRoom copyWith(
          {String? id,
          String? requestId,
          String? userA,
          String? userB,
          Value<String?> lastMessage = const Value.absent(),
          Value<DateTime?> lastMessageAt = const Value.absent()}) =>
      ChatRoom(
        id: id ?? this.id,
        requestId: requestId ?? this.requestId,
        userA: userA ?? this.userA,
        userB: userB ?? this.userB,
        lastMessage: lastMessage.present ? lastMessage.value : this.lastMessage,
        lastMessageAt:
            lastMessageAt.present ? lastMessageAt.value : this.lastMessageAt,
      );
  ChatRoom copyWithCompanion(ChatRoomsCompanion data) {
    return ChatRoom(
      id: data.id.present ? data.id.value : this.id,
      requestId: data.requestId.present ? data.requestId.value : this.requestId,
      userA: data.userA.present ? data.userA.value : this.userA,
      userB: data.userB.present ? data.userB.value : this.userB,
      lastMessage:
          data.lastMessage.present ? data.lastMessage.value : this.lastMessage,
      lastMessageAt: data.lastMessageAt.present
          ? data.lastMessageAt.value
          : this.lastMessageAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatRoom(')
          ..write('id: $id, ')
          ..write('requestId: $requestId, ')
          ..write('userA: $userA, ')
          ..write('userB: $userB, ')
          ..write('lastMessage: $lastMessage, ')
          ..write('lastMessageAt: $lastMessageAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, requestId, userA, userB, lastMessage, lastMessageAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatRoom &&
          other.id == this.id &&
          other.requestId == this.requestId &&
          other.userA == this.userA &&
          other.userB == this.userB &&
          other.lastMessage == this.lastMessage &&
          other.lastMessageAt == this.lastMessageAt);
}

class ChatRoomsCompanion extends UpdateCompanion<ChatRoom> {
  final Value<String> id;
  final Value<String> requestId;
  final Value<String> userA;
  final Value<String> userB;
  final Value<String?> lastMessage;
  final Value<DateTime?> lastMessageAt;
  final Value<int> rowid;
  const ChatRoomsCompanion({
    this.id = const Value.absent(),
    this.requestId = const Value.absent(),
    this.userA = const Value.absent(),
    this.userB = const Value.absent(),
    this.lastMessage = const Value.absent(),
    this.lastMessageAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatRoomsCompanion.insert({
    required String id,
    required String requestId,
    required String userA,
    required String userB,
    this.lastMessage = const Value.absent(),
    this.lastMessageAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        requestId = Value(requestId),
        userA = Value(userA),
        userB = Value(userB);
  static Insertable<ChatRoom> custom({
    Expression<String>? id,
    Expression<String>? requestId,
    Expression<String>? userA,
    Expression<String>? userB,
    Expression<String>? lastMessage,
    Expression<DateTime>? lastMessageAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (requestId != null) 'request_id': requestId,
      if (userA != null) 'user_a': userA,
      if (userB != null) 'user_b': userB,
      if (lastMessage != null) 'last_message': lastMessage,
      if (lastMessageAt != null) 'last_message_at': lastMessageAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatRoomsCompanion copyWith(
      {Value<String>? id,
      Value<String>? requestId,
      Value<String>? userA,
      Value<String>? userB,
      Value<String?>? lastMessage,
      Value<DateTime?>? lastMessageAt,
      Value<int>? rowid}) {
    return ChatRoomsCompanion(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      userA: userA ?? this.userA,
      userB: userB ?? this.userB,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (requestId.present) {
      map['request_id'] = Variable<String>(requestId.value);
    }
    if (userA.present) {
      map['user_a'] = Variable<String>(userA.value);
    }
    if (userB.present) {
      map['user_b'] = Variable<String>(userB.value);
    }
    if (lastMessage.present) {
      map['last_message'] = Variable<String>(lastMessage.value);
    }
    if (lastMessageAt.present) {
      map['last_message_at'] = Variable<DateTime>(lastMessageAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatRoomsCompanion(')
          ..write('id: $id, ')
          ..write('requestId: $requestId, ')
          ..write('userA: $userA, ')
          ..write('userB: $userB, ')
          ..write('lastMessage: $lastMessage, ')
          ..write('lastMessageAt: $lastMessageAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatMessagesTable extends ChatMessages
    with TableInfo<$ChatMessagesTable, ChatMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _supabaseIdMeta =
      const VerificationMeta('supabaseId');
  @override
  late final GeneratedColumn<String> supabaseId = GeneratedColumn<String>(
      'supabase_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _roomIdMeta = const VerificationMeta('roomId');
  @override
  late final GeneratedColumn<String> roomId = GeneratedColumn<String>(
      'room_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES chat_rooms (id)'));
  static const VerificationMeta _senderIdMeta =
      const VerificationMeta('senderId');
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
      'sender_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _imageUrlMeta =
      const VerificationMeta('imageUrl');
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
      'image_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _videoUrlMeta =
      const VerificationMeta('videoUrl');
  @override
  late final GeneratedColumn<String> videoUrl = GeneratedColumn<String>(
      'video_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _messageTypeMeta =
      const VerificationMeta('messageType');
  @override
  late final GeneratedColumn<String> messageType = GeneratedColumn<String>(
      'message_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('text'));
  static const VerificationMeta _isContractAcceptedMeta =
      const VerificationMeta('isContractAccepted');
  @override
  late final GeneratedColumn<bool> isContractAccepted = GeneratedColumn<bool>(
      'is_contract_accepted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_contract_accepted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isContractRejectedMeta =
      const VerificationMeta('isContractRejected');
  @override
  late final GeneratedColumn<bool> isContractRejected = GeneratedColumn<bool>(
      'is_contract_rejected', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_contract_rejected" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
      'is_read', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_read" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        supabaseId,
        roomId,
        senderId,
        content,
        imageUrl,
        videoUrl,
        messageType,
        isContractAccepted,
        isContractRejected,
        isRead,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_messages';
  @override
  VerificationContext validateIntegrity(Insertable<ChatMessage> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('supabase_id')) {
      context.handle(
          _supabaseIdMeta,
          supabaseId.isAcceptableOrUnknown(
              data['supabase_id']!, _supabaseIdMeta));
    }
    if (data.containsKey('room_id')) {
      context.handle(_roomIdMeta,
          roomId.isAcceptableOrUnknown(data['room_id']!, _roomIdMeta));
    } else if (isInserting) {
      context.missing(_roomIdMeta);
    }
    if (data.containsKey('sender_id')) {
      context.handle(_senderIdMeta,
          senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta));
    } else if (isInserting) {
      context.missing(_senderIdMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    }
    if (data.containsKey('image_url')) {
      context.handle(_imageUrlMeta,
          imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta));
    }
    if (data.containsKey('video_url')) {
      context.handle(_videoUrlMeta,
          videoUrl.isAcceptableOrUnknown(data['video_url']!, _videoUrlMeta));
    }
    if (data.containsKey('message_type')) {
      context.handle(
          _messageTypeMeta,
          messageType.isAcceptableOrUnknown(
              data['message_type']!, _messageTypeMeta));
    }
    if (data.containsKey('is_contract_accepted')) {
      context.handle(
          _isContractAcceptedMeta,
          isContractAccepted.isAcceptableOrUnknown(
              data['is_contract_accepted']!, _isContractAcceptedMeta));
    }
    if (data.containsKey('is_contract_rejected')) {
      context.handle(
          _isContractRejectedMeta,
          isContractRejected.isAcceptableOrUnknown(
              data['is_contract_rejected']!, _isContractRejectedMeta));
    }
    if (data.containsKey('is_read')) {
      context.handle(_isReadMeta,
          isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatMessage(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      supabaseId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}supabase_id']),
      roomId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}room_id'])!,
      senderId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sender_id'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content']),
      imageUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_url']),
      videoUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}video_url']),
      messageType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message_type'])!,
      isContractAccepted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_contract_accepted'])!,
      isContractRejected: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_contract_rejected'])!,
      isRead: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_read'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $ChatMessagesTable createAlias(String alias) {
    return $ChatMessagesTable(attachedDatabase, alias);
  }
}

class ChatMessage extends DataClass implements Insertable<ChatMessage> {
  final int id;
  final String? supabaseId;
  final String roomId;
  final String senderId;
  final String? content;
  final String? imageUrl;
  final String? videoUrl;
  final String messageType;
  final bool isContractAccepted;
  final bool isContractRejected;
  final bool isRead;
  final DateTime createdAt;
  const ChatMessage(
      {required this.id,
      this.supabaseId,
      required this.roomId,
      required this.senderId,
      this.content,
      this.imageUrl,
      this.videoUrl,
      required this.messageType,
      required this.isContractAccepted,
      required this.isContractRejected,
      required this.isRead,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || supabaseId != null) {
      map['supabase_id'] = Variable<String>(supabaseId);
    }
    map['room_id'] = Variable<String>(roomId);
    map['sender_id'] = Variable<String>(senderId);
    if (!nullToAbsent || content != null) {
      map['content'] = Variable<String>(content);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || videoUrl != null) {
      map['video_url'] = Variable<String>(videoUrl);
    }
    map['message_type'] = Variable<String>(messageType);
    map['is_contract_accepted'] = Variable<bool>(isContractAccepted);
    map['is_contract_rejected'] = Variable<bool>(isContractRejected);
    map['is_read'] = Variable<bool>(isRead);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ChatMessagesCompanion toCompanion(bool nullToAbsent) {
    return ChatMessagesCompanion(
      id: Value(id),
      supabaseId: supabaseId == null && nullToAbsent
          ? const Value.absent()
          : Value(supabaseId),
      roomId: Value(roomId),
      senderId: Value(senderId),
      content: content == null && nullToAbsent
          ? const Value.absent()
          : Value(content),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      videoUrl: videoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(videoUrl),
      messageType: Value(messageType),
      isContractAccepted: Value(isContractAccepted),
      isContractRejected: Value(isContractRejected),
      isRead: Value(isRead),
      createdAt: Value(createdAt),
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatMessage(
      id: serializer.fromJson<int>(json['id']),
      supabaseId: serializer.fromJson<String?>(json['supabaseId']),
      roomId: serializer.fromJson<String>(json['roomId']),
      senderId: serializer.fromJson<String>(json['senderId']),
      content: serializer.fromJson<String?>(json['content']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      videoUrl: serializer.fromJson<String?>(json['videoUrl']),
      messageType: serializer.fromJson<String>(json['messageType']),
      isContractAccepted: serializer.fromJson<bool>(json['isContractAccepted']),
      isContractRejected: serializer.fromJson<bool>(json['isContractRejected']),
      isRead: serializer.fromJson<bool>(json['isRead']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'supabaseId': serializer.toJson<String?>(supabaseId),
      'roomId': serializer.toJson<String>(roomId),
      'senderId': serializer.toJson<String>(senderId),
      'content': serializer.toJson<String?>(content),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'videoUrl': serializer.toJson<String?>(videoUrl),
      'messageType': serializer.toJson<String>(messageType),
      'isContractAccepted': serializer.toJson<bool>(isContractAccepted),
      'isContractRejected': serializer.toJson<bool>(isContractRejected),
      'isRead': serializer.toJson<bool>(isRead),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ChatMessage copyWith(
          {int? id,
          Value<String?> supabaseId = const Value.absent(),
          String? roomId,
          String? senderId,
          Value<String?> content = const Value.absent(),
          Value<String?> imageUrl = const Value.absent(),
          Value<String?> videoUrl = const Value.absent(),
          String? messageType,
          bool? isContractAccepted,
          bool? isContractRejected,
          bool? isRead,
          DateTime? createdAt}) =>
      ChatMessage(
        id: id ?? this.id,
        supabaseId: supabaseId.present ? supabaseId.value : this.supabaseId,
        roomId: roomId ?? this.roomId,
        senderId: senderId ?? this.senderId,
        content: content.present ? content.value : this.content,
        imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
        videoUrl: videoUrl.present ? videoUrl.value : this.videoUrl,
        messageType: messageType ?? this.messageType,
        isContractAccepted: isContractAccepted ?? this.isContractAccepted,
        isContractRejected: isContractRejected ?? this.isContractRejected,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt ?? this.createdAt,
      );
  ChatMessage copyWithCompanion(ChatMessagesCompanion data) {
    return ChatMessage(
      id: data.id.present ? data.id.value : this.id,
      supabaseId:
          data.supabaseId.present ? data.supabaseId.value : this.supabaseId,
      roomId: data.roomId.present ? data.roomId.value : this.roomId,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      content: data.content.present ? data.content.value : this.content,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      videoUrl: data.videoUrl.present ? data.videoUrl.value : this.videoUrl,
      messageType:
          data.messageType.present ? data.messageType.value : this.messageType,
      isContractAccepted: data.isContractAccepted.present
          ? data.isContractAccepted.value
          : this.isContractAccepted,
      isContractRejected: data.isContractRejected.present
          ? data.isContractRejected.value
          : this.isContractRejected,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessage(')
          ..write('id: $id, ')
          ..write('supabaseId: $supabaseId, ')
          ..write('roomId: $roomId, ')
          ..write('senderId: $senderId, ')
          ..write('content: $content, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('messageType: $messageType, ')
          ..write('isContractAccepted: $isContractAccepted, ')
          ..write('isContractRejected: $isContractRejected, ')
          ..write('isRead: $isRead, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      supabaseId,
      roomId,
      senderId,
      content,
      imageUrl,
      videoUrl,
      messageType,
      isContractAccepted,
      isContractRejected,
      isRead,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatMessage &&
          other.id == this.id &&
          other.supabaseId == this.supabaseId &&
          other.roomId == this.roomId &&
          other.senderId == this.senderId &&
          other.content == this.content &&
          other.imageUrl == this.imageUrl &&
          other.videoUrl == this.videoUrl &&
          other.messageType == this.messageType &&
          other.isContractAccepted == this.isContractAccepted &&
          other.isContractRejected == this.isContractRejected &&
          other.isRead == this.isRead &&
          other.createdAt == this.createdAt);
}

class ChatMessagesCompanion extends UpdateCompanion<ChatMessage> {
  final Value<int> id;
  final Value<String?> supabaseId;
  final Value<String> roomId;
  final Value<String> senderId;
  final Value<String?> content;
  final Value<String?> imageUrl;
  final Value<String?> videoUrl;
  final Value<String> messageType;
  final Value<bool> isContractAccepted;
  final Value<bool> isContractRejected;
  final Value<bool> isRead;
  final Value<DateTime> createdAt;
  const ChatMessagesCompanion({
    this.id = const Value.absent(),
    this.supabaseId = const Value.absent(),
    this.roomId = const Value.absent(),
    this.senderId = const Value.absent(),
    this.content = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.videoUrl = const Value.absent(),
    this.messageType = const Value.absent(),
    this.isContractAccepted = const Value.absent(),
    this.isContractRejected = const Value.absent(),
    this.isRead = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ChatMessagesCompanion.insert({
    this.id = const Value.absent(),
    this.supabaseId = const Value.absent(),
    required String roomId,
    required String senderId,
    this.content = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.videoUrl = const Value.absent(),
    this.messageType = const Value.absent(),
    this.isContractAccepted = const Value.absent(),
    this.isContractRejected = const Value.absent(),
    this.isRead = const Value.absent(),
    required DateTime createdAt,
  })  : roomId = Value(roomId),
        senderId = Value(senderId),
        createdAt = Value(createdAt);
  static Insertable<ChatMessage> custom({
    Expression<int>? id,
    Expression<String>? supabaseId,
    Expression<String>? roomId,
    Expression<String>? senderId,
    Expression<String>? content,
    Expression<String>? imageUrl,
    Expression<String>? videoUrl,
    Expression<String>? messageType,
    Expression<bool>? isContractAccepted,
    Expression<bool>? isContractRejected,
    Expression<bool>? isRead,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (supabaseId != null) 'supabase_id': supabaseId,
      if (roomId != null) 'room_id': roomId,
      if (senderId != null) 'sender_id': senderId,
      if (content != null) 'content': content,
      if (imageUrl != null) 'image_url': imageUrl,
      if (videoUrl != null) 'video_url': videoUrl,
      if (messageType != null) 'message_type': messageType,
      if (isContractAccepted != null)
        'is_contract_accepted': isContractAccepted,
      if (isContractRejected != null)
        'is_contract_rejected': isContractRejected,
      if (isRead != null) 'is_read': isRead,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ChatMessagesCompanion copyWith(
      {Value<int>? id,
      Value<String?>? supabaseId,
      Value<String>? roomId,
      Value<String>? senderId,
      Value<String?>? content,
      Value<String?>? imageUrl,
      Value<String?>? videoUrl,
      Value<String>? messageType,
      Value<bool>? isContractAccepted,
      Value<bool>? isContractRejected,
      Value<bool>? isRead,
      Value<DateTime>? createdAt}) {
    return ChatMessagesCompanion(
      id: id ?? this.id,
      supabaseId: supabaseId ?? this.supabaseId,
      roomId: roomId ?? this.roomId,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      messageType: messageType ?? this.messageType,
      isContractAccepted: isContractAccepted ?? this.isContractAccepted,
      isContractRejected: isContractRejected ?? this.isContractRejected,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (supabaseId.present) {
      map['supabase_id'] = Variable<String>(supabaseId.value);
    }
    if (roomId.present) {
      map['room_id'] = Variable<String>(roomId.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (videoUrl.present) {
      map['video_url'] = Variable<String>(videoUrl.value);
    }
    if (messageType.present) {
      map['message_type'] = Variable<String>(messageType.value);
    }
    if (isContractAccepted.present) {
      map['is_contract_accepted'] = Variable<bool>(isContractAccepted.value);
    }
    if (isContractRejected.present) {
      map['is_contract_rejected'] = Variable<bool>(isContractRejected.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessagesCompanion(')
          ..write('id: $id, ')
          ..write('supabaseId: $supabaseId, ')
          ..write('roomId: $roomId, ')
          ..write('senderId: $senderId, ')
          ..write('content: $content, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('messageType: $messageType, ')
          ..write('isContractAccepted: $isContractAccepted, ')
          ..write('isContractRejected: $isContractRejected, ')
          ..write('isRead: $isRead, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ReportsTable extends Reports with TableInfo<$ReportsTable, Report> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _requestIdMeta =
      const VerificationMeta('requestId');
  @override
  late final GeneratedColumn<String> requestId = GeneratedColumn<String>(
      'request_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _reporterIdMeta =
      const VerificationMeta('reporterId');
  @override
  late final GeneratedColumn<String> reporterId = GeneratedColumn<String>(
      'reporter_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _reportedUserIdMeta =
      const VerificationMeta('reportedUserId');
  @override
  late final GeneratedColumn<String> reportedUserId = GeneratedColumn<String>(
      'reported_user_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _forumThreadIdMeta =
      const VerificationMeta('forumThreadId');
  @override
  late final GeneratedColumn<String> forumThreadId = GeneratedColumn<String>(
      'forum_thread_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _forumReplyIdMeta =
      const VerificationMeta('forumReplyId');
  @override
  late final GeneratedColumn<String> forumReplyId = GeneratedColumn<String>(
      'forum_reply_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
      'reason', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('open'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        requestId,
        reporterId,
        reportedUserId,
        forumThreadId,
        forumReplyId,
        reason,
        status,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reports';
  @override
  VerificationContext validateIntegrity(Insertable<Report> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('request_id')) {
      context.handle(_requestIdMeta,
          requestId.isAcceptableOrUnknown(data['request_id']!, _requestIdMeta));
    }
    if (data.containsKey('reporter_id')) {
      context.handle(
          _reporterIdMeta,
          reporterId.isAcceptableOrUnknown(
              data['reporter_id']!, _reporterIdMeta));
    } else if (isInserting) {
      context.missing(_reporterIdMeta);
    }
    if (data.containsKey('reported_user_id')) {
      context.handle(
          _reportedUserIdMeta,
          reportedUserId.isAcceptableOrUnknown(
              data['reported_user_id']!, _reportedUserIdMeta));
    }
    if (data.containsKey('forum_thread_id')) {
      context.handle(
          _forumThreadIdMeta,
          forumThreadId.isAcceptableOrUnknown(
              data['forum_thread_id']!, _forumThreadIdMeta));
    }
    if (data.containsKey('forum_reply_id')) {
      context.handle(
          _forumReplyIdMeta,
          forumReplyId.isAcceptableOrUnknown(
              data['forum_reply_id']!, _forumReplyIdMeta));
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta,
          reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Report map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Report(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      requestId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}request_id']),
      reporterId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reporter_id'])!,
      reportedUserId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}reported_user_id']),
      forumThreadId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}forum_thread_id']),
      forumReplyId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}forum_reply_id']),
      reason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reason'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $ReportsTable createAlias(String alias) {
    return $ReportsTable(attachedDatabase, alias);
  }
}

class Report extends DataClass implements Insertable<Report> {
  final int id;
  final String? requestId;
  final String reporterId;
  final String? reportedUserId;
  final String? forumThreadId;
  final String? forumReplyId;
  final String reason;
  final String status;
  final DateTime createdAt;
  const Report(
      {required this.id,
      this.requestId,
      required this.reporterId,
      this.reportedUserId,
      this.forumThreadId,
      this.forumReplyId,
      required this.reason,
      required this.status,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || requestId != null) {
      map['request_id'] = Variable<String>(requestId);
    }
    map['reporter_id'] = Variable<String>(reporterId);
    if (!nullToAbsent || reportedUserId != null) {
      map['reported_user_id'] = Variable<String>(reportedUserId);
    }
    if (!nullToAbsent || forumThreadId != null) {
      map['forum_thread_id'] = Variable<String>(forumThreadId);
    }
    if (!nullToAbsent || forumReplyId != null) {
      map['forum_reply_id'] = Variable<String>(forumReplyId);
    }
    map['reason'] = Variable<String>(reason);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ReportsCompanion toCompanion(bool nullToAbsent) {
    return ReportsCompanion(
      id: Value(id),
      requestId: requestId == null && nullToAbsent
          ? const Value.absent()
          : Value(requestId),
      reporterId: Value(reporterId),
      reportedUserId: reportedUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(reportedUserId),
      forumThreadId: forumThreadId == null && nullToAbsent
          ? const Value.absent()
          : Value(forumThreadId),
      forumReplyId: forumReplyId == null && nullToAbsent
          ? const Value.absent()
          : Value(forumReplyId),
      reason: Value(reason),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory Report.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Report(
      id: serializer.fromJson<int>(json['id']),
      requestId: serializer.fromJson<String?>(json['requestId']),
      reporterId: serializer.fromJson<String>(json['reporterId']),
      reportedUserId: serializer.fromJson<String?>(json['reportedUserId']),
      forumThreadId: serializer.fromJson<String?>(json['forumThreadId']),
      forumReplyId: serializer.fromJson<String?>(json['forumReplyId']),
      reason: serializer.fromJson<String>(json['reason']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'requestId': serializer.toJson<String?>(requestId),
      'reporterId': serializer.toJson<String>(reporterId),
      'reportedUserId': serializer.toJson<String?>(reportedUserId),
      'forumThreadId': serializer.toJson<String?>(forumThreadId),
      'forumReplyId': serializer.toJson<String?>(forumReplyId),
      'reason': serializer.toJson<String>(reason),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Report copyWith(
          {int? id,
          Value<String?> requestId = const Value.absent(),
          String? reporterId,
          Value<String?> reportedUserId = const Value.absent(),
          Value<String?> forumThreadId = const Value.absent(),
          Value<String?> forumReplyId = const Value.absent(),
          String? reason,
          String? status,
          DateTime? createdAt}) =>
      Report(
        id: id ?? this.id,
        requestId: requestId.present ? requestId.value : this.requestId,
        reporterId: reporterId ?? this.reporterId,
        reportedUserId:
            reportedUserId.present ? reportedUserId.value : this.reportedUserId,
        forumThreadId:
            forumThreadId.present ? forumThreadId.value : this.forumThreadId,
        forumReplyId:
            forumReplyId.present ? forumReplyId.value : this.forumReplyId,
        reason: reason ?? this.reason,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
      );
  Report copyWithCompanion(ReportsCompanion data) {
    return Report(
      id: data.id.present ? data.id.value : this.id,
      requestId: data.requestId.present ? data.requestId.value : this.requestId,
      reporterId:
          data.reporterId.present ? data.reporterId.value : this.reporterId,
      reportedUserId: data.reportedUserId.present
          ? data.reportedUserId.value
          : this.reportedUserId,
      forumThreadId: data.forumThreadId.present
          ? data.forumThreadId.value
          : this.forumThreadId,
      forumReplyId: data.forumReplyId.present
          ? data.forumReplyId.value
          : this.forumReplyId,
      reason: data.reason.present ? data.reason.value : this.reason,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Report(')
          ..write('id: $id, ')
          ..write('requestId: $requestId, ')
          ..write('reporterId: $reporterId, ')
          ..write('reportedUserId: $reportedUserId, ')
          ..write('forumThreadId: $forumThreadId, ')
          ..write('forumReplyId: $forumReplyId, ')
          ..write('reason: $reason, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, requestId, reporterId, reportedUserId,
      forumThreadId, forumReplyId, reason, status, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Report &&
          other.id == this.id &&
          other.requestId == this.requestId &&
          other.reporterId == this.reporterId &&
          other.reportedUserId == this.reportedUserId &&
          other.forumThreadId == this.forumThreadId &&
          other.forumReplyId == this.forumReplyId &&
          other.reason == this.reason &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class ReportsCompanion extends UpdateCompanion<Report> {
  final Value<int> id;
  final Value<String?> requestId;
  final Value<String> reporterId;
  final Value<String?> reportedUserId;
  final Value<String?> forumThreadId;
  final Value<String?> forumReplyId;
  final Value<String> reason;
  final Value<String> status;
  final Value<DateTime> createdAt;
  const ReportsCompanion({
    this.id = const Value.absent(),
    this.requestId = const Value.absent(),
    this.reporterId = const Value.absent(),
    this.reportedUserId = const Value.absent(),
    this.forumThreadId = const Value.absent(),
    this.forumReplyId = const Value.absent(),
    this.reason = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ReportsCompanion.insert({
    this.id = const Value.absent(),
    this.requestId = const Value.absent(),
    required String reporterId,
    this.reportedUserId = const Value.absent(),
    this.forumThreadId = const Value.absent(),
    this.forumReplyId = const Value.absent(),
    required String reason,
    this.status = const Value.absent(),
    required DateTime createdAt,
  })  : reporterId = Value(reporterId),
        reason = Value(reason),
        createdAt = Value(createdAt);
  static Insertable<Report> custom({
    Expression<int>? id,
    Expression<String>? requestId,
    Expression<String>? reporterId,
    Expression<String>? reportedUserId,
    Expression<String>? forumThreadId,
    Expression<String>? forumReplyId,
    Expression<String>? reason,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (requestId != null) 'request_id': requestId,
      if (reporterId != null) 'reporter_id': reporterId,
      if (reportedUserId != null) 'reported_user_id': reportedUserId,
      if (forumThreadId != null) 'forum_thread_id': forumThreadId,
      if (forumReplyId != null) 'forum_reply_id': forumReplyId,
      if (reason != null) 'reason': reason,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ReportsCompanion copyWith(
      {Value<int>? id,
      Value<String?>? requestId,
      Value<String>? reporterId,
      Value<String?>? reportedUserId,
      Value<String?>? forumThreadId,
      Value<String?>? forumReplyId,
      Value<String>? reason,
      Value<String>? status,
      Value<DateTime>? createdAt}) {
    return ReportsCompanion(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      reporterId: reporterId ?? this.reporterId,
      reportedUserId: reportedUserId ?? this.reportedUserId,
      forumThreadId: forumThreadId ?? this.forumThreadId,
      forumReplyId: forumReplyId ?? this.forumReplyId,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (requestId.present) {
      map['request_id'] = Variable<String>(requestId.value);
    }
    if (reporterId.present) {
      map['reporter_id'] = Variable<String>(reporterId.value);
    }
    if (reportedUserId.present) {
      map['reported_user_id'] = Variable<String>(reportedUserId.value);
    }
    if (forumThreadId.present) {
      map['forum_thread_id'] = Variable<String>(forumThreadId.value);
    }
    if (forumReplyId.present) {
      map['forum_reply_id'] = Variable<String>(forumReplyId.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReportsCompanion(')
          ..write('id: $id, ')
          ..write('requestId: $requestId, ')
          ..write('reporterId: $reporterId, ')
          ..write('reportedUserId: $reportedUserId, ')
          ..write('forumThreadId: $forumThreadId, ')
          ..write('forumReplyId: $forumReplyId, ')
          ..write('reason: $reason, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $RequestsTable requests = $RequestsTable(this);
  late final $SponsoredAdsTable sponsoredAds = $SponsoredAdsTable(this);
  late final $RatingsTable ratings = $RatingsTable(this);
  late final $AdRatingsTable adRatings = $AdRatingsTable(this);
  late final $JobApplicationsTable jobApplications =
      $JobApplicationsTable(this);
  late final $NewsArticlesTable newsArticles = $NewsArticlesTable(this);
  late final $NotificationsTable notifications = $NotificationsTable(this);
  late final $ChatRoomsTable chatRooms = $ChatRoomsTable(this);
  late final $ChatMessagesTable chatMessages = $ChatMessagesTable(this);
  late final $ReportsTable reports = $ReportsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        users,
        requests,
        sponsoredAds,
        ratings,
        adRatings,
        jobApplications,
        newsArticles,
        notifications,
        chatRooms,
        chatMessages,
        reports
      ];
}

typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  required String id,
  required String name,
  required String email,
  required String hashedPassword,
  Value<String?> location,
  Value<String?> phone,
  Value<String?> profilePicturePath,
  Value<String?> bio,
  Value<bool> isAdmin,
  Value<DateTime?> bannedUntil,
  Value<DateTime?> createdAt,
  Value<int> rowid,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> email,
  Value<String> hashedPassword,
  Value<String?> location,
  Value<String?> phone,
  Value<String?> profilePicturePath,
  Value<String?> bio,
  Value<bool> isAdmin,
  Value<DateTime?> bannedUntil,
  Value<DateTime?> createdAt,
  Value<int> rowid,
});

class $$UsersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UsersTable,
    User,
    $$UsersTableFilterComposer,
    $$UsersTableOrderingComposer,
    $$UsersTableCreateCompanionBuilder,
    $$UsersTableUpdateCompanionBuilder> {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$UsersTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$UsersTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> email = const Value.absent(),
            Value<String> hashedPassword = const Value.absent(),
            Value<String?> location = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> profilePicturePath = const Value.absent(),
            Value<String?> bio = const Value.absent(),
            Value<bool> isAdmin = const Value.absent(),
            Value<DateTime?> bannedUntil = const Value.absent(),
            Value<DateTime?> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UsersCompanion(
            id: id,
            name: name,
            email: email,
            hashedPassword: hashedPassword,
            location: location,
            phone: phone,
            profilePicturePath: profilePicturePath,
            bio: bio,
            isAdmin: isAdmin,
            bannedUntil: bannedUntil,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String email,
            required String hashedPassword,
            Value<String?> location = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> profilePicturePath = const Value.absent(),
            Value<String?> bio = const Value.absent(),
            Value<bool> isAdmin = const Value.absent(),
            Value<DateTime?> bannedUntil = const Value.absent(),
            Value<DateTime?> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UsersCompanion.insert(
            id: id,
            name: name,
            email: email,
            hashedPassword: hashedPassword,
            location: location,
            phone: phone,
            profilePicturePath: profilePicturePath,
            bio: bio,
            isAdmin: isAdmin,
            bannedUntil: bannedUntil,
            createdAt: createdAt,
            rowid: rowid,
          ),
        ));
}

class $$UsersTableFilterComposer
    extends FilterComposer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get email => $state.composableBuilder(
      column: $state.table.email,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get hashedPassword => $state.composableBuilder(
      column: $state.table.hashedPassword,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get location => $state.composableBuilder(
      column: $state.table.location,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get phone => $state.composableBuilder(
      column: $state.table.phone,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get profilePicturePath => $state.composableBuilder(
      column: $state.table.profilePicturePath,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get bio => $state.composableBuilder(
      column: $state.table.bio,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isAdmin => $state.composableBuilder(
      column: $state.table.isAdmin,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get bannedUntil => $state.composableBuilder(
      column: $state.table.bannedUntil,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ComposableFilter adRatingsRefs(
      ComposableFilter Function($$AdRatingsTableFilterComposer f) f) {
    final $$AdRatingsTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $state.db.adRatings,
        getReferencedColumn: (t) => t.raterUserId,
        builder: (joinBuilder, parentComposers) =>
            $$AdRatingsTableFilterComposer(ComposerState(
                $state.db, $state.db.adRatings, joinBuilder, parentComposers)));
    return f(composer);
  }

  ComposableFilter jobApplicationsRefs(
      ComposableFilter Function($$JobApplicationsTableFilterComposer f) f) {
    final $$JobApplicationsTableFilterComposer composer =
        $state.composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $state.db.jobApplications,
            getReferencedColumn: (t) => t.applicantId,
            builder: (joinBuilder, parentComposers) =>
                $$JobApplicationsTableFilterComposer(ComposerState($state.db,
                    $state.db.jobApplications, joinBuilder, parentComposers)));
    return f(composer);
  }

  ComposableFilter newsArticlesRefs(
      ComposableFilter Function($$NewsArticlesTableFilterComposer f) f) {
    final $$NewsArticlesTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $state.db.newsArticles,
        getReferencedColumn: (t) => t.authorId,
        builder: (joinBuilder, parentComposers) =>
            $$NewsArticlesTableFilterComposer(ComposerState($state.db,
                $state.db.newsArticles, joinBuilder, parentComposers)));
    return f(composer);
  }

  ComposableFilter notificationsRefs(
      ComposableFilter Function($$NotificationsTableFilterComposer f) f) {
    final $$NotificationsTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $state.db.notifications,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder, parentComposers) =>
            $$NotificationsTableFilterComposer(ComposerState($state.db,
                $state.db.notifications, joinBuilder, parentComposers)));
    return f(composer);
  }
}

class $$UsersTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get email => $state.composableBuilder(
      column: $state.table.email,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get hashedPassword => $state.composableBuilder(
      column: $state.table.hashedPassword,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get location => $state.composableBuilder(
      column: $state.table.location,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get phone => $state.composableBuilder(
      column: $state.table.phone,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get profilePicturePath => $state.composableBuilder(
      column: $state.table.profilePicturePath,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get bio => $state.composableBuilder(
      column: $state.table.bio,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isAdmin => $state.composableBuilder(
      column: $state.table.isAdmin,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get bannedUntil => $state.composableBuilder(
      column: $state.table.bannedUntil,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$RequestsTableCreateCompanionBuilder = RequestsCompanion Function({
  required String id,
  required String title,
  Value<String?> body,
  required String location,
  required String price,
  required String uploadedBy,
  required DateTime createdAt,
  Value<DateTime?> expiresAt,
  Value<bool> isSponsored,
  Value<String?> contactPreference,
  Value<String?> imagePath,
  Value<String> status,
  Value<String?> fixerId,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<String?> category,
  Value<String> type,
  Value<bool> isEmergency,
  Value<int> rowid,
});
typedef $$RequestsTableUpdateCompanionBuilder = RequestsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String?> body,
  Value<String> location,
  Value<String> price,
  Value<String> uploadedBy,
  Value<DateTime> createdAt,
  Value<DateTime?> expiresAt,
  Value<bool> isSponsored,
  Value<String?> contactPreference,
  Value<String?> imagePath,
  Value<String> status,
  Value<String?> fixerId,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<String?> category,
  Value<String> type,
  Value<bool> isEmergency,
  Value<int> rowid,
});

class $$RequestsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RequestsTable,
    Request,
    $$RequestsTableFilterComposer,
    $$RequestsTableOrderingComposer,
    $$RequestsTableCreateCompanionBuilder,
    $$RequestsTableUpdateCompanionBuilder> {
  $$RequestsTableTableManager(_$AppDatabase db, $RequestsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$RequestsTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$RequestsTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String?> body = const Value.absent(),
            Value<String> location = const Value.absent(),
            Value<String> price = const Value.absent(),
            Value<String> uploadedBy = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> expiresAt = const Value.absent(),
            Value<bool> isSponsored = const Value.absent(),
            Value<String?> contactPreference = const Value.absent(),
            Value<String?> imagePath = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> fixerId = const Value.absent(),
            Value<double?> latitude = const Value.absent(),
            Value<double?> longitude = const Value.absent(),
            Value<String?> category = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<bool> isEmergency = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RequestsCompanion(
            id: id,
            title: title,
            body: body,
            location: location,
            price: price,
            uploadedBy: uploadedBy,
            createdAt: createdAt,
            expiresAt: expiresAt,
            isSponsored: isSponsored,
            contactPreference: contactPreference,
            imagePath: imagePath,
            status: status,
            fixerId: fixerId,
            latitude: latitude,
            longitude: longitude,
            category: category,
            type: type,
            isEmergency: isEmergency,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            Value<String?> body = const Value.absent(),
            required String location,
            required String price,
            required String uploadedBy,
            required DateTime createdAt,
            Value<DateTime?> expiresAt = const Value.absent(),
            Value<bool> isSponsored = const Value.absent(),
            Value<String?> contactPreference = const Value.absent(),
            Value<String?> imagePath = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> fixerId = const Value.absent(),
            Value<double?> latitude = const Value.absent(),
            Value<double?> longitude = const Value.absent(),
            Value<String?> category = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<bool> isEmergency = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RequestsCompanion.insert(
            id: id,
            title: title,
            body: body,
            location: location,
            price: price,
            uploadedBy: uploadedBy,
            createdAt: createdAt,
            expiresAt: expiresAt,
            isSponsored: isSponsored,
            contactPreference: contactPreference,
            imagePath: imagePath,
            status: status,
            fixerId: fixerId,
            latitude: latitude,
            longitude: longitude,
            category: category,
            type: type,
            isEmergency: isEmergency,
            rowid: rowid,
          ),
        ));
}

class $$RequestsTableFilterComposer
    extends FilterComposer<_$AppDatabase, $RequestsTable> {
  $$RequestsTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get title => $state.composableBuilder(
      column: $state.table.title,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get body => $state.composableBuilder(
      column: $state.table.body,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get location => $state.composableBuilder(
      column: $state.table.location,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get price => $state.composableBuilder(
      column: $state.table.price,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get expiresAt => $state.composableBuilder(
      column: $state.table.expiresAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isSponsored => $state.composableBuilder(
      column: $state.table.isSponsored,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get contactPreference => $state.composableBuilder(
      column: $state.table.contactPreference,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get imagePath => $state.composableBuilder(
      column: $state.table.imagePath,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get status => $state.composableBuilder(
      column: $state.table.status,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get latitude => $state.composableBuilder(
      column: $state.table.latitude,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get longitude => $state.composableBuilder(
      column: $state.table.longitude,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get category => $state.composableBuilder(
      column: $state.table.category,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get type => $state.composableBuilder(
      column: $state.table.type,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isEmergency => $state.composableBuilder(
      column: $state.table.isEmergency,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$UsersTableFilterComposer get uploadedBy {
    final $$UsersTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.uploadedBy,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableFilterComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }

  $$UsersTableFilterComposer get fixerId {
    final $$UsersTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fixerId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableFilterComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }

  ComposableFilter ratingsRefs(
      ComposableFilter Function($$RatingsTableFilterComposer f) f) {
    final $$RatingsTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $state.db.ratings,
        getReferencedColumn: (t) => t.requestId,
        builder: (joinBuilder, parentComposers) => $$RatingsTableFilterComposer(
            ComposerState(
                $state.db, $state.db.ratings, joinBuilder, parentComposers)));
    return f(composer);
  }

  ComposableFilter jobApplicationsRefs(
      ComposableFilter Function($$JobApplicationsTableFilterComposer f) f) {
    final $$JobApplicationsTableFilterComposer composer =
        $state.composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $state.db.jobApplications,
            getReferencedColumn: (t) => t.requestId,
            builder: (joinBuilder, parentComposers) =>
                $$JobApplicationsTableFilterComposer(ComposerState($state.db,
                    $state.db.jobApplications, joinBuilder, parentComposers)));
    return f(composer);
  }

  ComposableFilter notificationsRefs(
      ComposableFilter Function($$NotificationsTableFilterComposer f) f) {
    final $$NotificationsTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $state.db.notifications,
        getReferencedColumn: (t) => t.requestId,
        builder: (joinBuilder, parentComposers) =>
            $$NotificationsTableFilterComposer(ComposerState($state.db,
                $state.db.notifications, joinBuilder, parentComposers)));
    return f(composer);
  }
}

class $$RequestsTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $RequestsTable> {
  $$RequestsTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get title => $state.composableBuilder(
      column: $state.table.title,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get body => $state.composableBuilder(
      column: $state.table.body,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get location => $state.composableBuilder(
      column: $state.table.location,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get price => $state.composableBuilder(
      column: $state.table.price,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get expiresAt => $state.composableBuilder(
      column: $state.table.expiresAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isSponsored => $state.composableBuilder(
      column: $state.table.isSponsored,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get contactPreference => $state.composableBuilder(
      column: $state.table.contactPreference,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get imagePath => $state.composableBuilder(
      column: $state.table.imagePath,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get status => $state.composableBuilder(
      column: $state.table.status,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get latitude => $state.composableBuilder(
      column: $state.table.latitude,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get longitude => $state.composableBuilder(
      column: $state.table.longitude,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get category => $state.composableBuilder(
      column: $state.table.category,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get type => $state.composableBuilder(
      column: $state.table.type,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isEmergency => $state.composableBuilder(
      column: $state.table.isEmergency,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$UsersTableOrderingComposer get uploadedBy {
    final $$UsersTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.uploadedBy,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableOrderingComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }

  $$UsersTableOrderingComposer get fixerId {
    final $$UsersTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fixerId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableOrderingComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }
}

typedef $$SponsoredAdsTableCreateCompanionBuilder = SponsoredAdsCompanion
    Function({
  required String id,
  required String title,
  required String body,
  required String city,
  Value<String?> email,
  Value<String?> phone,
  required DateTime createdAt,
  required DateTime expiresAt,
  Value<String> category,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<String?> logoPath,
  Value<String?> website,
  Value<String?> ownerEmail,
  Value<String> status,
  Value<String?> orgNumber,
  Value<String?> userId,
  Value<String?> approvedBy,
  Value<int> rowid,
});
typedef $$SponsoredAdsTableUpdateCompanionBuilder = SponsoredAdsCompanion
    Function({
  Value<String> id,
  Value<String> title,
  Value<String> body,
  Value<String> city,
  Value<String?> email,
  Value<String?> phone,
  Value<DateTime> createdAt,
  Value<DateTime> expiresAt,
  Value<String> category,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<String?> logoPath,
  Value<String?> website,
  Value<String?> ownerEmail,
  Value<String> status,
  Value<String?> orgNumber,
  Value<String?> userId,
  Value<String?> approvedBy,
  Value<int> rowid,
});

class $$SponsoredAdsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SponsoredAdsTable,
    Ad,
    $$SponsoredAdsTableFilterComposer,
    $$SponsoredAdsTableOrderingComposer,
    $$SponsoredAdsTableCreateCompanionBuilder,
    $$SponsoredAdsTableUpdateCompanionBuilder> {
  $$SponsoredAdsTableTableManager(_$AppDatabase db, $SponsoredAdsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$SponsoredAdsTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$SponsoredAdsTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<String> city = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> expiresAt = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<double?> latitude = const Value.absent(),
            Value<double?> longitude = const Value.absent(),
            Value<String?> logoPath = const Value.absent(),
            Value<String?> website = const Value.absent(),
            Value<String?> ownerEmail = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> orgNumber = const Value.absent(),
            Value<String?> userId = const Value.absent(),
            Value<String?> approvedBy = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SponsoredAdsCompanion(
            id: id,
            title: title,
            body: body,
            city: city,
            email: email,
            phone: phone,
            createdAt: createdAt,
            expiresAt: expiresAt,
            category: category,
            latitude: latitude,
            longitude: longitude,
            logoPath: logoPath,
            website: website,
            ownerEmail: ownerEmail,
            status: status,
            orgNumber: orgNumber,
            userId: userId,
            approvedBy: approvedBy,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            required String body,
            required String city,
            Value<String?> email = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            required DateTime createdAt,
            required DateTime expiresAt,
            Value<String> category = const Value.absent(),
            Value<double?> latitude = const Value.absent(),
            Value<double?> longitude = const Value.absent(),
            Value<String?> logoPath = const Value.absent(),
            Value<String?> website = const Value.absent(),
            Value<String?> ownerEmail = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> orgNumber = const Value.absent(),
            Value<String?> userId = const Value.absent(),
            Value<String?> approvedBy = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SponsoredAdsCompanion.insert(
            id: id,
            title: title,
            body: body,
            city: city,
            email: email,
            phone: phone,
            createdAt: createdAt,
            expiresAt: expiresAt,
            category: category,
            latitude: latitude,
            longitude: longitude,
            logoPath: logoPath,
            website: website,
            ownerEmail: ownerEmail,
            status: status,
            orgNumber: orgNumber,
            userId: userId,
            approvedBy: approvedBy,
            rowid: rowid,
          ),
        ));
}

class $$SponsoredAdsTableFilterComposer
    extends FilterComposer<_$AppDatabase, $SponsoredAdsTable> {
  $$SponsoredAdsTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get title => $state.composableBuilder(
      column: $state.table.title,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get body => $state.composableBuilder(
      column: $state.table.body,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get city => $state.composableBuilder(
      column: $state.table.city,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get email => $state.composableBuilder(
      column: $state.table.email,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get phone => $state.composableBuilder(
      column: $state.table.phone,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get expiresAt => $state.composableBuilder(
      column: $state.table.expiresAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get category => $state.composableBuilder(
      column: $state.table.category,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get latitude => $state.composableBuilder(
      column: $state.table.latitude,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get longitude => $state.composableBuilder(
      column: $state.table.longitude,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get logoPath => $state.composableBuilder(
      column: $state.table.logoPath,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get website => $state.composableBuilder(
      column: $state.table.website,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get ownerEmail => $state.composableBuilder(
      column: $state.table.ownerEmail,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get status => $state.composableBuilder(
      column: $state.table.status,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get orgNumber => $state.composableBuilder(
      column: $state.table.orgNumber,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableFilterComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }

  $$UsersTableFilterComposer get approvedBy {
    final $$UsersTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.approvedBy,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableFilterComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }

  ComposableFilter adRatingsRefs(
      ComposableFilter Function($$AdRatingsTableFilterComposer f) f) {
    final $$AdRatingsTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $state.db.adRatings,
        getReferencedColumn: (t) => t.adId,
        builder: (joinBuilder, parentComposers) =>
            $$AdRatingsTableFilterComposer(ComposerState(
                $state.db, $state.db.adRatings, joinBuilder, parentComposers)));
    return f(composer);
  }
}

class $$SponsoredAdsTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $SponsoredAdsTable> {
  $$SponsoredAdsTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get title => $state.composableBuilder(
      column: $state.table.title,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get body => $state.composableBuilder(
      column: $state.table.body,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get city => $state.composableBuilder(
      column: $state.table.city,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get email => $state.composableBuilder(
      column: $state.table.email,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get phone => $state.composableBuilder(
      column: $state.table.phone,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get expiresAt => $state.composableBuilder(
      column: $state.table.expiresAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get category => $state.composableBuilder(
      column: $state.table.category,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get latitude => $state.composableBuilder(
      column: $state.table.latitude,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get longitude => $state.composableBuilder(
      column: $state.table.longitude,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get logoPath => $state.composableBuilder(
      column: $state.table.logoPath,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get website => $state.composableBuilder(
      column: $state.table.website,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get ownerEmail => $state.composableBuilder(
      column: $state.table.ownerEmail,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get status => $state.composableBuilder(
      column: $state.table.status,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get orgNumber => $state.composableBuilder(
      column: $state.table.orgNumber,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableOrderingComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }

  $$UsersTableOrderingComposer get approvedBy {
    final $$UsersTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.approvedBy,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableOrderingComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }
}

typedef $$RatingsTableCreateCompanionBuilder = RatingsCompanion Function({
  Value<int> id,
  required String requestId,
  required int ratingValue,
  Value<String?> comment,
  required String ratedUserId,
  required String raterUserId,
  required DateTime createdAt,
  Value<List<String>> imagePaths,
  Value<String?> replyText,
  Value<DateTime?> replyAt,
});
typedef $$RatingsTableUpdateCompanionBuilder = RatingsCompanion Function({
  Value<int> id,
  Value<String> requestId,
  Value<int> ratingValue,
  Value<String?> comment,
  Value<String> ratedUserId,
  Value<String> raterUserId,
  Value<DateTime> createdAt,
  Value<List<String>> imagePaths,
  Value<String?> replyText,
  Value<DateTime?> replyAt,
});

class $$RatingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RatingsTable,
    Rating,
    $$RatingsTableFilterComposer,
    $$RatingsTableOrderingComposer,
    $$RatingsTableCreateCompanionBuilder,
    $$RatingsTableUpdateCompanionBuilder> {
  $$RatingsTableTableManager(_$AppDatabase db, $RatingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$RatingsTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$RatingsTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> requestId = const Value.absent(),
            Value<int> ratingValue = const Value.absent(),
            Value<String?> comment = const Value.absent(),
            Value<String> ratedUserId = const Value.absent(),
            Value<String> raterUserId = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<List<String>> imagePaths = const Value.absent(),
            Value<String?> replyText = const Value.absent(),
            Value<DateTime?> replyAt = const Value.absent(),
          }) =>
              RatingsCompanion(
            id: id,
            requestId: requestId,
            ratingValue: ratingValue,
            comment: comment,
            ratedUserId: ratedUserId,
            raterUserId: raterUserId,
            createdAt: createdAt,
            imagePaths: imagePaths,
            replyText: replyText,
            replyAt: replyAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String requestId,
            required int ratingValue,
            Value<String?> comment = const Value.absent(),
            required String ratedUserId,
            required String raterUserId,
            required DateTime createdAt,
            Value<List<String>> imagePaths = const Value.absent(),
            Value<String?> replyText = const Value.absent(),
            Value<DateTime?> replyAt = const Value.absent(),
          }) =>
              RatingsCompanion.insert(
            id: id,
            requestId: requestId,
            ratingValue: ratingValue,
            comment: comment,
            ratedUserId: ratedUserId,
            raterUserId: raterUserId,
            createdAt: createdAt,
            imagePaths: imagePaths,
            replyText: replyText,
            replyAt: replyAt,
          ),
        ));
}

class $$RatingsTableFilterComposer
    extends FilterComposer<_$AppDatabase, $RatingsTable> {
  $$RatingsTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get ratingValue => $state.composableBuilder(
      column: $state.table.ratingValue,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get comment => $state.composableBuilder(
      column: $state.table.comment,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
      get imagePaths => $state.composableBuilder(
          column: $state.table.imagePaths,
          builder: (column, joinBuilders) => ColumnWithTypeConverterFilters(
              column,
              joinBuilders: joinBuilders));

  ColumnFilters<String> get replyText => $state.composableBuilder(
      column: $state.table.replyText,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get replyAt => $state.composableBuilder(
      column: $state.table.replyAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$RequestsTableFilterComposer get requestId {
    final $$RequestsTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.requestId,
        referencedTable: $state.db.requests,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$RequestsTableFilterComposer(ComposerState(
                $state.db, $state.db.requests, joinBuilder, parentComposers)));
    return composer;
  }

  $$UsersTableFilterComposer get ratedUserId {
    final $$UsersTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.ratedUserId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableFilterComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }

  $$UsersTableFilterComposer get raterUserId {
    final $$UsersTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.raterUserId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableFilterComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }
}

class $$RatingsTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $RatingsTable> {
  $$RatingsTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get ratingValue => $state.composableBuilder(
      column: $state.table.ratingValue,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get comment => $state.composableBuilder(
      column: $state.table.comment,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get imagePaths => $state.composableBuilder(
      column: $state.table.imagePaths,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get replyText => $state.composableBuilder(
      column: $state.table.replyText,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get replyAt => $state.composableBuilder(
      column: $state.table.replyAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$RequestsTableOrderingComposer get requestId {
    final $$RequestsTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.requestId,
        referencedTable: $state.db.requests,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$RequestsTableOrderingComposer(ComposerState(
                $state.db, $state.db.requests, joinBuilder, parentComposers)));
    return composer;
  }

  $$UsersTableOrderingComposer get ratedUserId {
    final $$UsersTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.ratedUserId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableOrderingComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }

  $$UsersTableOrderingComposer get raterUserId {
    final $$UsersTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.raterUserId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableOrderingComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }
}

typedef $$AdRatingsTableCreateCompanionBuilder = AdRatingsCompanion Function({
  Value<int> id,
  required String adId,
  required int ratingValue,
  Value<String?> comment,
  required String raterUserId,
  required DateTime createdAt,
  Value<List<String>> imagePaths,
  Value<String?> replyText,
  Value<DateTime?> replyAt,
  Value<int?> ratingQuality,
  Value<int?> ratingTime,
  Value<int?> ratingCommunication,
  Value<int?> ratingTotalExp,
});
typedef $$AdRatingsTableUpdateCompanionBuilder = AdRatingsCompanion Function({
  Value<int> id,
  Value<String> adId,
  Value<int> ratingValue,
  Value<String?> comment,
  Value<String> raterUserId,
  Value<DateTime> createdAt,
  Value<List<String>> imagePaths,
  Value<String?> replyText,
  Value<DateTime?> replyAt,
  Value<int?> ratingQuality,
  Value<int?> ratingTime,
  Value<int?> ratingCommunication,
  Value<int?> ratingTotalExp,
});

class $$AdRatingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AdRatingsTable,
    AdRating,
    $$AdRatingsTableFilterComposer,
    $$AdRatingsTableOrderingComposer,
    $$AdRatingsTableCreateCompanionBuilder,
    $$AdRatingsTableUpdateCompanionBuilder> {
  $$AdRatingsTableTableManager(_$AppDatabase db, $AdRatingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$AdRatingsTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$AdRatingsTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> adId = const Value.absent(),
            Value<int> ratingValue = const Value.absent(),
            Value<String?> comment = const Value.absent(),
            Value<String> raterUserId = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<List<String>> imagePaths = const Value.absent(),
            Value<String?> replyText = const Value.absent(),
            Value<DateTime?> replyAt = const Value.absent(),
            Value<int?> ratingQuality = const Value.absent(),
            Value<int?> ratingTime = const Value.absent(),
            Value<int?> ratingCommunication = const Value.absent(),
            Value<int?> ratingTotalExp = const Value.absent(),
          }) =>
              AdRatingsCompanion(
            id: id,
            adId: adId,
            ratingValue: ratingValue,
            comment: comment,
            raterUserId: raterUserId,
            createdAt: createdAt,
            imagePaths: imagePaths,
            replyText: replyText,
            replyAt: replyAt,
            ratingQuality: ratingQuality,
            ratingTime: ratingTime,
            ratingCommunication: ratingCommunication,
            ratingTotalExp: ratingTotalExp,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String adId,
            required int ratingValue,
            Value<String?> comment = const Value.absent(),
            required String raterUserId,
            required DateTime createdAt,
            Value<List<String>> imagePaths = const Value.absent(),
            Value<String?> replyText = const Value.absent(),
            Value<DateTime?> replyAt = const Value.absent(),
            Value<int?> ratingQuality = const Value.absent(),
            Value<int?> ratingTime = const Value.absent(),
            Value<int?> ratingCommunication = const Value.absent(),
            Value<int?> ratingTotalExp = const Value.absent(),
          }) =>
              AdRatingsCompanion.insert(
            id: id,
            adId: adId,
            ratingValue: ratingValue,
            comment: comment,
            raterUserId: raterUserId,
            createdAt: createdAt,
            imagePaths: imagePaths,
            replyText: replyText,
            replyAt: replyAt,
            ratingQuality: ratingQuality,
            ratingTime: ratingTime,
            ratingCommunication: ratingCommunication,
            ratingTotalExp: ratingTotalExp,
          ),
        ));
}

class $$AdRatingsTableFilterComposer
    extends FilterComposer<_$AppDatabase, $AdRatingsTable> {
  $$AdRatingsTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get ratingValue => $state.composableBuilder(
      column: $state.table.ratingValue,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get comment => $state.composableBuilder(
      column: $state.table.comment,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
      get imagePaths => $state.composableBuilder(
          column: $state.table.imagePaths,
          builder: (column, joinBuilders) => ColumnWithTypeConverterFilters(
              column,
              joinBuilders: joinBuilders));

  ColumnFilters<String> get replyText => $state.composableBuilder(
      column: $state.table.replyText,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get replyAt => $state.composableBuilder(
      column: $state.table.replyAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get ratingQuality => $state.composableBuilder(
      column: $state.table.ratingQuality,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get ratingTime => $state.composableBuilder(
      column: $state.table.ratingTime,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get ratingCommunication => $state.composableBuilder(
      column: $state.table.ratingCommunication,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get ratingTotalExp => $state.composableBuilder(
      column: $state.table.ratingTotalExp,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$SponsoredAdsTableFilterComposer get adId {
    final $$SponsoredAdsTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.adId,
        referencedTable: $state.db.sponsoredAds,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$SponsoredAdsTableFilterComposer(ComposerState($state.db,
                $state.db.sponsoredAds, joinBuilder, parentComposers)));
    return composer;
  }

  $$UsersTableFilterComposer get raterUserId {
    final $$UsersTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.raterUserId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableFilterComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }
}

class $$AdRatingsTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $AdRatingsTable> {
  $$AdRatingsTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get ratingValue => $state.composableBuilder(
      column: $state.table.ratingValue,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get comment => $state.composableBuilder(
      column: $state.table.comment,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get imagePaths => $state.composableBuilder(
      column: $state.table.imagePaths,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get replyText => $state.composableBuilder(
      column: $state.table.replyText,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get replyAt => $state.composableBuilder(
      column: $state.table.replyAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get ratingQuality => $state.composableBuilder(
      column: $state.table.ratingQuality,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get ratingTime => $state.composableBuilder(
      column: $state.table.ratingTime,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get ratingCommunication => $state.composableBuilder(
      column: $state.table.ratingCommunication,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get ratingTotalExp => $state.composableBuilder(
      column: $state.table.ratingTotalExp,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$SponsoredAdsTableOrderingComposer get adId {
    final $$SponsoredAdsTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.adId,
        referencedTable: $state.db.sponsoredAds,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$SponsoredAdsTableOrderingComposer(ComposerState($state.db,
                $state.db.sponsoredAds, joinBuilder, parentComposers)));
    return composer;
  }

  $$UsersTableOrderingComposer get raterUserId {
    final $$UsersTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.raterUserId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableOrderingComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }
}

typedef $$JobApplicationsTableCreateCompanionBuilder = JobApplicationsCompanion
    Function({
  Value<int> id,
  required String requestId,
  required String applicantId,
  required String message,
  Value<String> status,
  Value<String?> videoUrl,
  required DateTime createdAt,
});
typedef $$JobApplicationsTableUpdateCompanionBuilder = JobApplicationsCompanion
    Function({
  Value<int> id,
  Value<String> requestId,
  Value<String> applicantId,
  Value<String> message,
  Value<String> status,
  Value<String?> videoUrl,
  Value<DateTime> createdAt,
});

class $$JobApplicationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $JobApplicationsTable,
    JobApplication,
    $$JobApplicationsTableFilterComposer,
    $$JobApplicationsTableOrderingComposer,
    $$JobApplicationsTableCreateCompanionBuilder,
    $$JobApplicationsTableUpdateCompanionBuilder> {
  $$JobApplicationsTableTableManager(
      _$AppDatabase db, $JobApplicationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$JobApplicationsTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$JobApplicationsTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> requestId = const Value.absent(),
            Value<String> applicantId = const Value.absent(),
            Value<String> message = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> videoUrl = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              JobApplicationsCompanion(
            id: id,
            requestId: requestId,
            applicantId: applicantId,
            message: message,
            status: status,
            videoUrl: videoUrl,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String requestId,
            required String applicantId,
            required String message,
            Value<String> status = const Value.absent(),
            Value<String?> videoUrl = const Value.absent(),
            required DateTime createdAt,
          }) =>
              JobApplicationsCompanion.insert(
            id: id,
            requestId: requestId,
            applicantId: applicantId,
            message: message,
            status: status,
            videoUrl: videoUrl,
            createdAt: createdAt,
          ),
        ));
}

class $$JobApplicationsTableFilterComposer
    extends FilterComposer<_$AppDatabase, $JobApplicationsTable> {
  $$JobApplicationsTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get message => $state.composableBuilder(
      column: $state.table.message,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get status => $state.composableBuilder(
      column: $state.table.status,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get videoUrl => $state.composableBuilder(
      column: $state.table.videoUrl,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$RequestsTableFilterComposer get requestId {
    final $$RequestsTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.requestId,
        referencedTable: $state.db.requests,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$RequestsTableFilterComposer(ComposerState(
                $state.db, $state.db.requests, joinBuilder, parentComposers)));
    return composer;
  }

  $$UsersTableFilterComposer get applicantId {
    final $$UsersTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.applicantId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableFilterComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }
}

class $$JobApplicationsTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $JobApplicationsTable> {
  $$JobApplicationsTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get message => $state.composableBuilder(
      column: $state.table.message,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get status => $state.composableBuilder(
      column: $state.table.status,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get videoUrl => $state.composableBuilder(
      column: $state.table.videoUrl,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$RequestsTableOrderingComposer get requestId {
    final $$RequestsTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.requestId,
        referencedTable: $state.db.requests,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$RequestsTableOrderingComposer(ComposerState(
                $state.db, $state.db.requests, joinBuilder, parentComposers)));
    return composer;
  }

  $$UsersTableOrderingComposer get applicantId {
    final $$UsersTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.applicantId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableOrderingComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }
}

typedef $$NewsArticlesTableCreateCompanionBuilder = NewsArticlesCompanion
    Function({
  required String id,
  required String title,
  required String content,
  Value<String?> imageUrl,
  required String authorId,
  required DateTime createdAt,
  Value<DateTime?> updatedAt,
  Value<int> rowid,
});
typedef $$NewsArticlesTableUpdateCompanionBuilder = NewsArticlesCompanion
    Function({
  Value<String> id,
  Value<String> title,
  Value<String> content,
  Value<String?> imageUrl,
  Value<String> authorId,
  Value<DateTime> createdAt,
  Value<DateTime?> updatedAt,
  Value<int> rowid,
});

class $$NewsArticlesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NewsArticlesTable,
    NewsArticle,
    $$NewsArticlesTableFilterComposer,
    $$NewsArticlesTableOrderingComposer,
    $$NewsArticlesTableCreateCompanionBuilder,
    $$NewsArticlesTableUpdateCompanionBuilder> {
  $$NewsArticlesTableTableManager(_$AppDatabase db, $NewsArticlesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$NewsArticlesTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$NewsArticlesTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<String?> imageUrl = const Value.absent(),
            Value<String> authorId = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NewsArticlesCompanion(
            id: id,
            title: title,
            content: content,
            imageUrl: imageUrl,
            authorId: authorId,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            required String content,
            Value<String?> imageUrl = const Value.absent(),
            required String authorId,
            required DateTime createdAt,
            Value<DateTime?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NewsArticlesCompanion.insert(
            id: id,
            title: title,
            content: content,
            imageUrl: imageUrl,
            authorId: authorId,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
        ));
}

class $$NewsArticlesTableFilterComposer
    extends FilterComposer<_$AppDatabase, $NewsArticlesTable> {
  $$NewsArticlesTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get title => $state.composableBuilder(
      column: $state.table.title,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get content => $state.composableBuilder(
      column: $state.table.content,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get imageUrl => $state.composableBuilder(
      column: $state.table.imageUrl,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$UsersTableFilterComposer get authorId {
    final $$UsersTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.authorId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableFilterComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }

  ComposableFilter notificationsRefs(
      ComposableFilter Function($$NotificationsTableFilterComposer f) f) {
    final $$NotificationsTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $state.db.notifications,
        getReferencedColumn: (t) => t.articleId,
        builder: (joinBuilder, parentComposers) =>
            $$NotificationsTableFilterComposer(ComposerState($state.db,
                $state.db.notifications, joinBuilder, parentComposers)));
    return f(composer);
  }
}

class $$NewsArticlesTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $NewsArticlesTable> {
  $$NewsArticlesTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get title => $state.composableBuilder(
      column: $state.table.title,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get content => $state.composableBuilder(
      column: $state.table.content,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get imageUrl => $state.composableBuilder(
      column: $state.table.imageUrl,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$UsersTableOrderingComposer get authorId {
    final $$UsersTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.authorId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableOrderingComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }
}

typedef $$NotificationsTableCreateCompanionBuilder = NotificationsCompanion
    Function({
  Value<int> id,
  required String userId,
  required String title,
  required String body,
  Value<String?> requestId,
  Value<bool> isRead,
  required DateTime createdAt,
  Value<String?> articleId,
  Value<String?> threadId,
});
typedef $$NotificationsTableUpdateCompanionBuilder = NotificationsCompanion
    Function({
  Value<int> id,
  Value<String> userId,
  Value<String> title,
  Value<String> body,
  Value<String?> requestId,
  Value<bool> isRead,
  Value<DateTime> createdAt,
  Value<String?> articleId,
  Value<String?> threadId,
});

class $$NotificationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NotificationsTable,
    Notification,
    $$NotificationsTableFilterComposer,
    $$NotificationsTableOrderingComposer,
    $$NotificationsTableCreateCompanionBuilder,
    $$NotificationsTableUpdateCompanionBuilder> {
  $$NotificationsTableTableManager(_$AppDatabase db, $NotificationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$NotificationsTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$NotificationsTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<String?> requestId = const Value.absent(),
            Value<bool> isRead = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<String?> articleId = const Value.absent(),
            Value<String?> threadId = const Value.absent(),
          }) =>
              NotificationsCompanion(
            id: id,
            userId: userId,
            title: title,
            body: body,
            requestId: requestId,
            isRead: isRead,
            createdAt: createdAt,
            articleId: articleId,
            threadId: threadId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String userId,
            required String title,
            required String body,
            Value<String?> requestId = const Value.absent(),
            Value<bool> isRead = const Value.absent(),
            required DateTime createdAt,
            Value<String?> articleId = const Value.absent(),
            Value<String?> threadId = const Value.absent(),
          }) =>
              NotificationsCompanion.insert(
            id: id,
            userId: userId,
            title: title,
            body: body,
            requestId: requestId,
            isRead: isRead,
            createdAt: createdAt,
            articleId: articleId,
            threadId: threadId,
          ),
        ));
}

class $$NotificationsTableFilterComposer
    extends FilterComposer<_$AppDatabase, $NotificationsTable> {
  $$NotificationsTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get title => $state.composableBuilder(
      column: $state.table.title,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get body => $state.composableBuilder(
      column: $state.table.body,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isRead => $state.composableBuilder(
      column: $state.table.isRead,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get threadId => $state.composableBuilder(
      column: $state.table.threadId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableFilterComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }

  $$RequestsTableFilterComposer get requestId {
    final $$RequestsTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.requestId,
        referencedTable: $state.db.requests,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$RequestsTableFilterComposer(ComposerState(
                $state.db, $state.db.requests, joinBuilder, parentComposers)));
    return composer;
  }

  $$NewsArticlesTableFilterComposer get articleId {
    final $$NewsArticlesTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.articleId,
        referencedTable: $state.db.newsArticles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$NewsArticlesTableFilterComposer(ComposerState($state.db,
                $state.db.newsArticles, joinBuilder, parentComposers)));
    return composer;
  }
}

class $$NotificationsTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $NotificationsTable> {
  $$NotificationsTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get title => $state.composableBuilder(
      column: $state.table.title,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get body => $state.composableBuilder(
      column: $state.table.body,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isRead => $state.composableBuilder(
      column: $state.table.isRead,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get threadId => $state.composableBuilder(
      column: $state.table.threadId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $state.db.users,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) => $$UsersTableOrderingComposer(
            ComposerState(
                $state.db, $state.db.users, joinBuilder, parentComposers)));
    return composer;
  }

  $$RequestsTableOrderingComposer get requestId {
    final $$RequestsTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.requestId,
        referencedTable: $state.db.requests,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$RequestsTableOrderingComposer(ComposerState(
                $state.db, $state.db.requests, joinBuilder, parentComposers)));
    return composer;
  }

  $$NewsArticlesTableOrderingComposer get articleId {
    final $$NewsArticlesTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.articleId,
        referencedTable: $state.db.newsArticles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$NewsArticlesTableOrderingComposer(ComposerState($state.db,
                $state.db.newsArticles, joinBuilder, parentComposers)));
    return composer;
  }
}

typedef $$ChatRoomsTableCreateCompanionBuilder = ChatRoomsCompanion Function({
  required String id,
  required String requestId,
  required String userA,
  required String userB,
  Value<String?> lastMessage,
  Value<DateTime?> lastMessageAt,
  Value<int> rowid,
});
typedef $$ChatRoomsTableUpdateCompanionBuilder = ChatRoomsCompanion Function({
  Value<String> id,
  Value<String> requestId,
  Value<String> userA,
  Value<String> userB,
  Value<String?> lastMessage,
  Value<DateTime?> lastMessageAt,
  Value<int> rowid,
});

class $$ChatRoomsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ChatRoomsTable,
    ChatRoom,
    $$ChatRoomsTableFilterComposer,
    $$ChatRoomsTableOrderingComposer,
    $$ChatRoomsTableCreateCompanionBuilder,
    $$ChatRoomsTableUpdateCompanionBuilder> {
  $$ChatRoomsTableTableManager(_$AppDatabase db, $ChatRoomsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$ChatRoomsTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$ChatRoomsTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> requestId = const Value.absent(),
            Value<String> userA = const Value.absent(),
            Value<String> userB = const Value.absent(),
            Value<String?> lastMessage = const Value.absent(),
            Value<DateTime?> lastMessageAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ChatRoomsCompanion(
            id: id,
            requestId: requestId,
            userA: userA,
            userB: userB,
            lastMessage: lastMessage,
            lastMessageAt: lastMessageAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String requestId,
            required String userA,
            required String userB,
            Value<String?> lastMessage = const Value.absent(),
            Value<DateTime?> lastMessageAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ChatRoomsCompanion.insert(
            id: id,
            requestId: requestId,
            userA: userA,
            userB: userB,
            lastMessage: lastMessage,
            lastMessageAt: lastMessageAt,
            rowid: rowid,
          ),
        ));
}

class $$ChatRoomsTableFilterComposer
    extends FilterComposer<_$AppDatabase, $ChatRoomsTable> {
  $$ChatRoomsTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get requestId => $state.composableBuilder(
      column: $state.table.requestId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get userA => $state.composableBuilder(
      column: $state.table.userA,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get userB => $state.composableBuilder(
      column: $state.table.userB,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get lastMessage => $state.composableBuilder(
      column: $state.table.lastMessage,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get lastMessageAt => $state.composableBuilder(
      column: $state.table.lastMessageAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ComposableFilter chatMessagesRefs(
      ComposableFilter Function($$ChatMessagesTableFilterComposer f) f) {
    final $$ChatMessagesTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $state.db.chatMessages,
        getReferencedColumn: (t) => t.roomId,
        builder: (joinBuilder, parentComposers) =>
            $$ChatMessagesTableFilterComposer(ComposerState($state.db,
                $state.db.chatMessages, joinBuilder, parentComposers)));
    return f(composer);
  }
}

class $$ChatRoomsTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $ChatRoomsTable> {
  $$ChatRoomsTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get requestId => $state.composableBuilder(
      column: $state.table.requestId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get userA => $state.composableBuilder(
      column: $state.table.userA,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get userB => $state.composableBuilder(
      column: $state.table.userB,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get lastMessage => $state.composableBuilder(
      column: $state.table.lastMessage,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get lastMessageAt => $state.composableBuilder(
      column: $state.table.lastMessageAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$ChatMessagesTableCreateCompanionBuilder = ChatMessagesCompanion
    Function({
  Value<int> id,
  Value<String?> supabaseId,
  required String roomId,
  required String senderId,
  Value<String?> content,
  Value<String?> imageUrl,
  Value<String?> videoUrl,
  Value<String> messageType,
  Value<bool> isContractAccepted,
  Value<bool> isContractRejected,
  Value<bool> isRead,
  required DateTime createdAt,
});
typedef $$ChatMessagesTableUpdateCompanionBuilder = ChatMessagesCompanion
    Function({
  Value<int> id,
  Value<String?> supabaseId,
  Value<String> roomId,
  Value<String> senderId,
  Value<String?> content,
  Value<String?> imageUrl,
  Value<String?> videoUrl,
  Value<String> messageType,
  Value<bool> isContractAccepted,
  Value<bool> isContractRejected,
  Value<bool> isRead,
  Value<DateTime> createdAt,
});

class $$ChatMessagesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ChatMessagesTable,
    ChatMessage,
    $$ChatMessagesTableFilterComposer,
    $$ChatMessagesTableOrderingComposer,
    $$ChatMessagesTableCreateCompanionBuilder,
    $$ChatMessagesTableUpdateCompanionBuilder> {
  $$ChatMessagesTableTableManager(_$AppDatabase db, $ChatMessagesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$ChatMessagesTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$ChatMessagesTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> supabaseId = const Value.absent(),
            Value<String> roomId = const Value.absent(),
            Value<String> senderId = const Value.absent(),
            Value<String?> content = const Value.absent(),
            Value<String?> imageUrl = const Value.absent(),
            Value<String?> videoUrl = const Value.absent(),
            Value<String> messageType = const Value.absent(),
            Value<bool> isContractAccepted = const Value.absent(),
            Value<bool> isContractRejected = const Value.absent(),
            Value<bool> isRead = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              ChatMessagesCompanion(
            id: id,
            supabaseId: supabaseId,
            roomId: roomId,
            senderId: senderId,
            content: content,
            imageUrl: imageUrl,
            videoUrl: videoUrl,
            messageType: messageType,
            isContractAccepted: isContractAccepted,
            isContractRejected: isContractRejected,
            isRead: isRead,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> supabaseId = const Value.absent(),
            required String roomId,
            required String senderId,
            Value<String?> content = const Value.absent(),
            Value<String?> imageUrl = const Value.absent(),
            Value<String?> videoUrl = const Value.absent(),
            Value<String> messageType = const Value.absent(),
            Value<bool> isContractAccepted = const Value.absent(),
            Value<bool> isContractRejected = const Value.absent(),
            Value<bool> isRead = const Value.absent(),
            required DateTime createdAt,
          }) =>
              ChatMessagesCompanion.insert(
            id: id,
            supabaseId: supabaseId,
            roomId: roomId,
            senderId: senderId,
            content: content,
            imageUrl: imageUrl,
            videoUrl: videoUrl,
            messageType: messageType,
            isContractAccepted: isContractAccepted,
            isContractRejected: isContractRejected,
            isRead: isRead,
            createdAt: createdAt,
          ),
        ));
}

class $$ChatMessagesTableFilterComposer
    extends FilterComposer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get supabaseId => $state.composableBuilder(
      column: $state.table.supabaseId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get senderId => $state.composableBuilder(
      column: $state.table.senderId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get content => $state.composableBuilder(
      column: $state.table.content,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get imageUrl => $state.composableBuilder(
      column: $state.table.imageUrl,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get videoUrl => $state.composableBuilder(
      column: $state.table.videoUrl,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get messageType => $state.composableBuilder(
      column: $state.table.messageType,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isContractAccepted => $state.composableBuilder(
      column: $state.table.isContractAccepted,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isContractRejected => $state.composableBuilder(
      column: $state.table.isContractRejected,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isRead => $state.composableBuilder(
      column: $state.table.isRead,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$ChatRoomsTableFilterComposer get roomId {
    final $$ChatRoomsTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.roomId,
        referencedTable: $state.db.chatRooms,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$ChatRoomsTableFilterComposer(ComposerState(
                $state.db, $state.db.chatRooms, joinBuilder, parentComposers)));
    return composer;
  }
}

class $$ChatMessagesTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get supabaseId => $state.composableBuilder(
      column: $state.table.supabaseId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get senderId => $state.composableBuilder(
      column: $state.table.senderId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get content => $state.composableBuilder(
      column: $state.table.content,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get imageUrl => $state.composableBuilder(
      column: $state.table.imageUrl,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get videoUrl => $state.composableBuilder(
      column: $state.table.videoUrl,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get messageType => $state.composableBuilder(
      column: $state.table.messageType,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isContractAccepted => $state.composableBuilder(
      column: $state.table.isContractAccepted,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isContractRejected => $state.composableBuilder(
      column: $state.table.isContractRejected,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isRead => $state.composableBuilder(
      column: $state.table.isRead,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$ChatRoomsTableOrderingComposer get roomId {
    final $$ChatRoomsTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.roomId,
        referencedTable: $state.db.chatRooms,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$ChatRoomsTableOrderingComposer(ComposerState(
                $state.db, $state.db.chatRooms, joinBuilder, parentComposers)));
    return composer;
  }
}

typedef $$ReportsTableCreateCompanionBuilder = ReportsCompanion Function({
  Value<int> id,
  Value<String?> requestId,
  required String reporterId,
  Value<String?> reportedUserId,
  Value<String?> forumThreadId,
  Value<String?> forumReplyId,
  required String reason,
  Value<String> status,
  required DateTime createdAt,
});
typedef $$ReportsTableUpdateCompanionBuilder = ReportsCompanion Function({
  Value<int> id,
  Value<String?> requestId,
  Value<String> reporterId,
  Value<String?> reportedUserId,
  Value<String?> forumThreadId,
  Value<String?> forumReplyId,
  Value<String> reason,
  Value<String> status,
  Value<DateTime> createdAt,
});

class $$ReportsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ReportsTable,
    Report,
    $$ReportsTableFilterComposer,
    $$ReportsTableOrderingComposer,
    $$ReportsTableCreateCompanionBuilder,
    $$ReportsTableUpdateCompanionBuilder> {
  $$ReportsTableTableManager(_$AppDatabase db, $ReportsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$ReportsTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$ReportsTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> requestId = const Value.absent(),
            Value<String> reporterId = const Value.absent(),
            Value<String?> reportedUserId = const Value.absent(),
            Value<String?> forumThreadId = const Value.absent(),
            Value<String?> forumReplyId = const Value.absent(),
            Value<String> reason = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              ReportsCompanion(
            id: id,
            requestId: requestId,
            reporterId: reporterId,
            reportedUserId: reportedUserId,
            forumThreadId: forumThreadId,
            forumReplyId: forumReplyId,
            reason: reason,
            status: status,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> requestId = const Value.absent(),
            required String reporterId,
            Value<String?> reportedUserId = const Value.absent(),
            Value<String?> forumThreadId = const Value.absent(),
            Value<String?> forumReplyId = const Value.absent(),
            required String reason,
            Value<String> status = const Value.absent(),
            required DateTime createdAt,
          }) =>
              ReportsCompanion.insert(
            id: id,
            requestId: requestId,
            reporterId: reporterId,
            reportedUserId: reportedUserId,
            forumThreadId: forumThreadId,
            forumReplyId: forumReplyId,
            reason: reason,
            status: status,
            createdAt: createdAt,
          ),
        ));
}

class $$ReportsTableFilterComposer
    extends FilterComposer<_$AppDatabase, $ReportsTable> {
  $$ReportsTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get requestId => $state.composableBuilder(
      column: $state.table.requestId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get reporterId => $state.composableBuilder(
      column: $state.table.reporterId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get reportedUserId => $state.composableBuilder(
      column: $state.table.reportedUserId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get forumThreadId => $state.composableBuilder(
      column: $state.table.forumThreadId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get forumReplyId => $state.composableBuilder(
      column: $state.table.forumReplyId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get reason => $state.composableBuilder(
      column: $state.table.reason,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get status => $state.composableBuilder(
      column: $state.table.status,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));
}

class $$ReportsTableOrderingComposer
    extends OrderingComposer<_$AppDatabase, $ReportsTable> {
  $$ReportsTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get requestId => $state.composableBuilder(
      column: $state.table.requestId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get reporterId => $state.composableBuilder(
      column: $state.table.reporterId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get reportedUserId => $state.composableBuilder(
      column: $state.table.reportedUserId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get forumThreadId => $state.composableBuilder(
      column: $state.table.forumThreadId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get forumReplyId => $state.composableBuilder(
      column: $state.table.forumReplyId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get reason => $state.composableBuilder(
      column: $state.table.reason,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get status => $state.composableBuilder(
      column: $state.table.status,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<DateTime> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$RequestsTableTableManager get requests =>
      $$RequestsTableTableManager(_db, _db.requests);
  $$SponsoredAdsTableTableManager get sponsoredAds =>
      $$SponsoredAdsTableTableManager(_db, _db.sponsoredAds);
  $$RatingsTableTableManager get ratings =>
      $$RatingsTableTableManager(_db, _db.ratings);
  $$AdRatingsTableTableManager get adRatings =>
      $$AdRatingsTableTableManager(_db, _db.adRatings);
  $$JobApplicationsTableTableManager get jobApplications =>
      $$JobApplicationsTableTableManager(_db, _db.jobApplications);
  $$NewsArticlesTableTableManager get newsArticles =>
      $$NewsArticlesTableTableManager(_db, _db.newsArticles);
  $$NotificationsTableTableManager get notifications =>
      $$NotificationsTableTableManager(_db, _db.notifications);
  $$ChatRoomsTableTableManager get chatRooms =>
      $$ChatRoomsTableTableManager(_db, _db.chatRooms);
  $$ChatMessagesTableTableManager get chatMessages =>
      $$ChatMessagesTableTableManager(_db, _db.chatMessages);
  $$ReportsTableTableManager get reports =>
      $$ReportsTableTableManager(_db, _db.reports);
}
