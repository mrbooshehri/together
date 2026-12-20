import 'dart:async';

import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../domain/personal_message.dart';
import '../domain/repository_contracts.dart';
import '../domain/value_types.dart';
import 'repository_access.dart';
import 'together_foundation_database.dart';

final class DriftMessageTreasuryRepository
    implements MessageTreasuryRepository {
  DriftMessageTreasuryRepository(this.database, this.accessGuard);

  final TogetherFoundationDatabase database;
  final RepositoryAccessGuard accessGuard;

  @override
  Future<PersonalMessage?> findById(UuidV4 id) => _guarded(() async {
    final row = await (database.select(
      database.personalMessages,
    )..where((table) => table.id.equals(id.value))).getSingleOrNull();
    return row == null ? null : _message(row);
  });

  @override
  Stream<List<PersonalMessage>> watchAll() {
    accessGuard.ensureReady();
    final query = database.select(database.personalMessages)
      ..orderBy([
        (row) => OrderingTerm.asc(row.createdAtMicros),
        (row) => OrderingTerm.asc(row.id),
      ]);
    return _safeStream(
      query.watch(),
      (rows) => List.unmodifiable(rows.map(_message)),
    );
  }

  @override
  Stream<List<MessageCategory>> watchCustomCategories() {
    accessGuard.ensureReady();
    final query = database.select(database.messageCategories)
      ..orderBy([(row) => OrderingTerm.asc(row.name)]);
    return query.watch().transform(
      StreamTransformer.fromHandlers(
        handleData: (rows, sink) {
          try {
            accessGuard.ensureReady();
            sink.add(
              List.unmodifiable(
                rows.map(
                  (row) => MessageCategory.custom(
                    id: UuidV4.fromJson(row.id),
                    name: row.name,
                  ),
                ),
              ),
            );
          } on RepositoryFailure catch (failure) {
            sink.addError(failure);
          } on Object {
            sink.addError(
              const RepositoryFailure(RepositoryFailureCode.integrityFailure),
            );
          }
        },
        handleError: (_, _, sink) => sink.addError(
          const RepositoryFailure(RepositoryFailureCode.integrityFailure),
        ),
      ),
    );
  }

  @override
  Future<void> saveCustomCategory(MessageCategory category) =>
      _guarded(() async {
        if (category.isBuiltIn ||
            MessageBuiltInCategory.values.any(
              (builtIn) => builtIn.code == category.id,
            ) ||
            MessageBuiltInCategory.values.any(
              (builtIn) =>
                  builtIn.name.toLowerCase() == category.name.toLowerCase(),
            )) {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
        try {
          await database
              .into(database.messageCategories)
              .insert(
                MessageCategoriesCompanion.insert(
                  id: category.id,
                  name: category.name,
                ),
              );
        } on SqliteException {
          throw const RepositoryFailure(RepositoryFailureCode.conflict);
        }
      });

  @override
  Future<void> save(
    PersonalMessage message, {
    required bool isNew,
  }) => _guarded(() async {
    await database.transaction(() async {
      final old = await (database.select(
        database.personalMessages,
      )..where((row) => row.id.equals(message.id.value))).getSingleOrNull();
      if (isNew && old != null) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      if (!isNew && old == null) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      if (old != null &&
          message.modifiedAt.microsecondsSinceEpoch < old.modifiedAtMicros) {
        throw const RepositoryFailure(RepositoryFailureCode.conflict);
      }
      if (!_isBuiltInCategory(message.category) &&
          await (database.select(database.messageCategories)
                    ..where((row) => row.id.equals(message.category.id)))
                  .getSingleOrNull() ==
              null) {
        throw const RepositoryFailure(
          RepositoryFailureCode.constraintViolation,
        );
      }
      final value = old == null
          ? message
          : message.copyWith(
              createdAt: UtcInstant.fromJson(old.createdAtMicros),
            );
      await database
          .into(database.personalMessages)
          .insertOnConflictUpdate(
            PersonalMessagesCompanion(
              id: Value(value.id.value),
              title: Value(value.title),
              body: Value(value.body),
              categoryId: Value(value.category.id),
              categoryName: Value(value.category.name),
              privateNote: Value(value.privateNote),
              occasionId: Value(value.occasionId?.value),
              statusCode: Value(value.status.code),
              createdAtMicros: Value(value.createdAt.microsecondsSinceEpoch),
              modifiedAtMicros: Value(value.modifiedAt.microsecondsSinceEpoch),
              sentAtMicros: Value(value.sentAt?.microsecondsSinceEpoch),
              archivedFromStatusCode: Value(value.archivedFromStatus?.code),
            ),
          );
    });
  });

  @override
  Future<void> delete(UuidV4 id) => _guarded(() async {
    final count = await (database.delete(
      database.personalMessages,
    )..where((row) => row.id.equals(id.value))).go();
    if (count == 0) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    // Special Plan links intentionally retain their canonical source ID. The
    // plan repository can surface a deleted source as unavailable; no copied
    // message content is embedded in the link and no other plan data is lost.
  });

  Future<T> _guarded<T>(Future<T> Function() operation) async {
    accessGuard.ensureReady();
    try {
      return await operation();
    } on RepositoryFailure {
      rethrow;
    } on SqliteException {
      throw const RepositoryFailure(RepositoryFailureCode.integrityFailure);
    } on StateError {
      throw const RepositoryFailure(RepositoryFailureCode.storageNotReady);
    }
  }

  Stream<List<PersonalMessage>> _safeStream(
    Stream<List<PersonalMessageRow>> source,
    List<PersonalMessage> Function(List<PersonalMessageRow>) convert,
  ) => source.transform(
    StreamTransformer.fromHandlers(
      handleData: (rows, sink) {
        try {
          accessGuard.ensureReady();
          sink.add(convert(rows));
        } on RepositoryFailure catch (failure) {
          sink.addError(failure);
        } on Object {
          sink.addError(
            const RepositoryFailure(RepositoryFailureCode.integrityFailure),
          );
        }
      },
      handleError: (_, _, sink) => sink.addError(
        const RepositoryFailure(RepositoryFailureCode.integrityFailure),
      ),
    ),
  );
}

PersonalMessage _message(PersonalMessageRow row) {
  final category = MessageBuiltInCategory.values.where(
    (value) => value.code == row.categoryId,
  );
  final builtIn = category.firstOrNull;
  final fromStatus = row.archivedFromStatusCode == null
      ? null
      : MessageStatus.values.firstWhere(
          (status) => status.code == row.archivedFromStatusCode,
        );
  return PersonalMessage(
    id: UuidV4.fromJson(row.id),
    title: row.title,
    body: row.body,
    category: builtIn == null
        ? MessageCategory.custom(
            id: UuidV4.fromJson(row.categoryId),
            name: row.categoryName,
          )
        : MessageCategory.builtIn(builtIn),
    privateNote: row.privateNote,
    occasionId: row.occasionId == null ? null : UuidV4.fromJson(row.occasionId),
    status: MessageStatus.values.firstWhere(
      (status) => status.code == row.statusCode,
    ),
    createdAt: UtcInstant.fromJson(row.createdAtMicros),
    modifiedAt: UtcInstant.fromJson(row.modifiedAtMicros),
    sentAt: row.sentAtMicros == null
        ? null
        : UtcInstant.fromJson(row.sentAtMicros),
    archivedFromStatus: fromStatus,
  );
}

bool _isBuiltInCategory(MessageCategory category) =>
    category.isBuiltIn ||
    MessageBuiltInCategory.values.any((value) => value.code == category.id);
