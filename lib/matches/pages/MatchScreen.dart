import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:timevalut/theme/CustomColors.dart';
import 'package:timevalut/theme/CustomIcon.dart';

class Matchscreen extends StatelessWidget {
  const Matchscreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Customcolors.white,
      appBar: AppBar(
        backgroundColor: Customcolors.white,
        title: Text(
          "My Matches",
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: SvgPicture.asset(
          Customicon.heartLine,
          width: 100,
          height: 100,
          color: Colors.grey.shade300,
        ),
      ),
    );
  }
}
