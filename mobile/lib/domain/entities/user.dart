import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final bool isActive;

  const User({
    required this.id,
    required this.email,
    required this.name,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [id, email, name, isActive];
}

