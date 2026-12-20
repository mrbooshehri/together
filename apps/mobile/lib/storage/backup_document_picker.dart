import 'package:flutter/services.dart';

const _backupChannel = MethodChannel('dev.together.together/backup_v1');

final class BackupDocumentPicker {
  const BackupDocumentPicker();

  Future<bool> save(Uint8List encryptedArchive) async {
    try {
      return await _backupChannel.invokeMethod<bool>('saveBackup', {
            'bytes': encryptedArchive,
          }) ??
          false;
    } on PlatformException {
      return false;
    }
  }

  Future<Uint8List?> open() async {
    try {
      final platformBytes = await _backupChannel.invokeMethod<Uint8List>(
        'openBackup',
      );
      return platformBytes == null ? null : Uint8List.fromList(platformBytes);
    } on PlatformException {
      return null;
    }
  }
}
