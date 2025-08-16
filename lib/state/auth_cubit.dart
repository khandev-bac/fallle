import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timevalut/service/AuthService.dart';
import 'package:timevalut/state/auth_state.dart';
import 'package:timevalut/utils/RefreshException.dart';

class AuthCubit extends Cubit<AuthState> {
  final Authservice authservice = Authservice();
  AuthCubit() : super(AuthInitial());
  void signup({
    String? userName,
    String? email,
    String? password,
    int? age,
    String? bio,
    String? gender,
    String? genderPreference,
    File? profilePic,
    Map<String, dynamic>? location,
  }) async {
    emit(AuthLoading());
    try {
      final res = await authservice.SignupService(
        userName: userName,
        email: email,
        password: password,
        age: age,
        bio: bio,
        gender: gender,
        genderPreference: genderPreference,
        profilePic: profilePic,
        location: location,
      );
      emit(AuthSignUpSuccess(res));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  void login({String? email, String? password}) async {
    emit(AuthLoading());
    try {
      final res = await authservice.Login(email: email, password: password);
      emit(AuthLoginSuccess(res!));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  void fetchUserInfo() async {
    emit(AuthLoading());
    try {
      final user = await authservice.getUserInfo();
      emit(AuthUserInfoLoaded(user));
    } on RefreshTokenFailedException {
      emit(AuthNeedLogin()); // triggers login screen
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  void updateProfile({
    String? userName,
    int? age,
    String? bio,
    File? profilePic,
  }) async {
    emit(AuthLoading());
    try {
      final message = await authservice.UpdateProfileService(
        userName: userName,
        age: age,
        bio: bio,
        profilePic: profilePic,
      );

      // Optionally, fetch updated user info after profile update
      final updatedUser = await authservice.getUserInfo();
      emit(AuthUserInfoLoaded(updatedUser));

      // You can also emit a success message if needed
      // emit(AuthProfileUpdateSuccess(message));
    } on RefreshTokenFailedException {
      emit(AuthNeedLogin());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
