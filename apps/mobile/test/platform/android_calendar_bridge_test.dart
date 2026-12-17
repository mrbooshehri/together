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
}
