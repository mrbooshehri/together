import 'package:flutter_test/flutter_test.dart';
import 'package:together/domain/planning_models.dart';
import 'package:together/domain/repository_contracts.dart';
import 'package:together/domain/value_types.dart';
import 'package:together/features/scheduling/scheduling_sessions.dart';

void main() {
  late SchedulingApplicationSession session;
  final planId = _id(201);
  final milestoneId = _id(202);
  final t0 = _instant(100);

  MomentPlan specialPlan({MomentPlanStatus status = MomentPlanStatus.draft}) =>
      MomentPlan(
        id: planId,
        title: 'A special moment',
        planType: PlanType.special,
        specialPlanCategory: SpecialPlanCategory.celebration,
        scheduleAnchor: PlanScheduleAnchor.standalone(),
        status: status,
        createdAt: t0,
        modifiedAt: t0,
      );

  PlanMilestone milestone({
    UuidV4? id,
    UuidV4? parentId,
    PlanMilestoneStatus status = PlanMilestoneStatus.upcoming,
    UtcInstant? updatedAt,
    String name = 'Choose a place',
  }) => PlanMilestone(
    id: id ?? milestoneId,
    planId: parentId ?? planId,
    name: name,
    targetDate: null,
    notes: null,
    status: status,
    createdAt: t0,
    updatedAt: updatedAt ?? t0,
  );

  setUp(() async {
    session = SchedulingApplicationSession();
    await session.savePlanAggregate(
      plan: specialPlan(),
      steps: const [],
      dependencies: const [],
    );
  });

  test(
    'create, edit and lifecycle preserve identity and achievement history',
    () async {
      await session.createPlanMilestone(milestone());
      final firstReach = _instant(110);
      final reached = await session.reachPlanMilestone(
        planId: planId,
        milestoneId: milestoneId,
        eventId: _id(203),
        at: firstReach,
      );
      expect(reached.status, PlanMilestoneStatus.reached);

      // A repeated submit is safe and does not append another lifecycle event.
      final repeated = await session.reachPlanMilestone(
        planId: planId,
        milestoneId: milestoneId,
        eventId: _id(204),
        at: _instant(111),
      );
      expect(repeated.status, PlanMilestoneStatus.reached);
      expect(
        (await session.watchPlanMilestoneEvents(milestoneId).first).length,
        1,
      );

      final reopened = await session.reopenPlanMilestone(
        planId: planId,
        milestoneId: milestoneId,
        eventId: _id(205),
        at: firstReach,
      );
      expect(reopened.status, PlanMilestoneStatus.upcoming);
      final updated = reopened.edit(
        name: 'Choose a place together',
        targetDate: LocalDate(2027, 1, 5),
        notes: 'Keep it relaxed',
        at: _instant(111),
      );
      final saved = await session.updatePlanMilestone(updated);
      expect(saved.id, milestoneId);
      expect(saved.createdAt, t0);
      expect(saved.updatedAt, _instant(111));
      expect(
        (await session.watchPlanMilestoneEvents(milestoneId).first).map(
          (event) => event.type,
        ),
        [PlanMilestoneEventType.reached, PlanMilestoneEventType.reopened],
      );
    },
  );

  test(
    'invalid history and parent ownership are rejected atomically',
    () async {
      await session.createPlanMilestone(milestone());
      await expectLater(
        session.updatePlanMilestone(
          milestone(status: PlanMilestoneStatus.reached),
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      expect(
        (await session.watchPlanMilestones(planId).first).single.status,
        PlanMilestoneStatus.upcoming,
      );

      await session.savePlanAggregate(
        plan: MomentPlan(
          id: _id(206),
          title: 'Simple',
          planType: PlanType.simple,
          scheduleAnchor: PlanScheduleAnchor.standalone(),
          createdAt: t0,
          modifiedAt: t0,
        ),
        steps: const [],
        dependencies: const [],
      );
      await expectLater(
        session.createPlanMilestone(
          milestone(id: _id(207), parentId: _id(206)),
        ),
        throwsA(isA<RepositoryFailure>()),
      );
      expect((await session.watchPlanMilestones(planId).first).length, 1);
    },
  );

  test(
    'milestones preserve Special ownership and cascade with their plan',
    () async {
      await session.createPlanMilestone(milestone());
      final simple = specialPlan().reviseMaterially(
        planType: PlanType.simple,
        modifiedAt: _instant(120),
      );
      await expectLater(
        session.savePlanAggregate(
          plan: simple,
          steps: const [],
          dependencies: const [],
        ),
        throwsA(isA<RepositoryFailure>()),
      );

      await session.deletePlanAggregate(planId);
      expect(await session.watchPlanMilestones(planId).first, isEmpty);
      expect(
        await session.watchPlanMilestoneEvents(milestoneId).first,
        isEmpty,
      );
    },
  );

  test('terminal parent rejects milestone mutations', () async {
    final completed = specialPlan(status: MomentPlanStatus.completed);
    // A new aggregate cannot begin completed, so install an active parent then
    // complete it through the explicit lifecycle transition.
    await session.deletePlanAggregate(planId);
    final active = specialPlan(status: MomentPlanStatus.active);
    await session.savePlanAggregate(
      plan: active,
      steps: const [],
      dependencies: const [],
    );
    final finalPlan = active.complete(
      at: _instant(130),
      stepGraph: PlanDependencyGraph(active.id, const [], steps: const []),
    );
    await session.savePlanAggregate(
      plan: finalPlan,
      steps: const [],
      dependencies: const [],
    );
    await expectLater(
      session.createPlanMilestone(milestone()),
      throwsA(isA<RepositoryFailure>()),
    );
    expect(completed.status, MomentPlanStatus.completed);
  });

  test('milestone-task links replace atomically in either direction', () async {
    final secondMilestone = milestone(id: _id(206), name: 'Book a table');
    final firstTask = PlanStep(
      id: _id(207),
      planId: planId,
      title: 'Choose a place',
      isRequired: true,
      createdAt: t0,
      updatedAt: t0,
    );
    final secondTask = PlanStep(
      id: _id(208),
      planId: planId,
      title: 'Make a reservation',
      isRequired: false,
      createdAt: t0,
      updatedAt: t0,
    );
    await session.deletePlanAggregate(planId);
    await session.savePlanAggregate(
      plan: specialPlan(),
      steps: [firstTask, secondTask],
      dependencies: const [],
    );
    await session.createPlanMilestone(milestone());
    await session.createPlanMilestone(secondMilestone);
    await session.replaceMilestoneTasks(
      planId: planId,
      milestoneId: milestoneId,
      stepIds: [firstTask.id, secondTask.id],
    );
    await session.replaceStepMilestones(
      planId: planId,
      stepId: firstTask.id,
      milestoneIds: [secondMilestone.id],
    );
    final links = await session
        .watchPlanMilestoneTaskAssociations(planId)
        .first;
    expect(
      links,
      contains(
        PlanMilestoneTaskAssociation(
          planId: planId,
          milestoneId: milestoneId,
          stepId: secondTask.id,
        ),
      ),
    );
    expect(
      links,
      contains(
        PlanMilestoneTaskAssociation(
          planId: planId,
          milestoneId: secondMilestone.id,
          stepId: firstTask.id,
        ),
      ),
    );
    await expectLater(
      session.replaceMilestoneTasks(
        planId: planId,
        milestoneId: milestoneId,
        stepIds: [_id(999)],
      ),
      throwsA(isA<RepositoryFailure>()),
    );
    expect(
      await session.watchPlanMilestoneTaskAssociations(planId).first,
      links,
    );
    await session.deletePlanMilestone(planId: planId, milestoneId: milestoneId);
    expect((await session.watchPlanMilestoneTaskAssociations(planId).first), [
      PlanMilestoneTaskAssociation(
        planId: planId,
        milestoneId: secondMilestone.id,
        stepId: firstTask.id,
      ),
    ]);
    expect((await session.watchSteps(planId).first), hasLength(2));
    await session.deletePlanStep(planId: planId, stepId: firstTask.id);
    expect(
      await session.watchPlanMilestoneTaskAssociations(planId).first,
      isEmpty,
    );
    expect(
      (await session.watchPlanMilestones(planId).first).single.id,
      secondMilestone.id,
    );
  });
}

UuidV4 _id(int value) => UuidV4.parse(
  '00000000-0000-4000-8000-${value.toString().padLeft(12, '0')}',
);

UtcInstant _instant(int value) =>
    UtcInstant.fromMicrosecondsSinceEpoch(1_800_000_000_000 + value);
