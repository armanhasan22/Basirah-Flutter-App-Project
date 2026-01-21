import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/custom_text_field.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final session = data.session;
      if (session != null) {
        // Session pawa mane user verified, ekhon Home screen-e niye jan
        if (mounted) Navigator.pushReplacementNamed(context, '/home');
      }
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (response.user != null) {
        // Update last_login
        await Supabase.instance.client
            .from('users')
            .update({'last_login': DateTime.now().toIso8601String()})
            .eq('email', response.user!.email!);
      }

      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    } on AuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.mosque, size: 60, color: Color(0xFF5E8B7E)),
                  SizedBox(height: 40),
                  Text(
                    'Welcome Back',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Color(0xFF5E8B7E),
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  SizedBox(height: 40),
                  buildTextField(label: "Email Address", icon: Icons.email_outlined, controller: _emailController),
                  SizedBox(height: 20),
                  buildTextField(label: "Password", icon: Icons.lock_outline, obscureText: true, controller: _passwordController),
                  SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: _signIn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 0,
                    ),
                    child: Text("Log In", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("I don't have an account? ", style: TextStyle(color: Colors.grey)),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/register'),
                        child: Text("Sign Up", style: TextStyle(color: Color(0xFF5E8B7E), fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import '../widgets/custom_text_field.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
//
// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});
//
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends State<LoginScreen> {
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//
//   Future<void> _signIn() async {
//     final email = _emailController.text.trim();
//     final password = _passwordController.text.trim();
//
//     // ✅ Email regex
//     final emailRegex =
//     RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
//
//     // ✅ Password regex (minimum 6 characters)
//     final passwordRegex = RegExp(r'^.{6,}$');
//
//     // Email validation
//     if (!emailRegex.hasMatch(email)) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Invalid email format')),
//       );
//       return;
//     }
//
//     // Password validation
//     if (!passwordRegex.hasMatch(password)) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Password must be at least 6 characters')),
//       );
//       return;
//     }
//
//     try {
//       await Supabase.instance.client.auth.signInWithPassword(
//         email: email,
//         password: password,
//       );
//       if (mounted) {
//         Navigator.pushReplacementNamed(context, '/home');
//       }
//     } on AuthException catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context)
//             .showSnackBar(SnackBar(content: Text(e.message)));
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context)
//             .showSnackBar(SnackBar(content: Text('Login failed: $e')));
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             child: Padding(
//               padding: const EdgeInsets.all(30.0),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   const Icon(
//                     Icons.mosque,
//                     size: 60,
//                     color: Color(0xFF5E8B7E),
//                   ),
//                   const SizedBox(height: 40),
//                   Text(
//                     'Welcome Back',
//                     textAlign: TextAlign.center,
//                     style: Theme.of(context)
//                         .textTheme
//                         .headlineMedium
//                         ?.copyWith(
//                       color: const Color(0xFF5E8B7E),
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   const SizedBox(height: 40),
//                   buildTextField(
//                     label: "Email Address",
//                     icon: Icons.email_outlined,
//                     controller: _emailController,
//                   ),
//                   const SizedBox(height: 20),
//                   buildTextField(
//                     label: "Password",
//                     icon: Icons.lock_outline,
//                     obscureText: true,
//                     controller: _passwordController,
//                   ),
//                   const SizedBox(height: 30),
//                   ElevatedButton(
//                     onPressed: _signIn,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Theme.of(context).primaryColor,
//                       foregroundColor: Colors.white,
//                       padding:
//                       const EdgeInsets.symmetric(vertical: 16),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(15),
//                       ),
//                       elevation: 0,
//                     ),
//                     child: const Text(
//                       "Log In",
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       const Text(
//                         "I don't have an account? ",
//                         style: TextStyle(color: Colors.grey),
//                       ),
//                       GestureDetector(
//                         onTap: () =>
//                             Navigator.pushNamed(context, '/register'),
//                         child: const Text(
//                           "Sign Up",
//                           style: TextStyle(
//                             color: Color(0xFF5E8B7E),
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
