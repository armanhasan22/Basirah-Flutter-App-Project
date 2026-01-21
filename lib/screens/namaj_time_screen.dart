import 'package:flutter/material.dart';
import 'package:adhan/adhan.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/location_data.dart';

class NamajTimeScreen extends StatefulWidget {
  const NamajTimeScreen({super.key});

  @override
  State<NamajTimeScreen> createState() => _NamajTimeScreenState();
}

class _NamajTimeScreenState extends State<NamajTimeScreen> {
  String _userDivision = "Dhaka";
  late PrayerTimes _prayerTimes;
  final DateFormat _timeFormat = DateFormat('h:mm a');

  @override
  void initState() {
    super.initState();
    _calculatePrayerTimes();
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
              _calculatePrayerTimes();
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
    final nextPrayer = _prayerTimes.nextPrayer();
    
    return Scaffold(
      appBar: AppBar(
        title: Text("Prayer Times ($_userDivision)", style: TextStyle(color: Color(0xFF2D3E3A))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Color(0xFF2D3E3A)),
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          _prayerRow("Fajr", _timeFormat.format(_prayerTimes.fajr), true, nextPrayer == Prayer.fajr),
          _prayerRow("Sunrise", _timeFormat.format(_prayerTimes.sunrise), false, nextPrayer == Prayer.sunrise),
          _prayerRow("Dhuhr", _timeFormat.format(_prayerTimes.dhuhr), true, nextPrayer == Prayer.dhuhr),
          _prayerRow("Asr", _timeFormat.format(_prayerTimes.asr), true, nextPrayer == Prayer.asr),
          _prayerRow("Sunset", _timeFormat.format(_prayerTimes.maghrib), false, nextPrayer == Prayer.maghrib), 
          _prayerRow("Maghrib", _timeFormat.format(_prayerTimes.maghrib), true, nextPrayer == Prayer.maghrib),
          _prayerRow("Isha", _timeFormat.format(_prayerTimes.isha), true, nextPrayer == Prayer.isha),
        ],
      ),
    );
  }

  Widget _prayerRow(String name, String time, bool isFard, bool isNext) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isNext ? Color(0xFF5E8B7E) : (isFard ? Colors.white : Colors.transparent),
        borderRadius: BorderRadius.circular(15),
        border: (isFard || isNext) ? null : Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: TextStyle(
            fontSize: 16, 
            fontWeight: isFard || isNext ? FontWeight.bold : FontWeight.normal,
            color: isNext ? Colors.white : Color(0xFF2D3E3A),
          )),
          Text(time, style: TextStyle(
            fontSize: 16, 
            fontWeight: isFard || isNext ? FontWeight.bold : FontWeight.normal,
            color: isNext ? Colors.white : Color(0xFF5E8B7E)
          )),
        ],
      ),
    );
  }
}
