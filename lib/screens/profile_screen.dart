import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userName = 'Loading...';
  String userEmail = 'Loading...';
  String userDivision = 'Dhaka';
  bool _isBangla = false; 

  @override
  void initState() {
    super.initState();
    fetchProfileData();
  }

  Future<void> fetchProfileData() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    
    if (user != null) {
      try {
        final data = await supabase
            .from('users')
            .select()
            .eq('email', user.email as Object)
            .single();

        if (mounted) {
          setState(() {
            userName = data['full_name'];
            userEmail = data['email'];
            userDivision = data['division'];
          });
        }
      } catch (e) {
        debugPrint('fetchProfileData error: $e');
        if (mounted) {
          setState(() {
            userEmail = user.email ?? 'No Email';
            userName = 'Basirah User';
          });
        }
      }
    }
  }

  Future<void> _signOut() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Profile", style: TextStyle(color: Color(0xFF2D3E3A))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Color(0xFF2D3E3A)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFFA7C4BC),
              child: Icon(Icons.person, size: 50, color: Colors.white),
            ),
            SizedBox(height: 15),
            Text(userName, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(userEmail, style: TextStyle(color: Colors.grey)),
            SizedBox(height: 30),
            
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.location_on, color: Color(0xFF5E8B7E)),
                    title: Text(_isBangla ? "বিভাগ" : "Division"),
                    subtitle: Text(userDivision),
                  ),
                  ListTile(
                    leading: Icon(Icons.language, color: Color(0xFF5E8B7E)),
                    title: Text(_isBangla ? "ভাষা" : "Language"),
                    subtitle: Text(_isBangla ? "বাংলা" : "English"),
                    trailing: Switch(
                      value: _isBangla,
                      onChanged: (val) {
                         setState(() {
                           _isBangla = val;
                         });
                         ScaffoldMessenger.of(context).showSnackBar(
                           SnackBar(content: Text(_isBangla ? "Bangla Selected" : "English Selected"))
                         );
                      },
                      activeTrackColor: Color(0xFF5E8B7E),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: _signOut,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade50,
                foregroundColor: Colors.red,
                elevation: 0,
                minimumSize: Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: Text("Log Out"),
            ),
          ],
        ),
      ),
    );
  }
}
