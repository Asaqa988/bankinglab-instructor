import 'package:equatable/equatable.dart';

class OtpChallenge extends Equatable {
  const OtpChallenge({
    required this.id,
    required this.maskedPhone,
    required this.expiresAt,
  });

  final String id;
  final String maskedPhone;
  final DateTime expiresAt;

  @override
  List<Object?> get props => [id, maskedPhone, expiresAt];
}

class Session extends Equatable {
  const Session({required this.token, required this.customerName});

  final String token;
  final String customerName;

  @override
  List<Object?> get props => [token, customerName];
}
