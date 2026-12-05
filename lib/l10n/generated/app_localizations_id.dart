// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appBrandName => 'fitflow.';

  @override
  String get roleAdminOwner => 'ADMIN / OWNER';

  @override
  String get roleAdmin => 'ADMIN';

  @override
  String get navSummary => 'Ringkasan';

  @override
  String get navMembers => 'Member';

  @override
  String get navCheckIn => 'Check-in';

  @override
  String get navReports => 'Laporan';

  @override
  String get navMenu => 'Menu';

  @override
  String get navProfile => 'Profil';

  @override
  String greetingMorning(String name) {
    return 'Selamat pagi, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Selamat siang, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Selamat sore, $name';
  }

  @override
  String greetingNight(String name) {
    return 'Selamat malam, $name';
  }

  @override
  String get summaryTitle => 'Ringkasan gym';

  @override
  String get todayChip => 'Hari ini';

  @override
  String get checkInTodayLabel => 'Check-in hari ini';

  @override
  String qrManualBreakdown(int qr, int manual) {
    return '$qr QR · $manual manual';
  }

  @override
  String get insideGymLabel => 'Di dalam gym';

  @override
  String get membersTrainingLabel => 'Member sedang berlatih';

  @override
  String get quickAccessTitle => 'Akses cepat';

  @override
  String get allMenuAction => 'Semua menu';

  @override
  String get quickCheckIn => 'Check-in';

  @override
  String get quickMember => 'Member';

  @override
  String get quickMemberships => 'Paket Gym';

  @override
  String get quickPtPackages => 'Paket PT';

  @override
  String get quickPos => 'POS';

  @override
  String get quickClasses => 'Kelas & jadwal';

  @override
  String get todayAttendanceTitle => 'Kehadiran hari ini';

  @override
  String checkInCountLabel(int count) {
    return '$count check-in';
  }

  @override
  String get liveBadge => 'Langsung';

  @override
  String get recentCheckInsTitle => 'Check-in terbaru';

  @override
  String get seeAllAction => 'Lihat semua';

  @override
  String get noCheckInsToday => 'Belum ada check-in hari ini';

  @override
  String get selectBranchTitle => 'Pilih Gym Cabang';

  @override
  String get allMenuTitle => 'Semua menu';

  @override
  String get allMenuSubtitle =>
      'Kelola operasional dan bisnis dalam satu tempat.';

  @override
  String get searchMenuHint => 'Cari menu...';

  @override
  String get menuSectionOperational => 'Resepsionis';

  @override
  String get menuSectionSalesPackages => 'Penjualan & Paket';

  @override
  String get menuSectionBusiness => 'BISNIS';

  @override
  String get menuSectionMain => 'MENU UTAMA';

  @override
  String get menuSectionFinance => 'Keuangan & Laporan';

  @override
  String get menuSectionStaffTeam => 'Tim & Staf';

  @override
  String get menuSectionMarketing => 'Marketing & Komunitas';

  @override
  String get menuSectionSystemAssets => 'Fasilitas & Sistem';

  @override
  String get menuSectionAccount => 'AKUN';

  @override
  String get menuDashboard => 'Dashboard';

  @override
  String get menuNotifications => 'Notifikasi';

  @override
  String get menuMember => 'Anggota';

  @override
  String get menuCheckIn => 'Check In';

  @override
  String get menuSessions => 'Sesi PT';

  @override
  String get menuClasses => 'Kelas Grup';

  @override
  String get menuLeaderboard => 'Papan Peringkat';

  @override
  String get menuTrainer => 'Pelatih';

  @override
  String get menuPtPackages => 'Paket PT';

  @override
  String get menuPtMemberships => 'Membership PT';

  @override
  String get menuLeads => 'Prospek / Leads CRM';

  @override
  String get menuMembershipPackages => 'Paket Membership';

  @override
  String get menuAddonServices => 'Add-On & Rental';

  @override
  String get menuPromotions => 'Promo & Voucher';

  @override
  String get menuPos => 'Kasir (POS)';

  @override
  String get menuProduct => 'Produk';

  @override
  String get menuTransactions => 'Riwayat Transaksi';

  @override
  String get menuCashShifts => 'Shift & Laci Kas';

  @override
  String get menuRevenue => 'Analitik Pendapatan';

  @override
  String get menuExpenses => 'Pengeluaran';

  @override
  String get menuPayroll => 'Penggajian (Payroll)';

  @override
  String get menuPayslips => 'Slip Gaji';

  @override
  String get menuPaymentGateway => 'Payment Gateway';

  @override
  String get menuManagers => 'Admin';

  @override
  String get menuStaffAttendance => 'Kehadiran Staf';

  @override
  String get menuStaffSchedules => 'Jadwal Staf';

  @override
  String get menuAttendanceStats => 'Statistik Staf';

  @override
  String get menuEquipment => 'Peralatan Gym';

  @override
  String get menuReports => 'Laporan';

  @override
  String get menuActivity => 'Log Aktivitas';

  @override
  String get menuAnnouncements => 'Pengumuman';

  @override
  String get menuSettings => 'Pengaturan';

  @override
  String get menuProfile => 'Profil Admin';

  @override
  String get menuHelpCenter => 'Panduan Pengguna';

  @override
  String get menuCheckUpdate => 'Cek update';

  @override
  String get menuSearchEmpty => 'Menu tidak ditemukan';

  @override
  String get activeBranchDefault => 'FitFlow Gym';

  @override
  String get branchManagementHint => 'Ketuk untuk ganti cabang';

  @override
  String get checkInTitle => 'Check-in';

  @override
  String get checkInSubtitle => 'Sambut member, catat kehadiran.';

  @override
  String get scanQrTab => 'Scan QR';

  @override
  String get manualCheckInTab => 'Check-in manual';

  @override
  String get searchMemberPlaceholder => 'Cari nama atau ID member...';

  @override
  String membersFoundCount(int count) {
    return '$count member ditemukan';
  }

  @override
  String get membershipActiveBadge => 'Membership aktif';

  @override
  String get membershipExpiredBadge => 'Kedaluwarsa';

  @override
  String get membershipSuspendedBadge => 'Ditangguhkan';

  @override
  String get membershipInactiveBadge => 'Tidak aktif';

  @override
  String get checkedInBadge => 'Sudah check-in';

  @override
  String get notCheckedInLabel => 'Belum check-in';

  @override
  String validUntilLabel(String date) {
    return 'Hingga $date';
  }

  @override
  String gymSessionsLabel(int remaining, int total) {
    return 'GYM SESSIONS: $remaining/$total';
  }

  @override
  String get confirmCheckInBtn => 'Konfirmasi check-in';

  @override
  String get confirmCheckOutBtn => 'Konfirmasi check-out';

  @override
  String get searchMemberPrompt =>
      'Cari nama, email, HP, atau ID member untuk check-in manual.';

  @override
  String get noMembersFound => 'Member tidak ditemukan';

  @override
  String get checkInSuccessTitle => 'Check-in Berhasil!';

  @override
  String get checkOutSuccessTitle => 'Check-out Berhasil!';

  @override
  String get checkInDeniedTitle => 'Akses Ditolak';

  @override
  String get ptPackagesTitle => 'Paket PT';

  @override
  String get ptPackagesEmpty => 'Belum ada paket PT';

  @override
  String get ptMembershipsTitle => 'Membership PT';

  @override
  String get ptMembershipsEmpty => 'Belum ada membership PT aktif';

  @override
  String get helpCenterTitle => 'Panduan Pengguna';

  @override
  String get helpCenterSubtitle =>
      'Panduan cepat operasional & dukungan FitFlow';

  @override
  String get logoutAction => 'Keluar';

  @override
  String get profileMenuLabel => 'Profil Admin';

  @override
  String get retryAction => 'Coba Lagi';

  @override
  String get featureGuideShow => 'Lihat Panduan';

  @override
  String get featureGuideHide => 'Tutup Panduan';

  @override
  String get membershipGuideTitle => 'Penjelasan Fitur Paket Membership';

  @override
  String get membershipGuideSummary =>
      'Kelola paket akses masuk gym untuk pendaftaran kasir, perpanjangan & halaman join.';

  @override
  String get membershipGuidePeriod =>
      'PERIOD (Durasi Waktu): Akses masuk gym tanpa batas selama masa berlaku aktif (DAYS LEFT).';

  @override
  String get membershipGuideSession =>
      'GYM SESSIONS (Kunjungan): Kuota tiket datang mandiri (mis. 10x Datang), terpotong saat scan Turnstile Gate — bukan sesi PT.';

  @override
  String get membershipGuideExtras =>
      'Mendukung harga promo, deskripsi paket, serta filter durasi & kunjungan gym.';

  @override
  String get ptGuideTitle => 'Penjelasan Fitur Paket PT';

  @override
  String get ptGuideSummary =>
      'Katalog paket sesi latihan tatap muka bersama Personal Trainer, terpisah dari tiket masuk gym.';

  @override
  String get ptGuideSoloGroup =>
      'PT SESSIONS: Kuota bimbingan bersama Personal Trainer dengan batas masa berlaku & harga paket.';

  @override
  String get ptGuideDeduction =>
      'Kuota hanya berkurang saat sesi latihan dijadwalkan & diselesaikan — tidak pernah berkurang di Turnstile Gate.';

  @override
  String get ptGuideCommission =>
      'Terhubung langsung ke pembelian PT Member serta perhitungan laporan komisi & Payroll Trainer.';

  @override
  String get onboardingSetupTitle => 'Panduan Setup Awal';

  @override
  String get onboardingNextStep => 'LANGKAH BERIKUTNYA';

  @override
  String get onboardingProfileTitle => 'Lengkapi Profil & Logo Gym';

  @override
  String get onboardingProfileDesc =>
      'Tambahkan alamat dan identitas gym Anda.';

  @override
  String get onboardingPackageTitle => 'Buat Paket Membership Pertama';

  @override
  String get onboardingPackageDesc =>
      'Buat minimal 1 paket kunjungan agar member bisa mendaftar.';

  @override
  String get onboardingMemberTitle => 'Daftarkan Member Pertama';

  @override
  String get onboardingMemberDesc =>
      'Tambahkan atau import data member pertama Anda.';

  @override
  String get onboardingCheckInTitle => 'Coba Check-in Pertama';

  @override
  String get onboardingCheckInDesc =>
      'Uji scan QR atau check-in manual di meja resepsionis.';

  @override
  String get onboardingStartAction => 'Mulai';

  @override
  String get refocusCameraBtn => 'Fokus Ulang';

  @override
  String get tapToRefocusHint =>
      'Ketuk layar untuk fokus ulang · jika blur tekan Fokus Ulang';

  @override
  String get cameraRefocusingLabel => 'Memfokuskan ulang kamera...';

  @override
  String get scanQrPositionHint => 'Posisikan QR Code di dalam kotak';

  @override
  String get commonSave => 'Simpan';

  @override
  String get commonCancel => 'Batal';

  @override
  String get commonDelete => 'Hapus';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonConfirm => 'Konfirmasi';

  @override
  String get commonClose => 'Tutup';

  @override
  String get commonOptional => 'Opsional';

  @override
  String get commonSaving => 'Menyimpan...';

  @override
  String get commonAuto => 'Auto';

  @override
  String get commonAll => 'Semua';

  @override
  String get commonActive => 'Aktif';

  @override
  String get commonInactive => 'Nonaktif';

  @override
  String get commonCamera => 'Kamera';

  @override
  String get commonGallery => 'Galeri';

  @override
  String get commonYes => 'Ya';

  @override
  String get pkgMobileTitle => 'Paket membership';

  @override
  String get pkgMobileSubtitle => 'Kelola paket, harga, dan akses gym.';

  @override
  String get pkgGuidePill => 'Panduan';

  @override
  String get pkgAddBtn => 'Tambah paket';

  @override
  String get pkgSearchPlaceholder => 'Cari nama atau tipe paket...';

  @override
  String pkgFilterAllCount(int count) {
    return 'Semua · $count';
  }

  @override
  String pkgFilterActiveCount(int count) {
    return 'Aktif · $count';
  }

  @override
  String pkgFilterInactiveCount(int count) {
    return 'Nonaktif · $count';
  }

  @override
  String pkgCountLabel(int count) {
    return '$count paket membership';
  }

  @override
  String get pkgEmptyTitle => 'Belum ada paket membership';

  @override
  String get pkgEmptyFiltered => 'Tidak ada paket yang cocok dengan pencarian.';

  @override
  String get pkgEmptyActive => 'Tidak ada paket aktif yang cocok.';

  @override
  String get pkgEmptyInactive => 'Tidak ada paket nonaktif yang cocok.';

  @override
  String get pkgSortNewest => 'Terbaru';

  @override
  String get pkgSortOldest => 'Terlama';

  @override
  String get pkgSortNameAsc => 'Nama A–Z';

  @override
  String get pkgSortPriceAsc => 'Harga Terendah';

  @override
  String get pkgSortPriceDesc => 'Harga Tertinggi';

  @override
  String get pkgUnitMonthSingular => 'Bulan';

  @override
  String get pkgUnitMonthPlural => 'Bulan';

  @override
  String get pkgUnitWeekSingular => 'Minggu';

  @override
  String get pkgUnitWeekPlural => 'Minggu';

  @override
  String get pkgUnitSessionsShort => 'sesi';

  @override
  String get pkgUnitMinShort => 'mnt';

  @override
  String get pkgPerVisitDaily => 'Per Kunjungan / Harian';

  @override
  String pkgDiscountOff(int percent) {
    return '$percent% OFF';
  }

  @override
  String get pkgBadgeNewOnly => 'Khusus Member Baru';

  @override
  String get pkgBadgeExistingOnly => 'Khusus Member Lama';

  @override
  String get pkgNoAdminFee => 'Tanpa Biaya Admin';

  @override
  String get pkgAdminFeeOnce => 'Biaya Admin 1x/Paket';

  @override
  String pkgBonusPtBadge(int count) {
    return '+$count Sesi PT';
  }

  @override
  String pkgBonusDaysBadge(int count) {
    return '+$count Hari Ekstra';
  }

  @override
  String pkgCapacityBadge(int count) {
    return '$count Orang / Paket';
  }

  @override
  String get pkgExtraMemberBadge => 'Ekstra Anggota';

  @override
  String pkgQuotaBadge(int count) {
    return 'Kuota: $count';
  }

  @override
  String get pkgToggleActiveSuccess => 'Paket diaktifkan';

  @override
  String get pkgToggleInactiveSuccess => 'Paket dinonaktifkan';

  @override
  String get pkgCreatedSuccess => 'Paket berhasil dibuat';

  @override
  String get pkgUpdatedSuccess => 'Paket berhasil diperbarui';

  @override
  String get pkgDeletedSuccess => 'Paket berhasil dihapus';

  @override
  String get pkgDeleteTitle => 'Hapus Paket?';

  @override
  String pkgDeleteDesc(String name) {
    return 'Paket \"$name\" akan dihapus dari katalog. Member yang sudah aktif tetap dapat menggunakannya.';
  }

  @override
  String get pkgFormAddTitle => 'Tambah paket';

  @override
  String get pkgFormEditTitle => 'Edit paket';

  @override
  String get pkgFormBadgeNew => 'BARU';

  @override
  String get pkgFormBadgeEdit => 'EDIT';

  @override
  String get pkgFormAddSubtitle =>
      'Buat paket membership yang sesuai kebutuhan gym.';

  @override
  String get pkgFormEditSubtitle =>
      'Perbarui informasi, harga, dan akses paket.';

  @override
  String get pkgFormPreviewLabel => 'PRATINJAU KARTU';

  @override
  String get pkgFormPreviewSampleName => 'Contoh Paket Membership';

  @override
  String get pkgFormInfoSection => 'Informasi paket';

  @override
  String get pkgFormNameLabel => 'Nama Paket';

  @override
  String get pkgFormNameHint => 'Misal: Gold 3 Bulan / Couple Promo';

  @override
  String get pkgFormTypeLabel => 'Tipe Paket';

  @override
  String get pkgFormTypePeriod => 'Bulanan';

  @override
  String get pkgFormTypeWeek => 'Mingguan';

  @override
  String get pkgFormTypeSession => 'Paket Sesi';

  @override
  String get pkgFormTypePerVisit => 'Per Kunjungan';

  @override
  String get pkgFormDescLabel => 'Deskripsi';

  @override
  String get pkgFormDescHint => 'Jelaskan benefit atau aturan singkat paket...';

  @override
  String get pkgFormPriceDurationSection => 'Harga & durasi';

  @override
  String get pkgFormPriceLabel => 'Harga (Rp)';

  @override
  String get pkgFormDurationLabel => 'Durasi';

  @override
  String get pkgFormValidityMonthsLabel => 'Masa Berlaku (Bulan)';

  @override
  String get pkgFormTotalSessionsLabel => 'Total Kunjungan Gym';

  @override
  String get pkgFormSessionDurationLabel => 'Durasi per Sesi (mnt)';

  @override
  String get pkgFormValidityWeekHelper =>
      'Paket mingguan dibatasi 1 hingga 3 minggu.';

  @override
  String get pkgFormValidityMonthHelper =>
      'Akses gym tanpa batas selama masa berlaku aktif.';

  @override
  String get pkgFormPerVisitHelper =>
      'Paket harian berlaku 1x kunjungan di Turnstile Gate.';

  @override
  String get pkgFormOverstayToleranceLabel => 'Toleransi Overstay (mnt)';

  @override
  String get pkgFormOverstayFeeLabel => 'Denda Overstay (Rp)';

  @override
  String get pkgFormOverstayIntervalLabel => 'Interval Denda (mnt)';

  @override
  String get pkgFormApplyRegFee => 'Kenakan Biaya Registrasi?';

  @override
  String get pkgFormRegFeeModeLabel => 'Biaya Registrasi Dikenakan Ke';

  @override
  String get pkgFormRegFeePerPerson => 'Semua Orang Baru (Per Orang)';

  @override
  String get pkgFormRegFeePerPackage => '1 Orang Saja (1x Per Paket)';

  @override
  String get pkgFormRegFeePerPersonDesc =>
      'Biaya registrasi dikalikan jumlah orang baru di paket. Member perpanjang tetap Rp 0.';

  @override
  String get pkgFormRegFeePerPackageDesc =>
      'Biaya registrasi hanya ditagih 1x per pembelian paket, cocok untuk paket Couple/Duo.';

  @override
  String get pkgFormApplicableToLabel => 'Berlaku Untuk (Target Peserta)';

  @override
  String get pkgFormApplicableAll => 'Semua Member (Baru & Perpanjang)';

  @override
  String get pkgFormApplicableNew => 'Khusus Member Baru (Register Only)';

  @override
  String get pkgFormApplicableExisting => 'Khusus Perpanjang (Existing Only)';

  @override
  String get pkgFormPromoSection => 'Promo & Bundling (Opsional)';

  @override
  String get pkgFormOriginalPriceLabel => 'Harga Coret (Rp)';

  @override
  String get pkgFormBonusPtLabel => 'Bonus Sesi PT';

  @override
  String get pkgFormBonusDaysLabel => 'Bonus Hari Aktif';

  @override
  String get pkgFormMemberCapacityLabel => 'Kapasitas Member per Paket';

  @override
  String get pkgFormMemberCapacityHelper =>
      'Default 1 (perorangan). Isi >1 untuk paket Couple/Bestie/Grup.';

  @override
  String get pkgFormPartnerCriteriaLabel => 'Kriteria Partner Tambahan';

  @override
  String get pkgFormPartnerAny => 'Bebas: Member Lama atau Baru';

  @override
  String get pkgFormPartnerNew => 'Wajib Orang Baru';

  @override
  String get pkgFormPartnerExisting => 'Wajib Sesama Member Lama';

  @override
  String get pkgFormAllowExtraMembers => 'Izinkan Tambah Anggota Ekstra';

  @override
  String get pkgFormExtraMemberPriceLabel => 'Harga per Anggota Ekstra (Rp)';

  @override
  String get pkgFormCampaignQuotaLabel => 'Kuota Pembeli Promo';

  @override
  String get pkgFormCampaignQuotaHint => 'Kosongkan jika tanpa batas kuota';

  @override
  String get pkgFormAddonsSection => 'Layanan Add-On & Rental';

  @override
  String get pkgFormAddonFree => 'Gratis';

  @override
  String get pkgFormAddonDiscounted => 'Harga Khusus';

  @override
  String get pkgFormAddonDiscountPriceHint => 'Harga diskon (Rp)';

  @override
  String get pkgFormStatusSection => 'Status paket';

  @override
  String get pkgFormStatusActiveDesc =>
      'Paket ditampilkan di katalog penjualan & pendaftaran.';

  @override
  String get pkgFormStatusInactiveDesc =>
      'Paket disembunyikan dari katalog penjualan.';

  @override
  String get pkgFormEditNotice =>
      'Perubahan hanya berlaku untuk pendaftaran atau perpanjangan berikutnya.';

  @override
  String get pkgFormRequiredNameError => 'Nama paket wajib diisi';

  @override
  String get pkgFormWeeklyRangeError =>
      'Paket mingguan harus antara 1 dan 3 minggu';

  @override
  String get pkgFormSaveBtn => 'Simpan paket';

  @override
  String get pkgFormSaveChangesBtn => 'Simpan perubahan';

  @override
  String get memberFilterAll => 'Semua Member';

  @override
  String get memberFilterActive => 'Aktif';

  @override
  String get memberFilterExpiring => 'Segera Habis';

  @override
  String get memberFilterSuspended => 'Ditangguhkan';

  @override
  String get memberFilterExpired => 'Kedaluwarsa';

  @override
  String get memberFilterArchived => 'Diarsipkan';

  @override
  String get memberAddTitle => 'Tambah Member';

  @override
  String get memberEditTitle => 'Edit Member';

  @override
  String get memberInfoSection => 'Informasi member';

  @override
  String get memberFullNameLabel => 'Nama Lengkap *';

  @override
  String get memberFullNameHint => 'John Doe';

  @override
  String get memberNameRequired => 'Nama wajib diisi';

  @override
  String get memberIdLabel => 'ID Member';

  @override
  String get memberIdHint => 'cth. MEM-001';

  @override
  String get memberIdRequired => 'ID Member wajib diisi';

  @override
  String get memberRfidLabel => 'RFID Card UID (Opsional / Akses Gate)';

  @override
  String get memberRfidHint => 'Tap kartu RFID atau masukkan UID';

  @override
  String get memberSharedContactLabel =>
      'Gunakan Kontak Member Lain (Shared Phone & Email)';

  @override
  String get memberRefMemberLabel => 'Pilih Member Referensi *';

  @override
  String get memberRefMemberHint => 'Cari nama atau no. HP member...';

  @override
  String get memberRefMemberRequired => 'Pilih member referensi';

  @override
  String get memberNoPhone => 'Tanpa No. HP';

  @override
  String get memberEmailLabel => 'Email';

  @override
  String get memberEmailRequired => 'Email wajib diisi';

  @override
  String get memberPhoneLabel => 'No. HP / WhatsApp';

  @override
  String get memberPhoneRequired => 'No. HP wajib diisi';

  @override
  String get memberAddressLabel => 'Alamat *';

  @override
  String get memberAddressHint => 'Alamat lengkap member...';

  @override
  String get memberAddressRequired => 'Alamat wajib diisi';

  @override
  String get memberPhotoLabel => 'Foto Profil Member';

  @override
  String get memberChoosePhoto => 'Pilih Foto';

  @override
  String get memberChooseNewPhoto => 'Pilih Foto Baru';

  @override
  String get memberPhotoFormatHint => 'Format JPG/PNG, Maks. 5MB';

  @override
  String memberPickImageError(String error) {
    return 'Gagal mengambil gambar: $error';
  }

  @override
  String get memberSelectPackageSection => 'Pilih Paket Membership *';

  @override
  String get memberNoPackages => 'Belum ada paket di gym ini';

  @override
  String get memberSelectPackageError =>
      'Pilih paket membership terlebih dahulu';

  @override
  String get memberSelectPtSection => 'Pilih Personal Trainer (Sesi PT) *';

  @override
  String memberPtPackageSummary(int count) {
    return 'Paket ini mencakup $count Sesi Personal Trainer';
  }

  @override
  String memberPtBonusSummary(int count) {
    return 'Paket ini memberikan Bonus $count Sesi PT';
  }

  @override
  String get memberPtAssignedLabel => 'Personal Trainer yang Ditugaskan *';

  @override
  String get memberPtHint => 'Pilih Trainer...';

  @override
  String get memberPtRequiredError =>
      'Pilih Personal Trainer untuk paket sesi PT ini';

  @override
  String memberPartnerHeading(int number) {
    return 'Partner $number';
  }

  @override
  String memberPartnerBanner(int slot, String packageName) {
    return 'Anggota ke-$slot dari paket $packageName';
  }

  @override
  String get memberPartnerIdLabel => 'ID Member';

  @override
  String get memberPartnerNameLabel => 'Nama Lengkap *';

  @override
  String get memberPartnerNameHint => 'Nama lengkap partner';

  @override
  String memberPartnerNameRequired(int number) {
    return 'Nama lengkap Partner $number wajib diisi';
  }

  @override
  String get memberPartnerPhoneLabel => 'No. HP / WhatsApp';

  @override
  String get memberPartnerEmailLabel => 'Email';

  @override
  String get memberPartnerAddressLabel => 'Alamat';

  @override
  String get memberPartnerAddressHint => 'Alamat lengkap partner...';

  @override
  String get memberPartnerPhotoLabel => 'Foto Profil';

  @override
  String get memberChoosePartnerPhoto => 'Pilih Foto';

  @override
  String memberCapacityPeople(int count) {
    return '$count Orang';
  }

  @override
  String memberPtSessionsCount(int count) {
    return '$count Sesi PT';
  }

  @override
  String memberPtBonusCount(int count) {
    return '+$count Bonus PT';
  }

  @override
  String memberGymSessionsCount(int count) {
    return '$count Kunjungan Gym';
  }

  @override
  String memberMonthsCount(int count) {
    return '$count bulan';
  }

  @override
  String get memberSaveBtn => 'Simpan Member';

  @override
  String get memberSaveChangesBtn => 'Simpan Perubahan';

  @override
  String get memberAddedSuccess => 'Member berhasil ditambahkan';

  @override
  String get memberUpdatedSuccess => 'Data member berhasil diperbarui';

  @override
  String memberLoadError(String error) {
    return 'Gagal memuat data: $error';
  }

  @override
  String memberGenerateIdError(String error) {
    return 'Gagal generate ID: $error';
  }

  @override
  String get memberChangePasswordSection => 'Ubah Kata Sandi';

  @override
  String get memberNewPasswordLabel => 'Kata Sandi Baru *';

  @override
  String get memberNewPasswordHint => 'Minimal 6 karakter';

  @override
  String get memberPasswordRequired => 'Kata sandi baru wajib diisi';

  @override
  String get memberPasswordMinLength => 'Kata sandi minimal 6 karakter';

  @override
  String get memberExtendSection => 'Perpanjang Membership';

  @override
  String get memberSelectPackageOption => 'Pilih Paket';

  @override
  String get memberPaymentMethodLabel => 'Metode Pembayaran *';

  @override
  String get memberSelectPackageToExtend => 'Pilih paket untuk perpanjangan';

  @override
  String get memberStatusCardTitle => 'Status Keanggotaan';

  @override
  String get memberPackageLabel => 'Paket';

  @override
  String get memberValidUntilLabel => 'Berlaku Sampai';

  @override
  String get memberRemainingGymSessions => 'Sisa Kunjungan Gym';

  @override
  String get memberPtSessionsLabel => 'Sesi PT';

  @override
  String memberPtPkgLeft(int count) {
    return '$count sisa paket';
  }

  @override
  String get memberIncludedAddonsLabel => 'Layanan Add-On Termasuk';

  @override
  String get memberNoWaiverChip => 'Belum Waiver';

  @override
  String get memberParqAlertChip => 'Alert PAR-Q';

  @override
  String get memberWaiverChip => 'Waiver';

  @override
  String get memberWaiverTitle => 'Liability Waiver';

  @override
  String get memberWaiverStatusLabel => 'Status Waiver';

  @override
  String get memberWaiverSigned => 'Sudah Ditandatangani';

  @override
  String get memberWaiverUnsigned => 'Belum Ditandatangani';

  @override
  String get memberParqLabel => 'Kondisi Medis (PAR-Q)';

  @override
  String get memberParqAlert => 'Ada Riwayat Medis (Alert)';

  @override
  String get memberParqNormal => 'Tidak Ada Riwayat Khusus';

  @override
  String get memberContactLabel => 'Kontak';

  @override
  String get memberExtendTooltip => 'Perpanjang Membership';

  @override
  String get memberEditTooltip => 'Edit Member';

  @override
  String get memberWaiverTooltip => 'Lihat Surat Pernyataan / Waiver';

  @override
  String get memberRestoreTooltip => 'Pulihkan / Hapus';

  @override
  String get memberArchiveTooltip => 'Arsipkan Member';

  @override
  String get memberArchiveTitle => 'Arsipkan Member?';

  @override
  String memberArchiveDesc(String name) {
    return 'Member $name akan dipindahkan ke arsip. Member tidak dapat check-in selama diarsipkan.';
  }

  @override
  String get memberArchiveAction => 'Arsipkan';

  @override
  String get memberArchiveSuccess => 'Member berhasil diarsipkan';

  @override
  String get membersSubtitle => 'Kelola keanggotaan aktif dan profil member.';

  @override
  String get membersImportShort => 'Import';

  @override
  String get membersAddBtn => 'Tambah Member';

  @override
  String get membersSearchHint => 'Cari nama atau email...';

  @override
  String get membersFilterAllShort => 'Semua';

  @override
  String get membersFilterExpiredShort => 'Berakhir';

  @override
  String get membersFilterExpiringShort => 'Segera Berakhir';

  @override
  String membersCountLabel(int count) {
    return '$count member';
  }

  @override
  String get membersSortNewest => 'Terbaru';

  @override
  String get membersSortOldest => 'Terlama';

  @override
  String get membersSortNameAsc => 'Nama A–Z';

  @override
  String get membersSortNameDesc => 'Nama Z–A';

  @override
  String get membersSortExpiring => 'Segera Berakhir';

  @override
  String get membersNoPackage => 'Tanpa paket';

  @override
  String membersValidUntil(String date) {
    return 'Berlaku hingga $date';
  }

  @override
  String get membersNoExpiry => 'Belum ada masa aktif';

  @override
  String membersSessionsLeft(int remaining, int total) {
    return 'Sisa $remaining dari $total kunjungan';
  }

  @override
  String get membersSessionsUsedLabel => 'Sesi terpakai';

  @override
  String get membersExtendShort => 'Perpanjang';

  @override
  String get membersLogVisit => 'Catat Kunjungan';

  @override
  String membersLogVisitSuccess(String name, int remaining, int total) {
    return 'Kunjungan dicatat untuk $name. Sisa sesi: $remaining/$total';
  }

  @override
  String get membersRestoreBtn => 'Pulihkan';

  @override
  String get membersPermanentDeleteBtn => 'Hapus Permanen';

  @override
  String get membersPermanentDeleteTitle => 'Hapus Permanen?';

  @override
  String membersPermanentDeleteDesc(String name) {
    return 'Member $name dan seluruh riwayatnya akan dihapus permanen.';
  }

  @override
  String get membersVisitHistory => 'Riwayat Kunjungan';

  @override
  String get membersSendWhatsapp => 'Kirim WhatsApp';

  @override
  String get membersActivate => 'Aktifkan';

  @override
  String get membersSuspend => 'Tangguhkan';

  @override
  String get membersEmptyTitle => 'Belum ada member';

  @override
  String get membersEmptyDesc =>
      'Tidak ada member yang cocok dengan pencarian atau filter. Coba ubah filter atau tambah member baru.';

  @override
  String get membersStatusActive => 'Aktif';

  @override
  String get membersStatusExpired => 'Berakhir';

  @override
  String get membersStatusSuspended => 'Ditangguhkan';

  @override
  String get membersStatusArchived => 'Diarsipkan';

  @override
  String get pkgAutocompleteHint => 'Ketik nama atau harga paket...';

  @override
  String get pkgAutocompleteEmpty => 'Paket tidak ditemukan';

  @override
  String get pkgAutocompleteChange => 'Ganti';

  @override
  String get memberSetPasswordLabel => 'Set Password (Opsional)';

  @override
  String get memberSetPasswordHint => 'Kosongkan untuk atur via email';

  @override
  String get memberNoPackageOption => 'Tanpa Paket (Layanan Add-On Saja)';

  @override
  String get memberPromoCodeLabel => 'Kode Promo';

  @override
  String get memberApplyPromoBtn => 'Terapkan';

  @override
  String get memberPromoInvalid => 'Kode promo tidak valid';

  @override
  String get memberPromoDiscountLabel => 'Potongan Promo';

  @override
  String get memberPaymentCash => 'Tunai (Cash)';

  @override
  String get memberPaymentTransfer => 'Transfer Bank';

  @override
  String get memberPaymentCard => 'Kartu Debit / Kredit';

  @override
  String get memberSalesRepLabel =>
      'Konsultan Sales / Closing Staff (Opsional)';

  @override
  String get memberNoSalesRep => 'Tanpa Sales (Walk-in / Direct Organik)';

  @override
  String get memberAddonsSection => 'Pilihan Layanan Add-On & Rental';

  @override
  String get memberAddonFreeIncluded => 'Gratis (Termasuk Paket)';

  @override
  String memberAddonDiscountPrice(String price) {
    return 'Diskon: Rp $price';
  }

  @override
  String get memberAddonRentalNotesHint =>
      'Catatan rental (misal: Ukuran Sepatu 42)';

  @override
  String get memberAddonServiceNotesHint => 'Catatan layanan...';

  @override
  String get memberBillSummaryTitle => 'RINCIAN PEMBAYARAN KASIR';

  @override
  String get memberRegistrationFeeLabel => 'Biaya Registrasi';

  @override
  String memberRegistrationFeePerPerson(int count) {
    return '$count orang';
  }

  @override
  String get memberRegistrationFeePerPkg => '1x per paket';

  @override
  String get memberTotalReceivedLabel => 'Total Diterima';

  @override
  String memberExtendModeSwitch(int days) {
    return 'Tambah Masa Aktif (+$days Hari)';
  }

  @override
  String memberExtendModeDesc(String price) {
    return 'Perpanjang masa berlaku sisa kunjungan seharga Rp $price';
  }

  @override
  String get memberRenewSuccess => 'Membership berhasil diperpanjang';

  @override
  String get memberImportPriceOverride => 'Override Harga Manual';

  @override
  String get memberImportManualPrice => 'Harga Manual (Rp)';

  @override
  String get memberImportSkipVerify => 'Lewati Verifikasi Email';

  @override
  String get memberImportRecordTx => 'Catat ke Transaksi Keuangan';

  @override
  String get memberImportTxDate => 'Tanggal Transaksi';

  @override
  String get memberImportPickDate => 'Pilih Tanggal';

  @override
  String get memberImportSuccess => 'Member lama berhasil diimport';

  @override
  String get memberStartDateLabel => 'Tanggal Mulai Membership';

  @override
  String get memberStartDateToday => 'Hari Ini';

  @override
  String get memberValidityPeriod => 'Masa Berlaku';

  @override
  String get memberStatusScheduled => 'Terjadwal';

  @override
  String get memberActiveTodayChip => 'Aktif Hari Ini';

  @override
  String memberScheduledStartHint(String date, int days) {
    return 'Membership baru mulai aktif & bisa check-in pada $date ($days hari lagi).';
  }

  @override
  String get memberActiveTodayHint =>
      'Membership langsung aktif dan bisa check-in mulai hari ini.';

  @override
  String get memberStartDatePastError =>
      'Tanggal mulai membership tidak boleh kurang dari hari ini.';

  @override
  String get sessionReplacedNotice =>
      'Sesi Anda berakhir karena akun ini baru saja login di perangkat lain.';
}
