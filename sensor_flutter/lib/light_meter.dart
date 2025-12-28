import 'dart:async';
import 'package:flutter/material.dart';
import 'package:light_sensor/light_sensor.dart';

class LightMeter extends StatefulWidget {
  const LightMeter({super.key});

  @override
  State<LightMeter> createState() => _LightMeterState();
}

class _LightMeterState extends State<LightMeter> {
  int _luxValue = 0;
  String _statusMessage = "";
  StreamSubscription<int>? _subscription;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  Future<void> _startListening() async {
    try {
      final hasSensor = await LightSensor.hasSensor();
      if (!mounted) return;

      if (hasSensor) {
        _statusMessage = "Đang đo...";
        _subscription = LightSensor.luxStream().listen(
              (lux) {
            if (!mounted) return;
            setState(() => _luxValue = lux);
          },
          onError: (e) {
            if (!mounted) return;
            setState(() => _statusMessage = "Lỗi đọc cảm biến: $e");
          },
        );
        setState(() {});
      } else {
        setState(() => _statusMessage = "Thiết bị KHÔNG có cảm biến ánh sáng!");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMessage = "Lỗi: $e");
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  String getLightStatus(int lux) {
    if (lux < 10) return "TỐI OM (Phòng kín)";
    if (lux < 500) return "SÁNG VỪA (Trong nhà)";
    return "RẤT SÁNG (Ngoài trời)";
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = _luxValue < 50;

    return Scaffold(
      backgroundColor: isDark ? Colors.black87 : Colors.white,
      appBar: AppBar(
        title: const Text("Light Meter"),
        backgroundColor: isDark ? Colors.black : null,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lightbulb,
                  size: 100,
                  color: isDark ? Colors.grey : Colors.orangeAccent,
                ),
                const SizedBox(height: 20),
                Text(
                  "$_luxValue LUX",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  getLightStatus(_luxValue),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 16),
                if (_statusMessage.isNotEmpty)
                  Text(
                    _statusMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDark ? Colors.white60 : Colors.black45,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
