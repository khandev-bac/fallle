import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:timevalut/chat/pages/TalkScreen.dart';
import 'package:timevalut/matches/pages/MatchScreen.dart';
import 'package:timevalut/profile/pages/ProfileScreen.dart';
import 'package:timevalut/theme/CustomColors.dart';
import 'package:timevalut/theme/CustomIcon.dart';

class NavigationB extends StatefulWidget {
  const NavigationB({super.key});

  @override
  State<NavigationB> createState() => _NavigationBState();
}

class _NavigationBState extends State<NavigationB>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late PageController _pageController;
  late AnimationController _iconController;

  final List<Widget> _pages = [
    const Talkscreen(
      serverUrl: 'http://10.0.2.2:8000',
      agoraAppId: '22891e5c41e74b00affc0d55acad7dbc',
    ),
    const Matchscreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _iconController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _iconController.dispose();
    super.dispose();
  }

  void _onDestinationSelected(int index) {
    if (index == _currentIndex) return;

    setState(() {
      _currentIndex = index;
    });

    // Animate to the selected page
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );

    // Animate icon selection
    _iconController.forward().then((_) {
      _iconController.reverse();
    });
  }

  Widget _buildIcon(String iconPath, Color color, bool isSelected, int index) {
    return AnimatedBuilder(
      animation: _iconController,
      builder: (context, child) {
        final scale = (_currentIndex == index && _iconController.isAnimating)
            ? 1.0 + (_iconController.value * 0.15)
            : 1.0;

        return Transform.scale(
          scale: scale,
          child: SvgPicture.asset(
            iconPath,
            color: color,
            width: 28,
            height: 28,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: _pages.map((page) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: page,
          );
        }).toList(),
      ),
      bottomNavigationBar: NavigationBar(
        indicatorColor: Colors.transparent,
        backgroundColor: Customcolors.white,
        onDestinationSelected: _onDestinationSelected,
        selectedIndex: _currentIndex,
        destinations: [
          NavigationDestination(
            icon: _buildIcon(Customicon.talkLine, Customcolors.black, false, 0),
            selectedIcon: _buildIcon(
              Customicon.talk,
              Customcolors.black,
              true,
              0,
            ),
            label: "Talk",
          ),
          NavigationDestination(
            icon: _buildIcon(
              Customicon.heartLine,
              Customcolors.black,
              false,
              1,
            ),
            selectedIcon: _buildIcon(
              Customicon.heart,
              Customcolors.black,
              true,
              1,
            ),
            label: "Matches",
          ),
          NavigationDestination(
            icon: _buildIcon(
              Customicon.profileLine,
              Customcolors.black,
              false,
              2,
            ),
            selectedIcon: _buildIcon(
              Customicon.profile,
              Customcolors.black,
              true,
              2,
            ),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
