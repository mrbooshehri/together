import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:together/domain/personal_message.dart';
import 'package:together/domain/plan_inspiration_link.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/storage/database_key_vault.dart';
import 'package:together/storage/database_lifecycle.dart';
import 'package:together/storage/activity_action_repositories.dart';
import 'package:together/storage/message_treasury_repository.dart';
import 'package:together/storage/repository_access.dart';
import 'package:together/storage/scheduling_planning_repositories.dart';
import 'package:together/storage/sqlcipher_database_opener.dart';
import 'package:together/storage/together_foundation_database.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late MethodChannelDatabaseKeyVault vault;
  late DatabaseLifecycleCoordinator coordinator;
  late TogetherFoundationDatabase database;
  late RepositoryAccessGuard guard;
  late DriftMessageTreasuryRepository messages;
  late DriftPlanningRepository planning;

  setUp(() async {
    final namespace =
        'c3-test-messages-${Random.secure().nextInt(0x7fffffff).toRadixString(16)}';
    vault = MethodChannelDatabaseKeyVault.synthetic(namespace: namespace);
    coordinator = DatabaseLifecycleCoordinator(
      persistenceEnabled: true,
      keyVault: vault,
      opener: SqlCipherDatabaseOpener(),
    );
    final opened = await coordinator.initializeFresh(
      authorization: FreshDatabaseAuthorization.explicitUserApproval,
    );
    expect(opened.phase, DatabaseLifecyclePhase.ready);
    database = opened.database! as TogetherFoundationDatabase;
    guard = RepositoryAccessGuard(
      persistenceEnabled: () => true,
      lifecyclePhase: () => coordinator.state.phase,
    );
    messages = DriftMessageTreasuryRepository(database, guard);
    planning = DriftPlanningRepository(
      database,
      guard,
      DriftRecordedActionRepository(database, guard),
    );
  });

  tearDown(() async {
    await coordinator.close();
    await vault.cleanupSynthetic();
  });

  test(
    'drafts, edits, sent/archive state, deletion and protected links',
    () async {
      final plan = MomentPlan(
        id: _id(1),
        title: 'Synthetic Special Plan',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.celebration,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        createdAt: _instant(1),
        modifiedAt: _instant(1),
      );
      await planning.savePlanAggregate(
        plan: plan,
        steps: const [],
        dependencies: const [],
      );
      final message = PersonalMessage(
        id: _id(2),
        title: 'Draft title',
        body: '',
        category: MessageCategory.custom(id: _id(3), name: 'Tender'),
        privateNote: 'Synthetic note.',
        occasionId: null,
        status: MessageStatus.draft,
        createdAt: _instant(2),
        modifiedAt: _instant(2),
      );
      await messages.saveCustomCategory(message.category);
      await expectLater(
        messages.saveCustomCategory(
          MessageCategory.custom(id: _id(5), name: ' tender '),
        ),
        throwsA(
          isA<RepositoryFailure>().having(
            (failure) => failure.code,
            'code',
            RepositoryFailureCode.conflict,
          ),
        ),
      );
      await messages.save(message, isNew: true);
      final linked = PlanInspirationLink(
        id: _id(4),
        planId: plan.id,
        source: PlanInspirationSource.message,
        sourceId: message.id,
        linkedAt: _instant(2),
      );
      await planning.addPlanInspirationLink(linked);

      final edited = message.copyWith(
        title: 'Saved title',
        body: 'Synthetic content.',
        status: MessageStatus.saved,
        modifiedAt: _instant(5),
      );
      await messages.save(edited, isNew: false);
      final sent = (await messages.findById(message.id))!
          .copyWith(sentAt: _instant(6), modifiedAt: _instant(6));
      await messages.save(sent, isNew: false);
      final archived = (await messages.findById(message.id))!.copyWith(
        status: MessageStatus.archived,
        archivedFromStatus: MessageStatus.saved,
        modifiedAt: _instant(7),
      );
      await messages.save(archived, isNew: false);

      final restored = (await messages.watchAll().first).single;
      expect(restored.id, message.id);
      expect(restored.createdAt, message.createdAt);
      expect(restored.title, 'Saved title');
      expect(restored.body, 'Synthetic content.');
      expect(restored.privateNote, 'Synthetic note.');
      expect(restored.category.id, _id(3).value);
      expect(restored.category.name, 'Tender');
      expect(restored.sentAt, _instant(6));
      expect(restored.status, MessageStatus.archived);
      expect(restored.archivedFromStatus, MessageStatus.saved);
      final linkAfterSave =
          (await planning.watchPlanInspirationLinks(plan.id).first).single;
      expect(linkAfterSave.id, linked.id);
      expect(linkAfterSave.sourceId, linked.sourceId);
      expect(linkAfterSave.source, linked.source);

      await messages.delete(message.id);
      expect(await messages.findById(message.id), isNull);
      expect(
        (await messages.watchCustomCategories().first).single.name,
        'Tender',
        reason: 'categories outlive deletion of their last message',
      );
      final linkAfterDelete =
          (await planning.watchPlanInspirationLinks(plan.id).first).single;
      expect(linkAfterDelete.id, linked.id);
      expect(linkAfterDelete.sourceId, linked.sourceId);
      expect(
        linkAfterDelete.source,
        linked.source,
        reason: 'message deletion must not cascade its Special Plan reference',
      );
    },
  );

  test('v13 to v15 migration preserves existing plans and links', () async {
    final plan = MomentPlan(
      id: _id(10),
      title: 'Existing synthetic plan',
      planType: PlanType.special,
      specialPlanCategory: SpecialPlanCategory.celebration,
      scheduleAnchor: PlanScheduleAnchor.standalone(),
      createdAt: _instant(10),
      modifiedAt: _instant(10),
    );
    await planning.savePlanAggregate(
      plan: plan,
      steps: const [],
      dependencies: const [],
    );
    final link = PlanInspirationLink(
      id: _id(11),
      planId: plan.id,
      source: PlanInspirationSource.message,
      sourceId: _id(12),
      linkedAt: _instant(12),
    );
    await planning.addPlanInspirationLink(link);

    await database.customStatement('DROP TABLE message_reminder_occurrences');
    await database.customStatement('DROP TABLE message_reminders');
    await database.customStatement('DROP TABLE personal_messages');
    await database.customStatement('DROP TABLE message_categories');
    await database.customStatement('PRAGMA user_version = 13');
    await coordinator.close();
    final opened = await coordinator.openExisting();
    expect(opened.phase, DatabaseLifecyclePhase.ready);
    database = opened.database! as TogetherFoundationDatabase;
    guard = RepositoryAccessGuard(
      persistenceEnabled: () => true,
      lifecyclePhase: () => coordinator.state.phase,
    );
    messages = DriftMessageTreasuryRepository(database, guard);
    planning = DriftPlanningRepository(
      database,
      guard,
      DriftRecordedActionRepository(database, guard),
    );

    expect(foundationSchemaVersion, 15);
    expect(
      (await database.customSelect('PRAGMA user_version').getSingle())
          .read<int>('user_version'),
      15,
    );
    expect((await planning.findPlan(plan.id))?.title, plan.title);
    final migratedLink =
        (await planning.watchPlanInspirationLinks(plan.id).first).single;
    expect(migratedLink.id, link.id);
    expect(migratedLink.sourceId, link.sourceId);
    expect(migratedLink.source, link.source);
    expect(await messages.watchAll().first, isEmpty);
  });
}

UuidV4 _id(int value) => UuidV4.parse(
  '00000000-0000-4000-8000-${value.toString().padLeft(12, '0')}',
);

UtcInstant _instant(int value) =>
    UtcInstant.fromMicrosecondsSinceEpoch(1_797_062_400_000_000 + value);
