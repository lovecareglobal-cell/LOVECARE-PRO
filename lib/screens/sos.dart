import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../services/language_service.dart';
import '../services/translations.dart';

/// SOS Emergency - Flutter version of sos.html
/// - GPS auto-capture on open, fallback Accra 5.6037, -0.1870 if GPS fails (same as HTML)
/// - Saves sos_lat / sos_lng to SharedPreferences
/// - Buttons: Call Police 112, Call Ambulance 193, Find Nearby Police, Open in Google Maps, Share Location (WhatsApp / Share)

class SOSScreen extends StatefulWidget {
  const SOSScreen({super.key});
  @override
  State<SOSScreen> createState() => _SOSScreenState();
}

class _SOSScreenState extends State<SOSScreen> {
  double? lat, lng, acc;
  String locText = '';
  String accText = '';

  @override
  void initState() {
    super.initState();
    locText = tr('sosGettingLocation');
    _getLocation();
  }

  Future<void> _getLocation() async {
    setState(() => locText = tr('sosLocating'));
    try {
      final perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        setState(() { lat = 5.6037; lng = -0.1870; locText = tr('sosGpsFailedPermission'); });
        return;
      }
      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high, timeLimit: const Duration(seconds: 10));
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('sos_lat', pos.latitude);
      await prefs.setDouble('sos_lng', pos.longitude);
      setState(() {
        lat = pos.latitude; lng = pos.longitude; acc = pos.accuracy;
        locText = '${tr('sosLocationCaptured')}:\n${lat!.toStringAsFixed(6)}, ${lng!.toStringAsFixed(6)}';
        accText = '${tr('sosAccuracy')}: ${acc!.toStringAsFixed(0)}m • ${DateTime.now()} - ${tr('sosReadyMaps')}';
      });
    } catch (e) {
      setState(() { lat = 5.6037; lng = -0.1870; locText = '${tr('sosGpsFailed')}: $e - ${tr('sosEnableLocation')}'; });
    }
  }

  Future<void> _call(String number) async {
    final url = Uri.parse('tel:$number');
    if (await canLaunchUrl(url)) await launchUrl(url);
  }

  Future<void> _findNearbyPolice() async {
    if (lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('sosGettingLocationFirst'))));
      await _getLocation();
      await Future.delayed(const Duration(milliseconds: 1500));
    }
    final la = lat ?? 5.6037, lo = lng ?? -0.1870;
    final url = Uri.parse('https://www.google.com/maps/search/police+station+near+me/@$la,$lo,15z');
    if (await canLaunchUrl(url)) await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> _openInGoogleMaps() async {
    if (lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('sosNoGpsAccra'))));
      final url = Uri.parse('https://www.google.com/maps/search/police+station/@5.6037,-0.1870,14z');
      if (await canLaunchUrl(url)) await launchUrl(url, mode: LaunchMode.externalApplication);
      return;
    }
    final url = Uri.parse('https://www.google.com/maps?q=$lat,$lng&z=16');
    if (await canLaunchUrl(url)) await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> _shareLocation() async {
    if (lat == null || lng == null) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('sosAllowGpsFirst')))); return; }
    final msg = '🚨 ${tr('sosEmergencyShare')} - LOVE CARE GLOBAL\n${tr('sosNeedHelp')}\nhttps://www.google.com/maps?q=$lat,$lng\n${tr('sosAccuracy')}: ${acc != null ? acc!.toStringAsFixed(0) + 'm' : ''}\n${tr('sosTime')}: ${DateTime.now()}\n${tr('sosPolice')}: 112';
    await Share.share(msg, subject: tr('sosShareSubject'));
  }

  Future<void> _copyText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('sosCopied'))));
  }

  @override
  Widget build(BuildContext context) {
    final locStr = lat != null ? '${lat!.toStringAsFixed(6)}, ${lng!.toStringAsFixed(6)}' : tr('sosNoGpsYet');
    return Scaffold(
      backgroundColor: const Color(0xFF0E0A1C),
      appBar: AppBar(title: Text(tr('sosTitle'), style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF1A1633), actions: [DropdownButtonHideUnderline(child: DropdownButton<String>(value: LanguageService.instance.locale.languageCode, dropdownColor: const Color(0xFF0C0A1E), icon: const Icon(Icons.language, color: Colors.white, size: 24), items: LanguageService.languageNames.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value, style: const TextStyle(color: Colors.black)))).toList(), onChanged: (v) { if (v != null) LanguageService.instance.setLanguage(v); }))]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: const Color(0xFF1C1238), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.red.withOpacity(0.22))), child: Column(children: [
            Text(tr('sosEmergencyHeader'), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
            const SizedBox(height: 8),
            Text(tr('sosTapHelp'), textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFA78BFA), fontSize: 12)),
            const SizedBox(height: 12),
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12)), child: Column(children: [Text(locText, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)), const SizedBox(height: 6), Text(accText, style: const TextStyle(color: Colors.white60, fontSize: 11))])),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _getLocation, icon: const Icon(Icons.my_location), label: Text(tr('sosRefreshGps')), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFA855F7)))),
          ])),
          const SizedBox(height: 12),
          // Emergency calls
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF1C1238), borderRadius: BorderRadius.circular(20)), child: Column(children: [
            Text(tr('sosEmergencyCalls'), style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _callBtn(tr('sosCallPolice'), '112', Colors.red),
            _callBtn(tr('sosCallAmbulance'), '193', Colors.orange),
            _callBtn(tr('sosCallFire'), '191', Colors.deepOrange),
            _callBtn(tr('sosCallCeo'), '+233544121814', const Color(0xFFA855F7)),
          ])),
          const SizedBox(height: 12),
          // Maps + Share
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF1C1238), borderRadius: BorderRadius.circular(20)), child: Column(children: [
            Text(tr('sosLocationPolice'), style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _findNearbyPolice, style: ElevatedButton.styleFrom(backgroundColor: Colors.blue), child: Text(tr('sosFindPolice')))),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _openInGoogleMaps, style: ElevatedButton.styleFrom(backgroundColor: Colors.green), child: Text(tr('sosOpenMaps')))),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _shareLocation, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)), child: Text(tr('sosShareLocation')))),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => _copyText('🚨 ${tr('sosEmergencyShare')} - LOVE CARE GLOBAL\n${tr('sosNeedHelp')}\nhttps://www.google.com/maps?q=$lat,$lng\n${tr('sosPolice')}: 112'), child: Text(tr('sosCopyLocation')))),
            const SizedBox(height: 8),
            Text('${tr('sosLocation')}: $locStr', style: const TextStyle(color: Colors.white60, fontSize: 11)),
          ])),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _callBtn(String label, String number, Color color) => Padding(padding: const EdgeInsets.only(bottom: 8), child: SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => _call(number), style: ElevatedButton.styleFrom(backgroundColor: color, padding: const EdgeInsets.symmetric(vertical: 14)), child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)))));
}
