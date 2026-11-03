import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodel/auth_viewmodel.dart';
import '../main_navigation.dart';
import 'login_page.dart';
import 'splash_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthViewModel, AuthStatus>((vm) => vm.status);
    return switch (status) {
      AuthStatus.loading => const SplashPage(),
      AuthStatus.authenticated => const MainNavigation(),
      AuthStatus.unauthenticated => const LoginPage(),
    };
  }
}
