// ignore_for_file: library_private_types_in_public_api

import 'dart:convert';
import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import '../widgets/merchant_card.dart';
import 'merchant_custom_adder.dart';

// 🚀 Added single safe import
import '../l10n/app_localizations.dart';

class MerchantFinderScreen extends StatefulWidget {
  const MerchantFinderScreen({super.key});

  @override
  _MerchantFinderScreenState createState() => _MerchantFinderScreenState();
}

class _MerchantFinderScreenState extends State<MerchantFinderScreen> {
  static const String googleApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );

  GoogleMapController? mapController;

  LatLng _initialPosition = const LatLng(-6.1119, 106.7410);
  LatLng _hardwareUserLocation = const LatLng(-6.1119, 106.7410);

  final Location _location = Location();
  StreamSubscription<LocationData>? _locationSubscription;

  List<dynamic> _searchResults = [];

  bool _isLoading = false;
  bool _hasCenteredOnUser = false;
  bool _showAcquiredMode = false;
  bool _isSearching = false;
  bool _hasReceivedRealLocation = false;

  String _searchQuery = '';
  String? _pinnedSearchDocId;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _setupLocationStreaming();
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _prospectsStream() {
    return FirebaseFirestore.instance
        .collection('nearby_prospects')
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _acquiredMerchantsStream() {
    return FirebaseFirestore.instance
        .collection('acquired_merchants')
        .snapshots();
  }

  Future<void> _setupLocationStreaming() async {
    try {
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) serviceEnabled = await _location.requestService();
      if (!serviceEnabled) return;

      PermissionStatus permissionGranted = await _location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await _location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) return;
      }

      await _location.changeSettings(
        accuracy: LocationAccuracy.high,
        interval: 1000,
      );

      _locationSubscription = _location.onLocationChanged.listen((
        LocationData locationData,
      ) {
        if (locationData.latitude == null || locationData.longitude == null) {
          return;
        }

        final LatLng currentLatLng = LatLng(
          locationData.latitude!,
          locationData.longitude!,
        );
        _hardwareUserLocation = currentLatLng;
        _hasReceivedRealLocation = true;

        if (!_hasCenteredOnUser) {
          setState(() => _initialPosition = currentLatLng);
          if (mapController != null) {
            _hasCenteredOnUser = true;
            mapController?.animateCamera(
              CameraUpdate.newLatLngZoom(currentLatLng, 15),
            );
          }
        } else {
          setState(() {});
        }
      });
    } catch (e) {
      debugPrint("Location stream initialization error: $e");
    }
  }

  Future<void> _promptAlbumAssignment(
    String docId,
    String? currentAlbum,
  ) async {
    final TextEditingController newAlbumController = TextEditingController();
    String? selectedExistingAlbum;
    bool isCreatingNew = false;
    List<String> existingAlbums = [];

    try {
      final snap = await FirebaseFirestore.instance
          .collection('nearby_prospects')
          .get();
      Set<String> uniqueAlbums = {};
      for (var doc in snap.docs) {
        String? alb = doc.data()['route_album'];
        if (alb != null && alb.trim().isNotEmpty) uniqueAlbums.add(alb.trim());
      }
      existingAlbums = uniqueAlbums.toList()..sort();
    } catch (e) {
      debugPrint("Error fetching albums: $e");
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final l10n = AppLocalizations.of(context)!;
          return AlertDialog(
            title: Text(
              l10n.assignToRouteAlbum,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (existingAlbums.isNotEmpty && !isCreatingNew) ...[
                    Text(
                      l10n.addToExistingAlbum,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedExistingAlbum,
                          hint: Text(l10n.selectActiveBatch),
                          isExpanded: true,
                          items: existingAlbums.map((String album) {
                            return DropdownMenuItem<String>(
                              value: album,
                              child: Text(album),
                            );
                          }).toList(),
                          onChanged: (val) =>
                              setDialogState(() => selectedExistingAlbum = val),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      child: Center(
                        child: Text(
                          l10n.orSeparator,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (!isCreatingNew)
                    ElevatedButton.icon(
                      onPressed: () => setDialogState(() {
                        isCreatingNew = true;
                        selectedExistingAlbum = null;
                      }),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(40),
                        backgroundColor: const Color(
                          0xFF003366,
                        ).withValues(alpha: 0.08),
                        foregroundColor: const Color(0xFF003366),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l10n.createNewAlbum),
                    )
                  else ...[
                    Text(
                      l10n.createNewAlbumName,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: newAlbumController,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: l10n.albumName,
                        hintText: l10n.egKelapaGading,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        suffixIcon: existingAlbums.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.arrow_back,
                                  color: Colors.grey,
                                ),
                                onPressed: () => setDialogState(() {
                                  isCreatingNew = false;
                                  newAlbumController.clear();
                                }),
                              )
                            : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
              if (currentAlbum != null && currentAlbum.isNotEmpty)
                TextButton(
                  onPressed: () {
                    _updateFieldStatus(docId, null, "");
                    Navigator.pop(context);
                  },
                  child: Text(
                    l10n.removeFromRoute,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ElevatedButton(
                onPressed: () {
                  String finalAlbumName = isCreatingNew
                      ? newAlbumController.text.trim()
                      : (selectedExistingAlbum ?? "");
                  if (finalAlbumName.isNotEmpty) {
                    _updateFieldStatus(docId, null, finalAlbumName);
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.pleaseSelectAlbum)),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF003366),
                  foregroundColor: Colors.white,
                ),
                child: Text(l10n.saveBtn),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _fetchAutocompleteSuggestions(String text) async {
    final query = text.trim();
    setState(() => _searchQuery = query);

    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
        _pinnedSearchDocId = null;
      });
      return;
    }

    if (googleApiKey.isEmpty) return;

    final uri =
        Uri.https('maps.googleapis.com', '/maps/api/place/autocomplete/json', {
          'input': query,
          'location':
              '${_initialPosition.latitude},${_initialPosition.longitude}',
          'radius': '50000',
          'types': 'establishment',
          'key': googleApiKey,
        });

    try {
      final response = await http.get(uri);
      final data = json.decode(response.body);

      if (data['status'] == 'OK') {
        setState(() {
          _searchResults = data['predictions'] ?? [];
          _isSearching = _searchResults.isNotEmpty;
        });
      } else {
        setState(() {
          _searchResults = [];
          _isSearching = false;
        });
      }
    } catch (e) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
    }
  }

  Future<void> _selectSearchPrediction(dynamic prediction) async {
    final l10n = AppLocalizations.of(context)!;
    final String placeId = prediction['place_id'];
    final dynamic formatting = prediction['structured_formatting'];
    final String fallbackName =
        formatting is Map && formatting['main_text'] != null
        ? formatting['main_text'].toString()
        : l10n.searchedStore;

    setState(() {
      _isSearching = false;
      _searchResults = [];
      _isLoading = true;
    });

    if (googleApiKey.isEmpty) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    final uri = Uri.https('maps.googleapis.com', '/maps/api/place/details/json', {
      'place_id': placeId,
      'fields':
          'place_id,name,geometry,formatted_address,vicinity,formatted_phone_number',
      'key': googleApiKey,
    });

    try {
      final response = await http.get(uri);
      final data = json.decode(response.body);

      if (data['status'] == 'OK') {
        final result = data['result'];
        final String placeName = result['name'] ?? fallbackName;
        final double lat = _toDouble(result['geometry']['location']['lat']);
        final double lng = _toDouble(result['geometry']['location']['lng']);
        final String fullAddress =
            result['formatted_address'] ?? result['vicinity'] ?? '';
        final String phone = result['formatted_phone_number'] ?? '';

        final LatLng selectedLatLng = LatLng(lat, lng);
        final String cleanDocId = _safeDocId(placeName);

        await FirebaseFirestore.instance
            .collection('nearby_prospects')
            .doc(cleanDocId)
            .set({
              'name': placeName,
              'address': fullAddress,
              'latitude': lat,
              'longitude': lng,
              'phone_number': phone,
              'place_id': placeId,
              'source': 'manual_google_search',
              'searched_at': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));

        mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(selectedLatLng, 16),
        );

        setState(() {
          _pinnedSearchDocId = cleanDocId;
          _searchController.text = placeName;
          _searchQuery = placeName;
          _showAcquiredMode = false;
        });

        FocusScope.of(context).unfocus();
      }
    } catch (e) {
      debugPrint("Details failure: $e");
    }

    if (mounted) setState(() => _isLoading = false);
  }

  bool _matchesSearchQuery(Map<String, dynamic> data, String docId) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return true;

    final searchableText = [
      docId,
      data['name'],
      data['address'],
      data['google_name'],
      data['google_address'],
      data['phone_number'],
      data['contact_name'],
      data['notes'],
    ].where((v) => v != null).join(' ').toLowerCase();
    final queryWords = query
        .split(RegExp(r'\s+'))
        .where((word) => word.trim().isNotEmpty)
        .toList();

    if (queryWords.isEmpty) return true;
    return queryWords.every((word) => searchableText.contains(word));
  }

  List<Map<String, dynamic>> _buildProcessedProspects({
    required QuerySnapshot<Map<String, dynamic>> prospectSnapshot,
    required QuerySnapshot<Map<String, dynamic>> acquiredSnapshot,
  }) {
    final l10n = AppLocalizations.of(context)!;
    List<Map<String, dynamic>> temp = [];
    final bool hasSearchQuery = _searchQuery.trim().isNotEmpty;

    if (_showAcquiredMode) {
      for (var doc in acquiredSnapshot.docs) {
        final data = doc.data();
        final String docId = doc.id;

        final double lat = _toDouble(data['latitude']);
        final double lng = _toDouble(data['longitude']);
        final double dist = _calculateDistance(
          _hardwareUserLocation.latitude,
          _hardwareUserLocation.longitude,
          lat,
          lng,
        );

        final bool isPinnedSearchResult = _pinnedSearchDocId == docId;
        final bool matchesSearch = _matchesSearchQuery(data, docId);

        if (hasSearchQuery && !matchesSearch && !isPinnedSearchResult) continue;

        temp.add({
          'id': docId,
          'name': data['name'] ?? l10n.unknownStore,
          'address': data['google_address'] ?? data['address'] ?? '',
          'location': LatLng(lat, lng),
          'latitude': lat,
          'longitude': lng,
          'distance': dist,
          'status': 'accepted',
          'route_album': data['route_album'],
          'is_added_to_route': data['is_added_to_route'] ?? false,
          'contact_name': data['contact_name'] ?? '',
          'phone_number': data['phone_number'] ?? '',
          'notes': data['notes'] ?? '',
          'place_id': data['place_id'] ?? '',
        });
      }
    } else {
      final Set<String> acquiredIds = acquiredSnapshot.docs
          .map((d) => d.id)
          .toSet();

      for (var doc in prospectSnapshot.docs) {
        final data = doc.data();
        final String docId = doc.id;
        String? status = data['status'];

        if (status == 'irrelevant' ||
            status == 'accepted' ||
            acquiredIds.contains(docId)) {
          continue;
        }

        final double lat = _toDouble(data['latitude']);
        final double lng = _toDouble(data['longitude']);
        final double dist = _calculateDistance(
          _hardwareUserLocation.latitude,
          _hardwareUserLocation.longitude,
          lat,
          lng,
        );

        final bool isPinnedSearchResult = _pinnedSearchDocId == docId;
        final bool matchesSearch = _matchesSearchQuery(data, docId);

        if (hasSearchQuery && !matchesSearch && !isPinnedSearchResult) continue;
        if (!hasSearchQuery && !isPinnedSearchResult && dist > 100.0) continue;

        temp.add({
          'id': docId,
          'name': data['name'] ?? l10n.unknownStore,
          'address': data['google_address'] ?? data['address'] ?? '',
          'location': LatLng(lat, lng),
          'latitude': lat,
          'longitude': lng,
          'distance': dist,
          'status': status,
          'route_album': data['route_album'],
          'is_added_to_route': data['is_added_to_route'] ?? false,
          'contact_name': data['contact_name'] ?? '',
          'phone_number': data['phone_number'] ?? '',
          'notes': data['notes'] ?? '',
          'place_id': data['place_id'] ?? '',
        });
      }
    }

    temp.sort((a, b) {
      if (a['id'] == _pinnedSearchDocId) return -1;
      if (b['id'] == _pinnedSearchDocId) return 1;
      return a['distance'].compareTo(b['distance']);
    });

    if (!hasSearchQuery) {
      return temp.take(20).toList();
    }

    return temp;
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
    return cleaned.isEmpty
        ? DateTime.now().microsecondsSinceEpoch.toString()
        : cleaned;
  }

  Set<Marker> _buildMarkers(List<Map<String, dynamic>> prospects) {
    Set<Marker> markers = {};
    for (var p in prospects) {
      markers.add(
        Marker(
          markerId: MarkerId(p['id']),
          position: p['location'],
          infoWindow: InfoWindow(title: p['name']),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            _showAcquiredMode
                ? BitmapDescriptor.hueGreen
                : BitmapDescriptor.hueRed,
          ),
        ),
      );
    }
    return markers;
  }

  Future<void> _updateFieldStatus(
    String docId,
    String? statusField,
    String? albumField,
  ) async {
    await FirebaseFirestore.instance
        .collection('nearby_prospects')
        .doc(docId)
        .update({
          'status': ?statusField,
          'route_album': ?albumField,
          'is_added_to_route': albumField != null && albumField.isNotEmpty,
        });
  }

  Future<void> _acceptMerchant(Map<String, dynamic> merchant) async {
    final String docId = merchant['id'];
    final WriteBatch batch = FirebaseFirestore.instance.batch();

    batch.set(
      FirebaseFirestore.instance.collection('nearby_prospects').doc(docId),
      {'status': 'accepted', 'accepted_at': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
    batch.set(
      FirebaseFirestore.instance.collection('acquired_merchants').doc(docId),
      {
        'name': merchant['name'] ?? 'Unknown Store',
        'address': merchant['address'] ?? '',
        'latitude': merchant['latitude'],
        'longitude': merchant['longitude'],
        'phone_number': merchant['phone_number'] ?? '',
        'contact_name': merchant['contact_name'] ?? '',
        'notes': merchant['notes'] ?? '',
        'route_album': merchant['route_album'],
        'place_id': merchant['place_id'] ?? '',
        'status': 'accepted',
        'source': 'merchant_finder_acceptance',
        'uploaded_at': FieldValue.serverTimestamp(),
        'accepted_at': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    await batch.commit();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.addedToAcquired(merchant['name']),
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
    final bool isAccepted = merchant['status'] == 'accepted';
    final WriteBatch batch = FirebaseFirestore.instance.batch();

    batch.set(
      FirebaseFirestore.instance.collection('nearby_prospects').doc(docId),
      {'contact_name': newContact, 'phone_number': newPhone, 'notes': newNotes},
      SetOptions(merge: true),
    );
    if (isAccepted) {
      batch.set(
        FirebaseFirestore.instance.collection('acquired_merchants').doc(docId),
        {
          'contact_name': newContact,
          'phone_number': newPhone,
          'notes': newNotes,
        },
        SetOptions(merge: true),
      );
    }

    await batch.commit();
  }

  Future<void> _scanNearbyPlaces() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    if (googleApiKey.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.googleApiKeyMissingSimple,
            ),
          ),
        );
        setState(() => _isLoading = false);
      }
      return;
    }

    final uri =
        Uri.https('maps.googleapis.com', '/maps/api/place/nearbysearch/json', {
          'location':
              '${_initialPosition.latitude},${_initialPosition.longitude}',
          'radius': '1500',
          'type': 'establishment',
          'key': googleApiKey,
        });

    try {
      final response = await http.get(uri);
      final data = json.decode(response.body);

      if (data['status'] == 'OK') {
        final WriteBatch batch = FirebaseFirestore.instance.batch();
        final collection = FirebaseFirestore.instance.collection(
          'nearby_prospects',
        );

        for (var place in data['results']) {
          String name = place['name'] ?? '';
          String placeId = place['place_id'] ?? '';
          String docId = _safeDocId(name);
          String phoneNum = '';

          if (placeId.isNotEmpty) {
            try {
              final detailResponse = await http.get(
                Uri.https(
                  'maps.googleapis.com',
                  '/maps/api/place/details/json',
                  {
                    'place_id': placeId,
                    'fields': 'formatted_phone_number',
                    'key': googleApiKey,
                  },
                ),
              );
              final detailData = json.decode(detailResponse.body);
              if (detailData['status'] == 'OK' && detailData['result'] != null) {
                phoneNum = detailData['result']['formatted_phone_number'] ?? '';
              }
            } catch (e) {
              debugPrint("Batch entry phone error: $e");
            }
          }

          batch.set(collection.doc(docId), {
            'name': name,
            'address': place['vicinity'] ?? '',
            'latitude': place['geometry']['location']['lat'],
            'longitude': place['geometry']['location']['lng'],
            'phone_number': phoneNum,
            'place_id': placeId,
          }, SetOptions(merge: true));
        }

        await batch.commit();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.localAreaRefreshed),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.scanFailed(e.toString()),
            ),
          ),
        );
      }
    }

    if (mounted) setState(() => _isLoading = false);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const Color myBlue = Color(0xFF003366);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text(
          l10n.merchantFinderCanvas,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: myBlue,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_alt, color: Colors.white),
            tooltip: l10n.addCustomMerchantTooltip,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MerchantCustomAdderScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _acquiredMerchantsStream(),
          builder: (context, acquiredSnapshot) {
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _prospectsStream(),
              builder: (context, prospectSnapshot) {
                if (prospectSnapshot.hasError || acquiredSnapshot.hasError) {
                  return Center(child: Text(l10n.errorLoadingMerchants));
                }
                if (!prospectSnapshot.hasData || !acquiredSnapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFFF2AE1C)),
                  );
                }

                final prospects = _buildProcessedProspects(
                  prospectSnapshot: prospectSnapshot.data!,
                  acquiredSnapshot: acquiredSnapshot.data!,
                );

                final markers = _buildMarkers(prospects);

                return Column(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Stack(
                        children: [
                          GoogleMap(
                            key: const PageStorageKey('canvas_map'),
                            onMapCreated: (c) {
                              mapController = c;
                              if (!_hasCenteredOnUser &&
                                  _hasReceivedRealLocation) {
                                _hasCenteredOnUser = true;
                                mapController?.animateCamera(
                                  CameraUpdate.newLatLngZoom(
                                    _hardwareUserLocation,
                                    15,
                                  ),
                                );
                              }
                            },
                            initialCameraPosition: CameraPosition(
                              target: _initialPosition,
                              zoom: 15,
                            ),
                            myLocationEnabled: true,
                            myLocationButtonEnabled: true,
                            markers: markers,
                            onCameraMove: (position) =>
                                _initialPosition = position.target,
                          ),
                          Positioned(
                            top: 12,
                            left: 12,
                            right: 12,
                            child: Column(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 6,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: (val) =>
                                        _fetchAutocompleteSuggestions(val),
                                    decoration: InputDecoration(
                                      hintText: l10n.searchPlacesWorldwide,
                                      prefixIcon: const Icon(
                                        Icons.search,
                                        color: myBlue,
                                      ),
                                      suffixIcon:
                                          _searchController.text.isNotEmpty
                                          ? IconButton(
                                              icon: const Icon(
                                                Icons.clear,
                                                color: Colors.grey,
                                              ),
                                              onPressed: () {
                                                _searchController.clear();
                                                setState(() {
                                                  _searchQuery = '';
                                                  _pinnedSearchDocId = null;
                                                  _searchResults = [];
                                                  _isSearching = false;
                                                });
                                                _fetchAutocompleteSuggestions(
                                                  "",
                                                );
                                              },
                                            )
                                          : null,
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 14,
                                          ),
                                    ),
                                  ),
                                ),
                                if (_isSearching && _searchResults.isNotEmpty)
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    constraints: const BoxConstraints(
                                      maxHeight: 220,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 4,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: ListView.builder(
                                      shrinkWrap: true,
                                      padding: EdgeInsets.zero,
                                      itemCount: _searchResults.length,
                                      itemBuilder: (context, index) {
                                        final prediction =
                                            _searchResults[index];
                                        return ListTile(
                                          leading: const Icon(
                                            Icons.location_on,
                                            color: myBlue,
                                            size: 18,
                                          ),
                                          title: Text(
                                            prediction['description'],
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                            ),
                                          ),
                                          onTap: () => _selectSearchPrediction(
                                            prediction,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: Text(l10n.toAcquire),
                            selected: !_showAcquiredMode,
                            selectedColor: myBlue.withValues(alpha: 0.15),
                            onSelected: (bool selected) {
                              if (selected) {
                                setState(() => _showAcquiredMode = false);
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(l10n.acquired),
                            selected: _showAcquiredMode,
                            selectedColor: Colors.green.withValues(alpha: 0.15),
                            onSelected: (bool selected) {
                              if (selected) {
                                setState(() => _showAcquiredMode = true);
                              }
                            },
                          ),
                          const Spacer(),
                          Tooltip(
                            message: l10n.refreshScanLocalArea,
                            child: IconButton(
                              onPressed: _isLoading ? null : _scanNearbyPlaces,
                              style: IconButton.styleFrom(
                                backgroundColor: myBlue.withValues(alpha: 0.08),
                                foregroundColor: myBlue,
                              ),
                              icon: _isLoading
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFFF2AE1C),
                                      ),
                                    )
                                  : const Icon(Icons.refresh),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          if (_isLoading)
                            const LinearProgressIndicator(
                              color: Color(0xFFF2AE1C),
                            ),
                          Expanded(
                            child: prospects.isEmpty
                                ? Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(32.0),
                                      child: Text(
                                        _showAcquiredMode
                                            ? l10n.noAcquiredPortfolio
                                            : l10n.noTargetsFound,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    padding: EdgeInsets.zero,
                                    primary: false,
                                    itemCount: prospects.length,
                                    itemBuilder: (context, index) {
                                      final merchant = prospects[index];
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
                                            _promptAlbumAssignment(
                                              merchant['id'],
                                              merchant['route_album'],
                                            ),
                                        onApproached: () => _updateFieldStatus(
                                          merchant['id'],
                                          'approached',
                                          null,
                                        ),
                                        onAccepted: () =>
                                            _acceptMerchant(merchant),
                                        onRejected: () => _updateFieldStatus(
                                          merchant['id'],
                                          'rejected',
                                          null,
                                        ),
                                        onIrrelevant: () => _updateFieldStatus(
                                          merchant['id'],
                                          'irrelevant',
                                          null,
                                        ),
                                        onUnarchive: () {},
                                        onEditDetails:
                                            (
                                              newContact,
                                              newPhone,
                                              newNotes,
                                            ) async {
                                              await _updateMerchantDetails(
                                                merchant,
                                                newContact,
                                                newPhone,
                                                newNotes,
                                              );
                                            },
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
