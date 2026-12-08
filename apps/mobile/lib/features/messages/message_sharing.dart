import 'package:flutter/services.dart';

const _channel = MethodChannel('dev.together.together/message_sharing_v1');

Future<void> copyMessageBody(String body) =>
    Clipboard.setData(ClipboardData(text: body));

Future<void> shareMessageBody(String body) =>
    _channel.invokeMethod<void>('shareText', <String, Object>{'text': body});
