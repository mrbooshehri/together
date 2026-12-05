import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:together/storage/database_key_vault.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'clears decoded platform key bytes after copying into a lease',
    () async {
      const channelName = 'dev.together.test/key-vault';
      final codec = _CapturingMethodCodec();
      final channel = MethodChannel(channelName, codec);
      final platformKey = Uint8List.fromList(List<int>.filled(32, 0x5a));
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            expect(call.method, 'initializeFreshKey');
            return <String, Object?>{
              'databasePath': '/synthetic/no-backup/together.db',
              'key': platformKey,
            };
          });

      final vault = MethodChannelDatabaseKeyVault(channel: channel);
      final lease = await vault.initializeFresh();
      addTearDown(() {
        lease.close();
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      expect(codec.decodedKey, isNotNull);
      expect(codec.decodedKey, everyElement(0));
      expect(lease.isClosed, isFalse);
      expect(lease.useKey((key) => key.length), 32);
      expect(lease.useKey((key) => key.every((byte) => byte == 0x5a)), isTrue);
    },
  );
}

final class _CapturingMethodCodec extends StandardMethodCodec {
  Uint8List? decodedKey;

  @override
  dynamic decodeEnvelope(ByteData envelope) {
    final decoded = super.decodeEnvelope(envelope);
    if (decoded case final Map<Object?, Object?> result) {
      final key = result['key'];
      if (key is Uint8List) decodedKey = key;
    }
    return decoded;
  }
}
