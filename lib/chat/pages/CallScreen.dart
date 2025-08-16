import 'package:flutter/material.dart';
import 'package:timevalut/service/agora_service.dart';
import 'package:timevalut/service/socker_service.dart';

class CallScreen extends StatefulWidget {
  final String userId;
  final String serverUrl;
  final String agoraAppId;

  CallScreen({
    required this.userId,
    required this.serverUrl,
    required this.agoraAppId,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  String? currentChannel;
  String? currentToken;

  @override
  void initState() {
    super.initState();
    SocketService.connect(widget.userId, widget.serverUrl);
    AgoraService.init(widget.agoraAppId);

    SocketService.socket?.on('incoming_call', (data) async {
      bool accept = await _showIncomingCallDialog(data['from']);
      if (accept) {
        currentChannel = data['channelName'];
        currentToken = data['token'];
        await AgoraService.joinChannel(currentToken!, currentChannel!, 0);
      } else {
        SocketService.emit('call_rejected', {'to': data['from']});
      }
    });

    SocketService.socket?.on('call_ended', (data) async {
      await AgoraService.leaveChannel();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Call ended: ${data['callId']}')));
    });
  }

  Future<bool> _showIncomingCallDialog(String fromUser) async {
    return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Incoming Call'),
            content: Text('Call from $fromUser'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text('Reject'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text('Accept'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  void dispose() {
    SocketService.disconnect();
    AgoraService.leaveChannel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Call Screen')),
      body: Center(child: Text('Waiting for calls...')),
    );
  }
}
