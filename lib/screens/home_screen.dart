import 'package:flutter/material.dart';
import 'package:adhan/adhan.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/location_data.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userDivision = "Dhaka"; // Default
  late PrayerTimes _prayerTimes;
  final DateFormat _timeFormat = DateFormat('h:mm a');

  @override
  void initState() {
    super.initState();
    _calculatePrayerTimes(); // Initial calc with default
    _fetchUserlocation();
  }

  void _calculatePrayerTimes() {
    final coordinates = divisionCoordinates[_userDivision] ?? divisionCoordinates['Dhaka']!;
    final params = CalculationMethod.karachi.getParameters();
    params.madhab = Madhab.hanafi;
    setState(() {
      _prayerTimes = PrayerTimes.today(coordinates, params);
    });
  }

  Future<void> _fetchUserlocation() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      try {
        final data = await Supabase.instance.client
            .from('users')
            .select('division')
            .eq('email', user.email!)
            .maybeSingle();

        if (data != null && data['division'] != null) {
          if (mounted) {
            setState(() {
              _userDivision = data['division'];
              _calculatePrayerTimes(); // Recalculate with new division
            });
          }
        }
      } catch (e) {
        debugPrint("Error fetching location: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateString = DateFormat('EEEE, d MMM yyyy').format(DateTime.now());

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Assalamu Alaikum",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2D3E3A)),
                      ),
                      Text(
                        dateString,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/profile'),
                    child: CircleAvatar(
                      backgroundColor: Color(0xFFA7C4BC),
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                  )
                ],
              ),
              SizedBox(height: 30),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/namaj'),
                child: Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF5E8B7E), Color(0xFF4A7569)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(color: Color(0xFF5E8B7E).withValues(alpha: 0.3), blurRadius: 10, offset: Offset(0, 5))
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Prayer Times", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                            child: Text(_userDivision, style: TextStyle(color: Colors.white, fontSize: 12)),
                          )
                        ],
                      ),
                      SizedBox(height: 20),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _prayerItem("Fajr", _timeFormat.format(_prayerTimes.fajr)),
                            SizedBox(width: 20),
                            _prayerItem("Dhuhr", _timeFormat.format(_prayerTimes.dhuhr)),
                            SizedBox(width: 20),
                            _prayerItem("Asr", _timeFormat.format(_prayerTimes.asr)),
                            SizedBox(width: 20),
                            _prayerItem("Maghrib", _timeFormat.format(_prayerTimes.maghrib)),
                            SizedBox(width: 20),
                            _prayerItem("Isha", _timeFormat.format(_prayerTimes.isha)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30),
              GridView.count(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.1,
                children: [
                  _featureCard(context, "Qibla", Icons.explore, '/qibla'),
                  _featureCard(context, "Tasbih", Icons.fingerprint, '/tasbih'),
                  _featureCard(context, "Tracker", Icons.checklist, '/tracker'),
                  _featureCard(context, "Names of Allah", Icons.menu_book, '/names'),
                  _featureCard(context, "Profile", Icons.settings, '/profile'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _prayerItem(String name, String time) {
    return Column(
      children: [
        Text(time, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        SizedBox(height: 5),
        Text(name, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12)),
      ],
    );
  }

  Widget _featureCard(BuildContext context, String title, IconData icon, String route) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: Offset(0, 4))
        ]),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(color: Color(0xFFF7F4EB), shape: BoxShape.circle),
              child: Icon(icon, color: Color(0xFF5E8B7E), size: 30),
            ),
            SizedBox(height: 15),
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2D3E3A))),
          ],
        ),
      ),
    );
  }
}
