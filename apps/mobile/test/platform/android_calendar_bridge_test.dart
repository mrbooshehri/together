import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/platform/android_calendar_bridge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dev.together.together/calendar_v1');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('denied permission returns no calendars', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          channel,
          (_) async => <String, Object?>{
            'granted': false,
            'calendars': <Object?>[],
          },
        );

    final result = await AndroidCalendarBridge.discoverCalendars();

    expect(result.permissionGranted, isFalse);
    expect(result.calendars, isEmpty);
  });

  test('maps readable calendars without account names', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          channel,
          (_) async => <String, Object?>{
            'granted': true,
            'calendars': <Object?>[
              <String, Object?>{
                'calendarId': '12',
                'displayName': 'Personal',
                'accountType': 'com.example',
              },
            ],
          },
        );

    final result = await AndroidCalendarBridge.discoverCalendars();

    expect(result.permissionGranted, isTrue);
    expect(result.calendars, hasLength(1));
    expect(result.calendars.single.calendarId, '12');
    expect(result.calendars.single.displayName, 'Personal');
    expect(result.calendars.single.accountType, 'com.example');
  });

  test('local calendars receive a non-empty account scope', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          channel,
          (_) async => <String, Object?>{
            'granted': true,
            'calendars': <Object?>[
              <String, Object?>{
                'calendarId': '13',
                'displayName': 'On device',
                'accountType': '',
              },
            ],
          },
        );

    final result = await AndroidCalendarBridge.discoverCalendars();

    expect(result.calendars.single.accountScope, 'local');
  });

  test('missing platform response fails explicitly', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => null);

    await expectLater(
      AndroidCalendarBridge.discoverCalendars(),
      throwsA(isA<PlatformException>()),
    );
  });

  test(
    'queries only the requested calendar range and maps synthetic events',
    () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return <String, Object?>{
              'granted': true,
              'events': <Object?>[
                <String, Object?>{
                  'calendarId': '12',
                  'eventId': '42',
                  'occurrenceKey': '1797681600000',
                  'title': 'Synthetic appointment',
                  'startMillis': 1797681600000,
                  'endMillis': 1797685200000,
                  'allDay': false,
                  'timeZoneId': 'Asia/Tehran',
                },
              ],
            };
          });

      final query = await AndroidCalendarBridge.queryEvents(
        calendarIds: const ['12'],
        start: DateTime.fromMillisecondsSinceEpoch(1797552000000),
        end: DateTime.fromMillisecondsSinceEpoch(1797638400000),
      );

      expect(calls.single.method, 'queryEvents');
      expect(calls.single.arguments, {
        'calendarIds': ['12'],
        'startMillis': 1797552000000,
        'endMillis': 1797638400000,
      });
      expect(query.permissionGranted, isTrue);
      expect(query.events.single.title, 'Synthetic appointment');
      expect(query.events.single.calendarId, '12');
      expect(query.events.single.timeZoneId, 'Asia/Tehran');
    },
  );

  test('event query denial returns no records', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          channel,
          (_) async => <String, Object?>{
            'granted': false,
            'events': <Object?>[],
          },
        );

    final result = await AndroidCalendarBridge.queryEvents(
      calendarIds: const ['12'],
      start: DateTime(2026, 12, 1),
      end: DateTime(2027, 1, 1),
    );

    expect(result.permissionGranted, isFalse);
    expect(result.events, isEmpty);
  });
}
