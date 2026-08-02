// ignore_for_file: library_private_types_in_public_api
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;

// 🚀 Added single safe import
import '../l10n/app_localizations.dart';

class MerchantCustomAdderScreen extends StatefulWidget {
  const MerchantCustomAdderScreen({super.key});

  @override
  _MerchantCustomAdderScreenState createState() =>
      _MerchantCustomAdderScreenState();
}

class _MerchantCustomAdderScreenState extends State<MerchantCustomAdderScreen> {
  static const String googleApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  bool _isLoadingLocation = true;
  bool _isSaving = false;

  double? _currentLat;
  double? _currentLng;

  @override
  void initState() {
    super.initState();
    _fetchCurrentLocationAndAddress();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _fetchCurrentLocationAndAddress() async {
    try {
      final location = Location();
      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) throw Exception("GPS disabled");
      }

      PermissionStatus permissionGranted = await location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          throw Exception("GPS permission denied");
        }
      }

      final locData = await location.getLocation();
      _currentLat = locData.latitude;
      _currentLng = locData.longitude;

      if (_currentLat != null &&
          _currentLng != null &&
          googleApiKey.isNotEmpty) {
        final uri = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
          'latlng': '$_currentLat,$_currentLng',
          'key': googleApiKey,
        });

        final response = await http.get(uri);
        final data = json.decode(response.body);

        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          if (mounted) {
            setState(() {
              _addressController.text = data['results'][0]['formatted_address'];
            });
          }
        }
      }
    } catch (e) {
      debugPrint("Location/Geocoding error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.gpsErrorManual)),
        );
      }
    }

    if (mounted) {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  String _safeDocId(String input) {
    final cleaned = input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    return cleaned.isEmpty
        ? DateTime.now().microsecondsSinceEpoch.toString()
        : cleaned;
  }

  Future<void> _saveCustomMerchant() async {
    final l10n = AppLocalizations.of(context)!;
    final String name = _nameController.text.trim();
    final String address = _addressController.text.trim();

    if (name.isEmpty || address.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.nameAddressRequired)));
      return;
    }

    if (_currentLat == null || _currentLng == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.waitingGpsLock)));
      return;
    }

    setState(() => _isSaving = true);

    try {
      final String docId = _safeDocId(name);

      await FirebaseFirestore.instance
          .collection('nearby_prospects')
          .doc(docId)
          .set({
            'name': name,
            'address': address,
            'latitude': _currentLat,
            'longitude': _currentLng,
            'phone_number': _phoneController.text.trim(),
            'notes': _notesController.text.trim(),
            'source': 'manual_field_entry',
            'status': 'approached',
            'searched_at': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.merchantAddedCanvas(name))));
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint("Save error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToSave(e.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const Color myBlue = Color(0xFF003366);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.addCustomMerchantTitle,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: myBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoadingLocation
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Color(0xFFF2AE1C)),
                  const SizedBox(height: 16),
                  Text(
                    l10n.lockingGps,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.gps_fixed,
                          color: Colors.green,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.locationLocked,
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.merchantDetails,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: l10n.merchantNameStar,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _addressController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: l10n.addressEditableStar,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: l10n.phoneNumberOptional,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: l10n.initialNotesOptional,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _saveCustomMerchant,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: myBlue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            l10n.saveAndPin,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
