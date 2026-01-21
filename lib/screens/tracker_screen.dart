import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key});
  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  final Map<String, int> _prayerStatus = {
    "Fajr": 0, "Dhuhr": 0, "Asr": 0, "Maghrib": 0, "Isha": 0,
  };
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTodayStatus();
  }

  Future<void> _fetchTodayStatus() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      final today = DateTime.now().toIso8601String().split('T')[0];

      final userData = await Supabase.instance.client
          .from('users')
          .select('user_id')
          .eq('email', user.email!)
          .maybeSingle();
      
      if (userData == null) return; // User not found in public table
      final int dbUserId = userData['user_id'];

      final response = await Supabase.instance.client
          .from('prayer_tracker')
          .select()
          .eq('user_id', dbUserId)
          .eq('date', today);

      if (mounted) {
        setState(() {
          for (var record in response) {
            _prayerStatus[record['prayer_name']] = record['status'];
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching tracker: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(String prayer, int status) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    // Optimistic update
    setState(() => _prayerStatus[prayer] = status);

    try {
      final userData = await Supabase.instance.client
          .from('users')
          .select('user_id')
          .eq('email', user.email!)
          .maybeSingle();

      if (userData == null) return;
      final int dbUserId = userData['user_id'];
      final today = DateTime.now().toIso8601String().split('T')[0];

      await Supabase.instance.client.from('prayer_tracker').upsert({
        'user_id': dbUserId,
        'date': today,
        'prayer_name': prayer,
        'status': status,
      }, onConflict: 'user_id, date, prayer_name'); 
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to save: $e")));
    }
  }

  Future<void> _confirmReset() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Reset Tracker?"),
        content: Text("This will clear all your prayer records for today."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: Text("Reset", style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    );

    if (confirm == true) {
      _resetTracker();
    }
  }

  Future<void> _resetTracker() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    // 1. Reset UI Immediately
    setState(() {
      for (var key in _prayerStatus.keys) {
        _prayerStatus[key] = 0;
      }
    });

    try {
      final userData = await Supabase.instance.client
          .from('users')
          .select('user_id')
          .eq('email', user.email!)
          .maybeSingle();
      
      if (userData != null) {
        final int dbUserId = userData['user_id'];
        final today = DateTime.now().toIso8601String().split('T')[0];
        
        // 2. Clear from Database
        await Supabase.instance.client
            .from('prayer_tracker')
            .delete()
            .eq('user_id', dbUserId)
            .eq('date', today);
      }
    } catch (e) {
      debugPrint("Error resetting tracker: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Reset failed: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: Text("Daily Tracker", style: TextStyle(color: Color(0xFF2D3E3A))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Color(0xFF2D3E3A)),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _confirmReset,
            tooltip: "Reset All",
          )
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: _prayerStatus.keys.map((prayer) {
          int status = _prayerStatus[prayer]!;
          Color cardColor;
          if (status == 1) {
            cardColor = Colors.green.shade50;
          } else if (status == 2) {
            cardColor = Colors.red.shade50;
          } else {
            cardColor = Colors.white;
          }

          return Container(
            margin: EdgeInsets.only(bottom: 15),
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5, offset: Offset(0, 2))
              ],
              border: status != 0 ? Border.all(
                color: status == 1 ? Colors.green : Colors.red,
                width: 1
              ) : null
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  prayer, 
                  style: TextStyle(
                    fontSize: 18, 
                    fontWeight: FontWeight.bold,
                    color: status == 0 ? Color(0xFF2D3E3A) : (status == 1 ? Colors.green.shade800 : Colors.red.shade800)
                  )
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _updateStatus(prayer, 1),
                      icon: Icon(Icons.check_circle_outline),
                      color: status == 1 ? Colors.green : Colors.grey,
                      iconSize: 32,
                    ),
                    SizedBox(width: 10),
                    IconButton(
                      onPressed: () => _updateStatus(prayer, 2),
                      icon: Icon(Icons.cancel_outlined),
                      color: status == 2 ? Colors.red : Colors.grey,
                      iconSize: 32,
                    ),
                  ],
                )
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
