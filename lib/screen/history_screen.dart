// ignore_for_file: library_private_types_in_public_api

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:location/location.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../widgets/merchant_card.dart';

// 🚀 Added single safe import
import '../l10n/app_localizations.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // We keep the internal English state so Firestore queries still work perfectly
  String _selectedCategory = "Marked Irrelevant";

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  LatLng _userPosition = const LatLng(-6.1119, 106.7410);

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _getUserLocation() async {
    try {
      LocationData loc = await Location().getLocation();

      if (loc.latitude == null || loc.longitude == null) return;

      setState(() {
        _userPosition = LatLng(loc.latitude!, loc.longitude!);
      });
    } catch (_) {}
  }

  String _getStatusFilter() {
    switch (_selectedCategory) {
      case "Marked Irrelevant":
        return "irrelevant";
      case "Approached Stores":
        return "approached";
      case "Rejected Outlets":
        return "rejected";
      default:
        return "irrelevant";
    }
  }

  bool get _isAcceptedCategory => _selectedCategory == "Accepted";

  Stream<QuerySnapshot<Map<String, dynamic>>> _getHistoryStream() {
    if (_isAcceptedCategory) {
      return FirebaseFirestore.instance
          .collection('acquired_merchants')
          .snapshots();
    }

    return FirebaseFirestore.instance
        .collection('nearby_prospects')
        .where('status', isEqualTo: _getStatusFilter())
        .snapshots();
  }

  bool _matchesSearchQuery(Map<String, dynamic> data) {
    if (_searchQuery.trim().isEmpty) return true;

    final query = _searchQuery.trim().toLowerCase();

    final searchableText = [
      data['name'],
      data['address'],
      data['google_address'],
      data['contact_name'],
      data['phone_number'],
      data['notes'],
    ].where((v) => v != null).join(' ').toLowerCase();

    final queryWords = query
        .split(RegExp(r'\s+'))
        .where((word) => word.trim().isNotEmpty)
        .toList();

    if (queryWords.isEmpty) return true;

    return queryWords.every((word) => searchableText.contains(word));
  }

  Future<void> _unarchiveMerchantSpot(String docId) async {
    await FirebaseFirestore.instance
        .collection('nearby_prospects')
        .doc(docId)
        .update({'status': FieldValue.delete()});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.merchantRepooled)),
      );
    }
  }

  Future<void> _removeFromAcquired(String docId) async {
    await FirebaseFirestore.instance
        .collection('acquired_merchants')
        .doc(docId)
        .delete();

    await FirebaseFirestore.instance
        .collection('nearby_prospects')
        .doc(docId)
        .set({'status': FieldValue.delete()}, SetOptions(merge: true));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.merchantRemovedAcquired),
        ),
      );
    }
  }

  double _toDouble(dynamic value, double fallback) {
    if (value == null) return fallback;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is num) return value.toDouble();

    return double.tryParse(value.toString()) ?? fallback;
  }

  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    var p = 0.017453292519943295;
    var c = math.cos;

    var a =
        0.5 -
        c((lat2 - lat1) * p) / 2 +
        c(lat1 * p) * c(lat2 * p) * (1 - c((lon2 - lon1) * p)) / 2;

    return 12742 * math.asin(math.sqrt(a));
  }

  // 🚀 Helper to safely translate the internal string variables for the UI
  String _getLocalizedCategory(String category, AppLocalizations l10n) {
    switch (category) {
      case "Marked Irrelevant":
        return l10n.catMarkedIrrelevant;
      case "Approached Stores":
        return l10n.catApproachedStores;
      case "Rejected Outlets":
        return l10n.catRejectedOutlets;
      case "Accepted":
        return l10n.catAccepted;
      default:
        return category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const Color myBlue = Color(0xFF003366);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.historyArchivesTitle,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: myBlue,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  isExpanded: true,
                  style: const TextStyle(
                    color: myBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  items:
                      [
                        "Marked Irrelevant",
                        "Approached Stores",
                        "Rejected Outlets",
                        "Accepted",
                      ].map((val) {
                        return DropdownMenuItem(
                          value: val,
                          // 🚀 Dynamically translates the dropdown item display text
                          child: Text(_getLocalizedCategory(val, l10n)),
                        );
                      }).toList(),
                  onChanged: (newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedCategory = newValue;
                      });
                    }
                  },
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: l10n.searchCategory(
                  _getLocalizedCategory(_selectedCategory, l10n),
                ),
                prefixIcon: const Icon(Icons.search, color: myBlue),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = "";
                          });
                          FocusScope.of(context).unfocus();
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: myBlue),
                ),
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _getHistoryStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFFF2AE1C)),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      l10n.errorLoadingCategory(
                        _getLocalizedCategory(_selectedCategory, l10n),
                        snapshot.error.toString(),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.noElementsUnderCategory(
                        _getLocalizedCategory(_selectedCategory, l10n),
                      ),
                      style: const TextStyle(color: Colors.grey),
                    ),
                  );
                }

                final docs = snapshot.data!.docs.where((doc) {
                  return _matchesSearchQuery(doc.data());
                }).toList();

                if (docs.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.noResultsMatching(_searchQuery),
                      style: const TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data();

                    final double lat = _toDouble(
                      data['latitude'],
                      _userPosition.latitude,
                    );

                    final double lng = _toDouble(
                      data['longitude'],
                      _userPosition.longitude,
                    );

                    final double dist = _calculateDistance(
                      _userPosition.latitude,
                      _userPosition.longitude,
                      lat,
                      lng,
                    );

                    return ReusableMerchantCard(
                      name: data['name'] ?? l10n.unknownStore,
                      address: data['google_address'] ?? data['address'] ?? '',
                      distance: dist,
                      status: _isAcceptedCategory ? 'accepted' : data['status'],
                      activeAlbum: data['route_album'],
                      contactName: data['contact_name'],
                      phoneNumber: data['phone_number'],
                      notes: data['notes'],
                      onAddToRoute: () {},
                      onApproached: () {},
                      onAccepted: () {},
                      onRejected: () {},
                      onIrrelevant: () {},
                      onUnarchive: () {
                        if (_isAcceptedCategory) {
                          _removeFromAcquired(doc.id);
                        } else {
                          _unarchiveMerchantSpot(doc.id);
                        }
                      },
                      onEditDetails: (newContact, newPhone, newNotes) async {
                        await doc.reference.update({
                          'contact_name': newContact,
                          'phone_number': newPhone,
                          'notes': newNotes,
                        });
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
