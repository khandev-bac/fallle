import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  static IO.Socket? socket;

  static void connect(String userId, String serverUrl) {
    socket = IO.io("http://10.0.2.2:8000", <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    socket!.connect();

    socket!.onConnect((_) {
      print('Connected to socket: ${socket!.id}');
      socket!.emit('register_user', userId);
    });

    socket!.on('incoming_call', (data) {
      print(
        'Incoming call from ${data['from']} on channel ${data['channelName']}',
      );
    });

    socket!.on('call_ended', (data) {
      print('Call ended: $data');
    });

    socket!.on('disconnect', (_) => print('Disconnected'));
  }

  static void emit(String event, dynamic data) {
    socket?.emit(event, data);
  }

  static void disconnect() {
    socket?.disconnect();
  }
}
