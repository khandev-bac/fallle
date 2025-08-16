import 'package:flutter/material.dart';
import 'package:timevalut/service/AuthService.dart';
import 'package:timevalut/chat/pages/CallScreen.dart';
import 'package:timevalut/theme/CustomColors.dart';
import 'package:timevalut/widgets/CustomButton.dart';

class Talkscreen extends StatefulWidget {
  final String serverUrl;
  final String agoraAppId;

  const Talkscreen({
    super.key,
    required this.serverUrl,
    required this.agoraAppId,
  });

  @override
  State<Talkscreen> createState() => _TalkscreenState();
}

class _TalkscreenState extends State<Talkscreen> {
  late Future<String> _userIdFuture;
  final Authservice _authService = Authservice();

  @override
  void initState() {
    super.initState();
    _userIdFuture = _fetchUserId();
  }

  Future<String> _fetchUserId() async {
    final user = await _authService.getUserInfo();
    return user['id']; // assuming backend returns { id: "user123", ... }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Customcolors.white,
      appBar: AppBar(
        backgroundColor: Customcolors.white,
        centerTitle: true,
        title: Text("Talk", style: TextStyle(fontWeight: FontWeight.w500)),
      ),
      body: FutureBuilder<String>(
        future: _userIdFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final userId = snapshot.data!;

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Connect with someone new",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 20),
                Custombutton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CallScreen(
                          userId: userId,
                          serverUrl: widget.serverUrl,
                          agoraAppId: widget.agoraAppId,
                        ),
                      ),
                    );
                  },
                  borderRedius: 10,
                  text: "Start Connection",
                  textColor: Customcolors.white,
                  size: ButtonSize.medium,
                  animationDuration: const Duration(milliseconds: 200),
                  enabled: true,
                  backgroundColor: Customcolors.black,
                  height: 60,
                  width: MediaQuery.of(context).size.width * 0.6,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
