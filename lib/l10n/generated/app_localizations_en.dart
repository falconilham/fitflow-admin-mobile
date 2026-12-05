// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appBrandName => 'fitflow.';

  @override
  String get roleAdminOwner => 'ADMIN / OWNER';

  @override
  String get roleAdmin => 'ADMIN';

  @override
  String get navSummary => 'Overview';

  @override
  String get navMembers => 'Members';

  @override
  String get navCheckIn => 'Check-in';

  @override
  String get navReports => 'Reports';

  @override
  String get navMenu => 'Menu';

  @override
  String get navProfile => 'Profile';

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String greetingNight(String name) {
    return 'Good evening, $name';
  }

  @override
  String get summaryTitle => 'Gym overview';

  @override
  String get todayChip => 'Today';

  @override
  String get checkInTodayLabel => 'Check-ins today';

  @override
  String qrManualBreakdown(int qr, int manual) {
    return '$qr QR · $manual manual';
  }

  @override
  String get insideGymLabel => 'Inside gym';

  @override
  String get membersTrainingLabel => 'Members training now';

  @override
  String get quickAccessTitle => 'Quick access';

  @override
  String get allMenuAction => 'All menu';

  @override
  String get quickCheckIn => 'Check-in';

  @override
  String get quickMember => 'Members';

  @override
  String get quickMemberships => 'Membership';

  @override
  String get quickPtPackages => 'PT Package';

  @override
  String get quickPos => 'POS';

  @override
  String get quickClasses => 'Classes & schedule';

  @override
  String get todayAttendanceTitle => 'Today\'s attendance';

  @override
  String checkInCountLabel(int count) {
    return '$count check-ins';
  }

  @override
  String get liveBadge => 'Live';

  @override
  String get recentCheckInsTitle => 'Recent check-ins';

  @override
  String get seeAllAction => 'See all';

  @override
  String get noCheckInsToday => 'No check-ins today yet';

  @override
  String get selectBranchTitle => 'Select Gym Branch';

  @override
  String get allMenuTitle => 'All menu';

  @override
  String get allMenuSubtitle => 'Manage operations and business in one place.';

  @override
  String get searchMenuHint => 'Search menu...';

  @override
  String get menuSectionOperational => 'Front Desk';

  @override
  String get menuSectionSalesPackages => 'Sales & Packages';

  @override
  String get menuSectionBusiness => 'BUSINESS';

  @override
  String get menuSectionMain => 'MAIN MENU';

  @override
  String get menuSectionFinance => 'Finance & Reports';

  @override
  String get menuSectionStaffTeam => 'Team & Staff';

  @override
  String get menuSectionMarketing => 'Marketing & Community';

  @override
  String get menuSectionSystemAssets => 'Facility & System';

  @override
  String get menuSectionAccount => 'ACCOUNT';

  @override
  String get menuDashboard => 'Dashboard';

  @override
  String get menuNotifications => 'Notifications';

  @override
  String get menuMember => 'Members';

  @override
  String get menuCheckIn => 'Check In';

  @override
  String get menuSessions => 'PT Sessions';

  @override
  String get menuClasses => 'Group Classes';

  @override
  String get menuLeaderboard => 'Leaderboard';

  @override
  String get menuTrainer => 'Trainers';

  @override
  String get menuPtPackages => 'PT Packages';

  @override
  String get menuPtMemberships => 'PT Memberships';

  @override
  String get menuLeads => 'Leads CRM & Pipeline';

  @override
  String get menuMembershipPackages => 'Membership Packages';

  @override
  String get menuAddonServices => 'Add-On & Rental';

  @override
  String get menuPromotions => 'Promo & Vouchers';

  @override
  String get menuPos => 'Point of Sale';

  @override
  String get menuProduct => 'Products';

  @override
  String get menuTransactions => 'Transactions';

  @override
  String get menuCashShifts => 'Cash Shifts & Drawer';

  @override
  String get menuRevenue => 'Revenue Analytics';

  @override
  String get menuExpenses => 'Expenses';

  @override
  String get menuPayroll => 'Payroll';

  @override
  String get menuPayslips => 'Payslips';

  @override
  String get menuPaymentGateway => 'Payment Gateway';

  @override
  String get menuManagers => 'Admin';

  @override
  String get menuStaffAttendance => 'Staff Attendance';

  @override
  String get menuStaffSchedules => 'Staff Schedules';

  @override
  String get menuAttendanceStats => 'Staff Statistics';

  @override
  String get menuEquipment => 'Gym Equipment';

  @override
  String get menuReports => 'Reports';

  @override
  String get menuActivity => 'Activity Logs';

  @override
  String get menuAnnouncements => 'Announcements';

  @override
  String get menuSettings => 'Settings';

  @override
  String get menuProfile => 'Admin Profile';

  @override
  String get menuHelpCenter => 'User Guide';

  @override
  String get menuCheckUpdate => 'Check update';

  @override
  String get menuSearchEmpty => 'No matching menu found';

  @override
  String get activeBranchDefault => 'FitFlow Gym';

  @override
  String get branchManagementHint => 'Tap to switch branch';

  @override
  String get checkInTitle => 'Check-in';

  @override
  String get checkInSubtitle => 'Welcome members, record attendance.';

  @override
  String get scanQrTab => 'Scan QR';

  @override
  String get manualCheckInTab => 'Manual check-in';

  @override
  String get searchMemberPlaceholder => 'Search member name or ID...';

  @override
  String membersFoundCount(int count) {
    return '$count members found';
  }

  @override
  String get membershipActiveBadge => 'Active membership';

  @override
  String get membershipExpiredBadge => 'Expired';

  @override
  String get membershipSuspendedBadge => 'Suspended';

  @override
  String get membershipInactiveBadge => 'Inactive';

  @override
  String get checkedInBadge => 'Checked in';

  @override
  String get notCheckedInLabel => 'Not checked in';

  @override
  String validUntilLabel(String date) {
    return 'Until $date';
  }

  @override
  String gymSessionsLabel(int remaining, int total) {
    return 'GYM SESSIONS: $remaining/$total';
  }

  @override
  String get confirmCheckInBtn => 'Confirm check-in';

  @override
  String get confirmCheckOutBtn => 'Confirm check-out';

  @override
  String get searchMemberPrompt =>
      'Search name, email, phone, or member ID for manual check-in.';

  @override
  String get noMembersFound => 'No members found';

  @override
  String get checkInSuccessTitle => 'Check-in Granted!';

  @override
  String get checkOutSuccessTitle => 'Check-out Completed!';

  @override
  String get checkInDeniedTitle => 'Access Denied';

  @override
  String get ptPackagesTitle => 'PT Packages';

  @override
  String get ptPackagesEmpty => 'No PT packages yet';

  @override
  String get ptMembershipsTitle => 'PT Memberships';

  @override
  String get ptMembershipsEmpty => 'No active PT memberships';

  @override
  String get helpCenterTitle => 'User Guide';

  @override
  String get helpCenterSubtitle => 'Quick operations guide & FitFlow support';

  @override
  String get logoutAction => 'Logout';

  @override
  String get profileMenuLabel => 'Admin Profile';

  @override
  String get retryAction => 'Retry';

  @override
  String get featureGuideShow => 'Show Guide';

  @override
  String get featureGuideHide => 'Hide Guide';

  @override
  String get membershipGuideTitle => 'How Membership Packages Work';

  @override
  String get membershipGuideSummary =>
      'Manage gym entry packages for front desk signup, renewals & public join page.';

  @override
  String get membershipGuidePeriod =>
      'PERIOD (Time-Based): Unlimited gym access while validity duration remains active (DAYS LEFT).';

  @override
  String get membershipGuideSession =>
      'GYM SESSIONS (Visits): Ticket-based entry quota (e.g. 10x Visits), deducted at Turnstile Gate — not PT sessions.';

  @override
  String get membershipGuideExtras =>
      'Supports pricing, descriptions, and quick filtering by duration vs gym visits.';

  @override
  String get ptGuideTitle => 'How PT Packages Work';

  @override
  String get ptGuideSummary =>
      'Catalog of Personal Trainer coaching bundles sold separately from gym floor entry.';

  @override
  String get ptGuideSoloGroup =>
      'PT SESSIONS: 1-on-1 or group training session quota with configurable validity period & package pricing.';

  @override
  String get ptGuideDeduction =>
      'Sessions only deduct when booked and completed with a trainer — never deducted at the Turnstile Gate.';

  @override
  String get ptGuideCommission =>
      'Directly linked to member PT purchases and automated trainer commission / payroll tracking.';

  @override
  String get onboardingSetupTitle => 'Initial Setup Guide';

  @override
  String get onboardingNextStep => 'RECOMMENDED NEXT STEP';

  @override
  String get onboardingProfileTitle => 'Complete Gym Profile & Logo';

  @override
  String get onboardingProfileDesc =>
      'Add your gym address and branding identity.';

  @override
  String get onboardingPackageTitle => 'Create First Membership Package';

  @override
  String get onboardingPackageDesc =>
      'Create at least 1 entry package so members can join.';

  @override
  String get onboardingMemberTitle => 'Register First Member';

  @override
  String get onboardingMemberDesc => 'Add or import your first gym member.';

  @override
  String get onboardingCheckInTitle => 'Try First Check-in';

  @override
  String get onboardingCheckInDesc =>
      'Test QR scan or manual check-in at the front desk.';

  @override
  String get onboardingStartAction => 'Start';

  @override
  String get refocusCameraBtn => 'Refocus';

  @override
  String get tapToRefocusHint =>
      'Tap preview to refocus · or press Refocus if blurry';

  @override
  String get cameraRefocusingLabel => 'Refocusing camera...';

  @override
  String get scanQrPositionHint => 'Position QR Code inside the frame';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonClose => 'Close';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonSaving => 'Saving...';

  @override
  String get commonAuto => 'Auto';

  @override
  String get commonAll => 'All';

  @override
  String get commonActive => 'Active';

  @override
  String get commonInactive => 'Inactive';

  @override
  String get commonCamera => 'Camera';

  @override
  String get commonGallery => 'Gallery';

  @override
  String get commonYes => 'Yes';

  @override
  String get pkgMobileTitle => 'Package memberships';

  @override
  String get pkgMobileSubtitle => 'Manage plans, pricing, and gym access.';

  @override
  String get pkgGuidePill => 'Guide';

  @override
  String get pkgAddBtn => 'Add package';

  @override
  String get pkgSearchPlaceholder => 'Search package name or type...';

  @override
  String pkgFilterAllCount(int count) {
    return 'All · $count';
  }

  @override
  String pkgFilterActiveCount(int count) {
    return 'Active · $count';
  }

  @override
  String pkgFilterInactiveCount(int count) {
    return 'Inactive · $count';
  }

  @override
  String pkgCountLabel(int count) {
    return '$count packages';
  }

  @override
  String get pkgEmptyTitle => 'No membership packages yet';

  @override
  String get pkgEmptyFiltered => 'No packages match your search.';

  @override
  String get pkgEmptyActive => 'No active packages match the filter.';

  @override
  String get pkgEmptyInactive => 'No inactive packages match the filter.';

  @override
  String get pkgSortNewest => 'Newest';

  @override
  String get pkgSortOldest => 'Oldest';

  @override
  String get pkgSortNameAsc => 'Name A–Z';

  @override
  String get pkgSortPriceAsc => 'Lowest Price';

  @override
  String get pkgSortPriceDesc => 'Highest Price';

  @override
  String get pkgUnitMonthSingular => 'Month';

  @override
  String get pkgUnitMonthPlural => 'Months';

  @override
  String get pkgUnitWeekSingular => 'Week';

  @override
  String get pkgUnitWeekPlural => 'Weeks';

  @override
  String get pkgUnitSessionsShort => 'sessions';

  @override
  String get pkgUnitMinShort => 'min';

  @override
  String get pkgPerVisitDaily => 'Per Visit / Daily';

  @override
  String pkgDiscountOff(int percent) {
    return '$percent% OFF';
  }

  @override
  String get pkgBadgeNewOnly => 'New Members Only';

  @override
  String get pkgBadgeExistingOnly => 'Existing Members Only';

  @override
  String get pkgNoAdminFee => 'No Admin Fee';

  @override
  String get pkgAdminFeeOnce => 'Admin Fee 1x/Pkg';

  @override
  String pkgBonusPtBadge(int count) {
    return '+$count PT Sessions';
  }

  @override
  String pkgBonusDaysBadge(int count) {
    return '+$count Extra Days';
  }

  @override
  String pkgCapacityBadge(int count) {
    return '$count People / Pkg';
  }

  @override
  String get pkgExtraMemberBadge => 'Extra Members';

  @override
  String pkgQuotaBadge(int count) {
    return 'Quota: $count';
  }

  @override
  String get pkgToggleActiveSuccess => 'Package activated';

  @override
  String get pkgToggleInactiveSuccess => 'Package deactivated';

  @override
  String get pkgCreatedSuccess => 'Package created successfully';

  @override
  String get pkgUpdatedSuccess => 'Package updated successfully';

  @override
  String get pkgDeletedSuccess => 'Package deleted successfully';

  @override
  String get pkgDeleteTitle => 'Delete Package?';

  @override
  String pkgDeleteDesc(String name) {
    return 'Package \"$name\" will be removed from the catalog. Active members will keep access until expiry.';
  }

  @override
  String get pkgFormAddTitle => 'Add package';

  @override
  String get pkgFormEditTitle => 'Edit package';

  @override
  String get pkgFormBadgeNew => 'NEW';

  @override
  String get pkgFormBadgeEdit => 'EDIT';

  @override
  String get pkgFormAddSubtitle =>
      'Create a membership package tailored to your gym.';

  @override
  String get pkgFormEditSubtitle =>
      'Update package info, pricing, and gym access.';

  @override
  String get pkgFormPreviewLabel => 'LIVE CARD PREVIEW';

  @override
  String get pkgFormPreviewSampleName => 'Sample Membership Package';

  @override
  String get pkgFormInfoSection => 'Package information';

  @override
  String get pkgFormNameLabel => 'Package Name';

  @override
  String get pkgFormNameHint => 'e.g., Gold 3 Months / Couple Promo';

  @override
  String get pkgFormTypeLabel => 'Package Type';

  @override
  String get pkgFormTypePeriod => 'Monthly';

  @override
  String get pkgFormTypeWeek => 'Weekly';

  @override
  String get pkgFormTypeSession => 'Session Package';

  @override
  String get pkgFormTypePerVisit => 'Per Visit';

  @override
  String get pkgFormDescLabel => 'Description';

  @override
  String get pkgFormDescHint => 'Describe package benefits or short rules...';

  @override
  String get pkgFormPriceDurationSection => 'Price & duration';

  @override
  String get pkgFormPriceLabel => 'Price (IDR)';

  @override
  String get pkgFormDurationLabel => 'Duration';

  @override
  String get pkgFormValidityMonthsLabel => 'Validity (Months)';

  @override
  String get pkgFormTotalSessionsLabel => 'Total Gym Visits';

  @override
  String get pkgFormSessionDurationLabel => 'Duration / Visit (min)';

  @override
  String get pkgFormValidityWeekHelper =>
      'Weekly packages must be between 1 and 3 weeks.';

  @override
  String get pkgFormValidityMonthHelper =>
      'Unlimited gym entry while validity duration remains active.';

  @override
  String get pkgFormPerVisitHelper =>
      'Daily pass valid for 1 entry at Turnstile Gate.';

  @override
  String get pkgFormOverstayToleranceLabel => 'Overstay Tolerance (min)';

  @override
  String get pkgFormOverstayFeeLabel => 'Overstay Fee (IDR)';

  @override
  String get pkgFormOverstayIntervalLabel => 'Fee Interval (min)';

  @override
  String get pkgFormApplyRegFee => 'Apply Registration Fee?';

  @override
  String get pkgFormRegFeeModeLabel => 'Registration Fee Charged To';

  @override
  String get pkgFormRegFeePerPerson => 'All New People (Per Person)';

  @override
  String get pkgFormRegFeePerPackage => '1 Person Only (1x Per Package)';

  @override
  String get pkgFormRegFeePerPersonDesc =>
      'Registration fee is multiplied by the number of new people. Renewing members stay Rp 0.';

  @override
  String get pkgFormRegFeePerPackageDesc =>
      'Registration fee charged once per package purchase, ideal for Couple/Duo plans.';

  @override
  String get pkgFormApplicableToLabel => 'Applicable To (Target Audience)';

  @override
  String get pkgFormApplicableAll => 'All Members (New & Renewing)';

  @override
  String get pkgFormApplicableNew => 'New Members Only (Register Only)';

  @override
  String get pkgFormApplicableExisting => 'Renewing Members Only (Existing)';

  @override
  String get pkgFormPromoSection => 'Promo & Bundling (Optional)';

  @override
  String get pkgFormOriginalPriceLabel => 'Strikethrough Price (IDR)';

  @override
  String get pkgFormBonusPtLabel => 'Bonus PT Sessions';

  @override
  String get pkgFormBonusDaysLabel => 'Bonus Extra Days';

  @override
  String get pkgFormMemberCapacityLabel => 'Member Capacity per Package';

  @override
  String get pkgFormMemberCapacityHelper =>
      'Default 1 (solo). Set >1 for Couple/Duo/Group plans.';

  @override
  String get pkgFormPartnerCriteriaLabel => 'Partner Member Criteria';

  @override
  String get pkgFormPartnerAny => 'Any: Existing or New Member';

  @override
  String get pkgFormPartnerNew => 'New Members Only';

  @override
  String get pkgFormPartnerExisting => 'Existing Members Only';

  @override
  String get pkgFormAllowExtraMembers => 'Allow Extra Members';

  @override
  String get pkgFormExtraMemberPriceLabel => 'Price per Extra Member (IDR)';

  @override
  String get pkgFormCampaignQuotaLabel => 'Promo Buyer Quota';

  @override
  String get pkgFormCampaignQuotaHint => 'Leave empty for unlimited quota';

  @override
  String get pkgFormAddonsSection => 'Add-On Services & Rental';

  @override
  String get pkgFormAddonFree => 'Free';

  @override
  String get pkgFormAddonDiscounted => 'Special Price';

  @override
  String get pkgFormAddonDiscountPriceHint => 'Discount price (IDR)';

  @override
  String get pkgFormStatusSection => 'Package status';

  @override
  String get pkgFormStatusActiveDesc =>
      'Package is visible in sales & registration catalog.';

  @override
  String get pkgFormStatusInactiveDesc =>
      'Package is hidden from the sales catalog.';

  @override
  String get pkgFormEditNotice =>
      'Changes only apply to future signups or renewals.';

  @override
  String get pkgFormRequiredNameError => 'Package name is required';

  @override
  String get pkgFormWeeklyRangeError =>
      'Weekly packages must be between 1 and 3 weeks';

  @override
  String get pkgFormSaveBtn => 'Save package';

  @override
  String get pkgFormSaveChangesBtn => 'Save changes';

  @override
  String get memberFilterAll => 'All Members';

  @override
  String get memberFilterActive => 'Active';

  @override
  String get memberFilterExpiring => 'Expiring Soon';

  @override
  String get memberFilterSuspended => 'Suspended';

  @override
  String get memberFilterExpired => 'Expired';

  @override
  String get memberFilterArchived => 'Archived';

  @override
  String get memberAddTitle => 'Add Member';

  @override
  String get memberEditTitle => 'Edit Member';

  @override
  String get memberInfoSection => 'Member information';

  @override
  String get memberFullNameLabel => 'Full Name *';

  @override
  String get memberFullNameHint => 'John Doe';

  @override
  String get memberNameRequired => 'Name is required';

  @override
  String get memberIdLabel => 'Member ID';

  @override
  String get memberIdHint => 'e.g. MEM-001';

  @override
  String get memberIdRequired => 'Member ID is required';

  @override
  String get memberRfidLabel => 'RFID Card UID (Optional / Gate Access)';

  @override
  String get memberRfidHint => 'Tap RFID card or enter UID';

  @override
  String get memberSharedContactLabel =>
      'Use Another Member\'s Contact (Shared Phone & Email)';

  @override
  String get memberRefMemberLabel => 'Select Reference Member *';

  @override
  String get memberRefMemberHint => 'Search member name or phone...';

  @override
  String get memberRefMemberRequired => 'Select a reference member';

  @override
  String get memberNoPhone => 'No Phone';

  @override
  String get memberEmailLabel => 'Email';

  @override
  String get memberEmailRequired => 'Email is required';

  @override
  String get memberPhoneLabel => 'Phone / WhatsApp';

  @override
  String get memberPhoneRequired => 'Phone is required';

  @override
  String get memberAddressLabel => 'Address *';

  @override
  String get memberAddressHint => 'Member\'s full address...';

  @override
  String get memberAddressRequired => 'Address is required';

  @override
  String get memberPhotoLabel => 'Profile Photo';

  @override
  String get memberChoosePhoto => 'Choose Photo';

  @override
  String get memberChooseNewPhoto => 'Choose New Photo';

  @override
  String get memberPhotoFormatHint => 'JPG/PNG format, Max 5MB';

  @override
  String memberPickImageError(String error) {
    return 'Failed to pick image: $error';
  }

  @override
  String get memberSelectPackageSection => 'Select Membership Package *';

  @override
  String get memberNoPackages => 'No packages in this gym yet';

  @override
  String get memberSelectPackageError => 'Please select a membership package';

  @override
  String get memberSelectPtSection => 'Select Personal Trainer (PT Sessions) *';

  @override
  String memberPtPackageSummary(int count) {
    return 'This package includes $count Personal Trainer Sessions';
  }

  @override
  String memberPtBonusSummary(int count) {
    return 'This package includes $count Bonus PT Sessions';
  }

  @override
  String get memberPtAssignedLabel => 'Assigned Personal Trainer *';

  @override
  String get memberPtHint => 'Select Trainer...';

  @override
  String get memberPtRequiredError =>
      'Select a Personal Trainer for this PT package';

  @override
  String memberPartnerHeading(int number) {
    return 'Partner $number';
  }

  @override
  String memberPartnerBanner(int slot, String packageName) {
    return 'Member #$slot of package $packageName';
  }

  @override
  String get memberPartnerIdLabel => 'Member ID';

  @override
  String get memberPartnerNameLabel => 'Full Name *';

  @override
  String get memberPartnerNameHint => 'Partner\'s full name';

  @override
  String memberPartnerNameRequired(int number) {
    return 'Partner $number full name is required';
  }

  @override
  String get memberPartnerPhoneLabel => 'Phone / WhatsApp';

  @override
  String get memberPartnerEmailLabel => 'Email';

  @override
  String get memberPartnerAddressLabel => 'Address';

  @override
  String get memberPartnerAddressHint => 'Partner\'s full address...';

  @override
  String get memberPartnerPhotoLabel => 'Profile Photo';

  @override
  String get memberChoosePartnerPhoto => 'Choose Photo';

  @override
  String memberCapacityPeople(int count) {
    return '$count People';
  }

  @override
  String memberPtSessionsCount(int count) {
    return '$count PT Sessions';
  }

  @override
  String memberPtBonusCount(int count) {
    return '+$count Bonus PT';
  }

  @override
  String memberGymSessionsCount(int count) {
    return '$count Gym Visits';
  }

  @override
  String memberMonthsCount(int count) {
    return '$count months';
  }

  @override
  String get memberSaveBtn => 'Save Member';

  @override
  String get memberSaveChangesBtn => 'Save Changes';

  @override
  String get memberAddedSuccess => 'Member added successfully';

  @override
  String get memberUpdatedSuccess => 'Member updated successfully';

  @override
  String memberLoadError(String error) {
    return 'Failed to load data: $error';
  }

  @override
  String memberGenerateIdError(String error) {
    return 'Failed to generate ID: $error';
  }

  @override
  String get memberChangePasswordSection => 'Change Password';

  @override
  String get memberNewPasswordLabel => 'New Password *';

  @override
  String get memberNewPasswordHint => 'Minimum 6 characters';

  @override
  String get memberPasswordRequired => 'New password is required';

  @override
  String get memberPasswordMinLength =>
      'Password must be at least 6 characters';

  @override
  String get memberExtendSection => 'Extend Membership';

  @override
  String get memberSelectPackageOption => 'Select Package';

  @override
  String get memberPaymentMethodLabel => 'Payment Method *';

  @override
  String get memberSelectPackageToExtend => 'Select a package to extend';

  @override
  String get memberStatusCardTitle => 'Membership Status';

  @override
  String get memberPackageLabel => 'Package';

  @override
  String get memberValidUntilLabel => 'Valid Until';

  @override
  String get memberRemainingGymSessions => 'Remaining Gym Visits';

  @override
  String get memberPtSessionsLabel => 'PT Sessions';

  @override
  String memberPtPkgLeft(int count) {
    return '$count pkg left';
  }

  @override
  String get memberIncludedAddonsLabel => 'Included Add-On Services';

  @override
  String get memberNoWaiverChip => 'No Waiver';

  @override
  String get memberParqAlertChip => 'PAR-Q Alert';

  @override
  String get memberWaiverChip => 'Waiver';

  @override
  String get memberWaiverTitle => 'Liability Waiver';

  @override
  String get memberWaiverStatusLabel => 'Waiver Status';

  @override
  String get memberWaiverSigned => 'Signed';

  @override
  String get memberWaiverUnsigned => 'Not Signed';

  @override
  String get memberParqLabel => 'Medical Condition (PAR-Q)';

  @override
  String get memberParqAlert => 'Medical History Alert';

  @override
  String get memberParqNormal => 'No Special History';

  @override
  String get memberContactLabel => 'Contact';

  @override
  String get memberExtendTooltip => 'Extend Membership';

  @override
  String get memberEditTooltip => 'Edit Member';

  @override
  String get memberWaiverTooltip => 'View Liability Waiver / Certificate';

  @override
  String get memberRestoreTooltip => 'Restore / Delete';

  @override
  String get memberArchiveTooltip => 'Archive Member';

  @override
  String get memberArchiveTitle => 'Archive Member?';

  @override
  String memberArchiveDesc(String name) {
    return 'Member $name will be moved to archive and won\'t be able to check in while archived.';
  }

  @override
  String get memberArchiveAction => 'Archive';

  @override
  String get memberArchiveSuccess => 'Member archived successfully';

  @override
  String get membersSubtitle => 'Manage active memberships and user profiles.';

  @override
  String get membersImportShort => 'Import';

  @override
  String get membersAddBtn => 'Add Member';

  @override
  String get membersSearchHint => 'Search by name or email...';

  @override
  String get membersFilterAllShort => 'All';

  @override
  String get membersFilterExpiredShort => 'Expired';

  @override
  String get membersFilterExpiringShort => 'Expiring';

  @override
  String membersCountLabel(int count) {
    return '$count members';
  }

  @override
  String get membersSortNewest => 'Newest';

  @override
  String get membersSortOldest => 'Oldest';

  @override
  String get membersSortNameAsc => 'Name A–Z';

  @override
  String get membersSortNameDesc => 'Name Z–A';

  @override
  String get membersSortExpiring => 'Expiring soon';

  @override
  String get membersNoPackage => 'No active package';

  @override
  String membersValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get membersNoExpiry => 'No active period yet';

  @override
  String membersSessionsLeft(int remaining, int total) {
    return '$remaining of $total visits left';
  }

  @override
  String get membersSessionsUsedLabel => 'Sessions used';

  @override
  String get membersExtendShort => 'Extend';

  @override
  String get membersLogVisit => 'Log Visit';

  @override
  String membersLogVisitSuccess(String name, int remaining, int total) {
    return 'Visit logged for $name. Remaining sessions: $remaining/$total';
  }

  @override
  String get membersRestoreBtn => 'Restore';

  @override
  String get membersPermanentDeleteBtn => 'Permanent Delete';

  @override
  String get membersPermanentDeleteTitle => 'Permanent Delete?';

  @override
  String membersPermanentDeleteDesc(String name) {
    return 'Member $name and associated history will be deleted permanently.';
  }

  @override
  String get membersVisitHistory => 'Visit History';

  @override
  String get membersSendWhatsapp => 'Send WhatsApp';

  @override
  String get membersActivate => 'Activate';

  @override
  String get membersSuspend => 'Suspend';

  @override
  String get membersEmptyTitle => 'No members found';

  @override
  String get membersEmptyDesc =>
      'No members match your search or filters. Try adjusting your filter or add a new member.';

  @override
  String get membersStatusActive => 'Active';

  @override
  String get membersStatusExpired => 'Expired';

  @override
  String get membersStatusSuspended => 'Suspended';

  @override
  String get membersStatusArchived => 'Archived';

  @override
  String get pkgAutocompleteHint => 'Type package name or price...';

  @override
  String get pkgAutocompleteEmpty => 'No matching package found';

  @override
  String get pkgAutocompleteChange => 'Change';

  @override
  String get memberSetPasswordLabel => 'Set Password (Optional)';

  @override
  String get memberSetPasswordHint => 'Leave empty to set via email';

  @override
  String get memberNoPackageOption => 'No Package (Add-On Services Only)';

  @override
  String get memberPromoCodeLabel => 'Promo Code';

  @override
  String get memberApplyPromoBtn => 'Apply';

  @override
  String get memberPromoInvalid => 'Invalid promo code';

  @override
  String get memberPromoDiscountLabel => 'Promo Discount';

  @override
  String get memberPaymentCash => 'Cash';

  @override
  String get memberPaymentTransfer => 'Bank Transfer';

  @override
  String get memberPaymentCard => 'Debit / Credit Card';

  @override
  String get memberSalesRepLabel =>
      'Sales Consultant / Closing Staff (Optional)';

  @override
  String get memberNoSalesRep => 'No Sales Rep (Walk-in / Direct)';

  @override
  String get memberAddonsSection => 'Add-On & Rental Services';

  @override
  String get memberAddonFreeIncluded => 'Free (Included in Package)';

  @override
  String memberAddonDiscountPrice(String price) {
    return 'Discount: Rp $price';
  }

  @override
  String get memberAddonRentalNotesHint => 'Rental notes (e.g. Shoe size 42)';

  @override
  String get memberAddonServiceNotesHint => 'Service notes...';

  @override
  String get memberBillSummaryTitle => 'CASHIER PAYMENT SUMMARY';

  @override
  String get memberRegistrationFeeLabel => 'Registration Fee';

  @override
  String memberRegistrationFeePerPerson(int count) {
    return '$count person(s)';
  }

  @override
  String get memberRegistrationFeePerPkg => '1x per package';

  @override
  String get memberTotalReceivedLabel => 'Total Received';

  @override
  String memberExtendModeSwitch(int days) {
    return 'Extend Active Days (+$days Days)';
  }

  @override
  String memberExtendModeDesc(String price) {
    return 'Extend remaining visit validity for Rp $price';
  }

  @override
  String get memberRenewSuccess => 'Membership renewed successfully';

  @override
  String get memberImportPriceOverride => 'Override Price Manually';

  @override
  String get memberImportManualPrice => 'Manual Price (Rp)';

  @override
  String get memberImportSkipVerify => 'Skip Email Verification';

  @override
  String get memberImportRecordTx => 'Record Financial Transaction';

  @override
  String get memberImportTxDate => 'Transaction Date';

  @override
  String get memberImportPickDate => 'Pick Date';

  @override
  String get memberImportSuccess => 'Existing member imported successfully';

  @override
  String get memberStartDateLabel => 'Membership Start Date';

  @override
  String get memberStartDateToday => 'Today';

  @override
  String get memberValidityPeriod => 'Validity Period';

  @override
  String get memberStatusScheduled => 'Scheduled';

  @override
  String get memberActiveTodayChip => 'Active Today';

  @override
  String memberScheduledStartHint(String date, int days) {
    return 'Membership will activate and allow check-in starting $date (in $days day(s)).';
  }

  @override
  String get memberActiveTodayHint =>
      'Membership activates immediately and allows check-in today.';

  @override
  String get memberStartDatePastError =>
      'Membership start date cannot be earlier than today.';

  @override
  String get sessionReplacedNotice =>
      'Your session ended because this account was signed in on another device.';
}
