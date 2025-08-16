import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:timevalut/auth/pages/LoginScreen.dart';
import 'package:timevalut/auth/pages/SignupScreen.dart';
import 'package:timevalut/navigation.dart';
import 'package:timevalut/service/AuthService.dart';
import 'package:timevalut/state/auth_cubit.dart';
import 'package:timevalut/theme/CustomColors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  final authService = Authservice();
  Widget initialScreen = SignUpScreen(); // default for first-time user

  try {
    final isLogged = await authService.isLogged();
    if (isLogged) {
      initialScreen = const NavigationB(); // logged in
    } else {
      initialScreen = Loginscreen(); // token failed
    }
  } catch (e) {
    print("⚠️ Auth check failed: $e");
    initialScreen = SignUpScreen(); // refresh failed or no token
  }

  runApp(
    BlocProvider(
      create: (context) => AuthCubit(),
      child: MainApp(initialScreen: initialScreen),
    ),
  );
}

class MainApp extends StatelessWidget {
  final Widget initialScreen;
  const MainApp({super.key, required this.initialScreen});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: "Poppins",
        inputDecorationTheme: InputDecorationTheme(
          contentPadding: const EdgeInsets.all(20),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: Customcolors.lightBlack, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: Customcolors.black, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: Customcolors.red, width: 2),
          ),
        ),
      ),
      home: initialScreen,
    );
  }
}
