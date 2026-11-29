import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/language_service.dart';
import '../services/translations.dart';

/// Refund Query - Flutter version of refund-query.html
/// REAL REQUEST FORM - NOT history page. Policy page is refund.html.
/// Flow: Select Booking -> Reason + Details + Amount + Method + Destination -> Submit
/// Saves: refundRequests/{id} + allRefundRequests/{id} + bookings/{id}/refundRequested
/// With: Client Photo Name Phone Email + Patient + Nurse + Booking ID + Amount + Reason + Time
/// Policy: 100% before accept, 50% within 24h after accept, 0% after service starts (100% if nurse no-show)

class RefundQueryScreen extends StatefulWidget {
  const RefundQueryScreen({super.key});
  @override
  State<RefundQueryScreen> createState() => _RefundQueryScreenState();
}

class _RefundQueryScreenState extends State<RefundQueryScreen> {
  String clientName = 'ASABERE PETER';
  String clientPhone = '+233502957280';
  String clientEmail = 'lovecareglobal@gmail.com';
  String clientPhoto = '';
  Map<String, Map> allBookings = {};
  String? selectedBookingId;
  Map? selectedBooking;
  List<Map> refundHistory = [];
  String refundReason = '';
  String refundMethod = 'momo';
  final _detailsCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _destinationCtrl = TextEditingController();
  String status = '';
  bool isStatusOk = true;
  bool isSubmitting = false;

  final List<Map<String, String>> reasons = [
    {'value': 'nurse_rejected', 'label': 'rqReason_nurse_rejected'},
    {'value': 'nurse_no_show', 'label': 'rqReason_nurse_no_show'},
    {'value': 'cancelled_before_accept', 'label': 'rqReason_cancelled_before_accept'},
    {'value': 'cancelled_within_24h', 'label': 'rqReason_cancelled_within_24h'},
    {'value': 'double_payment', 'label': 'rqReason_double_payment'},
    {'value': 'increase_rate', 'label': 'rqReason_increase_rate'},
    {'value': 'other', 'label': 'rqReason_other'},
  ];

  @override
  void initState() {
    super.initState();
    _loadClientAndBookings();
    _loadRefundHistory();
  }

  Future<void> _loadClientAndBookings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      clientPhone = prefs.getString('clientPhone') ?? prefs.getString('phone') ?? '+233502957280';
      clientName = prefs.getString('clientName') ?? prefs.getString('fullName') ?? 'ASABERE PETER';
      clientEmail = prefs.getString('clientEmail') ?? prefs.getString('email') ?? 'lovecareglobal@gmail.com';
      clientPhoto = prefs.getString('clientPhotoUrl') ?? prefs.getString('clientPhoto') ?? prefs.getString('photoUrl') ?? '';
    });
    try {
      final snap = await FirebaseDatabase.instance.ref('bookings').get();
      final snap2 = await FirebaseDatabase.instance.ref('allBookings').get();
      Map<String, dynamic> bookings = {};
      if (snap.exists) bookings.addAll(Map<String, dynamic>.from(snap.value as Map));
      if (snap2.exists) bookings.addAll(Map<String, dynamic>.from(snap2.value as Map));
      final myPhoneDigits = clientPhone.replaceAll(RegExp(r'[^0-9]'), '');
      Map<String, Map> filtered = {};
      bookings.forEach((id, val) {
        final b = Map<String, dynamic>.from(val as Map);
        final bPhone = (b['clientPhone'] ?? b['phone'] ?? '').toString().replaceAll(RegExp(r'[^0-9]'), '');
        final phoneMatch = bPhone.isNotEmpty && myPhoneDigits.isNotEmpty && (bPhone == myPhoneDigits || (bPhone.length >= 9 && myPhoneDigits.length >= 9 && bPhone.substring(bPhone.length - 9) == myPhoneDigits.substring(myPhoneDigits.length - 9)));
        final emailMatch = b['clientEmail'] != null && clientEmail.isNotEmpty && b['clientEmail'].toString().toLowerCase() == clientEmail.toLowerCase();
        if (phoneMatch || emailMatch) filtered[id] = b;
      });
      setState(() => allBookings = filtered);
    } catch (e) {
      setState(() => status = '${tr('rqErrorLoadingBookings')}: $e');
    }
  }

  void _onBookingSelect(String? id) {
    setState(() {
      selectedBookingId = id;
      selectedBooking = id == null ? null : allBookings[id];
      if (selectedBooking != null) {
        _amountCtrl.text = (selectedBooking!['amount'] ?? 0).toString();
      }
    });
  }

  Future<void> _submitRefund() async {
    if (selectedBookingId == null) { setState(() { status = tr('rqSelectBookingFirst'); isStatusOk = false; }); return; }
    if (refundReason.isEmpty) { setState(() { status = tr('rqSelectReason'); isStatusOk = false; }); return; }
    if (_detailsCtrl.text.trim().isEmpty) { setState(() { status = tr('rqExplainDetails'); isStatusOk = false; }); return; }
    setState(() { status = tr('rqSubmitting'); isStatusOk = true; isSubmitting = true; });
    try {
      final b = selectedBooking!;
      final refundId = 'RFD_${DateTime.now().millisecondsSinceEpoch}_$selectedBookingId';
      final refundData = {
        'refundId': refundId,
        'bookingId': b['bookingId'] ?? selectedBookingId,
        'bookingKey': selectedBookingId,
        'status': 'pending',
        'reason': refundReason,
        'details': _detailsCtrl.text.trim(),
        'amount': double.tryParse(_amountCtrl.text.trim()) ?? (b['amount'] ?? 0),
        'currency': b['currency'] ?? 'GHS',
        'method': refundMethod,
        'destination': _destinationCtrl.text.trim(),
        'clientName': b['clientName'] ?? clientName,
        'clientPhone': b['clientPhone'] ?? b['phone'] ?? clientPhone,
        'clientEmail': b['clientEmail'] ?? clientEmail,
        'clientPhotoUrl': b['clientPhotoUrl'] ?? b['clientPhoto'] ?? clientPhoto,
        'clientPhoto': b['clientPhotoUrl'] ?? clientPhoto,
        'patientName': b['patientName'] ?? '',
        'patientPhone': b['patientPhone'] ?? '',
        'patientLocation': b['patientLocation'] ?? '',
        'patientLat': b['patientLat'],
        'patientLng': b['patientLng'],
        'nurseName': b['nurseName'] ?? '',
        'nursePhone': b['nursePhone'] ?? '',
        'nursePhotoUrl': b['nursePhotoUrl'] ?? '',
        'nurseId': b['nurseId'] ?? '',
        'paystackRef': b['paystackRef'] ?? '',
        'bookingStatus': b['status'] ?? '',
        'bookingTime': b['time'] ?? DateTime.now().millisecondsSinceEpoch,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
        'createdAtStr': DateTime.now().toString(),
        'clientLat': b['clientLat'],
        'clientLng': b['clientLng'],
      };
      await FirebaseDatabase.instance.ref('refundRequests/$refundId').set(refundData);
      await FirebaseDatabase.instance.ref('bookings/$selectedBookingId').update({'refundRequested': true, 'refundId': refundId, 'refundReason': refundReason, 'refundStatus': 'pending', 'refundRequestedAt': DateTime.now().millisecondsSinceEpoch});
      await FirebaseDatabase.instance.ref('allRefundRequests/$refundId').set(refundData);
      setState(() {
        status = '✅ ${tr('rqSubmitted')} ID: $refundId\n${tr('rqClient')}: $clientName • ${tr('rqPhone')}: $clientPhone • ${tr('rqEmail')}: $clientEmail • ${tr('rqPhoto')}: ${clientPhoto.isNotEmpty ? tr('rqYes') : tr('rqNo')}\n${tr('rqBooking')}: ${b['bookingId'] ?? selectedBookingId} • ${tr('rqAmount')}: GHS ${_amountCtrl.text} • ${tr('rqReason')}: $refundReason\n${tr('rqCeoProcessNote')}';
        isStatusOk = true;
        _detailsCtrl.clear();
      });
      _loadRefundHistory();
    } catch (e) {
      setState(() { status = '❌ ${tr('rqError')}: $e'; isStatusOk = false; });
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  Future<void> _loadRefundHistory() async {
    try {
      final snap = await FirebaseDatabase.instance.ref('refundRequests').get();
      if (!snap.exists) { setState(() => refundHistory = []); return; }
      final all = snap.value as Map;
      final myPhoneDigits = clientPhone.replaceAll(RegExp(r'[^0-9]'), '');
      List<Map> mine = [];
      all.forEach((k, val) {
        final r = Map<String, dynamic>.from(val as Map);
        final bPhone = (r['clientPhone'] ?? '').toString().replaceAll(RegExp(r'[^0-9]'), '');
        if (bPhone.isNotEmpty && myPhoneDigits.isNotEmpty && bPhone.length >= 9 && myPhoneDigits.length >= 9 && bPhone.substring(bPhone.length - 9) == myPhoneDigits.substring(myPhoneDigits.length - 9)) {
          mine.add(r);
        }
      });
      mine.sort((a, b) => (b['createdAt'] as num).compareTo(a['createdAt'] as num));
      setState(() => refundHistory = mine);
    } catch (_) {}
  }

  Future<void> _openWhatsApp() async {
    final url = Uri.parse('https://wa.me/233544121814?text=Hello%20CEO%20I%20want%20refund%20for%20booking%20${selectedBookingId ?? ''}');
    if (await canLaunchUrl(url)) await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Color _statusColor(String s) {
    if (s == 'approved' || s == 'paid') return Colors.green;
    if (s == 'rejected') return Colors.red;
    return Colors.amber;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0A1C),
      appBar: AppBar(
        title: Text(tr('rqTitle'), style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1A1633),
        actions: [DropdownButtonHideUnderline(child: DropdownButton<String>(value: LanguageService.instance.locale.languageCode, dropdownColor: const Color(0xFF0C0A1E), icon: const Icon(Icons.language, color: Colors.white, size: 24), items: LanguageService.languageNames.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value, style: const TextStyle(color: Colors.black)))).toList(), onChanged: (v) { if (v != null) LanguageService.instance.setLanguage(v); })), TextButton(onPressed: () {}, child: const Text('SOS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Client Card
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFFB923C).withOpacity(0.08), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFFB923C).withOpacity(0.2))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('rqRequestRefundHeader'), style: TextStyle(color: Color(0xFFFACC15), fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 10),
            Row(children: [
              CircleAvatar(radius: 24, backgroundImage: clientPhoto.isNotEmpty ? NetworkImage(clientPhoto) : null, child: clientPhoto.isEmpty ? Text(clientName.isNotEmpty ? clientName[0] : 'C') : null),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(clientName, style: const TextStyle(fontWeight: FontWeight.bold)), Text(clientPhone, style: const TextStyle(color: Color(0xFF86EFAC), fontSize: 11)), Text(clientEmail, style: const TextStyle(color: Color(0xFFA78BFA), fontSize: 10))])),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFFACC15).withOpacity(0.15), borderRadius: BorderRadius.circular(20)), child: Text(tr('rqYou'), style: TextStyle(fontSize: 9, color: Color(0xFFFDE68A)))),
            ]),
            const SizedBox(height: 8),
            Text('${allBookings.length} ${tr('rqBookingsFoundFor')} $clientName • $clientPhone • ${tr('rqPhoto')}: ${clientPhoto.isNotEmpty ? tr('rqYes') : tr('rqNo')} — ${tr('rqSelectOneToRequest')}', style: const TextStyle(color: Colors.grey, fontSize: 10)),
          ])),
          const SizedBox(height: 12),
          // Booking Select
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF1C1238), borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('rqSelectBookingToRefund'), style: TextStyle(fontWeight: FontWeight.bold)),
            Text(tr('rqSelectBookingHint'), style: TextStyle(color: Color(0xFFA78BFA), fontSize: 11)),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(value: selectedBookingId, decoration: InputDecoration(labelText: tr('rqYourBookings'), border: OutlineInputBorder()), items: allBookings.entries.map((e) {
              final b = e.value;
              return DropdownMenuItem(value: e.key, child: Text('${b['bookingId'] ?? e.key} • ${b['status'] ?? 'pending'} • ${b['nurseName'] ?? 'Nurse'} • ${b['currency'] ?? 'GHS'} ${b['amount'] ?? 0}', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis));
            }).toList(), onChanged: _onBookingSelect, hint: Text(tr('rqSelectBookingHint2'))),
            if (selectedBooking != null) ...[
              const SizedBox(height: 12),
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(14)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${selectedBooking!['bookingId'] ?? selectedBookingId} — ${selectedBooking!['status'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                Text('${tr('rqNurse')}: ${selectedBooking!['nurseName'] ?? ''} • ${selectedBooking!['nursePhone'] ?? ''}', style: const TextStyle(color: Color(0xFF86EFAC), fontSize: 11)),
                Text('${tr('rqPatient')}: ${selectedBooking!['patientName'] ?? ''} • ${selectedBooking!['patientLocation'] ?? ''} • ${tr('rqAmount')}: ${selectedBooking!['currency'] ?? 'GHS'} ${selectedBooking!['amount'] ?? 0}', style: const TextStyle(color: Color(0xFFA78BFA), fontSize: 11)),
                Text('${tr('rqPayRef')}: ${selectedBooking!['paystackRef'] ?? ''}', style: const TextStyle(color: Colors.grey, fontSize: 10)),
              ])),
            ],
          ])),
          const SizedBox(height: 12),
          // Refund Form
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF1C1238), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFFACC15), width: 2)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('rqFormTitle'), style: TextStyle(color: Color(0xFFFACC15), fontWeight: FontWeight.bold, fontSize: 14)),
            Text(tr('rqFormSubtitle'), style: TextStyle(color: Color(0xFFA78BFA), fontSize: 11)),
            const SizedBox(height: 12),
            Text(tr('rqRefundReasonLabel'), style: TextStyle(color: Color(0xFFFACC15), fontSize: 11, fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(value: refundReason.isEmpty ? null : refundReason, decoration: const InputDecoration(border: OutlineInputBorder()), items: reasons.map((r) => DropdownMenuItem(value: r['value'], child: Text(tr(r['label']!), style: const TextStyle(fontSize: 12)))).toList(), onChanged: (v) => setState(() => refundReason = v ?? ''), hint: Text(tr('rqSelectReasonHint'))),
            const SizedBox(height: 12),
            Text(tr('rqDetailsLabel'), style: TextStyle(color: Color(0xFFFACC15), fontSize: 11, fontWeight: FontWeight.bold)),
            TextField(controller: _detailsCtrl, maxLines: 3, decoration: InputDecoration(hintText: tr('rqExplainHint'), border: OutlineInputBorder())),
            const SizedBox(height: 12),
            Text(tr('rqRefundAmountLabel'), style: TextStyle(color: Color(0xFFFACC15), fontSize: 11, fontWeight: FontWeight.bold)),
            TextField(controller: _amountCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(border: OutlineInputBorder())),
            const SizedBox(height: 12),
            Text(tr('rqRefundMethodLabel'), style: TextStyle(color: Color(0xFFFACC15), fontSize: 11, fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(value: refundMethod, decoration: const InputDecoration(border: OutlineInputBorder()), items: [DropdownMenuItem(value: 'momo', child: Text(tr('rqMethodMomo'))), DropdownMenuItem(value: 'card', child: Text(tr('rqMethodCard'))), DropdownMenuItem(value: 'paystack_original', child: Text(tr('rqMethodPaystack')))], onChanged: (v) => setState(() => refundMethod = v ?? 'momo')),
            const SizedBox(height: 12),
            Text(tr('rqDestinationLabel'), style: TextStyle(color: Color(0xFFFACC15), fontSize: 11, fontWeight: FontWeight.bold)),
            TextField(controller: _destinationCtrl, decoration: InputDecoration(hintText: tr('rqDestinationHint'), border: OutlineInputBorder())),
            const SizedBox(height: 16),
            if (status.isNotEmpty) Container(width: double.infinity, padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: isStatusOk ? Colors.green.withOpacity(0.15) : Colors.red.withOpacity(0.15), borderRadius: BorderRadius.circular(10)), child: Text(status, style: TextStyle(color: isStatusOk ? const Color(0xFF86EFAC) : const Color(0xFFFCA5A5), fontSize: 11))),
            const SizedBox(height: 10),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: isSubmitting ? null : _submitRefund, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFACC15), padding: const EdgeInsets.symmetric(vertical: 14)), child: Text(isSubmitting ? tr('rqSubmittingBtn') : tr('rqSubmitBtn'), style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12)))),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: ElevatedButton.icon(onPressed: _openWhatsApp, icon: const Icon(Icons.chat), label: Text(tr('rqWhatsAppCeo'), style: TextStyle(fontSize: 11)), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)))),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.notifications), label: Text(tr('rqGoToAlerts'), style: TextStyle(fontSize: 11)))),
            ]),
          ])),
          const SizedBox(height: 12),
          // History
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF1C1238), borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('rqHistoryTitle'), style: TextStyle(fontWeight: FontWeight.bold)),
            Text(tr('rqHistorySubtitle'), style: TextStyle(color: Color(0xFFA78BFA), fontSize: 11)),
            const SizedBox(height: 10),
            if (refundHistory.isEmpty) Text(tr('rqNoRefundsYet'), style: TextStyle(color: Colors.grey)),
            ...refundHistory.map((r) => Container(
              margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(14), border: Border.all(color: _statusColor(r['status'].toString()).withOpacity(0.3))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Expanded(child: Text('${r['refundId']} — ${r['bookingId']}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12))), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: _statusColor(r['status'].toString()), borderRadius: BorderRadius.circular(20)), child: Text(r['status'].toString().toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)))]),
                const SizedBox(height: 6),
                Text('${tr('rqReason')}: ${r['reason']} • ${tr('rqAmount')}: ${r['currency']} ${r['amount']} • ${tr('rqMethod')}: ${r['method']} • ${r['createdAtStr']}', style: const TextStyle(color: Color(0xFFA78BFA), fontSize: 11)),
                Text('${tr('rqClient')}: ${r['clientName']} • ${r['clientPhone']} • ${r['clientEmail']} • ${tr('rqPhoto')}: ${r['clientPhotoUrl'] != null && r['clientPhotoUrl'].toString().isNotEmpty ? tr('rqYes') : tr('rqNo')}', style: const TextStyle(color: Colors.white60, fontSize: 10)),
                Text('${tr('rqPatient')}: ${r['patientName'] ?? ''} • ${tr('rqNurse')}: ${r['nurseName'] ?? ''} • ${tr('rqDetails')}: ${r['details']}', style: const TextStyle(color: Colors.white60, fontSize: 10)),
              ]),
            )),
          ])),
          const SizedBox(height: 12),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12), border: Border.all(style: BorderStyle.solid, color: const Color(0xFFA855F7).withOpacity(0.2))), child: Text(tr('rqHowItWorks'), style: TextStyle(color: Color(0xFFA78BFA), fontSize: 10))),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }
}
