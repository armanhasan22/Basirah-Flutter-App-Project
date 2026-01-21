import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TasbihCounterScreen extends StatefulWidget {
  const TasbihCounterScreen({super.key});
  @override
  State<TasbihCounterScreen> createState() => _TasbihCounterScreenState();
}

class _TasbihCounterScreenState extends State<TasbihCounterScreen> {
  int count = 0;
  List<Map<String, dynamic>> history = [];
  final TextEditingController _zikrController = TextEditingController(text: "Subhanallah");
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final userData = await Supabase.instance.client
          .from('users')
          .select('user_id')
          .eq('email', user.email!)
          .maybeSingle();

      if (userData == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }
      final int dbUserId = userData['user_id'];

      final response = await Supabase.instance.client
          .from('tasbih_logs')
          .select()
          .eq('user_id', dbUserId)
          .order('completed_at', ascending: false)
          .limit(20);

      if (mounted) {
        setState(() {
          history = List<Map<String, dynamic>>.from(response.map((e) => {
            'zikr': e['zikr_name'],
            'count': e['count'],
            'time': e['completed_at'].toString().substring(0, 16),
            'id': e['log_id'] // keeping ID for deletion if needed
          }));
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching tasbih history: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveCount() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      final userData = await Supabase.instance.client
          .from('users')
          .select('user_id')
          .eq('email', user.email!)
          .maybeSingle();

      if (userData == null) return;
      final int dbUserId = userData['user_id'];

      await Supabase.instance.client.from('tasbih_logs').insert({
        'user_id': dbUserId,
        'zikr_name': _zikrController.text,
        'count': count,
        // completed_at is default current timestamp
      });

      setState(() {
        history.insert(0, {
          'zikr': _zikrController.text,
          'count': count,
          'time': DateTime.now().toString().substring(0, 16),
        });
        count = 0;
      });

    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to save: $e")));
    }
  }

  Future<void> _deleteItem(int index) async {
    // Note: Local deletion only for now unless we implement delete API
    // Schema implies we can delete.
     setState(() => history.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Tasbih Counter", style: TextStyle(color: Color(0xFF2D3E3A))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Color(0xFF2D3E3A)),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40),
                  child: TextField(
                    controller: _zikrController,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(border: InputBorder.none, hintText: "Enter Zikr..."),
                    style: TextStyle(fontSize: 24, color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(height: 20),
                GestureDetector(
                  onTap: () => setState(() => count++),
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Theme.of(context).primaryColor.withValues(alpha: 0.4), blurRadius: 20, offset: Offset(0, 10))],
                    ),
                    child: Center(
                      child: Text(
                        "$count",
                        style: TextStyle(fontSize: 60, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () {
                         setState(() {
                           count = 0;
                         });
                      },
                      icon: Icon(Icons.refresh),
                      tooltip: "Reset",
                    ),
                    SizedBox(width: 20),
                    ElevatedButton.icon(
                      onPressed: _saveCount,
                      icon: Icon(Icons.save),
                      label: Text("Save"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Theme.of(context).primaryColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("History", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Expanded(
                    child: _isLoading 
                      ? Center(child: CircularProgressIndicator()) 
                      : (history.isEmpty 
                          ? Center(child: Text("No history yet", style: TextStyle(color: Colors.grey)))
                          : ListView.builder(
                              itemCount: history.length,
                              itemBuilder: (context, index) {
                                final item = history[index];
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(item['zikr'], style: TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text(item['time']),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text("${item['count']}", style: TextStyle(color: Theme.of(context).primaryColor, fontSize: 18, fontWeight: FontWeight.bold)),
                                      IconButton(
                                        icon: Icon(Icons.delete_outline, size: 20, color: Colors.grey),
                                        onPressed: () => _deleteItem(index),
                                      )
                                    ],
                                  ),
                                );
                              },
                            )),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
