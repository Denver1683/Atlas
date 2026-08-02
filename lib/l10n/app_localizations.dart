import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @acquisitionNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Acquisition Notes'**
  String get acquisitionNotesLabel;

  /// No description provided for @actionAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get actionAccept;

  /// No description provided for @actionApproach.
  ///
  /// In en, this message translates to:
  /// **'Approach'**
  String get actionApproach;

  /// No description provided for @actionIrrelevant.
  ///
  /// In en, this message translates to:
  /// **'Irrelevant'**
  String get actionIrrelevant;

  /// No description provided for @actionReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get actionReject;

  /// No description provided for @actionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get actionRemove;

  /// No description provided for @actionRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get actionRoute;

  /// No description provided for @actionUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get actionUnarchive;

  /// No description provided for @addBtn.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addBtn;

  /// No description provided for @addCustomMerchantTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Merchant'**
  String get addCustomMerchantTitle;

  /// No description provided for @addCustomMerchantTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Merchant'**
  String get addCustomMerchantTooltip;

  /// No description provided for @addToExistingAlbum.
  ///
  /// In en, this message translates to:
  /// **'Add to Existing Album:'**
  String get addToExistingAlbum;

  /// No description provided for @addedToAcquired.
  ///
  /// In en, this message translates to:
  /// **'{name} added to acquired merchants.'**
  String addedToAcquired(Object name);

  /// No description provided for @addedToCanvasBatch.
  ///
  /// In en, this message translates to:
  /// **'Added \'{name}\' into your \'{album}\' canvas batch!'**
  String addedToCanvasBatch(Object album, Object name);

  /// No description provided for @addressEditableStar.
  ///
  /// In en, this message translates to:
  /// **'Address (Editable) *'**
  String get addressEditableStar;

  /// No description provided for @albumName.
  ///
  /// In en, this message translates to:
  /// **'Album Name'**
  String get albumName;

  /// No description provided for @albumPrefix.
  ///
  /// In en, this message translates to:
  /// **'Album: {album}'**
  String albumPrefix(Object album);

  /// No description provided for @assignToRouteAlbum.
  ///
  /// In en, this message translates to:
  /// **'Assign to Route Album'**
  String get assignToRouteAlbum;

  /// No description provided for @cachingAssetParams.
  ///
  /// In en, this message translates to:
  /// **'Caching binary asset parameters...'**
  String get cachingAssetParams;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @catAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get catAccepted;

  /// No description provided for @catApproachedStores.
  ///
  /// In en, this message translates to:
  /// **'Approached Stores'**
  String get catApproachedStores;

  /// No description provided for @catMarkedIrrelevant.
  ///
  /// In en, this message translates to:
  /// **'Marked Irrelevant'**
  String get catMarkedIrrelevant;

  /// No description provided for @catRejectedOutlets.
  ///
  /// In en, this message translates to:
  /// **'Rejected Outlets'**
  String get catRejectedOutlets;

  /// No description provided for @completeAddress.
  ///
  /// In en, this message translates to:
  /// **'Complete Address:'**
  String get completeAddress;

  /// No description provided for @contactPersonNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact Person Name'**
  String get contactPersonNameLabel;

  /// No description provided for @contactPrefix.
  ///
  /// In en, this message translates to:
  /// **'Contact: {contact}'**
  String contactPrefix(Object contact);

  /// No description provided for @createNewAlbum.
  ///
  /// In en, this message translates to:
  /// **'Create New Album'**
  String get createNewAlbum;

  /// No description provided for @createNewAlbumName.
  ///
  /// In en, this message translates to:
  /// **'Create New Album Name:'**
  String get createNewAlbumName;

  /// No description provided for @currentLocationRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Current location refreshed.'**
  String get currentLocationRefreshed;

  /// No description provided for @dataConfigurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Configuration'**
  String get dataConfigurationTitle;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{distance} km'**
  String distanceKm(Object distance);

  /// No description provided for @downloadExcelReport.
  ///
  /// In en, this message translates to:
  /// **'Download Current Excel Report'**
  String get downloadExcelReport;

  /// No description provided for @edcDataStatus.
  ///
  /// In en, this message translates to:
  /// **'EDC Data Status'**
  String get edcDataStatus;

  /// No description provided for @editDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Data: {name}'**
  String editDataTitle(Object name);

  /// No description provided for @egKelapaGading.
  ///
  /// In en, this message translates to:
  /// **'e.g., Kelapa Gading East Batch'**
  String get egKelapaGading;

  /// No description provided for @errorFormat.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorFormat(Object error);

  /// No description provided for @errorLoadingCategory.
  ///
  /// In en, this message translates to:
  /// **'Error loading {category}: {error}'**
  String errorLoadingCategory(Object category, Object error);

  /// No description provided for @errorLoadingMerchants.
  ///
  /// In en, this message translates to:
  /// **'Error loading merchants'**
  String get errorLoadingMerchants;

  /// No description provided for @excelDataStatus.
  ///
  /// In en, this message translates to:
  /// **'Excel Data Status'**
  String get excelDataStatus;

  /// No description provided for @excelNoData.
  ///
  /// In en, this message translates to:
  /// **'Excel file has no data.'**
  String get excelNoData;

  /// No description provided for @failedToReconstruct.
  ///
  /// In en, this message translates to:
  /// **'Failed to reconstruct workbook: {error}'**
  String failedToReconstruct(Object error);

  /// No description provided for @failedToRefreshLocation.
  ///
  /// In en, this message translates to:
  /// **'Failed to refresh location: {error}'**
  String failedToRefreshLocation(Object error);

  /// No description provided for @failedToSave.
  ///
  /// In en, this message translates to:
  /// **'Failed to save: {error}'**
  String failedToSave(Object error);

  /// No description provided for @googleApiKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'Google API key is missing. Run with --dart-define'**
  String get googleApiKeyMissing;

  /// No description provided for @googleApiKeyMissingSimple.
  ///
  /// In en, this message translates to:
  /// **'Google API key is missing.'**
  String get googleApiKeyMissingSimple;

  /// No description provided for @gpsErrorManual.
  ///
  /// In en, this message translates to:
  /// **'Could not auto-fetch exact address. Please enter manually.'**
  String get gpsErrorManual;

  /// No description provided for @historyArchivesTitle.
  ///
  /// In en, this message translates to:
  /// **'History & Archives'**
  String get historyArchivesTitle;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History & Archives'**
  String get historyTitle;

  /// No description provided for @incompleteSessionMessage.
  ///
  /// In en, this message translates to:
  /// **'The application terminated before your transaction finished.\n\nWould you like to resume processing row {savedRow} of {totalRows}?'**
  String incompleteSessionMessage(Object savedRow, Object totalRows);

  /// No description provided for @incompleteSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Incomplete Session Found'**
  String get incompleteSessionTitle;

  /// No description provided for @initialNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Initial Notes (Optional)'**
  String get initialNotesOptional;

  /// No description provided for @internalNotes.
  ///
  /// In en, this message translates to:
  /// **'Internal Notes:'**
  String get internalNotes;

  /// No description provided for @lastFailedLookups.
  ///
  /// In en, this message translates to:
  /// **'Last failed lookups: {count}'**
  String lastFailedLookups(Object count);

  /// No description provided for @lastUploadFile.
  ///
  /// In en, this message translates to:
  /// **'Last upload file: {fileName}'**
  String lastUploadFile(Object fileName);

  /// No description provided for @lastUploaded.
  ///
  /// In en, this message translates to:
  /// **'Last uploaded: {date}'**
  String lastUploaded(Object date);

  /// No description provided for @lastUploadedRows.
  ///
  /// In en, this message translates to:
  /// **'Last uploaded rows: {count}'**
  String lastUploadedRows(Object count);

  /// No description provided for @qrDataStatus.
  ///
  /// In en, this message translates to:
  /// **'QR Merchant Data Status'**
  String get qrDataStatus;

  /// No description provided for @localAreaRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Local area refreshed successfully!'**
  String get localAreaRefreshed;

  /// No description provided for @locationLocked.
  ///
  /// In en, this message translates to:
  /// **'Location locked! Address auto-filled below.'**
  String get locationLocked;

  /// No description provided for @lockingGps.
  ///
  /// In en, this message translates to:
  /// **'Locking GPS and tagging location...'**
  String get lockingGps;

  /// No description provided for @merchantFinderCanvas.
  ///
  /// In en, this message translates to:
  /// **'Atlas'**
  String get merchantFinderCanvas;

  /// No description provided for @merchantAddedCanvas.
  ///
  /// In en, this message translates to:
  /// **'\'{name}\' added to your local canvas!'**
  String merchantAddedCanvas(Object name);

  /// No description provided for @merchantDetails.
  ///
  /// In en, this message translates to:
  /// **'Merchant Details'**
  String get merchantDetails;

  /// No description provided for @merchantNameStar.
  ///
  /// In en, this message translates to:
  /// **'Merchant Name *'**
  String get merchantNameStar;

  /// No description provided for @merchantRemovedAcquired.
  ///
  /// In en, this message translates to:
  /// **'Merchant removed from acquired list.'**
  String get merchantRemovedAcquired;

  /// No description provided for @merchantRepooled.
  ///
  /// In en, this message translates to:
  /// **'Merchant re-pooled into active workspace canvas!'**
  String get merchantRepooled;

  /// No description provided for @nameAddressRequired.
  ///
  /// In en, this message translates to:
  /// **'Name and Address are required.'**
  String get nameAddressRequired;

  /// No description provided for @navData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get navData;

  /// No description provided for @navFinder.
  ///
  /// In en, this message translates to:
  /// **'Finder'**
  String get navFinder;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get navRoute;

  /// No description provided for @navigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get navigate;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @noAcquiredPortfolio.
  ///
  /// In en, this message translates to:
  /// **'No acquired portfolio assets found for this search.'**
  String get noAcquiredPortfolio;

  /// No description provided for @noActiveRouteAlbums.
  ///
  /// In en, this message translates to:
  /// **'No active route albums mapped out.'**
  String get noActiveRouteAlbums;

  /// No description provided for @noAddressAvailable.
  ///
  /// In en, this message translates to:
  /// **'No address available.'**
  String get noAddressAvailable;

  /// No description provided for @noElements.
  ///
  /// In en, this message translates to:
  /// **'No elements found under \"{category}\".'**
  String noElements(Object category);

  /// No description provided for @noElementsUnderCategory.
  ///
  /// In en, this message translates to:
  /// **'No elements found under \"{category}\".'**
  String noElementsUnderCategory(Object category);

  /// No description provided for @noLoggedNotes.
  ///
  /// In en, this message translates to:
  /// **'No logged notes.'**
  String get noLoggedNotes;

  /// No description provided for @noResultsMatching.
  ///
  /// In en, this message translates to:
  /// **'No results matching \"{query}\".'**
  String noResultsMatching(Object query);

  /// No description provided for @noRouteMerchantsMatched.
  ///
  /// In en, this message translates to:
  /// **'No route merchants matched your search.'**
  String get noRouteMerchantsMatched;

  /// No description provided for @noSheetFound.
  ///
  /// In en, this message translates to:
  /// **'No sheet found.'**
  String get noSheetFound;

  /// No description provided for @noTargetsFound.
  ///
  /// In en, this message translates to:
  /// **'No targets found. Try typing a merchant name or press refresh to scan local area.'**
  String get noTargetsFound;

  /// No description provided for @notSetYet.
  ///
  /// In en, this message translates to:
  /// **'Not Set yet'**
  String get notSetYet;

  /// No description provided for @orSeparator.
  ///
  /// In en, this message translates to:
  /// **'— OR —'**
  String get orSeparator;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @phoneEmpty.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get phoneEmpty;

  /// No description provided for @phoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumberLabel;

  /// No description provided for @phoneNumberOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (Optional)'**
  String get phoneNumberOptional;

  /// No description provided for @phonePrefix.
  ///
  /// In en, this message translates to:
  /// **'Phone: {phone}'**
  String phonePrefix(Object phone);

  /// No description provided for @pleaseSelectAlbum.
  ///
  /// In en, this message translates to:
  /// **'Please select or enter an album name'**
  String get pleaseSelectAlbum;

  /// No description provided for @processingName.
  ///
  /// In en, this message translates to:
  /// **'Processing {name}...'**
  String processingName(Object name);

  /// No description provided for @progressPercent.
  ///
  /// In en, this message translates to:
  /// **'Progress: {percent}%'**
  String progressPercent(Object percent);

  /// No description provided for @refreshCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Refresh current location'**
  String get refreshCurrentLocation;

  /// No description provided for @refreshScanLocalArea.
  ///
  /// In en, this message translates to:
  /// **'Refresh / Scan Local Area'**
  String get refreshScanLocalArea;

  /// No description provided for @removeFromRoute.
  ///
  /// In en, this message translates to:
  /// **'Remove from Route'**
  String get removeFromRoute;

  /// No description provided for @restoringDatabaseSheet.
  ///
  /// In en, this message translates to:
  /// **'Restoring active database sheet...'**
  String get restoringDatabaseSheet;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @resumeUpload.
  ///
  /// In en, this message translates to:
  /// **'Resume Upload'**
  String get resumeUpload;

  /// No description provided for @routeOptimizerCanvas.
  ///
  /// In en, this message translates to:
  /// **'Route Optimizer Canvas'**
  String get routeOptimizerCanvas;

  /// No description provided for @rowProgress.
  ///
  /// In en, this message translates to:
  /// **'Row {current} of {total} | {task}'**
  String rowProgress(Object current, Object task, Object total);

  /// No description provided for @saveAndPin.
  ///
  /// In en, this message translates to:
  /// **'Save & Pin to Map'**
  String get saveAndPin;

  /// No description provided for @saveBtn.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveBtn;

  /// No description provided for @saveUpdatesBtn.
  ///
  /// In en, this message translates to:
  /// **'Save Updates'**
  String get saveUpdatesBtn;

  /// No description provided for @scanFailed.
  ///
  /// In en, this message translates to:
  /// **'Scan failed: {error}'**
  String scanFailed(Object error);

  /// No description provided for @searchCategory.
  ///
  /// In en, this message translates to:
  /// **'Search {category}...'**
  String searchCategory(Object category);

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search {category}...'**
  String searchHint(Object category);

  /// No description provided for @searchMerchantsInsideFolders.
  ///
  /// In en, this message translates to:
  /// **'Search merchants inside active folders...'**
  String get searchMerchantsInsideFolders;

  /// No description provided for @searchPlacesWorldwide.
  ///
  /// In en, this message translates to:
  /// **'Search places or venues worldwide...'**
  String get searchPlacesWorldwide;

  /// No description provided for @searchedStore.
  ///
  /// In en, this message translates to:
  /// **'Searched Store'**
  String get searchedStore;

  /// No description provided for @selectActiveBatch.
  ///
  /// In en, this message translates to:
  /// **'Select an active batch'**
  String get selectActiveBatch;

  /// No description provided for @sequentialDestinations.
  ///
  /// In en, this message translates to:
  /// **'{count} sequential destinations'**
  String sequentialDestinations(Object count);

  /// No description provided for @skipRowsMessage.
  ///
  /// In en, this message translates to:
  /// **'It looks like you previously processed {processedCount} rows from this exact file. Do you want to skip them and continue from Row {nextRow}?'**
  String skipRowsMessage(Object nextRow, Object processedCount);

  /// No description provided for @skipRowsTitle.
  ///
  /// In en, this message translates to:
  /// **'Resume Previous Batch?'**
  String get skipRowsTitle;

  /// No description provided for @skipToRow.
  ///
  /// In en, this message translates to:
  /// **'Skip to Row {nextRow}'**
  String skipToRow(Object nextRow);

  /// No description provided for @startFromRowOne.
  ///
  /// In en, this message translates to:
  /// **'Start Fresh (Row 1)'**
  String get startFromRowOne;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get statusAccepted;

  /// No description provided for @statusApproached.
  ///
  /// In en, this message translates to:
  /// **'Approached'**
  String get statusApproached;

  /// No description provided for @statusIrrelevant.
  ///
  /// In en, this message translates to:
  /// **'Irrelevant'**
  String get statusIrrelevant;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get statusSuggested;

  /// No description provided for @suggestedProspectsOnWay.
  ///
  /// In en, this message translates to:
  /// **'Suggested Prospects on Your Way:'**
  String get suggestedProspectsOnWay;

  /// No description provided for @taskEta.
  ///
  /// In en, this message translates to:
  /// **'{task} | ETA: {eta}'**
  String taskEta(Object eta, Object task);

  /// No description provided for @toAcquire.
  ///
  /// In en, this message translates to:
  /// **'To Acquire'**
  String get toAcquire;

  /// No description provided for @unassignedTerritory.
  ///
  /// In en, this message translates to:
  /// **'Unassigned Territory'**
  String get unassignedTerritory;

  /// No description provided for @unknownStore.
  ///
  /// In en, this message translates to:
  /// **'Unknown Store'**
  String get unknownStore;

  /// No description provided for @uploadDone.
  ///
  /// In en, this message translates to:
  /// **'Done! {uploadedCount} succeeded, {failedCount} failed.'**
  String uploadDone(Object failedCount, Object uploadedCount);

  /// No description provided for @uploadEdcExcel.
  ///
  /// In en, this message translates to:
  /// **'Upload EDC Excel'**
  String get uploadEdcExcel;

  /// No description provided for @uploadQRExcel.
  ///
  /// In en, this message translates to:
  /// **'Upload QR Merchant Excel'**
  String get uploadQRExcel;

  /// No description provided for @uploadNewExcel.
  ///
  /// In en, this message translates to:
  /// **'Upload New Excel & Parse'**
  String get uploadNewExcel;

  /// No description provided for @uploadPaused.
  ///
  /// In en, this message translates to:
  /// **'Upload Paused'**
  String get uploadPaused;

  /// No description provided for @uploadProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload Progress'**
  String get uploadProgressTitle;

  /// No description provided for @uploadingMerchants.
  ///
  /// In en, this message translates to:
  /// **'Uploading Merchants ({current} / {max})'**
  String uploadingMerchants(Object current, Object max);

  /// No description provided for @acquired.
  ///
  /// In en, this message translates to:
  /// **'Acquired'**
  String get acquired;

  /// No description provided for @waitingGpsLock.
  ///
  /// In en, this message translates to:
  /// **'Waiting for GPS lock...'**
  String get waitingGpsLock;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
