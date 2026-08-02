// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get acquisitionNotesLabel => 'Catatan Akuisisi';

  @override
  String get actionAccept => 'Terima';

  @override
  String get actionApproach => 'Dekati';

  @override
  String get actionIrrelevant => 'Tdk Relevan';

  @override
  String get actionReject => 'Tolak';

  @override
  String get actionRemove => 'Hapus';

  @override
  String get actionRoute => 'Rute';

  @override
  String get actionUnarchive => 'Pulihkan';

  @override
  String get addBtn => 'Tambah';

  @override
  String get addCustomMerchantTitle => 'Tambah Merchant Kustom';

  @override
  String get addCustomMerchantTooltip => 'Tambah Merchant Kustom';

  @override
  String get addToExistingAlbum => 'Tambahkan ke Album yang Ada:';

  @override
  String addedToAcquired(Object name) {
    return '$name ditambahkan ke merchant yang diperoleh.';
  }

  @override
  String addedToCanvasBatch(Object album, Object name) {
    return 'Ditambahkan \'$name\' ke dalam batch kanvas \'$album\' Anda!';
  }

  @override
  String get addressEditableStar => 'Alamat (Dapat Diedit) *';

  @override
  String get albumName => 'Nama Album';

  @override
  String albumPrefix(Object album) {
    return 'Album: $album';
  }

  @override
  String get assignToRouteAlbum => 'Tetapkan ke Album Rute';

  @override
  String get cachingAssetParams =>
      'Menyimpan parameter aset biner dalam cache...';

  @override
  String get cancel => 'Batal';

  @override
  String get catAccepted => 'Diterima';

  @override
  String get catApproachedStores => 'Toko yang Didekati';

  @override
  String get catMarkedIrrelevant => 'Ditandai Tidak Relevan';

  @override
  String get catRejectedOutlets => 'Outlet yang Ditolak';

  @override
  String get completeAddress => 'Alamat Lengkap:';

  @override
  String get contactPersonNameLabel => 'Nama Kontak Person';

  @override
  String contactPrefix(Object contact) {
    return 'Kontak: $contact';
  }

  @override
  String get createNewAlbum => 'Buat Album Baru';

  @override
  String get createNewAlbumName => 'Buat Nama Album Baru:';

  @override
  String get currentLocationRefreshed => 'Lokasi saat ini telah diperbarui.';

  @override
  String get dataConfigurationTitle => 'Konfigurasi Data';

  @override
  String get discard => 'Buang';

  @override
  String distanceKm(Object distance) {
    return '$distance km';
  }

  @override
  String get downloadExcelReport => 'Unduh Laporan Excel Saat Ini';

  @override
  String get edcDataStatus => 'Status Data EDC';

  @override
  String editDataTitle(Object name) {
    return 'Edit Data: $name';
  }

  @override
  String get egKelapaGading => 'misal, Batch Kelapa Gading Timur';

  @override
  String errorFormat(Object error) {
    return 'Kesalahan: $error';
  }

  @override
  String errorLoadingCategory(Object category, Object error) {
    return 'Kesalahan memuat $category: $error';
  }

  @override
  String get errorLoadingMerchants => 'Kesalahan memuat merchant';

  @override
  String get excelDataStatus => 'Status Data Excel';

  @override
  String get excelNoData => 'File Excel tidak memiliki data.';

  @override
  String failedToReconstruct(Object error) {
    return 'Gagal merekonstruksi buku kerja: $error';
  }

  @override
  String failedToRefreshLocation(Object error) {
    return 'Gagal memperbarui lokasi: $error';
  }

  @override
  String failedToSave(Object error) {
    return 'Gagal menyimpan: $error';
  }

  @override
  String get googleApiKeyMissing =>
      'Kunci API Google hilang. Jalankan dengan --dart-define';

  @override
  String get googleApiKeyMissingSimple => 'Kunci API Google hilang.';

  @override
  String get gpsErrorManual =>
      'Tidak dapat mengambil alamat pasti otomatis. Harap masukkan secara manual.';

  @override
  String get historyArchivesTitle => 'Riwayat & Arsip';

  @override
  String get historyTitle => 'Riwayat & Arsip';

  @override
  String incompleteSessionMessage(Object savedRow, Object totalRows) {
    return 'Aplikasi ditutup sebelum transaksi Anda selesai.\n\nApakah Anda ingin melanjutkan pemrosesan baris $savedRow dari $totalRows?';
  }

  @override
  String get incompleteSessionTitle => 'Sesi Tidak Selesai Ditemukan';

  @override
  String get initialNotesOptional => 'Catatan Awal (Opsional)';

  @override
  String get internalNotes => 'Catatan Internal:';

  @override
  String lastFailedLookups(Object count) {
    return 'Pencarian gagal terakhir: $count';
  }

  @override
  String lastUploadFile(Object fileName) {
    return 'File unggahan terakhir: $fileName';
  }

  @override
  String lastUploaded(Object date) {
    return 'Terakhir diunggah: $date';
  }

  @override
  String lastUploadedRows(Object count) {
    return 'Baris terakhir diunggah: $count';
  }

  @override
  String get qrDataStatus => 'Status Data QR Merchant';

  @override
  String get localAreaRefreshed => 'Area lokal berhasil disegarkan!';

  @override
  String get locationLocked =>
      'Lokasi terkunci! Alamat otomatis diisi di bawah.';

  @override
  String get lockingGps => 'Mengunci GPS dan menandai lokasi...';

  @override
  String get merchantFinderCanvas => 'Atlas';

  @override
  String merchantAddedCanvas(Object name) {
    return '\'$name\' ditambahkan ke kanvas lokal Anda!';
  }

  @override
  String get merchantDetails => 'Detail Merchant';

  @override
  String get merchantNameStar => 'Nama Merchant *';

  @override
  String get merchantRemovedAcquired =>
      'Merchant dihapus dari daftar yang diperoleh.';

  @override
  String get merchantRepooled =>
      'Merchant dikembalikan ke kanvas ruang kerja aktif!';

  @override
  String get nameAddressRequired => 'Nama dan Alamat wajib diisi.';

  @override
  String get navData => 'Data';

  @override
  String get navFinder => 'Pencari';

  @override
  String get navHistory => 'Riwayat';

  @override
  String get navRoute => 'Rute';

  @override
  String get navigate => 'Navigasi';

  @override
  String get never => 'Tidak pernah';

  @override
  String get noAcquiredPortfolio =>
      'Tidak ada aset portofolio yang diperoleh ditemukan untuk pencarian ini.';

  @override
  String get noActiveRouteAlbums =>
      'Tidak ada album rute aktif yang dipetakan.';

  @override
  String get noAddressAvailable => 'Alamat tidak tersedia.';

  @override
  String noElements(Object category) {
    return 'Tidak ada elemen ditemukan di bawah \"$category\".';
  }

  @override
  String noElementsUnderCategory(Object category) {
    return 'Tidak ada elemen ditemukan di bawah \"$category\".';
  }

  @override
  String get noLoggedNotes => 'Tidak ada catatan yang dicatat.';

  @override
  String noResultsMatching(Object query) {
    return 'Tidak ada hasil yang cocok dengan \"$query\".';
  }

  @override
  String get noRouteMerchantsMatched =>
      'Tidak ada merchant rute yang cocok dengan pencarian Anda.';

  @override
  String get noSheetFound => 'Lembar tidak ditemukan.';

  @override
  String get noTargetsFound =>
      'Target tidak ditemukan. Coba ketik nama merchant atau tekan segarkan untuk memindai area lokal.';

  @override
  String get notSetYet => 'Belum Diatur';

  @override
  String get orSeparator => '— ATAU —';

  @override
  String get pause => 'Jeda';

  @override
  String get paused => 'Dijeda';

  @override
  String get phoneEmpty => '—';

  @override
  String get phoneNumberLabel => 'Nomor Telepon';

  @override
  String get phoneNumberOptional => 'Nomor Telepon (Opsional)';

  @override
  String phonePrefix(Object phone) {
    return 'Telepon: $phone';
  }

  @override
  String get pleaseSelectAlbum => 'Harap pilih atau masukkan nama album';

  @override
  String processingName(Object name) {
    return 'Memproses $name...';
  }

  @override
  String progressPercent(Object percent) {
    return 'Kemajuan: $percent%';
  }

  @override
  String get refreshCurrentLocation => 'Segarkan lokasi saat ini';

  @override
  String get refreshScanLocalArea => 'Segarkan / Pindai Area Lokal';

  @override
  String get removeFromRoute => 'Hapus dari Rute';

  @override
  String get restoringDatabaseSheet => 'Memulihkan lembar basis data aktif...';

  @override
  String get resume => 'Lanjutkan';

  @override
  String get resumeUpload => 'Lanjutkan Unggahan';

  @override
  String get routeOptimizerCanvas => 'Kanvas Pengoptimal Rute';

  @override
  String rowProgress(Object current, Object task, Object total) {
    return 'Baris $current dari $total | $task';
  }

  @override
  String get saveAndPin => 'Simpan & Sematkan ke Peta';

  @override
  String get saveBtn => 'Simpan';

  @override
  String get saveUpdatesBtn => 'Simpan Pembaruan';

  @override
  String scanFailed(Object error) {
    return 'Pemindaian gagal: $error';
  }

  @override
  String searchCategory(Object category) {
    return 'Cari $category...';
  }

  @override
  String searchHint(Object category) {
    return 'Cari $category...';
  }

  @override
  String get searchMerchantsInsideFolders =>
      'Cari merchant di dalam folder aktif...';

  @override
  String get searchPlacesWorldwide =>
      'Cari tempat atau lokasi di seluruh dunia...';

  @override
  String get searchedStore => 'Toko yang Dicari';

  @override
  String get selectActiveBatch => 'Pilih batch aktif';

  @override
  String sequentialDestinations(Object count) {
    return '$count tujuan berurutan';
  }

  @override
  String skipRowsMessage(Object nextRow, Object processedCount) {
    return 'Sepertinya Anda sebelumnya telah memproses $processedCount baris dari file ini. Apakah Anda ingin melewatinya dan melanjutkan dari Baris $nextRow?';
  }

  @override
  String get skipRowsTitle => 'Lanjutkan Batch Sebelumnya?';

  @override
  String skipToRow(Object nextRow) {
    return 'Lanjut ke Baris $nextRow';
  }

  @override
  String get startFromRowOne => 'Mulai Baru (Baris 1)';

  @override
  String get statusAccepted => 'Diterima';

  @override
  String get statusApproached => 'Didekati';

  @override
  String get statusIrrelevant => 'Tidak Relevan';

  @override
  String get statusRejected => 'Ditolak';

  @override
  String get statusSuggested => 'Disarankan';

  @override
  String get suggestedProspectsOnWay =>
      'Prospek yang Disarankan di Perjalanan Anda:';

  @override
  String taskEta(Object eta, Object task) {
    return '$task | ETA: $eta';
  }

  @override
  String get toAcquire => 'Untuk Diakuisisi';

  @override
  String get unassignedTerritory => 'Wilayah Belum Ditugaskan';

  @override
  String get unknownStore => 'Toko Tidak Diketahui';

  @override
  String uploadDone(Object failedCount, Object uploadedCount) {
    return 'Selesai! $uploadedCount berhasil, $failedCount gagal.';
  }

  @override
  String get uploadEdcExcel => 'Unggah Excel EDC';

  @override
  String get uploadQRExcel => 'Unggah Excel QR Merchant';

  @override
  String get uploadNewExcel => 'Unggah Excel Baru & Urai';

  @override
  String get uploadPaused => 'Unggahan Dijeda';

  @override
  String get uploadProgressTitle => 'Kemajuan Unggahan';

  @override
  String uploadingMerchants(Object current, Object max) {
    return 'Mengunggah Merchant ($current / $max)';
  }

  @override
  String get acquired => 'Sudah Diakuisisi';

  @override
  String get waitingGpsLock => 'Menunggu penguncian GPS...';
}
