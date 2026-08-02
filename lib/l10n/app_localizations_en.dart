// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get acquisitionNotesLabel => 'Acquisition Notes';

  @override
  String get actionAccept => 'Accept';

  @override
  String get actionApproach => 'Approach';

  @override
  String get actionIrrelevant => 'Irrelevant';

  @override
  String get actionReject => 'Reject';

  @override
  String get actionRemove => 'Remove';

  @override
  String get actionRoute => 'Route';

  @override
  String get actionUnarchive => 'Unarchive';

  @override
  String get addBtn => 'Add';

  @override
  String get addCustomMerchantTitle => 'Add Custom Merchant';

  @override
  String get addCustomMerchantTooltip => 'Add Custom Merchant';

  @override
  String get addToExistingAlbum => 'Add to Existing Album:';

  @override
  String addedToAcquired(Object name) {
    return '$name added to acquired merchants.';
  }

  @override
  String addedToCanvasBatch(Object album, Object name) {
    return 'Added \'$name\' into your \'$album\' canvas batch!';
  }

  @override
  String get addressEditableStar => 'Address (Editable) *';

  @override
  String get albumName => 'Album Name';

  @override
  String albumPrefix(Object album) {
    return 'Album: $album';
  }

  @override
  String get assignToRouteAlbum => 'Assign to Route Album';

  @override
  String get cachingAssetParams => 'Caching binary asset parameters...';

  @override
  String get cancel => 'Cancel';

  @override
  String get catAccepted => 'Accepted';

  @override
  String get catApproachedStores => 'Approached Stores';

  @override
  String get catMarkedIrrelevant => 'Marked Irrelevant';

  @override
  String get catRejectedOutlets => 'Rejected Outlets';

  @override
  String get completeAddress => 'Complete Address:';

  @override
  String get contactPersonNameLabel => 'Contact Person Name';

  @override
  String contactPrefix(Object contact) {
    return 'Contact: $contact';
  }

  @override
  String get createNewAlbum => 'Create New Album';

  @override
  String get createNewAlbumName => 'Create New Album Name:';

  @override
  String get currentLocationRefreshed => 'Current location refreshed.';

  @override
  String get dataConfigurationTitle => 'Data Configuration';

  @override
  String get discard => 'Discard';

  @override
  String distanceKm(Object distance) {
    return '$distance km';
  }

  @override
  String get downloadExcelReport => 'Download Current Excel Report';

  @override
  String get edcDataStatus => 'EDC Data Status';

  @override
  String editDataTitle(Object name) {
    return 'Edit Data: $name';
  }

  @override
  String get egKelapaGading => 'e.g., Kelapa Gading East Batch';

  @override
  String errorFormat(Object error) {
    return 'Error: $error';
  }

  @override
  String errorLoadingCategory(Object category, Object error) {
    return 'Error loading $category: $error';
  }

  @override
  String get errorLoadingMerchants => 'Error loading merchants';

  @override
  String get excelDataStatus => 'Excel Data Status';

  @override
  String get excelNoData => 'Excel file has no data.';

  @override
  String failedToReconstruct(Object error) {
    return 'Failed to reconstruct workbook: $error';
  }

  @override
  String failedToRefreshLocation(Object error) {
    return 'Failed to refresh location: $error';
  }

  @override
  String failedToSave(Object error) {
    return 'Failed to save: $error';
  }

  @override
  String get googleApiKeyMissing =>
      'Google API key is missing. Run with --dart-define';

  @override
  String get googleApiKeyMissingSimple => 'Google API key is missing.';

  @override
  String get gpsErrorManual =>
      'Could not auto-fetch exact address. Please enter manually.';

  @override
  String get historyArchivesTitle => 'History & Archives';

  @override
  String get historyTitle => 'History & Archives';

  @override
  String incompleteSessionMessage(Object savedRow, Object totalRows) {
    return 'The application terminated before your transaction finished.\n\nWould you like to resume processing row $savedRow of $totalRows?';
  }

  @override
  String get incompleteSessionTitle => 'Incomplete Session Found';

  @override
  String get initialNotesOptional => 'Initial Notes (Optional)';

  @override
  String get internalNotes => 'Internal Notes:';

  @override
  String lastFailedLookups(Object count) {
    return 'Last failed lookups: $count';
  }

  @override
  String lastUploadFile(Object fileName) {
    return 'Last upload file: $fileName';
  }

  @override
  String lastUploaded(Object date) {
    return 'Last uploaded: $date';
  }

  @override
  String lastUploadedRows(Object count) {
    return 'Last uploaded rows: $count';
  }

  @override
  String get qrDataStatus => 'QR Merchant Data Status';

  @override
  String get localAreaRefreshed => 'Local area refreshed successfully!';

  @override
  String get locationLocked => 'Location locked! Address auto-filled below.';

  @override
  String get lockingGps => 'Locking GPS and tagging location...';

  @override
  String get merchantFinderCanvas => 'Atlas';

  @override
  String merchantAddedCanvas(Object name) {
    return '\'$name\' added to your local canvas!';
  }

  @override
  String get merchantDetails => 'Merchant Details';

  @override
  String get merchantNameStar => 'Merchant Name *';

  @override
  String get merchantRemovedAcquired => 'Merchant removed from acquired list.';

  @override
  String get merchantRepooled =>
      'Merchant re-pooled into active workspace canvas!';

  @override
  String get nameAddressRequired => 'Name and Address are required.';

  @override
  String get navData => 'Data';

  @override
  String get navFinder => 'Finder';

  @override
  String get navHistory => 'History';

  @override
  String get navRoute => 'Route';

  @override
  String get navigate => 'Navigate';

  @override
  String get never => 'Never';

  @override
  String get noAcquiredPortfolio =>
      'No acquired portfolio assets found for this search.';

  @override
  String get noActiveRouteAlbums => 'No active route albums mapped out.';

  @override
  String get noAddressAvailable => 'No address available.';

  @override
  String noElements(Object category) {
    return 'No elements found under \"$category\".';
  }

  @override
  String noElementsUnderCategory(Object category) {
    return 'No elements found under \"$category\".';
  }

  @override
  String get noLoggedNotes => 'No logged notes.';

  @override
  String noResultsMatching(Object query) {
    return 'No results matching \"$query\".';
  }

  @override
  String get noRouteMerchantsMatched =>
      'No route merchants matched your search.';

  @override
  String get noSheetFound => 'No sheet found.';

  @override
  String get noTargetsFound =>
      'No targets found. Try typing a merchant name or press refresh to scan local area.';

  @override
  String get notSetYet => 'Not Set yet';

  @override
  String get orSeparator => '— OR —';

  @override
  String get pause => 'Pause';

  @override
  String get paused => 'Paused';

  @override
  String get phoneEmpty => '—';

  @override
  String get phoneNumberLabel => 'Phone Number';

  @override
  String get phoneNumberOptional => 'Phone Number (Optional)';

  @override
  String phonePrefix(Object phone) {
    return 'Phone: $phone';
  }

  @override
  String get pleaseSelectAlbum => 'Please select or enter an album name';

  @override
  String processingName(Object name) {
    return 'Processing $name...';
  }

  @override
  String progressPercent(Object percent) {
    return 'Progress: $percent%';
  }

  @override
  String get refreshCurrentLocation => 'Refresh current location';

  @override
  String get refreshScanLocalArea => 'Refresh / Scan Local Area';

  @override
  String get removeFromRoute => 'Remove from Route';

  @override
  String get restoringDatabaseSheet => 'Restoring active database sheet...';

  @override
  String get resume => 'Resume';

  @override
  String get resumeUpload => 'Resume Upload';

  @override
  String get routeOptimizerCanvas => 'Route Optimizer Canvas';

  @override
  String rowProgress(Object current, Object task, Object total) {
    return 'Row $current of $total | $task';
  }

  @override
  String get saveAndPin => 'Save & Pin to Map';

  @override
  String get saveBtn => 'Save';

  @override
  String get saveUpdatesBtn => 'Save Updates';

  @override
  String scanFailed(Object error) {
    return 'Scan failed: $error';
  }

  @override
  String searchCategory(Object category) {
    return 'Search $category...';
  }

  @override
  String searchHint(Object category) {
    return 'Search $category...';
  }

  @override
  String get searchMerchantsInsideFolders =>
      'Search merchants inside active folders...';

  @override
  String get searchPlacesWorldwide => 'Search places or venues worldwide...';

  @override
  String get searchedStore => 'Searched Store';

  @override
  String get selectActiveBatch => 'Select an active batch';

  @override
  String sequentialDestinations(Object count) {
    return '$count sequential destinations';
  }

  @override
  String skipRowsMessage(Object nextRow, Object processedCount) {
    return 'It looks like you previously processed $processedCount rows from this exact file. Do you want to skip them and continue from Row $nextRow?';
  }

  @override
  String get skipRowsTitle => 'Resume Previous Batch?';

  @override
  String skipToRow(Object nextRow) {
    return 'Skip to Row $nextRow';
  }

  @override
  String get startFromRowOne => 'Start Fresh (Row 1)';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusApproached => 'Approached';

  @override
  String get statusIrrelevant => 'Irrelevant';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusSuggested => 'Suggested';

  @override
  String get suggestedProspectsOnWay => 'Suggested Prospects on Your Way:';

  @override
  String taskEta(Object eta, Object task) {
    return '$task | ETA: $eta';
  }

  @override
  String get toAcquire => 'To Acquire';

  @override
  String get unassignedTerritory => 'Unassigned Territory';

  @override
  String get unknownStore => 'Unknown Store';

  @override
  String uploadDone(Object failedCount, Object uploadedCount) {
    return 'Done! $uploadedCount succeeded, $failedCount failed.';
  }

  @override
  String get uploadEdcExcel => 'Upload EDC Excel';

  @override
  String get uploadQRExcel => 'Upload QR Merchant Excel';

  @override
  String get uploadNewExcel => 'Upload New Excel & Parse';

  @override
  String get uploadPaused => 'Upload Paused';

  @override
  String get uploadProgressTitle => 'Upload Progress';

  @override
  String uploadingMerchants(Object current, Object max) {
    return 'Uploading Merchants ($current / $max)';
  }

  @override
  String get acquired => 'Acquired';

  @override
  String get waitingGpsLock => 'Waiting for GPS lock...';
}
