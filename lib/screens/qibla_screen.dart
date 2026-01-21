import 'package:flutter/material.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:math' as math;

class QiblaDirectionScreen extends StatefulWidget {
  const QiblaDirectionScreen({super.key});

  @override
  State<QiblaDirectionScreen> createState() => _QiblaDirectionScreenState();
}

class _QiblaDirectionScreenState extends State<QiblaDirectionScreen> {
  bool _hasPermission = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final status = await Permission.location.status;
    if (status.isGranted) {
      if (mounted) {
        setState(() {
          _hasPermission = true;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _hasPermission = false;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _requestPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      if (mounted) {
        setState(() {
          _hasPermission = true;
        });
      }
    } else if (status.isPermanentlyDenied) {
      if (mounted) {
        openAppSettings();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: _buildAppBar(),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_hasPermission) {
      return Scaffold(
        appBar: _buildAppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_disabled, size: 60, color: Colors.grey),
              SizedBox(height: 20),
              Text("Location permission is needed\nto show Qibla direction.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[700])),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _requestPermission,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF5E8B7E), // background color
                  foregroundColor: Colors.white, // text color
                ),
                child: Text("Grant Permission"),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildCompass(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("Qibla Direction", style: TextStyle(color: Color(0xFF2D3E3A))),
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFF2D3E3A)),
    );
  }

  Widget _buildCompass() {
    return StreamBuilder(
      stream: FlutterQiblah.qiblahStream,
      builder: (_, AsyncSnapshot<QiblahDirection> snapshot) {
        // Show Compass UI even while waiting/loading
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        final qiblahDirection = snapshot.data;
        final double qiblahAngle = (qiblahDirection?.qiblah ?? 0) * (math.pi / 180) * -1;
        
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: Text("Waiting for sensor data...", style: TextStyle(color: Colors.orange)),
                ),
                
              Stack(
                alignment: Alignment.center,
                children: [
                  // Compass Dial
                   Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300, width: 2),
                      color: Colors.white,
                    ),
                  ),
                  // Rotating Needle
                  Transform.rotate(
                    angle: qiblahAngle,
                    child: Icon(Icons.navigation, size: 150, color: Color(0xFF5E8B7E)),
                  ),
                  Positioned(
                    top: 10,
                    child: Text("Qibla", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF5E8B7E))),
                  )
                ],
              ),
              SizedBox(height: 40),
              Text("Align arrow with Qibla", style: TextStyle(color: Colors.grey, fontSize: 16)),
              SizedBox(height: 10),
              Text(
                "${(qiblahDirection?.offset ?? 0).toStringAsFixed(1)}°", 
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2D3E3A))
              ),
            ],
          ),
        );
      },
    );
  }
}
