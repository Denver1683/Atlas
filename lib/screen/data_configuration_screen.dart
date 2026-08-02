// ignore_for_file: library_private_types_in_public_api

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' as excel_parser;
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

import '../l10n/app_localizations.dart';

class DataConfigurationScreen extends StatefulWidget {
  const DataConfigurationScreen({super.key});

  @override
  _DataConfigurationScreenState createState() =>
      _DataConfigurationScreenState();
}

class _DataConfigurationScreenState extends State<DataConfigurationScreen> {
  static const String googleApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isUploading = false;
  bool _isPaused = false;
  double _progress = 0.0;
  String _currentTask = '';
  String _etaText = '';

  String _activeUploadType = 'QR'; // 'QR' or 'edc'

  // State variables for Pause/Resume & Persistence
  excel_parser.Sheet? _activeSheet;
  int _totalRows = 0;
  int _currentRowIndex = 1;
  int _uploadedCount = 0;
  int _failedCount = 0;
  int _skippedCount = 0;
  String _activeFileName = '';
  String? _persistentFilePath;
  DateTime? _uploadStartTime;
  int _rowsProcessedSinceStart = 0;

  final DocumentReference<Map<String, dynamic>> _configDocQR =
      FirebaseFirestore.instance
          .collection('app_config')
          .doc('data_configuration');

  final DocumentReference<Map<String, dynamic>> _configDocEdc =
      FirebaseFirestore.instance
          .collection('app_config')
          .doc('data_configuration_edc');

  @override
  void initState() {
    super.initState();
    _initNotifications();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForIncompleteUpload();
    });
  }

  Future<void> _initNotifications() async {
    final AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
    );
  }

  Future<void> _showProgressNotification(
    int current,
    int max,
    String task,
    String eta,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'upload_channel',
          'Upload Progress',
          importance: Importance.low,
          priority: Priority.low,
          onlyAlertOnce: true,
          ongoing: true,
        );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    final typeLabel = _activeUploadType == 'edc' ? 'EDC' : 'QR';

    await _flutterLocalNotificationsPlugin.show(
      id: 0,
      title: 'Uploading $typeLabel Merchants ($current / $max)',
      body: l10n.taskEta(task, eta),
      notificationDetails: platformDetails,
    );
  }

  Future<void> _clearNotification() async {
    await _flutterLocalNotificationsPlugin.cancel(id: 0);
  }

  // ==========================================
  // 🚀 RECOVERY & SESSION PERSISTENCE LOGIC
  // ==========================================

  Future<void> _checkForIncompleteUpload() async {
    final prefs = await SharedPreferences.getInstance();
    final savedRow = prefs.getInt('upload_current_row');
    final totalRows = prefs.getInt('upload_total_rows');
    final filePath = prefs.getString('upload_file_path');
    final savedType = prefs.getString('upload_type') ?? 'QR';

    if (savedRow != null &&
        totalRows != null &&
        filePath != null &&
        savedRow < totalRows) {
      if (File(filePath).existsSync()) {
        _activeUploadType = savedType;
        _showResumeDialog(savedRow, totalRows, filePath);
      } else {
        await _clearSavedState();
      }
    }
  }

  void _showResumeDialog(int savedRow, int totalRows, String filePath) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          l10n.incompleteSessionTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          l10n.incompleteSessionMessage(
            savedRow.toString(),
            totalRows.toString(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _clearSavedState();
              Navigator.pop(context);
            },
            child: Text(
              l10n.discard,
              style: const TextStyle(color: Colors.red),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF003366),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              _resumeFromSavedState(filePath);
            },
            child: Text(l10n.resumeUpload),
          ),
        ],
      ),
    );
  }

  Future<void> _resumeFromSavedState(String filePath) async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _currentTask = AppLocalizations.of(context)!.restoringDatabaseSheet;
      _isUploading = true;
    });

    try {
      final bytes = await File(filePath).readAsBytes();
      final excel = excel_parser.Excel.decodeBytes(bytes);
      _activeSheet = excel.tables[excel.tables.keys.first];

      _totalRows = prefs.getInt('upload_total_rows') ?? 0;
      _currentRowIndex = prefs.getInt('upload_current_row') ?? 1;
      _uploadedCount = prefs.getInt('upload_success') ?? 0;
      _failedCount = prefs.getInt('upload_failed') ?? 0;
      _skippedCount = prefs.getInt('upload_skipped') ?? 0;
      _activeFileName = prefs.getString('upload_file_name') ?? 'Resumed File';
      _persistentFilePath = filePath;
      _activeUploadType = prefs.getString('upload_type') ?? 'QR';

      _uploadStartTime = DateTime.now();
      _rowsProcessedSinceStart = 0;

      _executeUploadLoop();
    } catch (e) {
      await _clearSavedState();
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.failedToReconstruct(e.toString()),
            ),
          ),
        );
      }
    }
  }

  Future<void> _clearSavedState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('upload_current_row');
    await prefs.remove('upload_total_rows');
    await prefs.remove('upload_success');
    await prefs.remove('upload_failed');
    await prefs.remove('upload_skipped');
    await prefs.remove('upload_file_path');
    await prefs.remove('upload_file_name');
    await prefs.remove('upload_type');

    if (_persistentFilePath != null) {
      final f = File(_persistentFilePath!);
      if (f.existsSync()) f.deleteSync();
      _persistentFilePath = null;
    }
  }

  // ==========================================
  // CORE UTILITIES & PROCESSING PIPELINE
  // ==========================================

  Future<bool> _ensureGoogleApiKeyLoaded() async {
    final String key = googleApiKey.trim();
    if (key.isNotEmpty) return true;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.googleApiKeyMissing),
        ),
      );
    }
    return false;
  }

  String _cellText(dynamic cell) {
    final dynamic value = cell?.value;
    if (value == null) return '';
    try {
      final dynamic innerValue = value.value;
      if (innerValue != null) return innerValue.toString().trim();
    } catch (_) {}
    return value.toString().trim();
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

  Future<Map<String, dynamic>?> _findPlaceFromGoogle(
    String name,
    String address,
  ) async {
    var result = await _performGoogleSearch('$name, $address');
    result ??= await _performGoogleSearch('$name, Jakarta');
    result ??= await _performGoogleSearch(name);
    return result;
  }

  Future<Map<String, dynamic>?> _performGoogleSearch(String query) async {
    final String key = googleApiKey.trim();
    if (key.isEmpty) return null;

    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/findplacefromtext/json',
      {
        'input': query.trim(),
        'inputtype': 'textquery',
        'fields': 'geometry,name,formatted_address,place_id',
        'key': key,
      },
    );

    try {
      final response = await http.get(uri);
      final data = json.decode(response.body);

      if (data['status'] == 'OK' &&
          data['candidates'] != null &&
          data['candidates'].isNotEmpty) {
        final candidate = data['candidates'][0];
        final loc = candidate['geometry']['location'];
        final String placeId = candidate['place_id'] ?? '';
        String phoneNumber = '';

        if (placeId.isNotEmpty) {
          final detailsUri = Uri.https(
            'maps.googleapis.com',
            '/maps/api/place/details/json',
            {
              'place_id': placeId,
              'fields': 'formatted_phone_number',
              'key': key,
            },
          );
          try {
            final detailsResponse = await http.get(detailsUri);
            final detailsData = json.decode(detailsResponse.body);
            if (detailsData['status'] == 'OK' &&
                detailsData['result'] != null) {
              phoneNumber =
                  detailsData['result']['formatted_phone_number'] ?? '';
            }
          } catch (_) {}
        }

        return {
          'latitude': loc['lat'],
          'longitude': loc['lng'],
          'google_name': candidate['name'] ?? '',
          'google_address': candidate['formatted_address'] ?? '',
          'place_id': placeId,
          'phone_number': phoneNumber,
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  void _calculateETA() {
    if (_uploadStartTime == null || _rowsProcessedSinceStart == 0) return;

    final elapsed = DateTime.now().difference(_uploadStartTime!);
    final msPerRow = elapsed.inMilliseconds / _rowsProcessedSinceStart;
    final remainingRows = _totalRows - _currentRowIndex;
    final remainingMs = msPerRow * remainingRows;

    final remainingDuration = Duration(milliseconds: remainingMs.toInt());

    if (remainingDuration.inMinutes > 0) {
      _etaText =
          '${remainingDuration.inMinutes}m ${remainingDuration.inSeconds % 60}s';
    } else {
      _etaText = '${remainingDuration.inSeconds}s';
    }
  }

  Future<void> _startOrResumeUpload(String uploadType) async {
    final hasApiKey = await _ensureGoogleApiKeyLoaded();
    if (!hasApiKey) return;

    if (_activeSheet == null) {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
        withData: true,
      );

      if (result == null) return;

      setState(() {
        _activeUploadType = uploadType;
        _currentTask = AppLocalizations.of(context)!.cachingAssetParams;
        _isUploading = true;
      });

      try {
        final appDir = await getApplicationDocumentsDirectory();
        final backupStorageFile = File(
          '${appDir.path}/interrupted_transaction_backup_${DateTime.now().millisecondsSinceEpoch}.xlsx',
        );

        if (result.files.single.bytes != null) {
          await backupStorageFile.writeAsBytes(result.files.single.bytes!);
        } else {
          await File(result.files.single.path!).copy(backupStorageFile.path);
        }
        _persistentFilePath = backupStorageFile.path;

        final bytes = await backupStorageFile.readAsBytes();
        final excel = excel_parser.Excel.decodeBytes(bytes);

        if (excel.tables.isEmpty) {
          throw Exception(AppLocalizations.of(context)!.noSheetFound);
        }

        _activeSheet = excel.tables[excel.tables.keys.first];
        if (_activeSheet == null || _activeSheet!.maxRows <= 1) {
          throw Exception(AppLocalizations.of(context)!.excelNoData);
        }

        _totalRows = _activeSheet!.maxRows;
        _currentRowIndex = 1;
        _uploadedCount = 0;
        _failedCount = 0;
        _skippedCount = 0;
        _activeFileName = result.files.single.name;
        _rowsProcessedSinceStart = 0;

        // 🚀 SMART SKIP LOGIC
        final targetDoc = uploadType == 'edc' ? _configDocEdc : _configDocQR;
        final docSnap = await targetDoc.get();

        if (docSnap.exists) {
          final data = docSnap.data()!;
          final String lastFileName = data['last_file_name'] ?? '';
          final int lastProcessedIndex = data['last_processed_row_index'] ?? 1;

          // Only trigger if it's the exact same file and it wasn't fully completed
          if (lastFileName == _activeFileName &&
              lastProcessedIndex > 1 &&
              lastProcessedIndex < _totalRows) {
            if (!mounted) return;
            final l10n = AppLocalizations.of(context)!;

            bool? skip = await showDialog<bool>(
              context: context,
              barrierDismissible: false,
              builder: (ctx) => AlertDialog(
                title: Text(
                  l10n.skipRowsTitle,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                content: Text(
                  l10n.skipRowsMessage(
                    (lastProcessedIndex - 1).toString(),
                    lastProcessedIndex.toString(),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(
                      l10n.startFromRowOne,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF003366),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(l10n.skipToRow(lastProcessedIndex.toString())),
                  ),
                ],
              ),
            );

            if (skip == null) {
              setState(() => _isUploading = false);
              return; // User dismissed, cancel everything
            }

            if (skip == true) {
              _currentRowIndex = lastProcessedIndex;
              // Inherit previous stats so progress is cumulative
              _uploadedCount = data['last_uploaded_count'] ?? 0;
              _failedCount = data['last_failed_google_lookup_count'] ?? 0;
              _skippedCount = data['last_skipped_count'] ?? 0;
            }
          }
        }
      } catch (e) {
        setState(() => _isUploading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.errorFormat(e.toString()),
              ),
            ),
          );
        }
        return;
      }
    }

    _executeUploadLoop();
  }

  Future<void> _executeUploadLoop() async {
    WakelockPlus.enable();
    setState(() {
      _isUploading = true;
      _isPaused = false;
      _uploadStartTime = DateTime.now();
      _rowsProcessedSinceStart = 0;
    });

    final collection = FirebaseFirestore.instance.collection(
      'acquired_merchants',
    );
    final prefs = await SharedPreferences.getInstance();

    while (_currentRowIndex < _totalRows) {
      if (!_isUploading) break;

      if (_isPaused) {
        await _showProgressNotification(
          _currentRowIndex,
          _totalRows,
          AppLocalizations.of(context)!.paused,
          AppLocalizations.of(context)!.paused,
        );
        await Future.delayed(const Duration(milliseconds: 500));
        continue;
      }

      final row = _activeSheet!.rows[_currentRowIndex];
      final String name = row.isNotEmpty ? _cellText(row[0]) : '';
      final String address = row.length > 1 ? _cellText(row[1]) : '';

      if (name.isEmpty) {
        _skippedCount++;
      } else {
        setState(
          () =>
              _currentTask = AppLocalizations.of(context)!.processingName(name),
        );

        final geo = await _findPlaceFromGoogle(name, address);

        if (geo != null) {
          final String docId = _safeDocId(name);
          await collection.doc(docId).set({
            'name': name,
            'address': address,
            'latitude': geo['latitude'],
            'longitude': geo['longitude'],
            'google_name': geo['google_name'],
            'google_address': geo['google_address'],
            'place_id': geo['place_id'],
            'phone_number': geo['phone_number'],
            'source': _activeUploadType == 'edc' ? 'excel_edc' : 'excel_QR',
            'uploaded_at': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
          _uploadedCount++;
        } else {
          _failedCount++;
        }
      }

      _currentRowIndex++;
      _rowsProcessedSinceStart++;

      await prefs.setInt('upload_current_row', _currentRowIndex);
      await prefs.setInt('upload_total_rows', _totalRows);
      await prefs.setInt('upload_success', _uploadedCount);
      await prefs.setInt('upload_failed', _failedCount);
      await prefs.setInt('upload_skipped', _skippedCount);
      await prefs.setString('upload_file_name', _activeFileName);
      await prefs.setString('upload_type', _activeUploadType);

      if (_persistentFilePath != null) {
        await prefs.setString('upload_file_path', _persistentFilePath!);
      }

      _calculateETA();
      setState(() {
        _progress = _currentRowIndex / _totalRows;
      });

      await _showProgressNotification(
        _currentRowIndex,
        _totalRows,
        AppLocalizations.of(context)!.processingName(name),
        _etaText,
      );

      await Future.delayed(const Duration(milliseconds: 150));
    }

    if (_currentRowIndex >= _totalRows) {
      final targetDoc = _activeUploadType == 'edc'
          ? _configDocEdc
          : _configDocQR;

      // 🚀 Save the exact row we stopped at, so the Smart Skip knows where to pick up
      await targetDoc.set({
        'last_excel_updated_at': FieldValue.serverTimestamp(),
        'last_file_name': _activeFileName,
        'last_uploaded_count': _uploadedCount,
        'last_failed_google_lookup_count': _failedCount,
        'last_skipped_count': _skippedCount,
        'last_processed_row_index': _currentRowIndex,
      }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(
                context,
              )!.uploadDone(_uploadedCount.toString(), _failedCount.toString()),
            ),
          ),
        );
      }
      await _clearSavedState();
      _resetUploadState();
    }
  }

  void _pauseUpload() {
    setState(() {
      _isPaused = true;
      _currentTask = AppLocalizations.of(context)!.uploadPaused;
      _etaText = '-';
    });
  }

  void _cancelUpload() async {
    setState(() {
      _isUploading = false;
      _isPaused = false;
    });
    await _clearSavedState();
    _resetUploadState();
  }

  void _resetUploadState() {
    WakelockPlus.disable();
    _clearNotification();
    setState(() {
      _isUploading = false;
      _isPaused = false;
      _activeSheet = null;
      _progress = 0.0;
      _currentTask = '';
      _etaText = '';
    });
  }

  String _formatTimestamp(dynamic value) {
    if (value == null) return AppLocalizations.of(context)!.never;
    if (value is Timestamp) {
      final dt = value.toDate();
      String twoDigits(int n) => n.toString().padLeft(2, '0');
      return '${dt.year}-${twoDigits(dt.month)}-${twoDigits(dt.day)} ${twoDigits(dt.hour)}:${twoDigits(dt.minute)}';
    }
    return value.toString();
  }

  Widget _buildStatusCard(
    String title,
    DocumentSnapshot<Map<String, dynamic>>? snapshot,
    AppLocalizations l10n,
  ) {
    final data = snapshot?.data();
    final lastUpdated = _formatTimestamp(data?['last_excel_updated_at']);
    final lastFile = data?['last_file_name'] ?? '-';
    final lastUploaded = data?['last_uploaded_count']?.toString() ?? '0';
    final lastFailed =
        data?['last_failed_google_lookup_count']?.toString() ?? '0';

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF003366),
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.lastUploaded(lastUpdated)),
            Text(l10n.lastUploadFile(lastFile.toString())),
            Text(l10n.lastUploadedRows(lastUploaded)),
            Text(l10n.lastFailedLookups(lastFailed)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const Color myBlue = Color(0xFF003366);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.dataConfigurationTitle,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: myBlue,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: _configDocQR.snapshots(),
            builder: (context, snapshot) {
              return _buildStatusCard(
                l10n.qrDataStatus,
                snapshot.data,
                l10n,
              );
            },
          ),

          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: _configDocEdc.snapshots(),
            builder: (context, snapshot) {
              return _buildStatusCard(l10n.edcDataStatus, snapshot.data, l10n);
            },
          ),

          if (_isUploading || _isPaused) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: myBlue.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.progressPercent(
                          (_progress * 100).toStringAsFixed(1),
                        ),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        _etaText,
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _progress,
                    color: const Color(0xFFF2AE1C),
                    backgroundColor: Colors.grey.shade200,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.rowProgress(
                      _currentRowIndex.toString(),
                      _totalRows.toString(),
                      _currentTask,
                    ),
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _isPaused
                              ? _startOrResumeUpload(_activeUploadType)
                              : _pauseUpload(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isPaused
                                ? Colors.green
                                : Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                          icon: Icon(
                            _isPaused ? Icons.play_arrow : Icons.pause,
                          ),
                          label: Text(_isPaused ? l10n.resume : l10n.pause),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _cancelUpload,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                          icon: const Icon(Icons.close),
                          label: Text(l10n.cancel),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ] else ...[
            ElevatedButton.icon(
              onPressed: () => _startOrResumeUpload('QR'),
              style: ElevatedButton.styleFrom(
                backgroundColor: myBlue,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.upload_file),
              label: Text(l10n.uploadQRExcel),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _startOrResumeUpload('edc'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal.shade700,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.point_of_sale),
              label: Text(l10n.uploadEdcExcel),
            ),
            const SizedBox(height: 12),
          ],

          OutlinedButton.icon(
            onPressed: null,
            style: OutlinedButton.styleFrom(
              foregroundColor: myBlue,
              minimumSize: const Size.fromHeight(48),
            ),
            icon: const Icon(Icons.download),
            label: Text(l10n.downloadExcelReport),
          ),
        ],
      ),
    );
  }
}
