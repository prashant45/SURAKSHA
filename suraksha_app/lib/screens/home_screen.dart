import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'contacts_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  static const platform = MethodChannel('com.suraksha_app/sms');

  List<String> emergencyContacts = [];
  String locationText = "📍 Location: Not available";
  bool isSending = false;
  Timer? liveLocationTimer;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _loadContacts();
    _updateLocation();
    _startAutoLocationUpdates();
  }

  @override
  void dispose() {
    liveLocationTimer?.cancel();
    super.dispose();
  }

  // ✅ Request permissions
  Future<void> _requestPermissions() async {
    await [
      Permission.location,
      Permission.sms,
      Permission.phone,
    ].request();
  }

  // ✅ Load saved contacts
  Future<void> _loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      emergencyContacts = prefs.getStringList('contacts') ?? [];
    });
  }

  // ✅ Get current location (fast & safe)
  Future<Position?> _getAccurateLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => locationText = "⚠️ Enable location services!");
        await Geolocator.openLocationSettings();
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }

      if (permission == LocationPermission.deniedForever) return null;

      // ✅ Quick: last known position
      Position? pos = await Geolocator.getLastKnownPosition();

      if (pos != null) {
        setState(() {
          locationText =
              "📍 ${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}";
        });
      }

      // ✅ Background fetch new position
      Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).then((freshPos) {
        setState(() {
          locationText =
              "📍 ${freshPos.latitude.toStringAsFixed(4)}, ${freshPos.longitude.toStringAsFixed(4)}";
        });
      });

      return pos;
    } catch (e) {
      debugPrint("❌ Location Error: $e");
      return null;
    }
  }

  // ✅ Update location text
  Future<void> _updateLocation() async {
    final pos = await _getAccurateLocation();
    if (pos != null) {
      setState(() {
        locationText =
            "📍 ${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}";
      });
    } else {
      setState(() => locationText = "⚠️ Location unavailable");
    }
  }

  // ✅ Auto-update every 5 seconds
  void _startAutoLocationUpdates() {
    liveLocationTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _updateLocation();
    });
  }

  // ✅ Siren + blinking
  Future<void> _playSiren() async {
    try {
      await _audioPlayer.play(AssetSource('70938__guitarguy1985__police2.wav'));
      for (int i = 0; i < 6; i++) {
        await Future.delayed(const Duration(milliseconds: 300));
        SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
          statusBarColor: i.isEven ? Colors.red : Colors.white,
        ));
      }
    } catch (e) {
      debugPrint("❌ Siren Error: $e");
    }
  }

  // ✅ SOS: WhatsApp (first contact) + SMS (others)
  Future<void> _sendSOS() async {
    if (isSending) return;
    setState(() => isSending = true);

    if (emergencyContacts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ No contacts added!")),
      );
      setState(() => isSending = false);
      return;
    }

    _playSiren();

    final pos = await _getAccurateLocation();
    final mapsLink = pos != null
        ? "https://maps.google.com/?q=${pos.latitude},${pos.longitude}"
        : "Location unavailable";

    final message =
        "🚨 EMERGENCY ALERT!\nI’m in danger! Please help me!\nMy location: $mapsLink";

    // ✅ WhatsApp to first contact
    await _sendToWhatsApp(emergencyContacts.first, message);

    // ✅ SMS to others
    for (final number in emergencyContacts.skip(1).take(4)) {
      await _sendNativeSMS(number, message);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ SOS sent successfully!")),
    );

    setState(() => isSending = false);
  }

  // ✅ Send WhatsApp
  Future<void> _sendToWhatsApp(String number, String message) async {
    try {
      final waUrl = Uri.parse(
          "https://wa.me/$number?text=${Uri.encodeComponent(message)}");
      if (await canLaunchUrl(waUrl)) {
        await launchUrl(waUrl, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint("❌ WhatsApp error: $e");
    }
  }

  // ✅ Send SMS (background)
  Future<void> _sendNativeSMS(String number, String message) async {
    try {
      await platform.invokeMethod('sendSMS', {
        'number': number,
        'message': message,
      });
    } catch (e) {
      debugPrint("❌ SMS error: $e");
    }
  }

  // ✅ Emergency Call
  Future<void> _callEmergency() async {
    if (await Permission.phone.request().isGranted) {
      final callUri = Uri(scheme: 'tel', path: '112');
      if (await canLaunchUrl(callUri)) {
        await launchUrl(callUri, mode: LaunchMode.externalApplication);
      }
    }
  }

  // ✅ UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🚨 Suraksha SOS"),
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.contacts),
            tooltip: "Manage Contacts",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactsScreen()),
              ).then((_) => _loadContacts());
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                locationText,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                icon: const Icon(Icons.warning_rounded, size: 30),
                label: const Text("SEND SOS 🚨"),
                onPressed: _sendSOS,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 60, vertical: 18),
                  textStyle: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.phone, size: 28),
                label: const Text("CALL 112"),
                onPressed: _callEmergency,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
