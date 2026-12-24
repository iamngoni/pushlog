import 'dart:async';

import 'package:glados/glados.dart' hide any;
import 'package:glados/glados.dart' as glados show any;
import 'package:mocktail/mocktail.dart';
import 'package:pushlog/core/services/pushlog_api_client.dart';
import 'package:pushlog/core/services/storage_service.dart';
import 'package:pushlog/weight/models/data/weight_entry.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/weight/models/repos/impl/cloud_weight_repository.dart';
import 'package:pushlog/weight/models/repos/impl/local_weight_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPushlogApiClient extends Mock implements PushlogApiClient {}

const _notDeployed = PushlogApiException(
  statusCode: 404,
  code: 'not_found',
  message: 'Route not found.',
);

WeightEntry _entry(String day, int grams, {bool dirty = false}) {
  return WeightEntry(
    recordedOn: day,
    weightGrams: grams,
    updatedAt: '${day}T08:00:00Z',
    dirty: dirty,
  );
}

Map<String, dynamic> _remote(List<WeightEntry> entries) => {
  'entries': [
    for (final entry in entries) entry.toJson()..remove('dirty'),
  ],
};

void main() {
  late StorageService storage;
  late LocalWeightRepository local;
  late _MockPushlogApiClient api;
  late CloudWeightRepository repository;
  var scope = 'uid-1';

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService(await SharedPreferences.getInstance());
    scope = 'uid-1';
    local = LocalWeightRepository(
      storage: storage,
      scopeResolver: () => scope,
    );
    api = _MockPushlogApiClient();
    repository = CloudWeightRepository(local: local, api: api);
  });

  test('a save the Worker rejects stays on the device, marked dirty', () async {
    when(
      () => api.put('/v1/weight/entries', body: any(named: 'body')),
    ).thenThrow(_notDeployed);

    await repository.saveEntry(_entry('2026-09-27', 70000));

    expect(local.loadEntries(), [_entry('2026-09-27', 70000, dirty: true)]);
  });

  test('a timed-out load keeps the local copy', () async {
    await local.saveEntries([_entry('2026-09-26', 70000)]);
    when(
      () => api.get('/v1/weight/entries'),
    ).thenThrow(TimeoutException('slow'));

    final result = await repository.loadEntries();

    expect(result.getOrElse(() => []), [_entry('2026-09-26', 70000)]);
  });

  test('a dirty day is pushed, then clean remote days are adopted', () async {
    await local.saveEntries([
      _entry('2026-09-26', 70000),
      _entry('2026-09-27', 71000, dirty: true),
    ]);
    when(
      () => api.put('/v1/weight/entries', body: any(named: 'body')),
    ).thenAnswer((_) async => {'updatedAt': '2026-09-27T09:00:00Z'});
    when(() => api.get('/v1/weight/entries')).thenAnswer(
      (_) async => _remote([
        _entry('2026-09-25', 69000),
        _entry('2026-09-26', 70500),
        _entry('2026-09-27', 71000),
      ]),
    );

    await repository.loadEntries();

    verify(
      () => api.put(
        '/v1/weight/entries',
        body: {'recordedOn': '2026-09-27', 'weightGrams': 71000},
      ),
    ).called(1);
    final stored = local.loadEntries();
    expect(stored.map((entry) => entry.weightGrams), [69000, 70500, 71000]);
    expect(stored.any((entry) => entry.dirty), isFalse);
  });

  test('a day that stays dirty is not overwritten by the pull', () async {
    await local.saveEntries([_entry('2026-09-27', 71000, dirty: true)]);
    when(
      () => api.put('/v1/weight/entries', body: any(named: 'body')),
    ).thenThrow(_notDeployed);
    when(
      () => api.get('/v1/weight/entries'),
    ).thenAnswer((_) async => _remote([_entry('2026-09-27', 65000)]));

    await repository.loadEntries();

    expect(local.loadEntries().single.weightGrams, 71000);
  });

  test('a day logged while the pull is in flight survives the merge', () async {
    final fetch = Completer<Map<String, dynamic>>();
    final fetchStarted = Completer<void>();
    when(() => api.get('/v1/weight/entries')).thenAnswer((_) {
      fetchStarted.complete();
      return fetch.future;
    });
    when(
      () => api.put('/v1/weight/entries', body: any(named: 'body')),
    ).thenAnswer((_) async => {'updatedAt': '2026-09-27T09:00:00Z'});

    final loading = repository.loadEntries();
    await fetchStarted.future;
    await repository.saveEntry(_entry('2026-09-27', 72000));
    fetch.complete(_remote([_entry('2026-09-20', 71000)]));
    final result = await loading;

    final days = result.getOrElse(() => []).map((entry) => entry.recordedOn);
    expect(days, ['2026-09-20', '2026-09-27']);
    expect(
      local.loadEntries().map((entry) => entry.recordedOn),
      ['2026-09-20', '2026-09-27'],
    );
  });

  test('a slow pull never lands in the next account', () async {
    final fetch = Completer<Map<String, dynamic>>();
    final fetchStarted = Completer<void>();
    when(() => api.get('/v1/weight/entries')).thenAnswer((_) {
      fetchStarted.complete();
      return fetch.future;
    });

    final loading = repository.loadEntries();
    await fetchStarted.future;
    scope = 'uid-2';
    fetch.complete(_remote([_entry('2026-09-20', 71000)]));
    await loading;

    expect(local.loadEntries(), isEmpty);
  });

  test('a reset during a pull is not undone by it', () async {
    final fetch = Completer<Map<String, dynamic>>();
    final fetchStarted = Completer<void>();
    when(() => api.get('/v1/weight/entries')).thenAnswer((_) {
      fetchStarted.complete();
      return fetch.future;
    });
    when(() => api.delete('/v1/weight')).thenAnswer((_) async {});

    final loading = repository.loadEntries();
    await fetchStarted.future;
    await repository.reset();
    fetch.complete(_remote([_entry('2026-09-20', 71000)]));
    await loading;

    expect(local.loadEntries(), isEmpty);
  });

  test('turning sharing off during a settings pull sticks', () async {
    const shared = WeightSettings(shareProgress: true);
    await local.saveSettings(shared);
    final fetch = Completer<Map<String, dynamic>>();
    final fetchStarted = Completer<void>();
    when(() => api.get('/v1/weight/settings')).thenAnswer((_) {
      fetchStarted.complete();
      return fetch.future;
    });
    when(
      () => api.put('/v1/weight/settings', body: any(named: 'body')),
    ).thenAnswer((_) async => const WeightSettings().toJson());

    final loading = repository.loadSettings();
    await fetchStarted.future;
    await repository.saveSettings(const WeightSettings());
    fetch.complete(shared.toJson());

    expect((await loading).shareProgress, isFalse);
    expect(local.loadSettings().shareProgress, isFalse);
  });

  test('overlapping settings writes leave the last choice in force', () async {
    final first = Completer<Map<String, dynamic>>();
    final sent = <bool>[];
    when(
      () => api.put('/v1/weight/settings', body: any(named: 'body')),
    ).thenAnswer((call) {
      final body = call.namedArguments[#body] as Map<String, dynamic>;
      sent.add(body['shareProgress'] as bool);
      return sent.length == 1 ? first.future : Future.value(body);
    });

    final on = repository.saveSettings(
      const WeightSettings(shareProgress: true),
    );
    await pumpEventQueue();
    final off = repository.saveSettings(const WeightSettings());
    await pumpEventQueue();
    expect(sent, [true]);
    first.complete(const WeightSettings(shareProgress: true).toJson());
    await Future.wait([on, off]);

    expect(sent, [true, false]);
    expect(local.loadSettings(), const WeightSettings());
  });

  test('a day put right while it is on its way ends up right', () async {
    final first = Completer<Map<String, dynamic>>();
    final sent = <int>[];
    when(
      () => api.put('/v1/weight/entries', body: any(named: 'body')),
    ).thenAnswer((call) {
      final body = call.namedArguments[#body] as Map<String, dynamic>;
      sent.add(body['weightGrams'] as int);
      return sent.length == 1 ? first.future : Future.value(body);
    });

    final saves = [repository.saveEntry(_entry('2026-09-27', 80000))];
    await pumpEventQueue();
    for (final grams in const [81000, 82000]) {
      saves.add(repository.saveEntry(_entry('2026-09-27', grams)));
    }
    await pumpEventQueue();
    // The next one waits. Two at once could arrive the wrong way round.
    expect(sent, [80000]);
    first.complete({'updatedAt': '2026-09-27T09:00:00Z'});
    await Future.wait(saves);

    expect(sent, [80000, 82000]);
    expect(local.loadEntries().single.weightGrams, 82000);
    expect(local.loadEntries().single.dirty, isFalse);
  });

  Glados(
    glados.any.listWithLengthInRange(
      1,
      12,
      glados.any.combine3(
        glados.any.intInRange(1, 4),
        glados.any.intInRange(60000, 60020),
        glados.any.choose([true, false]),
        (day, grams, waits) =>
            (day: '2026-09-0$day', grams: grams, waits: waits),
      ),
    ),
  ).test('the server ends up with what was last entered', (entries) async {
    await storage.clear();
    final onServer = <String, int>{};
    when(
      () => api.put('/v1/weight/entries', body: any(named: 'body')),
    ).thenAnswer((call) async {
      final body = call.namedArguments[#body] as Map<String, dynamic>;
      final grams = body['weightGrams'] as int;
      // Some take longer than others to get there.
      await pumpEventQueue(times: grams % 4);
      onServer[body['recordedOn'] as String] = grams;
      return const {'updatedAt': '2026-09-27T09:00:00Z'};
    });
    repository = CloudWeightRepository(local: local, api: api);

    final saves = <Future<void>>[];
    for (final entry in entries) {
      saves.add(repository.saveEntry(_entry(entry.day, entry.grams)));
      if (entry.waits) await pumpEventQueue(times: 2);
    }
    await Future.wait(saves);

    final last = {for (final entry in entries) entry.day: entry.grams};
    expect(onServer, last);
    expect(
      {
        for (final entry in local.loadEntries())
          entry.recordedOn: entry.weightGrams,
      },
      last,
    );
    expect(local.loadEntries().where((entry) => entry.dirty), isEmpty);
  });

  test('reset clears the device and the cloud', () async {
    await local.saveEntries([_entry('2026-09-27', 70000)]);
    await local.saveSettings(local.loadSettings());
    when(() => api.delete('/v1/weight')).thenAnswer((_) async {});

    await repository.reset();

    expect(storage.getString('pushlog.weight.entries.uid-1'), isNull);
    expect(storage.getString('pushlog.weight.settings.uid-1'), isNull);
    expect(local.resetPending, isFalse);
    verify(() => api.delete('/v1/weight')).called(1);
  });

  test('an offline reset is retried before the next pull', () async {
    await local.saveEntries([_entry('2026-09-27', 70000)]);
    when(() => api.delete('/v1/weight')).thenThrow(_notDeployed);

    await repository.reset();
    expect(local.resetPending, isTrue);

    // Still failing: the pull must not bring the cleared days back.
    when(
      () => api.get('/v1/weight/entries'),
    ).thenAnswer((_) async => _remote([_entry('2026-09-27', 70000)]));
    final stillPending = await repository.loadEntries();
    expect(stillPending.getOrElse(() => [_entry('x', 1)]), isEmpty);
    verifyNever(() => api.get('/v1/weight/entries'));

    // Once the delete lands, sync resumes.
    when(() => api.delete('/v1/weight')).thenAnswer((_) async {});
    when(
      () => api.get('/v1/weight/entries'),
    ).thenAnswer((_) async => _remote([]));
    await repository.loadEntries();
    expect(local.resetPending, isFalse);
    verify(() => api.get('/v1/weight/entries')).called(1);
  });

  test('clearLocal removes the named account after sign-out', () async {
    await local.saveEntries([_entry('2026-09-27', 70000)]);
    await local.saveSettings(local.loadSettings());
    scope = 'guest';

    await repository.clearLocal(uid: 'uid-1');

    expect(storage.getString('pushlog.weight.entries.uid-1'), isNull);
    expect(storage.getString('pushlog.weight.settings.uid-1'), isNull);
  });

  test('export leaves out sync bookkeeping', () async {
    await local.saveEntries([_entry('2026-09-27', 70000, dirty: true)]);

    expect(repository.exportEntries(), [
      {
        'recordedOn': '2026-09-27',
        'weightGrams': 70000,
        'updatedAt': '2026-09-27T08:00:00Z',
      },
    ]);
  });
}
