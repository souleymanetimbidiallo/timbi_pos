import 'package:flutter_riverpod/flutter_riverpod.dart';

enum UserRole {
  cashier,
  manager,
}

final authControllerProvider =
NotifierProvider<AuthController, UserRole>(AuthController.new);

class AuthController extends Notifier<UserRole> {
  @override
  UserRole build() {
    return UserRole.cashier;
  }

  bool get isManager => state == UserRole.manager;

  void loginManager() {
    state = UserRole.manager;
  }

  void logoutManager() {
    state = UserRole.cashier;
  }
}