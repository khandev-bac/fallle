sealed class AuthState {}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {}

final class AuthSignUpSuccess extends AuthState {
  final String message;
  AuthSignUpSuccess(this.message);
}

final class AuthLoginSuccess extends AuthState {
  final String message;
  AuthLoginSuccess(this.message);
}

final class AuthConfirmSignUpSuccess extends AuthState {
  final String message;
  AuthConfirmSignUpSuccess(this.message);
}

class AuthUserInfoLoaded extends AuthState {
  final Map<String, dynamic> user;
  AuthUserInfoLoaded(this.user);
}

final class AuthConfirmLoginSuccess extends AuthState {
  final String message;
  AuthConfirmLoginSuccess(this.message);
}

final class AuthError extends AuthState {
  final String error;
  AuthError(this.error);
}

final class AuthNeedLogin extends AuthState {}
