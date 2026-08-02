// ignore_for_file: library_private_types_in_public_api

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;

import '../widgets/merchant_card.dart';

// 🚀 Added single safe import
import '../l10n/app_localizations.dart';

class RoutePlannerScreen extends StatefulWidget {
  const RoutePlannerScreen({super.key});

  @override
  _RoutePlannerScreenState createState() => _RoutePlannerScreenState();
}

class _RoutePlannerScreenState extends State<RoutePlannerScreen> {
  LatLng? _userPosition;
  bool _isLocating = true;
  bool _isRefreshingLocation = false;
  String _searchQuery = "";

  final Location _location = Location();

  @override
  void initState() {
    super.initState();
    _getSingleInitialLocation(showFullLoading: true);
  }

  Future<void> _getSingleInitialLocation({
    required bool showFullLoading,
  }) async {
    try {
      if (showFullLoading) {
        if (mounted) {
          setState(() => _isLocating = true);
        }
      } else {
        if (mounted) {
          setState(() => _isRefreshingLocation = true);
        }
      }

      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) {
          if (mounted) {
            setState(() {
              _isLocating = false;
              _isRefreshingLocation = false;
            });
          }
          return;
        }
      }

      PermissionStatus permissionGranted = await _location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await _location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          if (mounted) {
            setState(() {
              _isLocating = false;
              _isRefreshingLocation = false;
            });
          }
          return;
        }
      }

      await _location.changeSettings(
        accuracy: LocationAccuracy.high,
        interval: 1000,
      );

      LocationData locData = await _location.getLocation();

      if (locData.latitude == null || locData.longitude == null) {
        if (mounted) {
          setState(() {
            _isLocating = false;
            _isRefreshingLocation = false;
          });
        }
        return;
      }

      if (mounted) {
        setState(() {
          _userPosition = LatLng(locData.latitude!, locData.longitude!);
          _isLocating = false;
          _isRefreshingLocation = false;
        });

        if (!showFullLoading) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.currentLocationRefreshed,
              ),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("GPS engine lock failed: $e");

      if (mounted) {
        setState(() {
          _isLocating = false;
          _isRefreshingLocation = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(
                context,
              )!.failedToRefreshLocation(e.toString()),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const Color myBlue = Color(0xFF003366);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.routeOptimizerCanvas,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: myBlue,
      ),
      body: _isLocating || _userPosition == null
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFF2AE1C)),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: (val) {
                            setState(() => _searchQuery = val.trim());
                          },
                          decoration: InputDecoration(
                            hintText: l10n.searchMerchantsInsideFolders,
                            prefixIcon: const Icon(
                              Icons.search,
                              color: myBlue,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 0,
                              horizontal: 16,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Tooltip(
                        message: l10n.refreshCurrentLocation,
                        child: IconButton(
                          onPressed: _isRefreshingLocation
                              ? null
                              : () => _getSingleInitialLocation(
                                  showFullLoading: false,
                                ),
                          style: IconButton.styleFrom(
                            backgroundColor: myBlue.withValues(alpha: 0.08),
                            foregroundColor: myBlue,
                          ),
                          icon: _isRefreshingLocation
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFFF2AE1C),
                                  ),
                                )
                              : const Icon(Icons.my_location),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('nearby_prospects')
                        .where('is_added_to_route', isEqualTo: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFF2AE1C),
                          ),
                        );
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Text(
                              l10n.noActiveRouteAlbums,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }

                      Map<String, List<Map<String, dynamic>>> groupedAlbums =
                          {};

                      for (var doc in snapshot.data!.docs) {
                        var data = doc.data() as Map<String, dynamic>;
                        String? status = data['status'];

                        if (status == 'irrelevant') continue;

                        String merchantName = data['name'] ?? l10n.unknownStore;

                        if (_searchQuery.isNotEmpty &&
                            !merchantName.toLowerCase().contains(
                              _searchQuery.toLowerCase(),
                            )) {
                          continue;
                        }

                        String albumName =
                            data['route_album'] ?? l10n.unassignedTerritory;

                        if (albumName.trim().isEmpty) {
                          albumName = l10n.unassignedTerritory;
                        }

                        double lat = _toDouble(data['latitude']);
                        double lng = _toDouble(data['longitude']);

                        groupedAlbums.putIfAbsent(albumName, () => []).add({
                          'id': doc.id,
                          'name': merchantName,
                          'address': data['address'] ?? '',
                          'latitude': lat,
                          'longitude': lng,
                          'status': status,
                          'route_album': albumName,
                          'contact_name': data['contact_name'] ?? '',
                          'phone_number': data['phone_number'] ?? '',
                          'notes': data['notes'] ?? '',
                          'place_id': data['place_id'] ?? '',
                        });
                      }

                      final sortedAlbumKeys = groupedAlbums.keys.toList()
                        ..sort();

                      if (sortedAlbumKeys.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Text(
                              l10n.noRouteMerchantsMatched,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: sortedAlbumKeys.length,
                        itemBuilder: (bc, index) {
                          final albumKey = sortedAlbumKeys[index];
                          final rawAlbumMerchants = groupedAlbums[albumKey]!;

                          return AlbumSectionCard(
                            albumName: albumKey,
                            rawMerchants: rawAlbumMerchants,
                            userPosition: _userPosition!,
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

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is num) return value.toDouble();

    return double.tryParse(value.toString()) ?? 0.0;
  }
}

class AlbumSectionCard extends StatefulWidget {
  final String albumName;
  final List<Map<String, dynamic>> rawMerchants;
  final LatLng userPosition;

  const AlbumSectionCard({
    super.key,
    required this.albumName,
    required this.rawMerchants,
    required this.userPosition,
  });

  @override
  _AlbumSectionCardState createState() => _AlbumSectionCardState();
}

class _AlbumSectionCardState extends State<AlbumSectionCard> {
  static const String _googleApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );

  bool _isExpanded = false;
  int _suggestionOffset = 0;

  List<Map<String, dynamic>> _optimizedMerchants = [];
  Future<List<Map<String, dynamic>>>? _suggestionsFuture;

  @override
  void initState() {
    super.initState();
    _processData();
  }

  @override
  void didUpdateWidget(covariant AlbumSectionCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    final bool merchantCountChanged =
        widget.rawMerchants.length != oldWidget.rawMerchants.length;

    final bool merchantContentChanged =
        _merchantSignature(widget.rawMerchants) !=
        _merchantSignature(oldWidget.rawMerchants);

    final bool locationChanged = _hasUserPositionChanged(
      oldWidget.userPosition,
      widget.userPosition,
    );

    if (merchantCountChanged || merchantContentChanged || locationChanged) {
      _processData();
    }
  }

  String _merchantSignature(List<Map<String, dynamic>> merchants) {
    return merchants
        .map((m) {
          return '${m['id']}|${m['latitude']}|${m['longitude']}|${m['status']}|${m['route_album']}';
        })
        .join(';');
  }

  bool _hasUserPositionChanged(LatLng oldPos, LatLng newPos) {
    final double distance = _calculateDistance(
      oldPos.latitude,
      oldPos.longitude,
      newPos.latitude,
      newPos.longitude,
    );

    return distance > 0.01;
  }

  void _processData() {
    _optimizedMerchants = _optimizeSequence(widget.rawMerchants);
    _suggestionsFuture = _getOnWaySuggestions();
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

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is num) return value.toDouble();

    return double.tryParse(value.toString()) ?? 0.0;
  }

  String _safeDocId(String input) {
    final cleaned = input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');

    if (cleaned.isEmpty) {
      return DateTime.now().microsecondsSinceEpoch.toString();
    }

    return cleaned;
  }

  List<Map<String, dynamic>> _optimizeSequence(
    List<Map<String, dynamic>> rawMerchants,
  ) {
    if (rawMerchants.isEmpty) return [];

    List<Map<String, dynamic>> remaining = List.from(rawMerchants);
    List<Map<String, dynamic>> optimizedChainingList = [];

    double currentLat = widget.userPosition.latitude;
    double currentLng = widget.userPosition.longitude;

    while (remaining.isNotEmpty) {
      int closestIndex = -1;
      double minLegDistance = double.infinity;

      for (int i = 0; i < remaining.length; i++) {
        double mLat = _toDouble(remaining[i]['latitude']);
        double mLng = _toDouble(remaining[i]['longitude']);

        double dynamicLegDistance = _calculateDistance(
          currentLat,
          currentLng,
          mLat,
          mLng,
        );

        if (dynamicLegDistance < minLegDistance) {
          minLegDistance = dynamicLegDistance;
          closestIndex = i;
        }
      }

      var closestMerchant = Map<String, dynamic>.from(remaining[closestIndex]);

      closestMerchant['distance'] = minLegDistance;
      optimizedChainingList.add(closestMerchant);

      currentLat = _toDouble(closestMerchant['latitude']);
      currentLng = _toDouble(closestMerchant['longitude']);

      remaining.removeAt(closestIndex);
    }

    return optimizedChainingList;
  }

  Future<List<Map<String, dynamic>>> _getOnWaySuggestions() async {
    if (_optimizedMerchants.isEmpty) return [];

    final String key = _googleApiKey.trim();

    if (key.isEmpty) {
      debugPrint("Google API key missing. Route suggestions disabled.");
      return [];
    }

    double originLat = widget.userPosition.latitude;
    double originLng = widget.userPosition.longitude;

    double destLat = _toDouble(_optimizedMerchants.last['latitude']);
    double destLng = _toDouble(_optimizedMerchants.last['longitude']);

    final dirUri =
        Uri.https('maps.googleapis.com', '/maps/api/directions/json', {
          'origin': '$originLat,$originLng',
          'destination': '$destLat,$destLng',
          'key': key,
        });

    List<Map<String, dynamic>> rawPool = [];

    try {
      final dirResponse = await http.get(dirUri);
      final dirData = json.decode(dirResponse.body);

      if (dirData['status'] == 'OK' && dirData['routes'].isNotEmpty) {
        final placesUri = Uri.https(
          'maps.googleapis.com',
          '/maps/api/place/nearbysearch/json',
          {
            'location': '$destLat,$destLng',
            'radius': '2000',
            'type': 'establishment',
            'keyword': 'spbu warung kopi',
            'key': key,
          },
        );

        final placesResponse = await http.get(placesUri);
        final placesData = json.decode(placesResponse.body);

        if (placesData['status'] == 'OK') {
          final db = FirebaseFirestore.instance;
          final acquiredSnap = await db.collection('acquired_merchants').get();

          List<String> acquiredIds = acquiredSnap.docs
              .map((d) => d.id)
              .toList();

          for (var place in placesData['results']) {
            String name = place['name'] ?? '';
            String placeId = place['place_id'] ?? '';
            String docId = _safeDocId(name);

            if (!acquiredIds.contains(docId)) {
              double pLat = _toDouble(place['geometry']['location']['lat']);
              double pLng = _toDouble(place['geometry']['location']['lng']);

              double dist = _calculateDistance(
                originLat,
                originLng,
                pLat,
                pLng,
              );

              rawPool.add({
                'id': docId,
                'place_id': placeId,
                'name': name,
                'address': place['vicinity'] ?? '',
                'distance': dist,
                'latitude': pLat,
                'longitude': pLng,
                'is_suggestion': true,
                'phone_number': '',
              });
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Corridor suggestion error: $e");
    }

    if (rawPool.isEmpty) return [];

    if (_suggestionOffset >= rawPool.length) {
      _suggestionOffset = 0;
    }

    List<Map<String, dynamic>> paginatedSuggestions = rawPool
        .skip(_suggestionOffset)
        .take(3)
        .toList();

    for (var sug in paginatedSuggestions) {
      String placeId = sug['place_id'] ?? '';

      if (placeId.isNotEmpty) {
        final detailUri = Uri.https(
          'maps.googleapis.com',
          '/maps/api/place/details/json',
          {'place_id': placeId, 'fields': 'formatted_phone_number', 'key': key},
        );

        try {
          final detailResponse = await http.get(detailUri);
          final detailData = json.decode(detailResponse.body);

          if (detailData['status'] == 'OK' && detailData['result'] != null) {
            sug['phone_number'] =
                detailData['result']['formatted_phone_number'] ?? '';
          }
        } catch (e) {
          debugPrint("Failed to fetch suggestion phone number: $e");
        }
      }
    }

    return paginatedSuggestions;
  }

  Future<void> _addSuggestedToAlbum(Map<String, dynamic> suggestion) async {
    await FirebaseFirestore.instance
        .collection('nearby_prospects')
        .doc(suggestion['id'])
        .set({
          'name': suggestion['name'],
          'address': suggestion['address'],
          'latitude': suggestion['latitude'],
          'longitude': suggestion['longitude'],
          'phone_number': suggestion['phone_number'] ?? '',
          'route_album': widget.albumName,
          'is_added_to_route': true,
          'place_id': suggestion['place_id'] ?? '',
          'source': 'route_suggestion',
        }, SetOptions(merge: true));

    if (mounted) {
      setState(() {
        _suggestionOffset += 3;
        _suggestionsFuture = _getOnWaySuggestions();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            )!.addedToCanvasBatch(suggestion['name'] ?? '', widget.albumName),
          ),
        ),
      );
    }
  }

  Future<void> _launchGoogleMapsNavigation() async {
    if (_optimizedMerchants.isEmpty) return;

    final finalStop = _optimizedMerchants.last;

    final double destLat = _toDouble(finalStop['latitude']);
    final double destLng = _toDouble(finalStop['longitude']);

    List<String> waypointCoordinates = [];

    for (int i = 0; i < _optimizedMerchants.length - 1; i++) {
      double wLat = _toDouble(_optimizedMerchants[i]['latitude']);
      double wLng = _toDouble(_optimizedMerchants[i]['longitude']);

      if (wLat != 0.0 && wLng != 0.0) {
        waypointCoordinates.add("$wLat,$wLng");
      }
    }

    String url =
        'https://www.google.com/maps/dir/?api=1'
        '&destination=$destLat,$destLng'
        '&travelmode=driving';

    if (waypointCoordinates.isNotEmpty) {
      String joinedWaypoints = waypointCoordinates.join('%7C');
      url += '&waypoints=$joinedWaypoints';
    }

    final Uri mapUri = Uri.parse(url);

    try {
      if (await canLaunchUrl(mapUri)) {
        await launchUrl(mapUri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(mapUri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint("Navigation launcher crash fallback: $e");
    }
  }

  Future<void> _deleteAlbumFolder() async {
    final snap = await FirebaseFirestore.instance
        .collection('nearby_prospects')
        .where('route_album', isEqualTo: widget.albumName)
        .get();

    final batch = FirebaseFirestore.instance.batch();

    for (var doc in snap.docs) {
      batch.update(doc.reference, {
        'is_added_to_route': false,
        'route_album': FieldValue.delete(),
      });
    }

    await batch.commit();
  }

  Future<void> _updateFieldStatus(String docId, String statusField) async {
    await FirebaseFirestore.instance
        .collection('nearby_prospects')
        .doc(docId)
        .update({
          if (statusField.isNotEmpty) 'status': statusField,
          'is_added_to_route': false,
          'route_album': "",
        });
  }

  Future<void> _acceptMerchant(Map<String, dynamic> merchant) async {
    final String docId = merchant['id'];

    final WriteBatch batch = FirebaseFirestore.instance.batch();

    final nearbyRef = FirebaseFirestore.instance
        .collection('nearby_prospects')
        .doc(docId);

    final acquiredRef = FirebaseFirestore.instance
        .collection('acquired_merchants')
        .doc(docId);

    batch.set(nearbyRef, {
      'status': 'accepted',
      'is_added_to_route': false,
      'route_album': '',
      'accepted_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    batch.set(acquiredRef, {
      'name': merchant['name'] ?? 'Unknown Store',
      'address': merchant['address'] ?? '',
      'latitude': merchant['latitude'],
      'longitude': merchant['longitude'],
      'phone_number': merchant['phone_number'] ?? '',
      'contact_name': merchant['contact_name'] ?? '',
      'notes': merchant['notes'] ?? '',
      'place_id': merchant['place_id'] ?? '',
      'status': 'accepted',
      'source': 'route_planner_acceptance',
      'uploaded_at': FieldValue.serverTimestamp(),
      'accepted_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await batch.commit();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            )!.addedToAcquired(merchant['name'] ?? 'Unknown Store'),
          ),
        ),
      );
    }
  }

  Future<void> _updateMerchantDetails(
    Map<String, dynamic> merchant,
    String newContact,
    String newPhone,
    String newNotes,
  ) async {
    final String docId = merchant['id'];

    await FirebaseFirestore.instance
        .collection('nearby_prospects')
        .doc(docId)
        .set({
          'contact_name': newContact,
          'phone_number': newPhone,
          'notes': newNotes,
        }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 3,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: Row(
                children: [
                  const Icon(Icons.folder, color: Colors.purple),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.albumName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.sequentialDestinations(
                            _optimizedMerchants.length.toString(),
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _launchGoogleMapsNavigation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF2AE1C),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                    ),
                    icon: const Icon(Icons.navigation, size: 14),
                    label: Text(
                      l10n.navigate,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                      size: 22,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: _deleteAlbumFolder,
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            Container(
              color: Colors.grey.shade50,
              child: Column(
                children: [
                  ..._optimizedMerchants.map((merchant) {
                    return ReusableMerchantCard(
                      name: merchant['name'],
                      address: merchant['address'],
                      distance: merchant['distance'],
                      status: merchant['status'],
                      activeAlbum: merchant['route_album'],
                      contactName: merchant['contact_name'],
                      phoneNumber: merchant['phone_number'],
                      notes: merchant['notes'],
                      onAddToRoute: () =>
                          _updateFieldStatus(merchant['id'], ""),
                      onApproached: () =>
                          _updateFieldStatus(merchant['id'], 'approached'),
                      onAccepted: () => _acceptMerchant(merchant),
                      onRejected: () =>
                          _updateFieldStatus(merchant['id'], 'rejected'),
                      onIrrelevant: () =>
                          _updateFieldStatus(merchant['id'], 'irrelevant'),
                      onUnarchive: () {},
                      onEditDetails: (newContact, newPhone, newNotes) async {
                        await _updateMerchantDetails(
                          merchant,
                          newContact,
                          newPhone,
                          newNotes,
                        );
                      },
                    );
                  }),
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: _suggestionsFuture,
                    builder: (context, suggestionSnapshot) {
                      if (suggestionSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.purple,
                              ),
                            ),
                          ),
                        );
                      }

                      if (!suggestionSnapshot.hasData ||
                          suggestionSnapshot.data!.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      final suggestions = suggestionSnapshot.data!;

                      return Container(
                        color: Colors.purple.withValues(alpha: 0.04),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 16.0,
                                right: 16.0,
                                top: 12.0,
                                bottom: 4.0,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.auto_awesome,
                                        color: Colors.purple,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        l10n.suggestedProspectsOnWay,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color: Colors.purple,
                                        ),
                                      ),
                                    ],
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.refresh,
                                      color: Colors.purple,
                                      size: 18,
                                    ),
                                    constraints: const BoxConstraints(),
                                    padding: EdgeInsets.zero,
                                    onPressed: () {
                                      setState(() {
                                        _suggestionOffset += 3;
                                        _suggestionsFuture =
                                            _getOnWaySuggestions();
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                            ...suggestions.map((sug) {
                              return ReusableMerchantCard(
                                name: sug['name'],
                                address: sug['address'],
                                distance: sug['distance'],
                                status: 'suggested',
                                contactName: '',
                                phoneNumber: sug['phone_number'],
                                notes: '',
                                onAddToRoute: () => _addSuggestedToAlbum(sug),
                                onApproached: () {},
                                onAccepted: () {},
                                onRejected: () {},
                                onIrrelevant: () {},
                                onUnarchive: () {},
                                onEditDetails: (_, _, _) async {},
                              );
                            }),
                            const SizedBox(height: 8),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
