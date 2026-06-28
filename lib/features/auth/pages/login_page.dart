import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/providers/user_provider.dart';
import 'package:pos/core/services/bluetooth_printer_service.dart';
import 'package:pos/features/orders/pages/order_type.dart';
import '../providers/auth_provider.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final auth = ref.watch(userProvider);

    ref.watch(bluetoothPermissionProvider);

    // auth.when(
    //   data: (data) {
    //     if (data!.isActive) {
    //       print("AUTH ADALAH");
    //       print(auth);
    //       return const OrderTypePage();
    //     }
    //   },
    //   error: (e, _) {},
    //   loading: () {},
    // );

    return const OrderTypePage();
  }
}

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF7A00), Color(0xFF0F172A)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: 420,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Restaurant POS Login',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(hintText: 'Email'),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(hintText: 'Password'),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        ref
                            .read(userProvider.notifier)
                            .login(
                              userName: emailController.text,
                              pass: passwordController.text,
                            );
                        // ref
                        //     .read(authProvider.notifier)
                        //     .login(
                        //       email: emailController.text,
                        //       password: passwordController.text,
                        //     );
                      },
                      child: auth.isLoading
                          ? const CircularProgressIndicator()
                          : const Text('Login'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Demo: admin@restaurant.com / admin123'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
