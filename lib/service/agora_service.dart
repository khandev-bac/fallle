import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class AgoraService {
  static late RtcEngine engine;

  static Future<void> init(String appId) async {
    engine = createAgoraRtcEngine();
    await engine.initialize(RtcEngineContext(appId: appId));
    await engine.enableVideo();

    engine.registerEventHandler(
      RtcEngineEventHandler(
        onUserJoined: (connection, remoteUid, elapsed) {
          print('Remote user joined: $remoteUid');
        },
        onUserOffline: (connection, remoteUid, reason) {
          print('Remote user left: $remoteUid');
        },
      ),
    );
  }

  static Future<void> joinChannel(
    String token,
    String channelName,
    int uid,
  ) async {
    await [Permission.camera, Permission.microphone].request();

    await engine.joinChannel(
      token: token,
      channelId: channelName,
      uid: uid,
      options: const ChannelMediaOptions(),
    );
  }

  static Future<void> leaveChannel() async {
    await engine.leaveChannel();
  }
}
