import 'dart:async';

import '../../domain/recorded_actions.dart';
import '../../domain/repository_contracts.dart';
import '../../domain/value_types.dart';

/// Application-scoped, session-only action history used while persistence is
/// unavailable. Null history means no complete history source is available.
final class RecordedActionSession {
  RecordedActionHistory? _history;
  final Set<void Function(RecordedActionHistory?)> _listeners = {};

  RecordedActionHistory? get history => _history;

  Stream<RecordedActionHistory?> watch() => Stream.multi((output) {
    void listener(RecordedActionHistory? value) => output.add(value);
    _listeners.add(listener);
    output.onCancel = () => _listeners.remove(listener);
    output.add(_history);
  });

  void append(RecordedAction action) {
    final current = _history;
    if (current?.actions.any((value) => value.id == action.id) == true) {
      throw const RepositoryFailure(RepositoryFailureCode.conflict);
    }
    if (current == null) {
      if (action.correctionOfId != null) {
        throw const RepositoryFailure(RepositoryFailureCode.notFound);
      }
      _history = RecordedActionHistory([action]);
    } else if (action.correctionOfId == null) {
      _history = RecordedActionHistory([...current.actions, action]);
    } else {
      try {
        _history = current.appendCorrection(action);
      } on ArgumentError {
        final parentExists = current.actions.any(
          (value) => value.id == action.correctionOfId,
        );
        throw RepositoryFailure(
          parentExists
              ? RepositoryFailureCode.conflict
              : RepositoryFailureCode.notFound,
        );
      }
    }
    _publish();
  }

  RecordedAction? findEffectiveForAnyVersionId(UuidV4 id) {
    final history = _history;
    if (history == null) return null;
    final byId = {for (final action in history.actions) action.id: action};
    final root = _rootFor(byId[id], byId);
    if (root == null) return null;
    final rootId = root.id;
    final effective = history.effectiveActions;
    for (final action in effective) {
      if (_rootFor(action, byId)?.id == rootId) return action;
    }
    return null;
  }

  RecordedActionHistory? findCorrectionHistory(UuidV4 id) {
    final history = _history;
    if (history == null) return null;
    final byId = {for (final action in history.actions) action.id: action};
    final root = _rootFor(byId[id], byId);
    if (root == null) return null;
    final rootId = root.id;
    final chain = <RecordedAction>[];
    for (final action in history.actions) {
      if (_rootFor(action, byId)?.id == rootId) chain.add(action);
    }
    return RecordedActionHistory(chain);
  }

  void deleteCorrectionChain(UuidV4 id) {
    final current = _history;
    if (current == null || !current.actions.any((action) => action.id == id)) {
      throw const RepositoryFailure(RepositoryFailureCode.notFound);
    }
    _history = current.deleteChainFor(id);
    _publish();
  }

  void _publish() {
    for (final listener in List.of(_listeners)) {
      listener(_history);
    }
  }

  RecordedAction? _rootFor(
    RecordedAction? action,
    Map<UuidV4, RecordedAction> byId,
  ) {
    var current = action;
    while (current?.correctionOfId != null) {
      current = byId[current!.correctionOfId];
    }
    return current;
  }
}
