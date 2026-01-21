import 'package:flutter/material.dart';
import '../widgets/custom_text_field.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  String selectedDivision = 'Dhaka';
  final List<String> divisions = ['Dhaka', 'Chittagong', 'Rajshahi', 'Khulna', 'Barisal', 'Sylhet', 'Rangpur', 'Mymensingh'];
  
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  Future<void> _signUp() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    // Regex patterns
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    final passwordRegex = RegExp(r'^.{6,}$'); // Minimum 6 characters

    if (name.isEmpty) { 
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter your full name")));
      return;
    }

    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid email format")));
      return;
    }

    if (!passwordRegex.hasMatch(password)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password must be at least 6 characters")));
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Passwords do not match")));
      return;
    }
    
    try {
      final authResponse = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: 'basirah://login-callback',
      );

      // Insert extra data into public 'users' table as per schema requirements
      if (authResponse.user != null) {
        // Use upsert to handle cases where the email might already exist in the 'users' table
        await Supabase.instance.client.from('users').upsert({
          'full_name': name,
          'email': email,
          'password_hash': 'managed_by_supabase_auth',
          'division': selectedDivision,
        }, onConflict: 'email');

        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(
               content: Text("Account created! Please check your email for verification link."),
               backgroundColor: Colors.green,
               duration: Duration(seconds: 5),
             )
           );
           // Do NOT navigate to home immediately. Let user verify first.
           Navigator.pop(context); // Go back to login
        }
      }
    } on AuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Signup failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Color(0xFF5E8B7E)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Create Account',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Color(0xFF5E8B7E),
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(height: 30),
            buildTextField(label: "Full Name", icon: Icons.person_outline, controller: _nameController),
            SizedBox(height: 20),
            buildTextField(label: "Email", icon: Icons.email_outlined, controller: _emailController),
            SizedBox(height: 20),
            buildTextField(label: "Password", icon: Icons.lock_outline, obscureText: true, controller: _passwordController),
            SizedBox(height: 20),
            buildTextField(label: "Confirm Password", icon: Icons.lock_outline, obscureText: true, controller: _confirmPasswordController),
            SizedBox(height: 20),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedDivision,
                  isExpanded: true,
                  items: divisions.map((String value) {
                    return DropdownMenuItem<String>(value: value, child: Text(value));
                  }).toList(),
                  onChanged: (newValue) => setState(() => selectedDivision = newValue!),
                ),
              ),
            ),
            SizedBox(height: 40),
            ElevatedButton(
              onPressed: _signUp,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 0,
              ),
              child: Text("Create Account", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("I already have an account? ", style: TextStyle(color: Colors.grey)),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text("Sign In", style: TextStyle(color: Color(0xFF5E8B7E), fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
