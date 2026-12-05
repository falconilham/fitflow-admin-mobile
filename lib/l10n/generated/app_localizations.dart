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
/// import 'generated/app_localizations.dart';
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
    Locale('id')
  ];

  /// No description provided for @appBrandName.
  ///
  /// In id, this message translates to:
  /// **'fitflow.'**
  String get appBrandName;

  /// No description provided for @roleAdminOwner.
  ///
  /// In id, this message translates to:
  /// **'ADMIN / OWNER'**
  String get roleAdminOwner;

  /// No description provided for @roleAdmin.
  ///
  /// In id, this message translates to:
  /// **'ADMIN'**
  String get roleAdmin;

  /// No description provided for @navSummary.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan'**
  String get navSummary;

  /// No description provided for @navMembers.
  ///
  /// In id, this message translates to:
  /// **'Member'**
  String get navMembers;

  /// No description provided for @navCheckIn.
  ///
  /// In id, this message translates to:
  /// **'Check-in'**
  String get navCheckIn;

  /// No description provided for @navReports.
  ///
  /// In id, this message translates to:
  /// **'Laporan'**
  String get navReports;

  /// No description provided for @navMenu.
  ///
  /// In id, this message translates to:
  /// **'Menu'**
  String get navMenu;

  /// No description provided for @navProfile.
  ///
  /// In id, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @greetingMorning.
  ///
  /// In id, this message translates to:
  /// **'Selamat pagi, {name}'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In id, this message translates to:
  /// **'Selamat siang, {name}'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In id, this message translates to:
  /// **'Selamat sore, {name}'**
  String greetingEvening(String name);

  /// No description provided for @greetingNight.
  ///
  /// In id, this message translates to:
  /// **'Selamat malam, {name}'**
  String greetingNight(String name);

  /// No description provided for @summaryTitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan gym'**
  String get summaryTitle;

  /// No description provided for @todayChip.
  ///
  /// In id, this message translates to:
  /// **'Hari ini'**
  String get todayChip;

  /// No description provided for @checkInTodayLabel.
  ///
  /// In id, this message translates to:
  /// **'Check-in hari ini'**
  String get checkInTodayLabel;

  /// No description provided for @qrManualBreakdown.
  ///
  /// In id, this message translates to:
  /// **'{qr} QR · {manual} manual'**
  String qrManualBreakdown(int qr, int manual);

  /// No description provided for @insideGymLabel.
  ///
  /// In id, this message translates to:
  /// **'Di dalam gym'**
  String get insideGymLabel;

  /// No description provided for @membersTrainingLabel.
  ///
  /// In id, this message translates to:
  /// **'Member sedang berlatih'**
  String get membersTrainingLabel;

  /// No description provided for @quickAccessTitle.
  ///
  /// In id, this message translates to:
  /// **'Akses cepat'**
  String get quickAccessTitle;

  /// No description provided for @allMenuAction.
  ///
  /// In id, this message translates to:
  /// **'Semua menu'**
  String get allMenuAction;

  /// No description provided for @quickCheckIn.
  ///
  /// In id, this message translates to:
  /// **'Check-in'**
  String get quickCheckIn;

  /// No description provided for @quickMember.
  ///
  /// In id, this message translates to:
  /// **'Member'**
  String get quickMember;

  /// No description provided for @quickMemberships.
  ///
  /// In id, this message translates to:
  /// **'Paket Gym'**
  String get quickMemberships;

  /// No description provided for @quickPtPackages.
  ///
  /// In id, this message translates to:
  /// **'Paket PT'**
  String get quickPtPackages;

  /// No description provided for @quickPos.
  ///
  /// In id, this message translates to:
  /// **'POS'**
  String get quickPos;

  /// No description provided for @quickClasses.
  ///
  /// In id, this message translates to:
  /// **'Kelas & jadwal'**
  String get quickClasses;

  /// No description provided for @todayAttendanceTitle.
  ///
  /// In id, this message translates to:
  /// **'Kehadiran hari ini'**
  String get todayAttendanceTitle;

  /// No description provided for @checkInCountLabel.
  ///
  /// In id, this message translates to:
  /// **'{count} check-in'**
  String checkInCountLabel(int count);

  /// No description provided for @liveBadge.
  ///
  /// In id, this message translates to:
  /// **'Langsung'**
  String get liveBadge;

  /// No description provided for @recentCheckInsTitle.
  ///
  /// In id, this message translates to:
  /// **'Check-in terbaru'**
  String get recentCheckInsTitle;

  /// No description provided for @seeAllAction.
  ///
  /// In id, this message translates to:
  /// **'Lihat semua'**
  String get seeAllAction;

  /// No description provided for @noCheckInsToday.
  ///
  /// In id, this message translates to:
  /// **'Belum ada check-in hari ini'**
  String get noCheckInsToday;

  /// No description provided for @selectBranchTitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih Gym Cabang'**
  String get selectBranchTitle;

  /// No description provided for @allMenuTitle.
  ///
  /// In id, this message translates to:
  /// **'Semua menu'**
  String get allMenuTitle;

  /// No description provided for @allMenuSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola operasional dan bisnis dalam satu tempat.'**
  String get allMenuSubtitle;

  /// No description provided for @searchMenuHint.
  ///
  /// In id, this message translates to:
  /// **'Cari menu...'**
  String get searchMenuHint;

  /// No description provided for @menuSectionOperational.
  ///
  /// In id, this message translates to:
  /// **'Resepsionis'**
  String get menuSectionOperational;

  /// No description provided for @menuSectionSalesPackages.
  ///
  /// In id, this message translates to:
  /// **'Penjualan & Paket'**
  String get menuSectionSalesPackages;

  /// No description provided for @menuSectionBusiness.
  ///
  /// In id, this message translates to:
  /// **'BISNIS'**
  String get menuSectionBusiness;

  /// No description provided for @menuSectionMain.
  ///
  /// In id, this message translates to:
  /// **'MENU UTAMA'**
  String get menuSectionMain;

  /// No description provided for @menuSectionFinance.
  ///
  /// In id, this message translates to:
  /// **'Keuangan & Laporan'**
  String get menuSectionFinance;

  /// No description provided for @menuSectionStaffTeam.
  ///
  /// In id, this message translates to:
  /// **'Tim & Staf'**
  String get menuSectionStaffTeam;

  /// No description provided for @menuSectionMarketing.
  ///
  /// In id, this message translates to:
  /// **'Marketing & Komunitas'**
  String get menuSectionMarketing;

  /// No description provided for @menuSectionSystemAssets.
  ///
  /// In id, this message translates to:
  /// **'Fasilitas & Sistem'**
  String get menuSectionSystemAssets;

  /// No description provided for @menuSectionAccount.
  ///
  /// In id, this message translates to:
  /// **'AKUN'**
  String get menuSectionAccount;

  /// No description provided for @menuDashboard.
  ///
  /// In id, this message translates to:
  /// **'Dashboard'**
  String get menuDashboard;

  /// No description provided for @menuNotifications.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get menuNotifications;

  /// No description provided for @menuMember.
  ///
  /// In id, this message translates to:
  /// **'Anggota'**
  String get menuMember;

  /// No description provided for @menuCheckIn.
  ///
  /// In id, this message translates to:
  /// **'Check In'**
  String get menuCheckIn;

  /// No description provided for @menuSessions.
  ///
  /// In id, this message translates to:
  /// **'Sesi PT'**
  String get menuSessions;

  /// No description provided for @menuClasses.
  ///
  /// In id, this message translates to:
  /// **'Kelas Grup'**
  String get menuClasses;

  /// No description provided for @menuLeaderboard.
  ///
  /// In id, this message translates to:
  /// **'Papan Peringkat'**
  String get menuLeaderboard;

  /// No description provided for @menuTrainer.
  ///
  /// In id, this message translates to:
  /// **'Pelatih'**
  String get menuTrainer;

  /// No description provided for @menuPtPackages.
  ///
  /// In id, this message translates to:
  /// **'Paket PT'**
  String get menuPtPackages;

  /// No description provided for @menuPtMemberships.
  ///
  /// In id, this message translates to:
  /// **'Membership PT'**
  String get menuPtMemberships;

  /// No description provided for @menuLeads.
  ///
  /// In id, this message translates to:
  /// **'Prospek / Leads CRM'**
  String get menuLeads;

  /// No description provided for @menuMembershipPackages.
  ///
  /// In id, this message translates to:
  /// **'Paket Membership'**
  String get menuMembershipPackages;

  /// No description provided for @menuAddonServices.
  ///
  /// In id, this message translates to:
  /// **'Add-On & Rental'**
  String get menuAddonServices;

  /// No description provided for @menuPromotions.
  ///
  /// In id, this message translates to:
  /// **'Promo & Voucher'**
  String get menuPromotions;

  /// No description provided for @menuPos.
  ///
  /// In id, this message translates to:
  /// **'Kasir (POS)'**
  String get menuPos;

  /// No description provided for @menuProduct.
  ///
  /// In id, this message translates to:
  /// **'Produk'**
  String get menuProduct;

  /// No description provided for @menuTransactions.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Transaksi'**
  String get menuTransactions;

  /// No description provided for @menuCashShifts.
  ///
  /// In id, this message translates to:
  /// **'Shift & Laci Kas'**
  String get menuCashShifts;

  /// No description provided for @menuRevenue.
  ///
  /// In id, this message translates to:
  /// **'Analitik Pendapatan'**
  String get menuRevenue;

  /// No description provided for @menuExpenses.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran'**
  String get menuExpenses;

  /// No description provided for @menuPayroll.
  ///
  /// In id, this message translates to:
  /// **'Penggajian (Payroll)'**
  String get menuPayroll;

  /// No description provided for @menuPayslips.
  ///
  /// In id, this message translates to:
  /// **'Slip Gaji'**
  String get menuPayslips;

  /// No description provided for @menuPaymentGateway.
  ///
  /// In id, this message translates to:
  /// **'Payment Gateway'**
  String get menuPaymentGateway;

  /// No description provided for @menuManagers.
  ///
  /// In id, this message translates to:
  /// **'Admin'**
  String get menuManagers;

  /// No description provided for @menuStaffAttendance.
  ///
  /// In id, this message translates to:
  /// **'Kehadiran Staf'**
  String get menuStaffAttendance;

  /// No description provided for @menuStaffSchedules.
  ///
  /// In id, this message translates to:
  /// **'Jadwal Staf'**
  String get menuStaffSchedules;

  /// No description provided for @menuAttendanceStats.
  ///
  /// In id, this message translates to:
  /// **'Statistik Staf'**
  String get menuAttendanceStats;

  /// No description provided for @menuEquipment.
  ///
  /// In id, this message translates to:
  /// **'Peralatan Gym'**
  String get menuEquipment;

  /// No description provided for @menuReports.
  ///
  /// In id, this message translates to:
  /// **'Laporan'**
  String get menuReports;

  /// No description provided for @menuActivity.
  ///
  /// In id, this message translates to:
  /// **'Log Aktivitas'**
  String get menuActivity;

  /// No description provided for @menuAnnouncements.
  ///
  /// In id, this message translates to:
  /// **'Pengumuman'**
  String get menuAnnouncements;

  /// No description provided for @menuSettings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get menuSettings;

  /// No description provided for @menuProfile.
  ///
  /// In id, this message translates to:
  /// **'Profil Admin'**
  String get menuProfile;

  /// No description provided for @menuHelpCenter.
  ///
  /// In id, this message translates to:
  /// **'Panduan Pengguna'**
  String get menuHelpCenter;

  /// No description provided for @menuCheckUpdate.
  ///
  /// In id, this message translates to:
  /// **'Cek update'**
  String get menuCheckUpdate;

  /// No description provided for @menuSearchEmpty.
  ///
  /// In id, this message translates to:
  /// **'Menu tidak ditemukan'**
  String get menuSearchEmpty;

  /// No description provided for @activeBranchDefault.
  ///
  /// In id, this message translates to:
  /// **'FitFlow Gym'**
  String get activeBranchDefault;

  /// No description provided for @branchManagementHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk ganti cabang'**
  String get branchManagementHint;

  /// No description provided for @checkInTitle.
  ///
  /// In id, this message translates to:
  /// **'Check-in'**
  String get checkInTitle;

  /// No description provided for @checkInSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Sambut member, catat kehadiran.'**
  String get checkInSubtitle;

  /// No description provided for @scanQrTab.
  ///
  /// In id, this message translates to:
  /// **'Scan QR'**
  String get scanQrTab;

  /// No description provided for @manualCheckInTab.
  ///
  /// In id, this message translates to:
  /// **'Check-in manual'**
  String get manualCheckInTab;

  /// No description provided for @searchMemberPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Cari nama atau ID member...'**
  String get searchMemberPlaceholder;

  /// No description provided for @membersFoundCount.
  ///
  /// In id, this message translates to:
  /// **'{count} member ditemukan'**
  String membersFoundCount(int count);

  /// No description provided for @membershipActiveBadge.
  ///
  /// In id, this message translates to:
  /// **'Membership aktif'**
  String get membershipActiveBadge;

  /// No description provided for @membershipExpiredBadge.
  ///
  /// In id, this message translates to:
  /// **'Kedaluwarsa'**
  String get membershipExpiredBadge;

  /// No description provided for @membershipSuspendedBadge.
  ///
  /// In id, this message translates to:
  /// **'Ditangguhkan'**
  String get membershipSuspendedBadge;

  /// No description provided for @membershipInactiveBadge.
  ///
  /// In id, this message translates to:
  /// **'Tidak aktif'**
  String get membershipInactiveBadge;

  /// No description provided for @checkedInBadge.
  ///
  /// In id, this message translates to:
  /// **'Sudah check-in'**
  String get checkedInBadge;

  /// No description provided for @notCheckedInLabel.
  ///
  /// In id, this message translates to:
  /// **'Belum check-in'**
  String get notCheckedInLabel;

  /// No description provided for @validUntilLabel.
  ///
  /// In id, this message translates to:
  /// **'Hingga {date}'**
  String validUntilLabel(String date);

  /// No description provided for @gymSessionsLabel.
  ///
  /// In id, this message translates to:
  /// **'GYM SESSIONS: {remaining}/{total}'**
  String gymSessionsLabel(int remaining, int total);

  /// No description provided for @confirmCheckInBtn.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi check-in'**
  String get confirmCheckInBtn;

  /// No description provided for @confirmCheckOutBtn.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi check-out'**
  String get confirmCheckOutBtn;

  /// No description provided for @searchMemberPrompt.
  ///
  /// In id, this message translates to:
  /// **'Cari nama, email, HP, atau ID member untuk check-in manual.'**
  String get searchMemberPrompt;

  /// No description provided for @noMembersFound.
  ///
  /// In id, this message translates to:
  /// **'Member tidak ditemukan'**
  String get noMembersFound;

  /// No description provided for @checkInSuccessTitle.
  ///
  /// In id, this message translates to:
  /// **'Check-in Berhasil!'**
  String get checkInSuccessTitle;

  /// No description provided for @checkOutSuccessTitle.
  ///
  /// In id, this message translates to:
  /// **'Check-out Berhasil!'**
  String get checkOutSuccessTitle;

  /// No description provided for @checkInDeniedTitle.
  ///
  /// In id, this message translates to:
  /// **'Akses Ditolak'**
  String get checkInDeniedTitle;

  /// No description provided for @ptPackagesTitle.
  ///
  /// In id, this message translates to:
  /// **'Paket PT'**
  String get ptPackagesTitle;

  /// No description provided for @ptPackagesEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada paket PT'**
  String get ptPackagesEmpty;

  /// No description provided for @ptMembershipsTitle.
  ///
  /// In id, this message translates to:
  /// **'Membership PT'**
  String get ptMembershipsTitle;

  /// No description provided for @ptMembershipsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada membership PT aktif'**
  String get ptMembershipsEmpty;

  /// No description provided for @helpCenterTitle.
  ///
  /// In id, this message translates to:
  /// **'Panduan Pengguna'**
  String get helpCenterTitle;

  /// No description provided for @helpCenterSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Panduan cepat operasional & dukungan FitFlow'**
  String get helpCenterSubtitle;

  /// No description provided for @logoutAction.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get logoutAction;

  /// No description provided for @profileMenuLabel.
  ///
  /// In id, this message translates to:
  /// **'Profil Admin'**
  String get profileMenuLabel;

  /// No description provided for @retryAction.
  ///
  /// In id, this message translates to:
  /// **'Coba Lagi'**
  String get retryAction;

  /// No description provided for @featureGuideShow.
  ///
  /// In id, this message translates to:
  /// **'Lihat Panduan'**
  String get featureGuideShow;

  /// No description provided for @featureGuideHide.
  ///
  /// In id, this message translates to:
  /// **'Tutup Panduan'**
  String get featureGuideHide;

  /// No description provided for @membershipGuideTitle.
  ///
  /// In id, this message translates to:
  /// **'Penjelasan Fitur Paket Membership'**
  String get membershipGuideTitle;

  /// No description provided for @membershipGuideSummary.
  ///
  /// In id, this message translates to:
  /// **'Kelola paket akses masuk gym untuk pendaftaran kasir, perpanjangan & halaman join.'**
  String get membershipGuideSummary;

  /// No description provided for @membershipGuidePeriod.
  ///
  /// In id, this message translates to:
  /// **'PERIOD (Durasi Waktu): Akses masuk gym tanpa batas selama masa berlaku aktif (DAYS LEFT).'**
  String get membershipGuidePeriod;

  /// No description provided for @membershipGuideSession.
  ///
  /// In id, this message translates to:
  /// **'GYM SESSIONS (Kunjungan): Kuota tiket datang mandiri (mis. 10x Datang), terpotong saat scan Turnstile Gate — bukan sesi PT.'**
  String get membershipGuideSession;

  /// No description provided for @membershipGuideExtras.
  ///
  /// In id, this message translates to:
  /// **'Mendukung harga promo, deskripsi paket, serta filter durasi & kunjungan gym.'**
  String get membershipGuideExtras;

  /// No description provided for @ptGuideTitle.
  ///
  /// In id, this message translates to:
  /// **'Penjelasan Fitur Paket PT'**
  String get ptGuideTitle;

  /// No description provided for @ptGuideSummary.
  ///
  /// In id, this message translates to:
  /// **'Katalog paket sesi latihan tatap muka bersama Personal Trainer, terpisah dari tiket masuk gym.'**
  String get ptGuideSummary;

  /// No description provided for @ptGuideSoloGroup.
  ///
  /// In id, this message translates to:
  /// **'PT SESSIONS: Kuota bimbingan bersama Personal Trainer dengan batas masa berlaku & harga paket.'**
  String get ptGuideSoloGroup;

  /// No description provided for @ptGuideDeduction.
  ///
  /// In id, this message translates to:
  /// **'Kuota hanya berkurang saat sesi latihan dijadwalkan & diselesaikan — tidak pernah berkurang di Turnstile Gate.'**
  String get ptGuideDeduction;

  /// No description provided for @ptGuideCommission.
  ///
  /// In id, this message translates to:
  /// **'Terhubung langsung ke pembelian PT Member serta perhitungan laporan komisi & Payroll Trainer.'**
  String get ptGuideCommission;

  /// No description provided for @onboardingSetupTitle.
  ///
  /// In id, this message translates to:
  /// **'Panduan Setup Awal'**
  String get onboardingSetupTitle;

  /// No description provided for @onboardingNextStep.
  ///
  /// In id, this message translates to:
  /// **'LANGKAH BERIKUTNYA'**
  String get onboardingNextStep;

  /// No description provided for @onboardingProfileTitle.
  ///
  /// In id, this message translates to:
  /// **'Lengkapi Profil & Logo Gym'**
  String get onboardingProfileTitle;

  /// No description provided for @onboardingProfileDesc.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan alamat dan identitas gym Anda.'**
  String get onboardingProfileDesc;

  /// No description provided for @onboardingPackageTitle.
  ///
  /// In id, this message translates to:
  /// **'Buat Paket Membership Pertama'**
  String get onboardingPackageTitle;

  /// No description provided for @onboardingPackageDesc.
  ///
  /// In id, this message translates to:
  /// **'Buat minimal 1 paket kunjungan agar member bisa mendaftar.'**
  String get onboardingPackageDesc;

  /// No description provided for @onboardingMemberTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftarkan Member Pertama'**
  String get onboardingMemberTitle;

  /// No description provided for @onboardingMemberDesc.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan atau import data member pertama Anda.'**
  String get onboardingMemberDesc;

  /// No description provided for @onboardingCheckInTitle.
  ///
  /// In id, this message translates to:
  /// **'Coba Check-in Pertama'**
  String get onboardingCheckInTitle;

  /// No description provided for @onboardingCheckInDesc.
  ///
  /// In id, this message translates to:
  /// **'Uji scan QR atau check-in manual di meja resepsionis.'**
  String get onboardingCheckInDesc;

  /// No description provided for @onboardingStartAction.
  ///
  /// In id, this message translates to:
  /// **'Mulai'**
  String get onboardingStartAction;

  /// No description provided for @refocusCameraBtn.
  ///
  /// In id, this message translates to:
  /// **'Fokus Ulang'**
  String get refocusCameraBtn;

  /// No description provided for @tapToRefocusHint.
  ///
  /// In id, this message translates to:
  /// **'Ketuk layar untuk fokus ulang · jika blur tekan Fokus Ulang'**
  String get tapToRefocusHint;

  /// No description provided for @cameraRefocusingLabel.
  ///
  /// In id, this message translates to:
  /// **'Memfokuskan ulang kamera...'**
  String get cameraRefocusingLabel;

  /// No description provided for @scanQrPositionHint.
  ///
  /// In id, this message translates to:
  /// **'Posisikan QR Code di dalam kotak'**
  String get scanQrPositionHint;

  /// No description provided for @commonSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In id, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonConfirm.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi'**
  String get commonConfirm;

  /// No description provided for @commonClose.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get commonClose;

  /// No description provided for @commonOptional.
  ///
  /// In id, this message translates to:
  /// **'Opsional'**
  String get commonOptional;

  /// No description provided for @commonSaving.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan...'**
  String get commonSaving;

  /// No description provided for @commonAuto.
  ///
  /// In id, this message translates to:
  /// **'Auto'**
  String get commonAuto;

  /// No description provided for @commonAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get commonAll;

  /// No description provided for @commonActive.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get commonActive;

  /// No description provided for @commonInactive.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get commonInactive;

  /// No description provided for @commonCamera.
  ///
  /// In id, this message translates to:
  /// **'Kamera'**
  String get commonCamera;

  /// No description provided for @commonGallery.
  ///
  /// In id, this message translates to:
  /// **'Galeri'**
  String get commonGallery;

  /// No description provided for @commonYes.
  ///
  /// In id, this message translates to:
  /// **'Ya'**
  String get commonYes;

  /// No description provided for @pkgMobileTitle.
  ///
  /// In id, this message translates to:
  /// **'Paket membership'**
  String get pkgMobileTitle;

  /// No description provided for @pkgMobileSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola paket, harga, dan akses gym.'**
  String get pkgMobileSubtitle;

  /// No description provided for @pkgGuidePill.
  ///
  /// In id, this message translates to:
  /// **'Panduan'**
  String get pkgGuidePill;

  /// No description provided for @pkgAddBtn.
  ///
  /// In id, this message translates to:
  /// **'Tambah paket'**
  String get pkgAddBtn;

  /// No description provided for @pkgSearchPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Cari nama atau tipe paket...'**
  String get pkgSearchPlaceholder;

  /// No description provided for @pkgFilterAllCount.
  ///
  /// In id, this message translates to:
  /// **'Semua · {count}'**
  String pkgFilterAllCount(int count);

  /// No description provided for @pkgFilterActiveCount.
  ///
  /// In id, this message translates to:
  /// **'Aktif · {count}'**
  String pkgFilterActiveCount(int count);

  /// No description provided for @pkgFilterInactiveCount.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif · {count}'**
  String pkgFilterInactiveCount(int count);

  /// No description provided for @pkgCountLabel.
  ///
  /// In id, this message translates to:
  /// **'{count} paket membership'**
  String pkgCountLabel(int count);

  /// No description provided for @pkgEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada paket membership'**
  String get pkgEmptyTitle;

  /// No description provided for @pkgEmptyFiltered.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada paket yang cocok dengan pencarian.'**
  String get pkgEmptyFiltered;

  /// No description provided for @pkgEmptyActive.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada paket aktif yang cocok.'**
  String get pkgEmptyActive;

  /// No description provided for @pkgEmptyInactive.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada paket nonaktif yang cocok.'**
  String get pkgEmptyInactive;

  /// No description provided for @pkgSortNewest.
  ///
  /// In id, this message translates to:
  /// **'Terbaru'**
  String get pkgSortNewest;

  /// No description provided for @pkgSortOldest.
  ///
  /// In id, this message translates to:
  /// **'Terlama'**
  String get pkgSortOldest;

  /// No description provided for @pkgSortNameAsc.
  ///
  /// In id, this message translates to:
  /// **'Nama A–Z'**
  String get pkgSortNameAsc;

  /// No description provided for @pkgSortPriceAsc.
  ///
  /// In id, this message translates to:
  /// **'Harga Terendah'**
  String get pkgSortPriceAsc;

  /// No description provided for @pkgSortPriceDesc.
  ///
  /// In id, this message translates to:
  /// **'Harga Tertinggi'**
  String get pkgSortPriceDesc;

  /// No description provided for @pkgUnitMonthSingular.
  ///
  /// In id, this message translates to:
  /// **'Bulan'**
  String get pkgUnitMonthSingular;

  /// No description provided for @pkgUnitMonthPlural.
  ///
  /// In id, this message translates to:
  /// **'Bulan'**
  String get pkgUnitMonthPlural;

  /// No description provided for @pkgUnitWeekSingular.
  ///
  /// In id, this message translates to:
  /// **'Minggu'**
  String get pkgUnitWeekSingular;

  /// No description provided for @pkgUnitWeekPlural.
  ///
  /// In id, this message translates to:
  /// **'Minggu'**
  String get pkgUnitWeekPlural;

  /// No description provided for @pkgUnitSessionsShort.
  ///
  /// In id, this message translates to:
  /// **'sesi'**
  String get pkgUnitSessionsShort;

  /// No description provided for @pkgUnitMinShort.
  ///
  /// In id, this message translates to:
  /// **'mnt'**
  String get pkgUnitMinShort;

  /// No description provided for @pkgPerVisitDaily.
  ///
  /// In id, this message translates to:
  /// **'Per Kunjungan / Harian'**
  String get pkgPerVisitDaily;

  /// No description provided for @pkgDiscountOff.
  ///
  /// In id, this message translates to:
  /// **'{percent}% OFF'**
  String pkgDiscountOff(int percent);

  /// No description provided for @pkgBadgeNewOnly.
  ///
  /// In id, this message translates to:
  /// **'Khusus Member Baru'**
  String get pkgBadgeNewOnly;

  /// No description provided for @pkgBadgeExistingOnly.
  ///
  /// In id, this message translates to:
  /// **'Khusus Member Lama'**
  String get pkgBadgeExistingOnly;

  /// No description provided for @pkgNoAdminFee.
  ///
  /// In id, this message translates to:
  /// **'Tanpa Biaya Admin'**
  String get pkgNoAdminFee;

  /// No description provided for @pkgAdminFeeOnce.
  ///
  /// In id, this message translates to:
  /// **'Biaya Admin 1x/Paket'**
  String get pkgAdminFeeOnce;

  /// No description provided for @pkgBonusPtBadge.
  ///
  /// In id, this message translates to:
  /// **'+{count} Sesi PT'**
  String pkgBonusPtBadge(int count);

  /// No description provided for @pkgBonusDaysBadge.
  ///
  /// In id, this message translates to:
  /// **'+{count} Hari Ekstra'**
  String pkgBonusDaysBadge(int count);

  /// No description provided for @pkgCapacityBadge.
  ///
  /// In id, this message translates to:
  /// **'{count} Orang / Paket'**
  String pkgCapacityBadge(int count);

  /// No description provided for @pkgExtraMemberBadge.
  ///
  /// In id, this message translates to:
  /// **'Ekstra Anggota'**
  String get pkgExtraMemberBadge;

  /// No description provided for @pkgQuotaBadge.
  ///
  /// In id, this message translates to:
  /// **'Kuota: {count}'**
  String pkgQuotaBadge(int count);

  /// No description provided for @pkgToggleActiveSuccess.
  ///
  /// In id, this message translates to:
  /// **'Paket diaktifkan'**
  String get pkgToggleActiveSuccess;

  /// No description provided for @pkgToggleInactiveSuccess.
  ///
  /// In id, this message translates to:
  /// **'Paket dinonaktifkan'**
  String get pkgToggleInactiveSuccess;

  /// No description provided for @pkgCreatedSuccess.
  ///
  /// In id, this message translates to:
  /// **'Paket berhasil dibuat'**
  String get pkgCreatedSuccess;

  /// No description provided for @pkgUpdatedSuccess.
  ///
  /// In id, this message translates to:
  /// **'Paket berhasil diperbarui'**
  String get pkgUpdatedSuccess;

  /// No description provided for @pkgDeletedSuccess.
  ///
  /// In id, this message translates to:
  /// **'Paket berhasil dihapus'**
  String get pkgDeletedSuccess;

  /// No description provided for @pkgDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus Paket?'**
  String get pkgDeleteTitle;

  /// No description provided for @pkgDeleteDesc.
  ///
  /// In id, this message translates to:
  /// **'Paket \"{name}\" akan dihapus dari katalog. Member yang sudah aktif tetap dapat menggunakannya.'**
  String pkgDeleteDesc(String name);

  /// No description provided for @pkgFormAddTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah paket'**
  String get pkgFormAddTitle;

  /// No description provided for @pkgFormEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Edit paket'**
  String get pkgFormEditTitle;

  /// No description provided for @pkgFormBadgeNew.
  ///
  /// In id, this message translates to:
  /// **'BARU'**
  String get pkgFormBadgeNew;

  /// No description provided for @pkgFormBadgeEdit.
  ///
  /// In id, this message translates to:
  /// **'EDIT'**
  String get pkgFormBadgeEdit;

  /// No description provided for @pkgFormAddSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Buat paket membership yang sesuai kebutuhan gym.'**
  String get pkgFormAddSubtitle;

  /// No description provided for @pkgFormEditSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Perbarui informasi, harga, dan akses paket.'**
  String get pkgFormEditSubtitle;

  /// No description provided for @pkgFormPreviewLabel.
  ///
  /// In id, this message translates to:
  /// **'PRATINJAU KARTU'**
  String get pkgFormPreviewLabel;

  /// No description provided for @pkgFormPreviewSampleName.
  ///
  /// In id, this message translates to:
  /// **'Contoh Paket Membership'**
  String get pkgFormPreviewSampleName;

  /// No description provided for @pkgFormInfoSection.
  ///
  /// In id, this message translates to:
  /// **'Informasi paket'**
  String get pkgFormInfoSection;

  /// No description provided for @pkgFormNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama Paket'**
  String get pkgFormNameLabel;

  /// No description provided for @pkgFormNameHint.
  ///
  /// In id, this message translates to:
  /// **'Misal: Gold 3 Bulan / Couple Promo'**
  String get pkgFormNameHint;

  /// No description provided for @pkgFormTypeLabel.
  ///
  /// In id, this message translates to:
  /// **'Tipe Paket'**
  String get pkgFormTypeLabel;

  /// No description provided for @pkgFormTypePeriod.
  ///
  /// In id, this message translates to:
  /// **'Bulanan'**
  String get pkgFormTypePeriod;

  /// No description provided for @pkgFormTypeWeek.
  ///
  /// In id, this message translates to:
  /// **'Mingguan'**
  String get pkgFormTypeWeek;

  /// No description provided for @pkgFormTypeSession.
  ///
  /// In id, this message translates to:
  /// **'Paket Sesi'**
  String get pkgFormTypeSession;

  /// No description provided for @pkgFormTypePerVisit.
  ///
  /// In id, this message translates to:
  /// **'Per Kunjungan'**
  String get pkgFormTypePerVisit;

  /// No description provided for @pkgFormDescLabel.
  ///
  /// In id, this message translates to:
  /// **'Deskripsi'**
  String get pkgFormDescLabel;

  /// No description provided for @pkgFormDescHint.
  ///
  /// In id, this message translates to:
  /// **'Jelaskan benefit atau aturan singkat paket...'**
  String get pkgFormDescHint;

  /// No description provided for @pkgFormPriceDurationSection.
  ///
  /// In id, this message translates to:
  /// **'Harga & durasi'**
  String get pkgFormPriceDurationSection;

  /// No description provided for @pkgFormPriceLabel.
  ///
  /// In id, this message translates to:
  /// **'Harga (Rp)'**
  String get pkgFormPriceLabel;

  /// No description provided for @pkgFormDurationLabel.
  ///
  /// In id, this message translates to:
  /// **'Durasi'**
  String get pkgFormDurationLabel;

  /// No description provided for @pkgFormValidityMonthsLabel.
  ///
  /// In id, this message translates to:
  /// **'Masa Berlaku (Bulan)'**
  String get pkgFormValidityMonthsLabel;

  /// No description provided for @pkgFormTotalSessionsLabel.
  ///
  /// In id, this message translates to:
  /// **'Total Kunjungan Gym'**
  String get pkgFormTotalSessionsLabel;

  /// No description provided for @pkgFormSessionDurationLabel.
  ///
  /// In id, this message translates to:
  /// **'Durasi per Sesi (mnt)'**
  String get pkgFormSessionDurationLabel;

  /// No description provided for @pkgFormValidityWeekHelper.
  ///
  /// In id, this message translates to:
  /// **'Paket mingguan dibatasi 1 hingga 3 minggu.'**
  String get pkgFormValidityWeekHelper;

  /// No description provided for @pkgFormValidityMonthHelper.
  ///
  /// In id, this message translates to:
  /// **'Akses gym tanpa batas selama masa berlaku aktif.'**
  String get pkgFormValidityMonthHelper;

  /// No description provided for @pkgFormPerVisitHelper.
  ///
  /// In id, this message translates to:
  /// **'Paket harian berlaku 1x kunjungan di Turnstile Gate.'**
  String get pkgFormPerVisitHelper;

  /// No description provided for @pkgFormOverstayToleranceLabel.
  ///
  /// In id, this message translates to:
  /// **'Toleransi Overstay (mnt)'**
  String get pkgFormOverstayToleranceLabel;

  /// No description provided for @pkgFormOverstayFeeLabel.
  ///
  /// In id, this message translates to:
  /// **'Denda Overstay (Rp)'**
  String get pkgFormOverstayFeeLabel;

  /// No description provided for @pkgFormOverstayIntervalLabel.
  ///
  /// In id, this message translates to:
  /// **'Interval Denda (mnt)'**
  String get pkgFormOverstayIntervalLabel;

  /// No description provided for @pkgFormApplyRegFee.
  ///
  /// In id, this message translates to:
  /// **'Kenakan Biaya Registrasi?'**
  String get pkgFormApplyRegFee;

  /// No description provided for @pkgFormRegFeeModeLabel.
  ///
  /// In id, this message translates to:
  /// **'Biaya Registrasi Dikenakan Ke'**
  String get pkgFormRegFeeModeLabel;

  /// No description provided for @pkgFormRegFeePerPerson.
  ///
  /// In id, this message translates to:
  /// **'Semua Orang Baru (Per Orang)'**
  String get pkgFormRegFeePerPerson;

  /// No description provided for @pkgFormRegFeePerPackage.
  ///
  /// In id, this message translates to:
  /// **'1 Orang Saja (1x Per Paket)'**
  String get pkgFormRegFeePerPackage;

  /// No description provided for @pkgFormRegFeePerPersonDesc.
  ///
  /// In id, this message translates to:
  /// **'Biaya registrasi dikalikan jumlah orang baru di paket. Member perpanjang tetap Rp 0.'**
  String get pkgFormRegFeePerPersonDesc;

  /// No description provided for @pkgFormRegFeePerPackageDesc.
  ///
  /// In id, this message translates to:
  /// **'Biaya registrasi hanya ditagih 1x per pembelian paket, cocok untuk paket Couple/Duo.'**
  String get pkgFormRegFeePerPackageDesc;

  /// No description provided for @pkgFormApplicableToLabel.
  ///
  /// In id, this message translates to:
  /// **'Berlaku Untuk (Target Peserta)'**
  String get pkgFormApplicableToLabel;

  /// No description provided for @pkgFormApplicableAll.
  ///
  /// In id, this message translates to:
  /// **'Semua Member (Baru & Perpanjang)'**
  String get pkgFormApplicableAll;

  /// No description provided for @pkgFormApplicableNew.
  ///
  /// In id, this message translates to:
  /// **'Khusus Member Baru (Register Only)'**
  String get pkgFormApplicableNew;

  /// No description provided for @pkgFormApplicableExisting.
  ///
  /// In id, this message translates to:
  /// **'Khusus Perpanjang (Existing Only)'**
  String get pkgFormApplicableExisting;

  /// No description provided for @pkgFormPromoSection.
  ///
  /// In id, this message translates to:
  /// **'Promo & Bundling (Opsional)'**
  String get pkgFormPromoSection;

  /// No description provided for @pkgFormOriginalPriceLabel.
  ///
  /// In id, this message translates to:
  /// **'Harga Coret (Rp)'**
  String get pkgFormOriginalPriceLabel;

  /// No description provided for @pkgFormBonusPtLabel.
  ///
  /// In id, this message translates to:
  /// **'Bonus Sesi PT'**
  String get pkgFormBonusPtLabel;

  /// No description provided for @pkgFormBonusDaysLabel.
  ///
  /// In id, this message translates to:
  /// **'Bonus Hari Aktif'**
  String get pkgFormBonusDaysLabel;

  /// No description provided for @pkgFormMemberCapacityLabel.
  ///
  /// In id, this message translates to:
  /// **'Kapasitas Member per Paket'**
  String get pkgFormMemberCapacityLabel;

  /// No description provided for @pkgFormMemberCapacityHelper.
  ///
  /// In id, this message translates to:
  /// **'Default 1 (perorangan). Isi >1 untuk paket Couple/Bestie/Grup.'**
  String get pkgFormMemberCapacityHelper;

  /// No description provided for @pkgFormPartnerCriteriaLabel.
  ///
  /// In id, this message translates to:
  /// **'Kriteria Partner Tambahan'**
  String get pkgFormPartnerCriteriaLabel;

  /// No description provided for @pkgFormPartnerAny.
  ///
  /// In id, this message translates to:
  /// **'Bebas: Member Lama atau Baru'**
  String get pkgFormPartnerAny;

  /// No description provided for @pkgFormPartnerNew.
  ///
  /// In id, this message translates to:
  /// **'Wajib Orang Baru'**
  String get pkgFormPartnerNew;

  /// No description provided for @pkgFormPartnerExisting.
  ///
  /// In id, this message translates to:
  /// **'Wajib Sesama Member Lama'**
  String get pkgFormPartnerExisting;

  /// No description provided for @pkgFormAllowExtraMembers.
  ///
  /// In id, this message translates to:
  /// **'Izinkan Tambah Anggota Ekstra'**
  String get pkgFormAllowExtraMembers;

  /// No description provided for @pkgFormExtraMemberPriceLabel.
  ///
  /// In id, this message translates to:
  /// **'Harga per Anggota Ekstra (Rp)'**
  String get pkgFormExtraMemberPriceLabel;

  /// No description provided for @pkgFormCampaignQuotaLabel.
  ///
  /// In id, this message translates to:
  /// **'Kuota Pembeli Promo'**
  String get pkgFormCampaignQuotaLabel;

  /// No description provided for @pkgFormCampaignQuotaHint.
  ///
  /// In id, this message translates to:
  /// **'Kosongkan jika tanpa batas kuota'**
  String get pkgFormCampaignQuotaHint;

  /// No description provided for @pkgFormAddonsSection.
  ///
  /// In id, this message translates to:
  /// **'Layanan Add-On & Rental'**
  String get pkgFormAddonsSection;

  /// No description provided for @pkgFormAddonFree.
  ///
  /// In id, this message translates to:
  /// **'Gratis'**
  String get pkgFormAddonFree;

  /// No description provided for @pkgFormAddonDiscounted.
  ///
  /// In id, this message translates to:
  /// **'Harga Khusus'**
  String get pkgFormAddonDiscounted;

  /// No description provided for @pkgFormAddonDiscountPriceHint.
  ///
  /// In id, this message translates to:
  /// **'Harga diskon (Rp)'**
  String get pkgFormAddonDiscountPriceHint;

  /// No description provided for @pkgFormStatusSection.
  ///
  /// In id, this message translates to:
  /// **'Status paket'**
  String get pkgFormStatusSection;

  /// No description provided for @pkgFormStatusActiveDesc.
  ///
  /// In id, this message translates to:
  /// **'Paket ditampilkan di katalog penjualan & pendaftaran.'**
  String get pkgFormStatusActiveDesc;

  /// No description provided for @pkgFormStatusInactiveDesc.
  ///
  /// In id, this message translates to:
  /// **'Paket disembunyikan dari katalog penjualan.'**
  String get pkgFormStatusInactiveDesc;

  /// No description provided for @pkgFormEditNotice.
  ///
  /// In id, this message translates to:
  /// **'Perubahan hanya berlaku untuk pendaftaran atau perpanjangan berikutnya.'**
  String get pkgFormEditNotice;

  /// No description provided for @pkgFormRequiredNameError.
  ///
  /// In id, this message translates to:
  /// **'Nama paket wajib diisi'**
  String get pkgFormRequiredNameError;

  /// No description provided for @pkgFormWeeklyRangeError.
  ///
  /// In id, this message translates to:
  /// **'Paket mingguan harus antara 1 dan 3 minggu'**
  String get pkgFormWeeklyRangeError;

  /// No description provided for @pkgFormSaveBtn.
  ///
  /// In id, this message translates to:
  /// **'Simpan paket'**
  String get pkgFormSaveBtn;

  /// No description provided for @pkgFormSaveChangesBtn.
  ///
  /// In id, this message translates to:
  /// **'Simpan perubahan'**
  String get pkgFormSaveChangesBtn;

  /// No description provided for @memberFilterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua Member'**
  String get memberFilterAll;

  /// No description provided for @memberFilterActive.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get memberFilterActive;

  /// No description provided for @memberFilterExpiring.
  ///
  /// In id, this message translates to:
  /// **'Segera Habis'**
  String get memberFilterExpiring;

  /// No description provided for @memberFilterSuspended.
  ///
  /// In id, this message translates to:
  /// **'Ditangguhkan'**
  String get memberFilterSuspended;

  /// No description provided for @memberFilterExpired.
  ///
  /// In id, this message translates to:
  /// **'Kedaluwarsa'**
  String get memberFilterExpired;

  /// No description provided for @memberFilterArchived.
  ///
  /// In id, this message translates to:
  /// **'Diarsipkan'**
  String get memberFilterArchived;

  /// No description provided for @memberAddTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah Member'**
  String get memberAddTitle;

  /// No description provided for @memberEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Edit Member'**
  String get memberEditTitle;

  /// No description provided for @memberInfoSection.
  ///
  /// In id, this message translates to:
  /// **'Informasi member'**
  String get memberInfoSection;

  /// No description provided for @memberFullNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama Lengkap *'**
  String get memberFullNameLabel;

  /// No description provided for @memberFullNameHint.
  ///
  /// In id, this message translates to:
  /// **'John Doe'**
  String get memberFullNameHint;

  /// No description provided for @memberNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama wajib diisi'**
  String get memberNameRequired;

  /// No description provided for @memberIdLabel.
  ///
  /// In id, this message translates to:
  /// **'ID Member'**
  String get memberIdLabel;

  /// No description provided for @memberIdHint.
  ///
  /// In id, this message translates to:
  /// **'cth. MEM-001'**
  String get memberIdHint;

  /// No description provided for @memberIdRequired.
  ///
  /// In id, this message translates to:
  /// **'ID Member wajib diisi'**
  String get memberIdRequired;

  /// No description provided for @memberRfidLabel.
  ///
  /// In id, this message translates to:
  /// **'RFID Card UID (Opsional / Akses Gate)'**
  String get memberRfidLabel;

  /// No description provided for @memberRfidHint.
  ///
  /// In id, this message translates to:
  /// **'Tap kartu RFID atau masukkan UID'**
  String get memberRfidHint;

  /// No description provided for @memberSharedContactLabel.
  ///
  /// In id, this message translates to:
  /// **'Gunakan Kontak Member Lain (Shared Phone & Email)'**
  String get memberSharedContactLabel;

  /// No description provided for @memberRefMemberLabel.
  ///
  /// In id, this message translates to:
  /// **'Pilih Member Referensi *'**
  String get memberRefMemberLabel;

  /// No description provided for @memberRefMemberHint.
  ///
  /// In id, this message translates to:
  /// **'Cari nama atau no. HP member...'**
  String get memberRefMemberHint;

  /// No description provided for @memberRefMemberRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih member referensi'**
  String get memberRefMemberRequired;

  /// No description provided for @memberNoPhone.
  ///
  /// In id, this message translates to:
  /// **'Tanpa No. HP'**
  String get memberNoPhone;

  /// No description provided for @memberEmailLabel.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get memberEmailLabel;

  /// No description provided for @memberEmailRequired.
  ///
  /// In id, this message translates to:
  /// **'Email wajib diisi'**
  String get memberEmailRequired;

  /// No description provided for @memberPhoneLabel.
  ///
  /// In id, this message translates to:
  /// **'No. HP / WhatsApp'**
  String get memberPhoneLabel;

  /// No description provided for @memberPhoneRequired.
  ///
  /// In id, this message translates to:
  /// **'No. HP wajib diisi'**
  String get memberPhoneRequired;

  /// No description provided for @memberAddressLabel.
  ///
  /// In id, this message translates to:
  /// **'Alamat *'**
  String get memberAddressLabel;

  /// No description provided for @memberAddressHint.
  ///
  /// In id, this message translates to:
  /// **'Alamat lengkap member...'**
  String get memberAddressHint;

  /// No description provided for @memberAddressRequired.
  ///
  /// In id, this message translates to:
  /// **'Alamat wajib diisi'**
  String get memberAddressRequired;

  /// No description provided for @memberPhotoLabel.
  ///
  /// In id, this message translates to:
  /// **'Foto Profil Member'**
  String get memberPhotoLabel;

  /// No description provided for @memberChoosePhoto.
  ///
  /// In id, this message translates to:
  /// **'Pilih Foto'**
  String get memberChoosePhoto;

  /// No description provided for @memberChooseNewPhoto.
  ///
  /// In id, this message translates to:
  /// **'Pilih Foto Baru'**
  String get memberChooseNewPhoto;

  /// No description provided for @memberPhotoFormatHint.
  ///
  /// In id, this message translates to:
  /// **'Format JPG/PNG, Maks. 5MB'**
  String get memberPhotoFormatHint;

  /// No description provided for @memberPickImageError.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengambil gambar: {error}'**
  String memberPickImageError(String error);

  /// No description provided for @memberSelectPackageSection.
  ///
  /// In id, this message translates to:
  /// **'Pilih Paket Membership *'**
  String get memberSelectPackageSection;

  /// No description provided for @memberNoPackages.
  ///
  /// In id, this message translates to:
  /// **'Belum ada paket di gym ini'**
  String get memberNoPackages;

  /// No description provided for @memberSelectPackageError.
  ///
  /// In id, this message translates to:
  /// **'Pilih paket membership terlebih dahulu'**
  String get memberSelectPackageError;

  /// No description provided for @memberSelectPtSection.
  ///
  /// In id, this message translates to:
  /// **'Pilih Personal Trainer (Sesi PT) *'**
  String get memberSelectPtSection;

  /// No description provided for @memberPtPackageSummary.
  ///
  /// In id, this message translates to:
  /// **'Paket ini mencakup {count} Sesi Personal Trainer'**
  String memberPtPackageSummary(int count);

  /// No description provided for @memberPtBonusSummary.
  ///
  /// In id, this message translates to:
  /// **'Paket ini memberikan Bonus {count} Sesi PT'**
  String memberPtBonusSummary(int count);

  /// No description provided for @memberPtAssignedLabel.
  ///
  /// In id, this message translates to:
  /// **'Personal Trainer yang Ditugaskan *'**
  String get memberPtAssignedLabel;

  /// No description provided for @memberPtHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih Trainer...'**
  String get memberPtHint;

  /// No description provided for @memberPtRequiredError.
  ///
  /// In id, this message translates to:
  /// **'Pilih Personal Trainer untuk paket sesi PT ini'**
  String get memberPtRequiredError;

  /// No description provided for @memberPartnerHeading.
  ///
  /// In id, this message translates to:
  /// **'Partner {number}'**
  String memberPartnerHeading(int number);

  /// No description provided for @memberPartnerBanner.
  ///
  /// In id, this message translates to:
  /// **'Anggota ke-{slot} dari paket {packageName}'**
  String memberPartnerBanner(int slot, String packageName);

  /// No description provided for @memberPartnerIdLabel.
  ///
  /// In id, this message translates to:
  /// **'ID Member'**
  String get memberPartnerIdLabel;

  /// No description provided for @memberPartnerNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama Lengkap *'**
  String get memberPartnerNameLabel;

  /// No description provided for @memberPartnerNameHint.
  ///
  /// In id, this message translates to:
  /// **'Nama lengkap partner'**
  String get memberPartnerNameHint;

  /// No description provided for @memberPartnerNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama lengkap Partner {number} wajib diisi'**
  String memberPartnerNameRequired(int number);

  /// No description provided for @memberPartnerPhoneLabel.
  ///
  /// In id, this message translates to:
  /// **'No. HP / WhatsApp'**
  String get memberPartnerPhoneLabel;

  /// No description provided for @memberPartnerEmailLabel.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get memberPartnerEmailLabel;

  /// No description provided for @memberPartnerAddressLabel.
  ///
  /// In id, this message translates to:
  /// **'Alamat'**
  String get memberPartnerAddressLabel;

  /// No description provided for @memberPartnerAddressHint.
  ///
  /// In id, this message translates to:
  /// **'Alamat lengkap partner...'**
  String get memberPartnerAddressHint;

  /// No description provided for @memberPartnerPhotoLabel.
  ///
  /// In id, this message translates to:
  /// **'Foto Profil'**
  String get memberPartnerPhotoLabel;

  /// No description provided for @memberChoosePartnerPhoto.
  ///
  /// In id, this message translates to:
  /// **'Pilih Foto'**
  String get memberChoosePartnerPhoto;

  /// No description provided for @memberCapacityPeople.
  ///
  /// In id, this message translates to:
  /// **'{count} Orang'**
  String memberCapacityPeople(int count);

  /// No description provided for @memberPtSessionsCount.
  ///
  /// In id, this message translates to:
  /// **'{count} Sesi PT'**
  String memberPtSessionsCount(int count);

  /// No description provided for @memberPtBonusCount.
  ///
  /// In id, this message translates to:
  /// **'+{count} Bonus PT'**
  String memberPtBonusCount(int count);

  /// No description provided for @memberGymSessionsCount.
  ///
  /// In id, this message translates to:
  /// **'{count} Kunjungan Gym'**
  String memberGymSessionsCount(int count);

  /// No description provided for @memberMonthsCount.
  ///
  /// In id, this message translates to:
  /// **'{count} bulan'**
  String memberMonthsCount(int count);

  /// No description provided for @memberSaveBtn.
  ///
  /// In id, this message translates to:
  /// **'Simpan Member'**
  String get memberSaveBtn;

  /// No description provided for @memberSaveChangesBtn.
  ///
  /// In id, this message translates to:
  /// **'Simpan Perubahan'**
  String get memberSaveChangesBtn;

  /// No description provided for @memberAddedSuccess.
  ///
  /// In id, this message translates to:
  /// **'Member berhasil ditambahkan'**
  String get memberAddedSuccess;

  /// No description provided for @memberUpdatedSuccess.
  ///
  /// In id, this message translates to:
  /// **'Data member berhasil diperbarui'**
  String get memberUpdatedSuccess;

  /// No description provided for @memberLoadError.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat data: {error}'**
  String memberLoadError(String error);

  /// No description provided for @memberGenerateIdError.
  ///
  /// In id, this message translates to:
  /// **'Gagal generate ID: {error}'**
  String memberGenerateIdError(String error);

  /// No description provided for @memberChangePasswordSection.
  ///
  /// In id, this message translates to:
  /// **'Ubah Kata Sandi'**
  String get memberChangePasswordSection;

  /// No description provided for @memberNewPasswordLabel.
  ///
  /// In id, this message translates to:
  /// **'Kata Sandi Baru *'**
  String get memberNewPasswordLabel;

  /// No description provided for @memberNewPasswordHint.
  ///
  /// In id, this message translates to:
  /// **'Minimal 6 karakter'**
  String get memberNewPasswordHint;

  /// No description provided for @memberPasswordRequired.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi baru wajib diisi'**
  String get memberPasswordRequired;

  /// No description provided for @memberPasswordMinLength.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi minimal 6 karakter'**
  String get memberPasswordMinLength;

  /// No description provided for @memberExtendSection.
  ///
  /// In id, this message translates to:
  /// **'Perpanjang Membership'**
  String get memberExtendSection;

  /// No description provided for @memberSelectPackageOption.
  ///
  /// In id, this message translates to:
  /// **'Pilih Paket'**
  String get memberSelectPackageOption;

  /// No description provided for @memberPaymentMethodLabel.
  ///
  /// In id, this message translates to:
  /// **'Metode Pembayaran *'**
  String get memberPaymentMethodLabel;

  /// No description provided for @memberSelectPackageToExtend.
  ///
  /// In id, this message translates to:
  /// **'Pilih paket untuk perpanjangan'**
  String get memberSelectPackageToExtend;

  /// No description provided for @memberStatusCardTitle.
  ///
  /// In id, this message translates to:
  /// **'Status Keanggotaan'**
  String get memberStatusCardTitle;

  /// No description provided for @memberPackageLabel.
  ///
  /// In id, this message translates to:
  /// **'Paket'**
  String get memberPackageLabel;

  /// No description provided for @memberValidUntilLabel.
  ///
  /// In id, this message translates to:
  /// **'Berlaku Sampai'**
  String get memberValidUntilLabel;

  /// No description provided for @memberRemainingGymSessions.
  ///
  /// In id, this message translates to:
  /// **'Sisa Kunjungan Gym'**
  String get memberRemainingGymSessions;

  /// No description provided for @memberPtSessionsLabel.
  ///
  /// In id, this message translates to:
  /// **'Sesi PT'**
  String get memberPtSessionsLabel;

  /// No description provided for @memberPtPkgLeft.
  ///
  /// In id, this message translates to:
  /// **'{count} sisa paket'**
  String memberPtPkgLeft(int count);

  /// No description provided for @memberIncludedAddonsLabel.
  ///
  /// In id, this message translates to:
  /// **'Layanan Add-On Termasuk'**
  String get memberIncludedAddonsLabel;

  /// No description provided for @memberNoWaiverChip.
  ///
  /// In id, this message translates to:
  /// **'Belum Waiver'**
  String get memberNoWaiverChip;

  /// No description provided for @memberParqAlertChip.
  ///
  /// In id, this message translates to:
  /// **'Alert PAR-Q'**
  String get memberParqAlertChip;

  /// No description provided for @memberWaiverChip.
  ///
  /// In id, this message translates to:
  /// **'Waiver'**
  String get memberWaiverChip;

  /// No description provided for @memberWaiverTitle.
  ///
  /// In id, this message translates to:
  /// **'Liability Waiver'**
  String get memberWaiverTitle;

  /// No description provided for @memberWaiverStatusLabel.
  ///
  /// In id, this message translates to:
  /// **'Status Waiver'**
  String get memberWaiverStatusLabel;

  /// No description provided for @memberWaiverSigned.
  ///
  /// In id, this message translates to:
  /// **'Sudah Ditandatangani'**
  String get memberWaiverSigned;

  /// No description provided for @memberWaiverUnsigned.
  ///
  /// In id, this message translates to:
  /// **'Belum Ditandatangani'**
  String get memberWaiverUnsigned;

  /// No description provided for @memberParqLabel.
  ///
  /// In id, this message translates to:
  /// **'Kondisi Medis (PAR-Q)'**
  String get memberParqLabel;

  /// No description provided for @memberParqAlert.
  ///
  /// In id, this message translates to:
  /// **'Ada Riwayat Medis (Alert)'**
  String get memberParqAlert;

  /// No description provided for @memberParqNormal.
  ///
  /// In id, this message translates to:
  /// **'Tidak Ada Riwayat Khusus'**
  String get memberParqNormal;

  /// No description provided for @memberContactLabel.
  ///
  /// In id, this message translates to:
  /// **'Kontak'**
  String get memberContactLabel;

  /// No description provided for @memberExtendTooltip.
  ///
  /// In id, this message translates to:
  /// **'Perpanjang Membership'**
  String get memberExtendTooltip;

  /// No description provided for @memberEditTooltip.
  ///
  /// In id, this message translates to:
  /// **'Edit Member'**
  String get memberEditTooltip;

  /// No description provided for @memberWaiverTooltip.
  ///
  /// In id, this message translates to:
  /// **'Lihat Surat Pernyataan / Waiver'**
  String get memberWaiverTooltip;

  /// No description provided for @memberRestoreTooltip.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan / Hapus'**
  String get memberRestoreTooltip;

  /// No description provided for @memberArchiveTooltip.
  ///
  /// In id, this message translates to:
  /// **'Arsipkan Member'**
  String get memberArchiveTooltip;

  /// No description provided for @memberArchiveTitle.
  ///
  /// In id, this message translates to:
  /// **'Arsipkan Member?'**
  String get memberArchiveTitle;

  /// No description provided for @memberArchiveDesc.
  ///
  /// In id, this message translates to:
  /// **'Member {name} akan dipindahkan ke arsip. Member tidak dapat check-in selama diarsipkan.'**
  String memberArchiveDesc(String name);

  /// No description provided for @memberArchiveAction.
  ///
  /// In id, this message translates to:
  /// **'Arsipkan'**
  String get memberArchiveAction;

  /// No description provided for @memberArchiveSuccess.
  ///
  /// In id, this message translates to:
  /// **'Member berhasil diarsipkan'**
  String get memberArchiveSuccess;

  /// No description provided for @membersSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kelola keanggotaan aktif dan profil member.'**
  String get membersSubtitle;

  /// No description provided for @membersImportShort.
  ///
  /// In id, this message translates to:
  /// **'Import'**
  String get membersImportShort;

  /// No description provided for @membersAddBtn.
  ///
  /// In id, this message translates to:
  /// **'Tambah Member'**
  String get membersAddBtn;

  /// No description provided for @membersSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari nama atau email...'**
  String get membersSearchHint;

  /// No description provided for @membersFilterAllShort.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get membersFilterAllShort;

  /// No description provided for @membersFilterExpiredShort.
  ///
  /// In id, this message translates to:
  /// **'Berakhir'**
  String get membersFilterExpiredShort;

  /// No description provided for @membersFilterExpiringShort.
  ///
  /// In id, this message translates to:
  /// **'Segera Berakhir'**
  String get membersFilterExpiringShort;

  /// No description provided for @membersCountLabel.
  ///
  /// In id, this message translates to:
  /// **'{count} member'**
  String membersCountLabel(int count);

  /// No description provided for @membersSortNewest.
  ///
  /// In id, this message translates to:
  /// **'Terbaru'**
  String get membersSortNewest;

  /// No description provided for @membersSortOldest.
  ///
  /// In id, this message translates to:
  /// **'Terlama'**
  String get membersSortOldest;

  /// No description provided for @membersSortNameAsc.
  ///
  /// In id, this message translates to:
  /// **'Nama A–Z'**
  String get membersSortNameAsc;

  /// No description provided for @membersSortNameDesc.
  ///
  /// In id, this message translates to:
  /// **'Nama Z–A'**
  String get membersSortNameDesc;

  /// No description provided for @membersSortExpiring.
  ///
  /// In id, this message translates to:
  /// **'Segera Berakhir'**
  String get membersSortExpiring;

  /// No description provided for @membersNoPackage.
  ///
  /// In id, this message translates to:
  /// **'Tanpa paket'**
  String get membersNoPackage;

  /// No description provided for @membersValidUntil.
  ///
  /// In id, this message translates to:
  /// **'Berlaku hingga {date}'**
  String membersValidUntil(String date);

  /// No description provided for @membersNoExpiry.
  ///
  /// In id, this message translates to:
  /// **'Belum ada masa aktif'**
  String get membersNoExpiry;

  /// No description provided for @membersSessionsLeft.
  ///
  /// In id, this message translates to:
  /// **'Sisa {remaining} dari {total} kunjungan'**
  String membersSessionsLeft(int remaining, int total);

  /// No description provided for @membersSessionsUsedLabel.
  ///
  /// In id, this message translates to:
  /// **'Sesi terpakai'**
  String get membersSessionsUsedLabel;

  /// No description provided for @membersExtendShort.
  ///
  /// In id, this message translates to:
  /// **'Perpanjang'**
  String get membersExtendShort;

  /// No description provided for @membersLogVisit.
  ///
  /// In id, this message translates to:
  /// **'Catat Kunjungan'**
  String get membersLogVisit;

  /// No description provided for @membersLogVisitSuccess.
  ///
  /// In id, this message translates to:
  /// **'Kunjungan dicatat untuk {name}. Sisa sesi: {remaining}/{total}'**
  String membersLogVisitSuccess(String name, int remaining, int total);

  /// No description provided for @membersRestoreBtn.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan'**
  String get membersRestoreBtn;

  /// No description provided for @membersPermanentDeleteBtn.
  ///
  /// In id, this message translates to:
  /// **'Hapus Permanen'**
  String get membersPermanentDeleteBtn;

  /// No description provided for @membersPermanentDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus Permanen?'**
  String get membersPermanentDeleteTitle;

  /// No description provided for @membersPermanentDeleteDesc.
  ///
  /// In id, this message translates to:
  /// **'Member {name} dan seluruh riwayatnya akan dihapus permanen.'**
  String membersPermanentDeleteDesc(String name);

  /// No description provided for @membersVisitHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Kunjungan'**
  String get membersVisitHistory;

  /// No description provided for @membersSendWhatsapp.
  ///
  /// In id, this message translates to:
  /// **'Kirim WhatsApp'**
  String get membersSendWhatsapp;

  /// No description provided for @membersActivate.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan'**
  String get membersActivate;

  /// No description provided for @membersSuspend.
  ///
  /// In id, this message translates to:
  /// **'Tangguhkan'**
  String get membersSuspend;

  /// No description provided for @membersEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada member'**
  String get membersEmptyTitle;

  /// No description provided for @membersEmptyDesc.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada member yang cocok dengan pencarian atau filter. Coba ubah filter atau tambah member baru.'**
  String get membersEmptyDesc;

  /// No description provided for @membersStatusActive.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get membersStatusActive;

  /// No description provided for @membersStatusExpired.
  ///
  /// In id, this message translates to:
  /// **'Berakhir'**
  String get membersStatusExpired;

  /// No description provided for @membersStatusSuspended.
  ///
  /// In id, this message translates to:
  /// **'Ditangguhkan'**
  String get membersStatusSuspended;

  /// No description provided for @membersStatusArchived.
  ///
  /// In id, this message translates to:
  /// **'Diarsipkan'**
  String get membersStatusArchived;

  /// No description provided for @pkgAutocompleteHint.
  ///
  /// In id, this message translates to:
  /// **'Ketik nama atau harga paket...'**
  String get pkgAutocompleteHint;

  /// No description provided for @pkgAutocompleteEmpty.
  ///
  /// In id, this message translates to:
  /// **'Paket tidak ditemukan'**
  String get pkgAutocompleteEmpty;

  /// No description provided for @pkgAutocompleteChange.
  ///
  /// In id, this message translates to:
  /// **'Ganti'**
  String get pkgAutocompleteChange;

  /// No description provided for @memberSetPasswordLabel.
  ///
  /// In id, this message translates to:
  /// **'Set Password (Opsional)'**
  String get memberSetPasswordLabel;

  /// No description provided for @memberSetPasswordHint.
  ///
  /// In id, this message translates to:
  /// **'Kosongkan untuk atur via email'**
  String get memberSetPasswordHint;

  /// No description provided for @memberNoPackageOption.
  ///
  /// In id, this message translates to:
  /// **'Tanpa Paket (Layanan Add-On Saja)'**
  String get memberNoPackageOption;

  /// No description provided for @memberPromoCodeLabel.
  ///
  /// In id, this message translates to:
  /// **'Kode Promo'**
  String get memberPromoCodeLabel;

  /// No description provided for @memberApplyPromoBtn.
  ///
  /// In id, this message translates to:
  /// **'Terapkan'**
  String get memberApplyPromoBtn;

  /// No description provided for @memberPromoInvalid.
  ///
  /// In id, this message translates to:
  /// **'Kode promo tidak valid'**
  String get memberPromoInvalid;

  /// No description provided for @memberPromoDiscountLabel.
  ///
  /// In id, this message translates to:
  /// **'Potongan Promo'**
  String get memberPromoDiscountLabel;

  /// No description provided for @memberPaymentCash.
  ///
  /// In id, this message translates to:
  /// **'Tunai (Cash)'**
  String get memberPaymentCash;

  /// No description provided for @memberPaymentTransfer.
  ///
  /// In id, this message translates to:
  /// **'Transfer Bank'**
  String get memberPaymentTransfer;

  /// No description provided for @memberPaymentCard.
  ///
  /// In id, this message translates to:
  /// **'Kartu Debit / Kredit'**
  String get memberPaymentCard;

  /// No description provided for @memberSalesRepLabel.
  ///
  /// In id, this message translates to:
  /// **'Konsultan Sales / Closing Staff (Opsional)'**
  String get memberSalesRepLabel;

  /// No description provided for @memberNoSalesRep.
  ///
  /// In id, this message translates to:
  /// **'Tanpa Sales (Walk-in / Direct Organik)'**
  String get memberNoSalesRep;

  /// No description provided for @memberAddonsSection.
  ///
  /// In id, this message translates to:
  /// **'Pilihan Layanan Add-On & Rental'**
  String get memberAddonsSection;

  /// No description provided for @memberAddonFreeIncluded.
  ///
  /// In id, this message translates to:
  /// **'Gratis (Termasuk Paket)'**
  String get memberAddonFreeIncluded;

  /// No description provided for @memberAddonDiscountPrice.
  ///
  /// In id, this message translates to:
  /// **'Diskon: Rp {price}'**
  String memberAddonDiscountPrice(String price);

  /// No description provided for @memberAddonRentalNotesHint.
  ///
  /// In id, this message translates to:
  /// **'Catatan rental (misal: Ukuran Sepatu 42)'**
  String get memberAddonRentalNotesHint;

  /// No description provided for @memberAddonServiceNotesHint.
  ///
  /// In id, this message translates to:
  /// **'Catatan layanan...'**
  String get memberAddonServiceNotesHint;

  /// No description provided for @memberBillSummaryTitle.
  ///
  /// In id, this message translates to:
  /// **'RINCIAN PEMBAYARAN KASIR'**
  String get memberBillSummaryTitle;

  /// No description provided for @memberRegistrationFeeLabel.
  ///
  /// In id, this message translates to:
  /// **'Biaya Registrasi'**
  String get memberRegistrationFeeLabel;

  /// No description provided for @memberRegistrationFeePerPerson.
  ///
  /// In id, this message translates to:
  /// **'{count} orang'**
  String memberRegistrationFeePerPerson(int count);

  /// No description provided for @memberRegistrationFeePerPkg.
  ///
  /// In id, this message translates to:
  /// **'1x per paket'**
  String get memberRegistrationFeePerPkg;

  /// No description provided for @memberTotalReceivedLabel.
  ///
  /// In id, this message translates to:
  /// **'Total Diterima'**
  String get memberTotalReceivedLabel;

  /// No description provided for @memberExtendModeSwitch.
  ///
  /// In id, this message translates to:
  /// **'Tambah Masa Aktif (+{days} Hari)'**
  String memberExtendModeSwitch(int days);

  /// No description provided for @memberExtendModeDesc.
  ///
  /// In id, this message translates to:
  /// **'Perpanjang masa berlaku sisa kunjungan seharga Rp {price}'**
  String memberExtendModeDesc(String price);

  /// No description provided for @memberRenewSuccess.
  ///
  /// In id, this message translates to:
  /// **'Membership berhasil diperpanjang'**
  String get memberRenewSuccess;

  /// No description provided for @memberImportPriceOverride.
  ///
  /// In id, this message translates to:
  /// **'Override Harga Manual'**
  String get memberImportPriceOverride;

  /// No description provided for @memberImportManualPrice.
  ///
  /// In id, this message translates to:
  /// **'Harga Manual (Rp)'**
  String get memberImportManualPrice;

  /// No description provided for @memberImportSkipVerify.
  ///
  /// In id, this message translates to:
  /// **'Lewati Verifikasi Email'**
  String get memberImportSkipVerify;

  /// No description provided for @memberImportRecordTx.
  ///
  /// In id, this message translates to:
  /// **'Catat ke Transaksi Keuangan'**
  String get memberImportRecordTx;

  /// No description provided for @memberImportTxDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal Transaksi'**
  String get memberImportTxDate;

  /// No description provided for @memberImportPickDate.
  ///
  /// In id, this message translates to:
  /// **'Pilih Tanggal'**
  String get memberImportPickDate;

  /// No description provided for @memberImportSuccess.
  ///
  /// In id, this message translates to:
  /// **'Member lama berhasil diimport'**
  String get memberImportSuccess;

  /// No description provided for @memberStartDateLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal Mulai Membership'**
  String get memberStartDateLabel;

  /// No description provided for @memberStartDateToday.
  ///
  /// In id, this message translates to:
  /// **'Hari Ini'**
  String get memberStartDateToday;

  /// No description provided for @memberValidityPeriod.
  ///
  /// In id, this message translates to:
  /// **'Masa Berlaku'**
  String get memberValidityPeriod;

  /// No description provided for @memberStatusScheduled.
  ///
  /// In id, this message translates to:
  /// **'Terjadwal'**
  String get memberStatusScheduled;

  /// No description provided for @memberActiveTodayChip.
  ///
  /// In id, this message translates to:
  /// **'Aktif Hari Ini'**
  String get memberActiveTodayChip;

  /// No description provided for @memberScheduledStartHint.
  ///
  /// In id, this message translates to:
  /// **'Membership baru mulai aktif & bisa check-in pada {date} ({days} hari lagi).'**
  String memberScheduledStartHint(String date, int days);

  /// No description provided for @memberActiveTodayHint.
  ///
  /// In id, this message translates to:
  /// **'Membership langsung aktif dan bisa check-in mulai hari ini.'**
  String get memberActiveTodayHint;

  /// No description provided for @memberStartDatePastError.
  ///
  /// In id, this message translates to:
  /// **'Tanggal mulai membership tidak boleh kurang dari hari ini.'**
  String get memberStartDatePastError;

  /// No description provided for @sessionReplacedNotice.
  ///
  /// In id, this message translates to:
  /// **'Sesi Anda berakhir karena akun ini baru saja login di perangkat lain.'**
  String get sessionReplacedNotice;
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
      'that was used.');
}
