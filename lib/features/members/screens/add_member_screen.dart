import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/api_repository.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/dashboard/providers/dashboard_providers.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/error_handler.dart';
import '../../../shared/utils/format.dart';
import '../../../shared/widgets/package_autocomplete_field.dart';

class PartnerMemberData {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController memberIdCtrl = TextEditingController();
  final TextEditingController rfidCtrl = TextEditingController();
  final TextEditingController addressCtrl = TextEditingController();
  Uint8List? imageBytes;
  String? base64Image;
  bool generatingId = false;

  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    memberIdCtrl.dispose();
    rfidCtrl.dispose();
    addressCtrl.dispose();
  }

  Map<String, dynamic> toJson() => {
        'name': nameCtrl.text.trim(),
        'phone': phoneCtrl.text.trim(),
        'email': emailCtrl.text.trim(),
        if (memberIdCtrl.text.isNotEmpty) 'memberId': memberIdCtrl.text.trim(),
        if (rfidCtrl.text.isNotEmpty) 'rfidCardUid': rfidCtrl.text.trim(),
        if (addressCtrl.text.isNotEmpty) 'address': addressCtrl.text.trim(),
        if (base64Image != null) 'memberPhoto': base64Image,
      };
}

class _SelectedAddOnState {
  _SelectedAddOnState({
    required this.addOnId,
    required this.name,
    required this.type,
    required this.basePrice,
    required this.pricingMode,
    required this.isFree,
    required this.paidAmount,
  });

  final int addOnId;
  final String name;
  final String type;
  final int basePrice;
  String pricingMode; // 'FREE' | 'DISCOUNTED' | 'REGULAR'
  bool isFree;
  int paidAmount;
  String notes = '';

  Map<String, dynamic> toPayload() => {
        'addOnId': addOnId,
        'notes': notes.trim().isEmpty ? null : notes.trim(),
        'isIncluded': isFree,
        'paidAmount': paidAmount,
      };
}

class _AppliedPromoState {
  _AppliedPromoState({
    required this.code,
    required this.discountType,
    required this.discountValue,
    required this.discountAmount,
    required this.bonusPtSessions,
    this.trainerId,
  });

  final String code;
  final String discountType;
  final int discountValue;
  int discountAmount;
  final int bonusPtSessions;
  final int? trainerId;
}

class AddMemberScreen extends ConsumerStatefulWidget {
  const AddMemberScreen({super.key});
  @override
  ConsumerState<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends ConsumerState<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _memberIdCtrl = TextEditingController();
  final _rfidCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _promoCtrl = TextEditingController();

  List<MembershipPackage> _packages = [];
  List<Member> _allMembers = [];
  List<Trainer> _trainers = [];
  List<Map<String, dynamic>> _salesReps = [];
  List<Map<String, dynamic>> _availableAddOns = [];

  int? _selectedPkg;
  bool _noPackageMode = false;
  int? _selectedTrainerId;
  int? _selectedSalesRepId;
  String _paymentMethod = 'Cash';
  DateTime _startDate = () {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }();
  final List<PartnerMemberData> _partners = [];
  final Map<int, _SelectedAddOnState> _selectedAddOns = {};

  _AppliedPromoState? _appliedPromo;
  bool _validatingPromo = false;
  String? _promoError;

  bool _loading = false;
  bool _pkgLoading = true;
  bool _generatingId = false;
  GymSettings _settings = const GymSettings();

  Uint8List? _imageBytes;
  String? _base64Image;
  bool _isSharedPhone = false;
  int? _referenceMemberId;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _memberIdCtrl.dispose();
    _rfidCtrl.dispose();
    _addressCtrl.dispose();
    _passwordCtrl.dispose();
    _promoCtrl.dispose();
    for (final p in _partners) {
      p.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchData() async {
    final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
    if (gymId == null) {
      setState(() => _pkgLoading = false);
      return;
    }
    try {
      final repo = ref.read(apiRepositoryProvider);
      final results = await Future.wait([
        repo.getPackages(gymId),
        repo.getGymSettings(gymId).catchError((_) => const GymSettings()),
        repo.getMembers(gymId, limit: 1000).catchError((_) => <Member>[]),
        repo.getTrainers(gymId).catchError((_) => <Map<String, dynamic>>[]),
        repo.generateMemberId(gymId).catchError((_) => ''),
        repo.getSalesStaff(gymId).catchError((_) => <Map<String, dynamic>>[]),
        repo.getAddonServices(gymId).catchError((_) => <Map<String, dynamic>>[]),
      ]);
      if (!mounted) return;
      final rawAddOns = results[6] as List<Map<String, dynamic>>;
      setState(() {
        _packages = results[0] as List<MembershipPackage>;
        _settings = results[1] as GymSettings;
        _allMembers = results[2] as List<Member>;
        final trainerData = results[3] as List<Map<String, dynamic>>;
        _trainers = trainerData.map((t) => Trainer.fromJson(t)).toList();
        final generated = results[4] as String;
        if (_memberIdCtrl.text.trim().isEmpty && generated.isNotEmpty) {
          _memberIdCtrl.text = generated;
        }
        _salesReps = results[5] as List<Map<String, dynamic>>;
        _availableAddOns = rawAddOns
            .where((a) => a['isActive'] != false)
            .toList();
        _pkgLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _pkgLoading = false);
    }
  }

  Future<void> _generateId() async {
    final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
    if (gymId == null) return;
    setState(() => _generatingId = true);
    try {
      final id = await ref.read(apiRepositoryProvider).generateMemberId(gymId);
      _memberIdCtrl.text = id;
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        final lang = Localizations.localeOf(context).languageCode;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.memberGenerateIdError(ErrorHandler.parse(e, languageCode: lang))),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _generatingId = false);
    }
  }

  Future<void> _generatePartnerId(PartnerMemberData partner) async {
    final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
    if (gymId == null) return;
    setState(() => partner.generatingId = true);
    try {
      final id = await ref.read(apiRepositoryProvider).generateMemberId(gymId);
      partner.memberIdCtrl.text = id;
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        final lang = Localizations.localeOf(context).languageCode;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.memberGenerateIdError(ErrorHandler.parse(e, languageCode: lang))),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => partner.generatingId = false);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 70,
      );
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _base64Image = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        });
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.memberPickImageError('$e')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _pickPartnerImage(PartnerMemberData partner, ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 70,
      );
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          partner.imageBytes = bytes;
          partner.base64Image = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        });
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.memberPickImageError('$e')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showPhotoSourceBottomSheet({PartnerMemberData? partner}) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: AppColors.accent),
              title: Text(l10n.commonCamera, style: const TextStyle(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                if (partner != null) {
                  _pickPartnerImage(partner, ImageSource.camera);
                } else {
                  _pickImage(ImageSource.camera);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: AppColors.accent),
              title: Text(l10n.commonGallery, style: const TextStyle(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                if (partner != null) {
                  _pickPartnerImage(partner, ImageSource.gallery);
                } else {
                  _pickImage(ImageSource.gallery);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  MembershipPackage? get _selectedPkgObj {
    if (_noPackageMode || _selectedPkg == null) return null;
    for (final p in _packages) {
      if (p.id == _selectedPkg) return p;
    }
    return null;
  }

  void _syncSelectedAddOnsForPackage(MembershipPackage? pkg) {
    for (final entry in _selectedAddOns.entries) {
      final item = entry.value;
      final pao = pkg?.includedAddOns
          .cast<PackageIncludedAddOn?>()
          .firstWhere((a) => a?.addOnId == item.addOnId, orElse: () => null);
      if (pao != null && pkg != null) {
        item.pricingMode = pao.pricingMode;
        item.isFree = pao.pricingMode == 'FREE';
        item.paidAmount = item.isFree
            ? 0
            : (pao.pricingMode == 'DISCOUNTED'
                ? (pao.discountedPrice ?? 0)
                : item.basePrice);
      } else {
        item.pricingMode = 'REGULAR';
        item.isFree = false;
        item.paidAmount = item.basePrice;
      }
    }
  }

  void _recalculatePromoDiscount(MembershipPackage? pkg) {
    final promo = _appliedPromo;
    if (promo == null) return;
    final packagePrice = pkg?.price ?? 0;
    if (promo.discountType == 'PERCENTAGE') {
      promo.discountAmount = (packagePrice * (promo.discountValue / 100)).round();
    } else {
      promo.discountAmount =
          promo.discountValue > packagePrice ? packagePrice : promo.discountValue;
    }
  }

  void _onPackageSelected(int? pkgId, {required bool hasPtFeature}) {
    final List<PartnerMemberData> newlyAdded = [];
    setState(() {
      _noPackageMode = pkgId == null;
      _selectedPkg = pkgId;
      final pkg = _selectedPkgObj;

      final targetPartners =
          (pkg != null && pkg.isGroupPackage) ? pkg.memberCapacity - 1 : 0;
      while (_partners.length < targetPartners) {
        final p = PartnerMemberData();
        _partners.add(p);
        newlyAdded.add(p);
      }
      while (_partners.length > targetPartners) {
        _partners.removeLast().dispose();
      }

      final needsPt = (pkg != null && pkg.hasPtSessionsFor(hasPtFeature)) ||
          (hasPtFeature && (_appliedPromo?.bonusPtSessions ?? 0) > 0);
      if (!needsPt) {
        _selectedTrainerId = null;
      }

      _syncSelectedAddOnsForPackage(pkg);
      _recalculatePromoDiscount(pkg);
    });
    for (final partner in newlyAdded) {
      _generatePartnerId(partner);
    }
  }

  void _toggleAddOn(Map<String, dynamic> addon) {
    final id = (addon['id'] as num?)?.toInt() ?? 0;
    if (id <= 0) return;
    setState(() {
      if (_selectedAddOns.containsKey(id)) {
        _selectedAddOns.remove(id);
      } else {
        final basePrice = (addon['price'] as num?)?.toInt() ?? 0;
        final pkg = _selectedPkgObj;
        final pao = pkg?.includedAddOns
            .cast<PackageIncludedAddOn?>()
            .firstWhere((a) => a?.addOnId == id, orElse: () => null);
        final pricingMode = pao?.pricingMode ?? 'REGULAR';
        final isFree = pao != null && pricingMode == 'FREE';
        final paidAmount = isFree
            ? 0
            : (pao != null && pricingMode == 'DISCOUNTED'
                ? (pao.discountedPrice ?? 0)
                : basePrice);
        _selectedAddOns[id] = _SelectedAddOnState(
          addOnId: id,
          name: addon['name'] as String? ?? '',
          type: addon['type'] as String? ?? 'RENTAL',
          basePrice: basePrice,
          pricingMode: pao != null ? pricingMode : 'REGULAR',
          isFree: isFree,
          paidAmount: paidAmount,
        );
      }
    });
  }

  Future<void> _applyPromo() async {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    final code = _promoCtrl.text.trim();
    final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
    if (code.isEmpty || gymId == null) return;

    setState(() {
      _validatingPromo = true;
      _promoError = null;
    });
    try {
      final pkg = _selectedPkgObj;
      final res = await ref.read(apiRepositoryProvider).validatePromotion(
            code: code,
            gymId: gymId,
            packageId: pkg?.id,
            amount: pkg?.price ?? 0,
            purchaseType: 'NEW_MEMBER',
          );
      if (!mounted) return;
      if (res['valid'] == true && res['promotion'] is Map) {
        final promoMap = Map<String, dynamic>.from(res['promotion'] as Map);
        final trainerId = (res['trainerId'] as num?)?.toInt();
        setState(() {
          _appliedPromo = _AppliedPromoState(
            code: promoMap['code'] as String? ?? code.toUpperCase(),
            discountType: promoMap['discountType'] as String? ?? 'FIXED',
            discountValue: (promoMap['discountValue'] as num?)?.toInt() ?? 0,
            discountAmount: (res['discountAmount'] as num?)?.toInt() ?? 0,
            bonusPtSessions: (res['bonusPtSessions'] as num?)?.toInt() ?? 0,
            trainerId: trainerId,
          );
          if (trainerId != null) {
            _selectedTrainerId = trainerId;
          }
        });
      } else {
        setState(() {
          _promoError = res['message'] as String? ?? l10n.memberPromoInvalid;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _promoError = ErrorHandler.parse(e, languageCode: langCode);
      });
    } finally {
      if (mounted) setState(() => _validatingPromo = false);
    }
  }

  bool _canSubmit({required bool hasPtFeature}) {
    if (_loading) return false;
    if (_nameCtrl.text.trim().isEmpty) return false;
    if (_settings.requireMemberId && _memberIdCtrl.text.trim().isEmpty) {
      return false;
    }

    if (_isSharedPhone) {
      if (_referenceMemberId == null) return false;
    } else {
      if (_settings.mandatoryContact == 'email' &&
          _emailCtrl.text.trim().isEmpty) {
        return false;
      }
      if (_settings.mandatoryContact == 'phone' &&
          _phoneCtrl.text.trim().isEmpty) {
        return false;
      }
    }

    if (_addressCtrl.text.trim().isEmpty) return false;

    if (_noPackageMode) {
      if (_selectedAddOns.isEmpty) return false;
    } else {
      if (_selectedPkg == null) return false;
    }

    final pkg = _selectedPkgObj;
    final needsPt = hasPtFeature &&
        ((pkg != null && pkg.hasPtSessionsFor(hasPtFeature)) ||
            (_appliedPromo?.bonusPtSessions ?? 0) > 0);
    if (needsPt &&
        _appliedPromo?.trainerId == null &&
        _selectedTrainerId == null) {
      return false;
    }

    for (final p in _partners) {
      if (p.nameCtrl.text.trim().isEmpty) return false;
      if (_settings.requireMemberId && p.memberIdCtrl.text.trim().isEmpty) {
        return false;
      }
      if (!_isSharedPhone) {
        if (_settings.mandatoryContact == 'email' &&
            p.emailCtrl.text.trim().isEmpty) {
          return false;
        }
        if (_settings.mandatoryContact == 'phone' &&
            p.phoneCtrl.text.trim().isEmpty) {
          return false;
        }
      }
    }

    return true;
  }

  DateTime _todayDateOnly() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> _pickStartDate() async {
    final today = _todayDateOnly();
    final safeInitial = _startDate.isBefore(today) ? today : _startDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: safeInitial,
      firstDate: today,
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _startDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  DateTime _computePreviewEndDate(
    DateTime startDate,
    MembershipPackage? pkg, {
    required bool hasSessionPackages,
  }) {
    if (pkg == null) {
      return startDate.add(const Duration(days: 30));
    }
    final isPerVisit = pkg.type == 'SESSION' && !hasSessionPackages;
    if (isPerVisit) {
      return startDate;
    }
    if (pkg.type == 'SESSION') {
      return startDate.add(
        Duration(days: pkg.durationMonths > 0 ? pkg.durationMonths * 30 - 1 : 1),
      );
    }
    if (pkg.type == 'WEEK') {
      final weeks = pkg.durationMonths > 0 ? pkg.durationMonths : 1;
      return startDate.add(Duration(days: weeks * 7 - 1));
    }
    final months = pkg.durationMonths > 0 ? pkg.durationMonths : 1;
    return startDate.add(Duration(days: months * 30 - 1));
  }

  Future<void> _submit({required bool hasPtFeature}) async {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_startDate.isBefore(_todayDateOnly())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.memberStartDatePastError),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_settings.requireMemberId && _memberIdCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.memberIdRequired)),
      );
      return;
    }
    if (!_noPackageMode && _selectedPkg == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.memberSelectPackageError)),
      );
      return;
    }
    if (_noPackageMode && _selectedAddOns.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.memberSelectPackageError)),
      );
      return;
    }

    final pkg = _selectedPkgObj;
    final needsPt = hasPtFeature &&
        ((pkg != null && pkg.hasPtSessionsFor(hasPtFeature)) ||
            (_appliedPromo?.bonusPtSessions ?? 0) > 0);
    if (needsPt && _appliedPromo?.trainerId == null && _selectedTrainerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.memberPtRequiredError),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    for (int i = 0; i < _partners.length; i++) {
      final p = _partners[i];
      if (p.nameCtrl.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.memberPartnerNameRequired(i + 1)),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }

    final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
    if (gymId == null) return;
    setState(() => _loading = true);
    try {
      await ref.read(apiRepositoryProvider).createMember(gymId, {
        'name': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
        if (_memberIdCtrl.text.isNotEmpty) 'memberId': _memberIdCtrl.text.trim(),
        if (_rfidCtrl.text.isNotEmpty) 'rfidCardUid': _rfidCtrl.text.trim(),
        if (_passwordCtrl.text.isNotEmpty) 'password': _passwordCtrl.text,
        'packageId': _noPackageMode ? 0 : _selectedPkg,
        'startDate': DateFormat('yyyy-MM-dd').format(_startDate),
        'paymentMethod': _paymentMethod,
        if (_appliedPromo != null) 'promoCode': _appliedPromo!.code,
        if (hasPtFeature && _selectedTrainerId != null)
          'selectedTrainerId': _selectedTrainerId,
        if (_selectedSalesRepId != null) 'salesRepId': _selectedSalesRepId,
        if (_base64Image != null) 'memberPhoto': _base64Image,
        'isSharedPhone': _isSharedPhone,
        if (_isSharedPhone && _referenceMemberId != null)
          'referenceMemberId': _referenceMemberId,
        if (_partners.isNotEmpty)
          'additionalMembers': _partners.map((p) => p.toJson()).toList(),
        if (_selectedAddOns.isNotEmpty)
          'addOns': _selectedAddOns.values.map((a) => a.toPayload()).toList(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.memberAddedSuccess),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ErrorHandler.parse(e, languageCode: langCode)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authProvider).valueOrNull;
    final gyms = ref.watch(myGymsProvider).valueOrNull ?? const <GymSimple>[];
    final features = AccessControl.resolveActiveFeatures(
      admin: authState?.admin,
      gyms: gyms,
      activeGymId: authState?.activeGymId,
    );
    final hasPtFeature = AccessControl.hasPtFeature(features);
    final hasGateAccess = AccessControl.hasGateAccessFeature(features);
    final hasSessionPackages = features?.contains('session_packages') ?? false;
    final primary = Theme.of(context).colorScheme.primary;

    final emailRequired = _settings.mandatoryContact == 'email';
    final phoneRequired = _settings.mandatoryContact == 'phone';
    final selectedPkgObj = _selectedPkgObj;
    final showPtSection = hasPtFeature &&
        ((selectedPkgObj != null && selectedPkgObj.hasPtSessionsFor(hasPtFeature)) ||
            (_appliedPromo?.bonusPtSessions ?? 0) > 0);

    final packagePrice = selectedPkgObj?.price ?? 0;
    final discount = _appliedPromo?.discountAmount ?? 0;
    final effectivePkgPrice = (packagePrice - discount).clamp(0, packagePrice);
    final totalNewMembers = 1 + _partners.length;
    int totalRegFee = 0;
    if (selectedPkgObj != null &&
        selectedPkgObj.hasRegistrationFee &&
        _settings.registrationFee > 0) {
      totalRegFee = selectedPkgObj.registrationFeeMode == 'PER_PACKAGE'
          ? _settings.registrationFee
          : totalNewMembers * _settings.registrationFee;
    }
    final totalAddOnsAmount = _selectedAddOns.values.fold<int>(
      0,
      (sum, item) => sum + (item.isFree ? 0 : item.paidAmount),
    );
    final grandTotal = effectivePkgPrice + totalRegFee + totalAddOnsAmount;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.memberAddTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── INFORMASI MEMBER ──
            _section(l10n.memberInfoSection, [
              _label(l10n.memberFullNameLabel),
              TextFormField(
                controller: _nameCtrl,
                style: const TextStyle(color: AppColors.textPrimary),
                validator: (v) => v!.isEmpty ? l10n.memberNameRequired : null,
                decoration: InputDecoration(hintText: l10n.memberFullNameHint),
              ),
              const SizedBox(height: 14),

              _label(
                '${l10n.memberIdLabel}${_settings.requireMemberId ? ' *' : ' (${l10n.commonOptional})'}',
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _memberIdCtrl,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: InputDecoration(hintText: l10n.memberIdHint),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _generatingId ? null : _generateId,
                    child: _generatingId
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                        : Text(l10n.commonAuto),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              if (hasGateAccess) ...[
                _label(l10n.memberRfidLabel),
                TextFormField(
                  controller: _rfidCtrl,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(hintText: l10n.memberRfidHint),
                ),
                const SizedBox(height: 14),
              ],

              Row(
                children: [
                  Checkbox(
                    value: _isSharedPhone,
                    activeColor: primary,
                    checkColor: Colors.black,
                    onChanged: (val) {
                      setState(() {
                        _isSharedPhone = val ?? false;
                        if (!_isSharedPhone) {
                          _referenceMemberId = null;
                          _emailCtrl.clear();
                          _phoneCtrl.clear();
                        }
                      });
                    },
                  ),
                  Expanded(
                    child: Text(
                      l10n.memberSharedContactLabel,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              if (_isSharedPhone) ...[
                _label(l10n.memberRefMemberLabel),
                Autocomplete<Member>(
                  displayStringForOption: (Member option) =>
                      '${option.name} (${option.phone ?? l10n.memberNoPhone})',
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    if (textEditingValue.text.isEmpty) return _allMembers;
                    return _allMembers.where((Member option) {
                      return option.name
                              .toLowerCase()
                              .contains(textEditingValue.text.toLowerCase()) ||
                          (option.phone ?? '').contains(textEditingValue.text);
                    });
                  },
                  onSelected: (Member selection) {
                    setState(() {
                      _referenceMemberId = selection.id;
                      _emailCtrl.text = selection.email;
                      _phoneCtrl.text = selection.phone ?? '';
                    });
                  },
                  optionsViewBuilder: (context, onSelected, options) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        color: AppColors.surface,
                        elevation: 4.0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width - 64,
                          height: 200,
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: options.length,
                            itemBuilder: (BuildContext context, int index) {
                              final option = options.elementAt(index);
                              return InkWell(
                                onTap: () => onSelected(option),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        option.name,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        option.phone ?? l10n.memberNoPhone,
                                        style: const TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                  fieldViewBuilder: (
                    context,
                    textEditingController,
                    focusNode,
                    onFieldSubmitted,
                  ) {
                    return TextFormField(
                      controller: textEditingController,
                      focusNode: focusNode,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: l10n.memberRefMemberHint,
                      ),
                      validator: (v) => _isSharedPhone && _referenceMemberId == null
                          ? l10n.memberRefMemberRequired
                          : null,
                    );
                  },
                ),
                const SizedBox(height: 14),
              ],

              _label(
                '${l10n.memberEmailLabel}${emailRequired ? ' *' : ' (${l10n.commonOptional})'}',
              ),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: AppColors.textPrimary),
                readOnly: _isSharedPhone,
                validator: emailRequired && !_isSharedPhone
                    ? (v) => v!.isEmpty ? l10n.memberEmailRequired : null
                    : null,
                decoration: InputDecoration(
                  hintText: emailRequired
                      ? 'john@email.com'
                      : '${l10n.memberEmailLabel} (${l10n.commonOptional})',
                ),
              ),
              const SizedBox(height: 14),

              _label(
                '${l10n.memberPhoneLabel}${phoneRequired ? ' *' : ' (${l10n.commonOptional})'}',
              ),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: AppColors.textPrimary),
                readOnly: _isSharedPhone,
                validator: phoneRequired && !_isSharedPhone
                    ? (v) => v!.isEmpty ? l10n.memberPhoneRequired : null
                    : null,
                decoration: InputDecoration(
                  hintText: phoneRequired
                      ? '08xxxxxxxxxx'
                      : '${l10n.memberPhoneLabel} (${l10n.commonOptional})',
                ),
              ),
              const SizedBox(height: 14),

              _label(l10n.memberAddressLabel),
              TextFormField(
                controller: _addressCtrl,
                maxLines: 2,
                style: const TextStyle(color: AppColors.textPrimary),
                validator: (v) => v!.isEmpty ? l10n.memberAddressRequired : null,
                decoration: InputDecoration(hintText: l10n.memberAddressHint),
              ),
              const SizedBox(height: 14),

              _label(l10n.memberSetPasswordLabel),
              TextFormField(
                controller: _passwordCtrl,
                obscureText: true,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(hintText: l10n.memberSetPasswordHint),
              ),
              const SizedBox(height: 14),

              _label(l10n.memberPhotoLabel),
              const SizedBox(height: 4),
              Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.surface,
                    backgroundImage:
                        _imageBytes != null ? MemoryImage(_imageBytes!) : null,
                    child: _imageBytes == null
                        ? const Icon(
                            Icons.person_rounded,
                            size: 40,
                            color: AppColors.textMuted,
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _showPhotoSourceBottomSheet(),
                          icon: const Icon(Icons.camera_alt_rounded, size: 18),
                          label: Text(l10n.memberChoosePhoto),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.card,
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.border),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.memberPhotoFormatHint,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ]),
            const SizedBox(height: 16),

            // ── PILIH PAKET MEMBERSHIP & PEMBAYARAN ──
            _section(l10n.memberSelectPackageSection, [
              if (_pkgLoading)
                Center(
                  child: CircularProgressIndicator(
                    color: primary,
                    strokeWidth: 2,
                  ),
                )
              else ...[
                if (_availableAddOns.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _onPackageSelected(
                        _noPackageMode
                            ? (_packages.isNotEmpty ? _packages.first.id : null)
                            : null,
                        hasPtFeature: hasPtFeature,
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            value: _noPackageMode,
                            activeColor: primary,
                            checkColor: Colors.black,
                            onChanged: (v) => _onPackageSelected(
                              (v ?? false)
                                  ? null
                                  : (_packages.isNotEmpty ? _packages.first.id : null),
                              hasPtFeature: hasPtFeature,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              l10n.memberNoPackageOption,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (!_noPackageMode) ...[
                  if (_packages.isEmpty)
                    Text(
                      l10n.memberNoPackages,
                      style: const TextStyle(color: AppColors.textMuted),
                    )
                  else
                    PackageAutocompleteField(
                      packages: _packages,
                      selectedPackageId: _selectedPkg,
                      hasPtFeature: hasPtFeature,
                      onSelected: (p) => _onPackageSelected(
                        p.id,
                        hasPtFeature: hasPtFeature,
                      ),
                    ),
                ],
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _label(l10n.memberStartDateLabel),
                    if (_startDate != _todayDateOnly())
                      GestureDetector(
                        onTap: () => setState(() => _startDate = _todayDateOnly()),
                        child: Text(
                          l10n.memberStartDateToday,
                          style: TextStyle(
                            color: primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                InkWell(
                  onTap: _pickStartDate,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          LucideIcons.calendar,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            DateFormat('dd MMM yyyy').format(_startDate),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(
                          LucideIcons.chevronDown,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
                Builder(
                  builder: (context) {
                    final today = _todayDateOnly();
                    final previewEnd = _computePreviewEndDate(
                      _startDate,
                      selectedPkgObj,
                      hasSessionPackages: hasSessionPackages,
                    );
                    final isFuture = _startDate.isAfter(today);
                    final startsInDays =
                        isFuture ? _startDate.difference(today).inDays : 0;
                    final startLabel = DateFormat('dd MMM yyyy').format(_startDate);
                    final endLabel = DateFormat('dd MMM yyyy').format(previewEnd);
                    final accent =
                        isFuture ? const Color(0xFF38BDF8) : const Color(0xFF22C55E);
                    return Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: accent.withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: accent.withAlpha(75)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${l10n.memberValidityPeriod}: $startLabel – $endLabel',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: accent.withAlpha(38),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  isFuture
                                      ? l10n.memberStatusScheduled
                                      : l10n.memberActiveTodayChip,
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isFuture
                                ? l10n.memberScheduledStartHint(
                                    startLabel,
                                    startsInDays,
                                  )
                                : l10n.memberActiveTodayHint,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],

              // Registration Fee Notice
              if (totalRegFee > 0 && selectedPkgObj != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: primary.withAlpha(22),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: primary.withAlpha(70)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.memberRegistrationFeeLabel,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                          Text(
                            selectedPkgObj.registrationFeeMode == 'PER_PACKAGE'
                                ? l10n.memberRegistrationFeePerPkg
                                : l10n.memberRegistrationFeePerPerson(totalNewMembers),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Rp ${formatPrice(totalRegFee)}',
                        style: TextStyle(
                          color: primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Promo Code
              if (!_noPackageMode && _packages.isNotEmpty) ...[
                const SizedBox(height: 16),
                _label(l10n.memberPromoCodeLabel),
                if (_appliedPromo == null)
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _promoCtrl,
                          textCapitalization: TextCapitalization.characters,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontFamily: 'monospace',
                          ),
                          decoration: const InputDecoration(hintText: 'PROMO12PT'),
                          onChanged: (_) {
                            if (_promoError != null) {
                              setState(() => _promoError = null);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: _validatingPromo ? null : _applyPromo,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border),
                          minimumSize: const Size(0, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: _validatingPromo
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(l10n.memberApplyPromoBtn),
                      ),
                    ],
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: primary.withAlpha(24),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: primary),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _appliedPromo!.code,
                                style: TextStyle(
                                  color: primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              if (_appliedPromo!.discountAmount > 0)
                                Text(
                                  '${l10n.memberPromoDiscountLabel}: Rp ${formatPrice(_appliedPromo!.discountAmount)}',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 12,
                                  ),
                                ),
                              if (_appliedPromo!.bonusPtSessions > 0)
                                Text(
                                  l10n.memberPtBonusSummary(_appliedPromo!.bonusPtSessions),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          color: AppColors.textSecondary,
                          onPressed: () => setState(() {
                            _appliedPromo = null;
                            _promoCtrl.clear();
                            _promoError = null;
                          }),
                        ),
                      ],
                    ),
                  ),
                if (_promoError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _promoError!,
                    style: const TextStyle(color: AppColors.error, fontSize: 12),
                  ),
                ],
              ],

              // Payment Method
              const SizedBox(height: 16),
              _label(l10n.memberPaymentMethodLabel),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _paymentMethod,
                    dropdownColor: AppColors.surface,
                    isExpanded: true,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                    items: [
                      DropdownMenuItem(value: 'Cash', child: Text(l10n.memberPaymentCash)),
                      DropdownMenuItem(
                        value: 'Transfer',
                        child: Text(l10n.memberPaymentTransfer),
                      ),
                      const DropdownMenuItem(value: 'QRIS', child: Text('QRIS')),
                      DropdownMenuItem(
                        value: 'Debit/Credit',
                        child: Text(l10n.memberPaymentCard),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _paymentMethod = v);
                    },
                  ),
                ),
              ),

              // Sales Rep
              if (_salesReps.isNotEmpty) ...[
                const SizedBox(height: 16),
                _label(l10n.memberSalesRepLabel),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int?>(
                      value: _selectedSalesRepId,
                      dropdownColor: AppColors.surface,
                      isExpanded: true,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                      items: [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text(
                            l10n.memberNoSalesRep,
                            style: const TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                        ..._salesReps.map((s) {
                          final sid = (s['id'] as num?)?.toInt();
                          final name = s['name'] as String? ?? '';
                          final role = (s['role'] as String? ?? 'STAFF').toUpperCase();
                          return DropdownMenuItem<int?>(
                            value: sid,
                            child: Text('$name ($role)'),
                          );
                        }),
                      ],
                      onChanged: (v) => setState(() => _selectedSalesRepId = v),
                    ),
                  ),
                ),
              ],

              // Add-On & Rental Selection
              if (_availableAddOns.isNotEmpty) ...[
                const SizedBox(height: 16),
                _label(l10n.memberAddonsSection),
                ..._availableAddOns.map((addon) {
                  final id = (addon['id'] as num?)?.toInt() ?? 0;
                  final name = addon['name'] as String? ?? '';
                  final type = addon['type'] as String? ?? 'RENTAL';
                  final basePrice = (addon['price'] as num?)?.toInt() ?? 0;
                  final selected = _selectedAddOns[id];
                  final isChecked = selected != null;
                  final pao = selectedPkgObj?.includedAddOns
                      .cast<PackageIncludedAddOn?>()
                      .firstWhere((a) => a?.addOnId == id, orElse: () => null);
                  final pricingMode = pao?.pricingMode ?? 'REGULAR';
                  final subtitle = pao != null && selectedPkgObj != null
                      ? (pricingMode == 'FREE'
                          ? l10n.memberAddonFreeIncluded
                          : pricingMode == 'DISCOUNTED'
                              ? l10n.memberAddonDiscountPrice(
                                  formatPrice(pao.discountedPrice ?? 0),
                                )
                              : 'Rp ${formatPrice(basePrice)}')
                      : 'Rp ${formatPrice(basePrice)}';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isChecked ? primary.withAlpha(16) : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isChecked ? primary : AppColors.borderSubtle,
                      ),
                    ),
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () => _toggleAddOn(addon),
                          child: Row(
                            children: [
                              Checkbox(
                                value: isChecked,
                                activeColor: primary,
                                checkColor: Colors.black,
                                onChanged: (_) => _toggleAddOn(addon),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      subtitle,
                                      style: TextStyle(
                                        color: pricingMode == 'FREE' && pao != null
                                            ? primary
                                            : AppColors.textSecondary,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isChecked) ...[
                          const SizedBox(height: 6),
                          TextFormField(
                            initialValue: selected.notes,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12.5,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: type == 'RENTAL'
                                  ? l10n.memberAddonRentalNotesHint
                                  : l10n.memberAddonServiceNotesHint,
                            ),
                            onChanged: (val) => selected.notes = val,
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ],

              // Cashier Payment Summary
              if (selectedPkgObj != null || _selectedAddOns.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.memberBillSummaryTitle,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _billRow(
                        selectedPkgObj?.name ?? l10n.membersNoPackage,
                        'Rp ${formatPrice(packagePrice)}',
                      ),
                      if (totalRegFee > 0)
                        _billRow(
                          l10n.memberRegistrationFeeLabel,
                          'Rp ${formatPrice(totalRegFee)}',
                          valueColor: primary,
                        ),
                      if (discount > 0)
                        _billRow(
                          '${l10n.memberPromoDiscountLabel} (${_appliedPromo?.code ?? ''})',
                          '- Rp ${formatPrice(discount)}',
                          valueColor: const Color(0xFF34D399),
                        ),
                      if (totalAddOnsAmount > 0)
                        _billRow(
                          'Add-On (${_selectedAddOns.length})',
                          'Rp ${formatPrice(totalAddOnsAmount)}',
                        ),
                      const Divider(color: AppColors.borderSubtle, height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.memberTotalReceivedLabel,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Rp ${formatPrice(grandTotal)}',
                            style: TextStyle(
                              color: primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 15.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 16),

            // ── PERSONAL TRAINER SELECTION ──
            if (showPtSection) ...[
              _section(l10n.memberSelectPtSection, [
                Row(
                  children: [
                    Icon(LucideIcons.dumbbell, size: 16, color: primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        selectedPkgObj?.type == 'PT'
                            ? l10n.memberPtPackageSummary(
                                selectedPkgObj?.totalSessions ?? 1,
                              )
                            : l10n.memberPtBonusSummary(
                                (selectedPkgObj?.bonusPtSessions ?? 0) +
                                    (_appliedPromo?.bonusPtSessions ?? 0),
                              ),
                        style: TextStyle(
                          color: primary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _label(l10n.memberPtAssignedLabel),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _selectedTrainerId,
                      dropdownColor: AppColors.surface,
                      isExpanded: true,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                      hint: Text(
                        l10n.memberPtHint,
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                      items: _trainers.map((t) {
                        return DropdownMenuItem<int>(
                          value: t.id,
                          child: Text(
                            '${t.name}${t.specialty != null && t.specialty!.isNotEmpty ? " (${t.specialty})" : ""}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        );
                      }).toList(),
                      onChanged: _appliedPromo?.trainerId != null
                          ? null
                          : (val) => setState(() => _selectedTrainerId = val),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
            ],

            // ── PARTNER CARDS WHEN CAPACITY > 1 ──
            if (_partners.isNotEmpty) ...[
              ...List.generate(_partners.length, (idx) {
                final partner = _partners[idx];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _section(l10n.memberPartnerHeading(idx + 1), [
                    Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: primary.withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: primary.withAlpha(60)),
                      ),
                      child: Row(
                        children: [
                          Icon(LucideIcons.users, size: 16, color: primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.memberPartnerBanner(
                                idx + 2,
                                selectedPkgObj?.name ?? 'Duo/Group',
                              ),
                              style: TextStyle(
                                color: primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _label(
                      '${l10n.memberPartnerIdLabel}${_settings.requireMemberId ? ' *' : ' (${l10n.commonOptional})'}',
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: partner.memberIdCtrl,
                            style: const TextStyle(color: AppColors.textPrimary),
                            decoration: InputDecoration(hintText: l10n.memberIdHint),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: partner.generatingId
                              ? null
                              : () => _generatePartnerId(partner),
                          child: partner.generatingId
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.black,
                                  ),
                                )
                              : Text(l10n.commonAuto),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _label(l10n.memberPartnerNameLabel),
                    TextFormField(
                      controller: partner.nameCtrl,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: l10n.memberPartnerNameHint,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _label(
                      '${l10n.memberPartnerPhoneLabel}${phoneRequired ? ' *' : ' (${l10n.commonOptional})'}',
                    ),
                    TextFormField(
                      controller: partner.phoneCtrl,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(hintText: '08xxxxxxxxxx'),
                    ),
                    const SizedBox(height: 14),
                    _label(
                      '${l10n.memberPartnerEmailLabel}${emailRequired ? ' *' : ' (${l10n.commonOptional})'}',
                    ),
                    TextFormField(
                      controller: partner.emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(hintText: 'partner@email.com'),
                    ),
                    const SizedBox(height: 14),
                    if (hasGateAccess) ...[
                      _label(l10n.memberRfidLabel),
                      TextFormField(
                        controller: partner.rfidCtrl,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(hintText: l10n.memberRfidHint),
                      ),
                      const SizedBox(height: 14),
                    ],
                    _label(
                      '${l10n.memberPartnerAddressLabel} (${l10n.commonOptional})',
                    ),
                    TextFormField(
                      controller: partner.addressCtrl,
                      maxLines: 2,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: l10n.memberPartnerAddressHint,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _label(l10n.memberPartnerPhotoLabel),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: AppColors.surface,
                          backgroundImage: partner.imageBytes != null
                              ? MemoryImage(partner.imageBytes!)
                              : null,
                          child: partner.imageBytes == null
                              ? const Icon(
                                  Icons.person_rounded,
                                  size: 36,
                                  color: AppColors.textMuted,
                                )
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                _showPhotoSourceBottomSheet(partner: partner),
                            icon: const Icon(Icons.camera_alt_rounded, size: 18),
                            label: Text(l10n.memberChoosePartnerPhoto),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.card,
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(color: AppColors.border),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ]),
                );
              }),
            ],

            const SizedBox(height: 8),

            ListenableBuilder(
              listenable: Listenable.merge([
                _nameCtrl,
                _memberIdCtrl,
                _emailCtrl,
                _phoneCtrl,
                _addressCtrl,
                for (final p in _partners) ...[
                  p.nameCtrl,
                  p.memberIdCtrl,
                  p.emailCtrl,
                  p.phoneCtrl,
                ],
              ]),
              builder: (context, _) {
                final canSave = _canSubmit(hasPtFeature: hasPtFeature);
                return SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      disabledBackgroundColor: AppColors.borderSubtle,
                      disabledForegroundColor: AppColors.textMuted,
                    ),
                    onPressed: canSave
                        ? () => _submit(hasPtFeature: hasPtFeature)
                        : null,
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                        : Text(l10n.memberSaveBtn),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _billRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      );
}
