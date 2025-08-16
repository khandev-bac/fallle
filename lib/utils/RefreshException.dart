class RefreshTokenFailedException implements Exception {
  final String message;
  RefreshTokenFailedException([this.message = "Refresh token failed"]);

  @override
  String toString() => "RefreshTokenFailedException: $message";
}
