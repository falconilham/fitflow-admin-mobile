import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/api_repository.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/dashboard/providers/dashboard_providers.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/error_handler.dart';
import '../../../shared/utils/format.dart';

/// Full-screen Add / Edit Membership Package page matching the polished web-mobile layout.
/// Returns `true` when saved, `'deleted'` when deleted, or `null` when cancelled.
class AddEditMembershipPackageScreen extends ConsumerStatefulWidget {
  const AddEditMembershipPackageScreen({
    super.key,
    this.existing,
  });

  final MembershipPackage? existing;

  @override
  ConsumerState<AddEditMembershipPackageScreen> createState() =>
      _AddEditMembershipPackageScreenState();
}

class _AddEditMembershipPackageScreenState
    extends ConsumerState<AddEditMembershipPackageScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _durationCtrl;
  late final TextEditingController _totalSessionsCtrl;
  late final TextEditingController _sessionDurationCtrl;
  late final TextEditingController _overstayTolCtrl;
  late final TextEditingController _overstayFeeCtrl;
  late final TextEditingController _overstayIntervalCtrl;
  late final TextEditingController _originalPriceCtrl;
  late final TextEditingController _bonusPtCtrl;
  late final TextEditingController _bonusDaysCtrl;
  late final TextEditingController _capacityCtrl;
  late final TextEditingController _extraMemberPriceCtrl;
  late final TextEditingController _quotaCtrl;

  late String _pkgType; // 'PERIOD' | 'WEEK' | 'SESSION'
  late bool _hasRegistrationFee;
  late String _registrationFeeMode; // 'PER_PERSON' | 'PER_PACKAGE'
  late String _applicableTo; // 'ALL' | 'NEW_ONLY' | 'EXISTING_ONLY'
  late String _groupPartnerType; // 'ANY' | 'NEW_ONLY' | 'EXISTING_ONLY'
  late bool _allowAddonMembers;
  late bool _isActive;

  bool _promoExpanded = false;
  bool _addonsExpanded = false;
  bool _saving = false;
  bool _deleting = false;

  List<Map<String, dynamic>> _availableAddons = const [];
  final Map<int, _SelectedAddonState> _selectedAddons = {};
  final Map<int, TextEditingController> _addonDiscountCtrls = {};

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _priceCtrl = TextEditingController(text: e != null ? '${e.price}' : '');
    _durationCtrl = TextEditingController(text: '${e?.durationMonths ?? 1}');
    _totalSessionsCtrl =
        TextEditingController(text: '${e?.totalSessions ?? 10}');
    _sessionDurationCtrl =
        TextEditingController(text: '${e?.sessionDuration ?? 60}');
    _overstayTolCtrl =
        TextEditingController(text: '${e?.overstayTolerance ?? 0}');
    _overstayFeeCtrl = TextEditingController(
      text: e != null && e.overstayFee > 0 ? '${e.overstayFee}' : '',
    );
    _overstayIntervalCtrl =
        TextEditingController(text: '${e?.overstayInterval ?? 30}');
    _originalPriceCtrl = TextEditingController(
      text: e?.originalPrice != null && e!.originalPrice! > 0
          ? '${e.originalPrice}'
          : '',
    );
    _bonusPtCtrl = TextEditingController(
      text: e != null && e.bonusPtSessions > 0 ? '${e.bonusPtSessions}' : '',
    );
    _bonusDaysCtrl = TextEditingController(
      text: e != null && e.bonusDays > 0 ? '${e.bonusDays}' : '',
    );
    _capacityCtrl = TextEditingController(text: '${e?.memberCapacity ?? 1}');
    _extraMemberPriceCtrl = TextEditingController(
      text: e?.addonPricePerMember != null && e!.addonPricePerMember! > 0
          ? '${e.addonPricePerMember}'
          : '',
    );
    _quotaCtrl = TextEditingController(
      text: e?.campaignQuota != null && e!.campaignQuota! > 0
          ? '${e.campaignQuota}'
          : '',
    );

    final rawType = e?.type ?? 'PERIOD';
    _pkgType = (rawType == 'WEEK' || rawType == 'SESSION') ? rawType : 'PERIOD';
    _hasRegistrationFee = e?.hasRegistrationFee ?? true;
    _registrationFeeMode = e?.registrationFeeMode ?? 'PER_PERSON';
    _applicableTo = e?.applicableTo ?? 'ALL';
    _groupPartnerType = e?.groupPartnerType ?? 'ANY';
    _allowAddonMembers = e?.allowAddonMembers ?? false;
    _isActive = e?.isActive ?? true;

    if (e != null) {
      _promoExpanded = (e.originalPrice ?? 0) > 0 ||
          e.bonusPtSessions > 0 ||
          e.bonusDays > 0 ||
          e.memberCapacity > 1 ||
          e.allowAddonMembers ||
          (e.campaignQuota ?? 0) > 0;
      for (final inc in e.includedAddOns) {
        _selectedAddons[inc.addOnId] = _SelectedAddonState(
          addOnId: inc.addOnId,
          pricingMode: inc.pricingMode,
        );
        _addonDiscountCtrls[inc.addOnId] = TextEditingController(
          text: inc.discountedPrice != null && inc.discountedPrice! > 0
              ? '${inc.discountedPrice}'
              : '',
        );
      }
      _addonsExpanded = e.includedAddOns.isNotEmpty;
    }

    // Re-render live card preview cleanly as fields change.
    for (final ctrl in [
      _nameCtrl,
      _priceCtrl,
      _originalPriceCtrl,
      _durationCtrl,
      _totalSessionsCtrl,
      _sessionDurationCtrl,
      _bonusPtCtrl,
      _bonusDaysCtrl,
      _capacityCtrl,
    ]) {
      ctrl.addListener(_onPreviewChanged);
    }

    _loadAddons();
  }

  void _onPreviewChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadAddons() async {
    final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
    if (gymId == null) return;
    try {
      final list = await ref.read(apiRepositoryProvider).getAddonServices(gymId);
      if (!mounted) return;
      setState(() {
        _availableAddons = list
            .where((a) => a['isActive'] != false)
            .toList(growable: false);
      });
    } catch (_) {
      // Optional section; safely ignore if gym doesn't use add-ons.
    }
  }

  @override
  void dispose() {
    for (final ctrl in [
      _nameCtrl,
      _descCtrl,
      _priceCtrl,
      _durationCtrl,
      _totalSessionsCtrl,
      _sessionDurationCtrl,
      _overstayTolCtrl,
      _overstayFeeCtrl,
      _overstayIntervalCtrl,
      _originalPriceCtrl,
      _bonusPtCtrl,
      _bonusDaysCtrl,
      _capacityCtrl,
      _extraMemberPriceCtrl,
      _quotaCtrl,
    ]) {
      ctrl.dispose();
    }
    for (final ctrl in _addonDiscountCtrls.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  int _parseInt(TextEditingController c, {int fallback = 0}) {
    return int.tryParse(c.text.trim()) ?? fallback;
  }

  int? _parseNullableInt(TextEditingController c) {
    final v = int.tryParse(c.text.trim());
    if (v == null || v <= 0) return null;
    return v;
  }

  Future<void> _submit({required bool hasPtFeature, required bool hasSessionPackages}) async {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;

    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _showError(l10n.pkgFormRequiredNameError);
      return;
    }
    final duration = _parseInt(_durationCtrl, fallback: 1);
    if (_pkgType == 'WEEK' && (duration < 1 || duration > 3)) {
      _showError(l10n.pkgFormWeeklyRangeError);
      return;
    }

    final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
    if (gymId == null) return;

    setState(() => _saving = true);
    try {
      final price = _parseInt(_priceCtrl, fallback: 0);
      final originalPrice = _parseNullableInt(_originalPriceCtrl);
      final capacity = _parseInt(_capacityCtrl, fallback: 1).clamp(1, 999);
      final bonusPt = hasPtFeature ? _parseInt(_bonusPtCtrl, fallback: 0) : 0;
      final bonusDays = _parseInt(_bonusDaysCtrl, fallback: 0);
      final totalSessions = _parseInt(_totalSessionsCtrl, fallback: 10).clamp(1, 9999);
      final sessionDuration = _parseInt(_sessionDurationCtrl, fallback: 60).clamp(5, 1440);

      final packageAddOns = _selectedAddons.entries.map((entry) {
        final ctrl = _addonDiscountCtrls[entry.key];
        final discountVal = ctrl != null ? int.tryParse(ctrl.text.trim()) : null;
        return {
          'addOnId': entry.key,
          'pricingMode': entry.value.pricingMode,
          if (entry.value.pricingMode == 'DISCOUNTED' && discountVal != null)
            'discountedPrice': discountVal,
        };
      }).toList();

      final payload = <String, dynamic>{
        'name': name,
        'type': _pkgType,
        'price': price,
        'durationMonths': _pkgType == 'SESSION' && !hasSessionPackages ? 0 : duration.clamp(1, 120),
        'description': _descCtrl.text.trim(),
        'hasRegistrationFee': _hasRegistrationFee,
        'registrationFeeMode': _registrationFeeMode,
        'applicableTo': _applicableTo,
        'isActive': _isActive,
        'originalPrice': originalPrice,
        'bonusPtSessions': bonusPt,
        'bonusDays': bonusDays,
        'memberCapacity': capacity,
        'groupPartnerType': capacity > 1 ? _groupPartnerType : 'ANY',
        'allowAddonMembers': _allowAddonMembers,
        'addonPricePerMember':
            _allowAddonMembers ? _parseNullableInt(_extraMemberPriceCtrl) : null,
        'campaignQuota': _parseNullableInt(_quotaCtrl),
        'packageAddOns': packageAddOns,
        if (_pkgType == 'SESSION') ...{
          'totalSessions': hasSessionPackages ? totalSessions : 1,
          'sessionDuration': sessionDuration,
          'overstayTolerance': _parseInt(_overstayTolCtrl, fallback: 0),
          'overstayFee': _parseInt(_overstayFeeCtrl, fallback: 0),
          'overstayInterval':
              _parseInt(_overstayIntervalCtrl, fallback: 30).clamp(1, 1440),
        },
      };

      final repo = ref.read(apiRepositoryProvider);
      if (_isEdit) {
        await repo.updatePackage(widget.existing!.id, payload);
      } else {
        await repo.createPackage(gymId, payload);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit ? l10n.pkgUpdatedSuccess : l10n.pkgCreatedSuccess),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop('saved');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showError(ErrorHandler.parse(e, languageCode: langCode));
    }
  }

  Future<void> _confirmAndDelete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.error.withAlpha(28),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.error.withAlpha(70)),
                    ),
                    child: const Icon(LucideIcons.trash2, color: AppColors.error, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.pkgDeleteTitle,
                      style: GoogleFonts.figtree(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.pkgDeleteDesc(existing.name),
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13.5, height: 1.45),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(l10n.commonCancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(l10n.commonDelete, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true) return;
    setState(() => _deleting = true);
    try {
      await ref.read(apiRepositoryProvider).deletePackage(existing.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pkgDeletedSuccess), backgroundColor: AppColors.success),
      );
      Navigator.of(context).pop('deleted');
    } catch (e) {
      if (!mounted) return;
      setState(() => _deleting = false);
      _showError(ErrorHandler.parse(e, languageCode: langCode));
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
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
    final hasSessionPackages = AccessControl.hasSessionPackagesFeature(features);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leadingWidth: 58,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 10, bottom: 10),
          child: InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(LucideIcons.arrowLeft, size: 18, color: AppColors.textPrimary),
            ),
          ),
        ),
        titleSpacing: 8,
        title: Row(
          children: [
            Flexible(
              child: Text(
                _isEdit ? l10n.pkgFormEditTitle : l10n.pkgFormAddTitle,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.figtree(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.accent.withAlpha(40),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                _isEdit ? l10n.pkgFormBadgeEdit : l10n.pkgFormBadgeNew,
                style: const TextStyle(
                  color: AppColors.accent,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (_isEdit)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: InkWell(
                  onTap: _deleting ? null : _confirmAndDelete,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.error.withAlpha(26),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.error.withAlpha(65)),
                    ),
                    child: _deleting
                        ? const Center(
                            child: SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.error),
                            ),
                          )
                        : const Icon(LucideIcons.trash2, size: 17, color: AppColors.error),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  Text(
                    _isEdit ? l10n.pkgFormEditSubtitle : l10n.pkgFormAddSubtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ── LIVE PREVIEW CARD ──
                  _buildLivePreviewCard(l10n, hasPtFeature, hasSessionPackages),
                  const SizedBox(height: 16),

                  // ── CARD 1: PACKAGE INFORMATION ──
                  _buildSectionCard(
                    icon: LucideIcons.package,
                    title: l10n.pkgFormInfoSection,
                    children: [
                      _externalLabel(l10n.pkgFormNameLabel, required: true),
                      TextFormField(
                        controller: _nameCtrl,
                        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                        decoration: _inputDeco(hint: l10n.pkgFormNameHint),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? l10n.pkgFormRequiredNameError : null,
                      ),
                      const SizedBox(height: 14),
                      _externalLabel(l10n.pkgFormTypeLabel),
                      const SizedBox(height: 4),
                      _buildTypeSegmentedPills(l10n, hasSessionPackages),
                      const SizedBox(height: 14),
                      _externalLabel(l10n.pkgFormDescLabel),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 3,
                        style: const TextStyle(color: AppColors.textPrimary, fontSize: 13.5),
                        decoration: _inputDeco(hint: l10n.pkgFormDescHint),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── CARD 2: PRICE & DURATION ──
                  _buildSectionCard(
                    icon: LucideIcons.wallet,
                    title: l10n.pkgFormPriceDurationSection,
                    children: [
                      if (_pkgType == 'PERIOD' || _pkgType == 'WEEK') ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _externalLabel(l10n.pkgFormPriceLabel, required: true),
                                  _buildCurrencyField(_priceCtrl),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _externalLabel(l10n.pkgFormDurationLabel, required: true),
                                  _buildUnitNumberField(
                                    controller: _durationCtrl,
                                    unit: _pkgType == 'WEEK'
                                        ? (_parseInt(_durationCtrl, fallback: 1) == 1
                                            ? l10n.pkgUnitWeekSingular
                                            : l10n.pkgUnitWeekPlural)
                                        : (_parseInt(_durationCtrl, fallback: 1) == 1
                                            ? l10n.pkgUnitMonthSingular
                                            : l10n.pkgUnitMonthPlural),
                                    validator: (v) {
                                      final n = int.tryParse((v ?? '').trim()) ?? 0;
                                      if (_pkgType == 'WEEK' && (n < 1 || n > 3)) {
                                        return l10n.pkgFormWeeklyRangeError;
                                      }
                                      if (n < 1) return '>= 1';
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _pkgType == 'WEEK'
                              ? l10n.pkgFormValidityWeekHelper
                              : l10n.pkgFormValidityMonthHelper,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                        ),
                      ] else if (_pkgType == 'SESSION' && hasSessionPackages) ...[
                        _externalLabel(l10n.pkgFormPriceLabel, required: true),
                        _buildCurrencyField(_priceCtrl),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _externalLabel(l10n.pkgFormTotalSessionsLabel, required: true),
                                  _buildNumberField(_totalSessionsCtrl, hint: '10'),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _externalLabel(l10n.pkgFormSessionDurationLabel),
                                  _buildNumberField(_sessionDurationCtrl, hint: '60'),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _externalLabel(l10n.pkgFormValidityMonthsLabel),
                        _buildUnitNumberField(
                          controller: _durationCtrl,
                          unit: _parseInt(_durationCtrl, fallback: 1) == 1
                              ? l10n.pkgUnitMonthSingular
                              : l10n.pkgUnitMonthPlural,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _externalLabel(l10n.pkgFormOverstayToleranceLabel),
                                  _buildNumberField(_overstayTolCtrl, hint: '0'),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _externalLabel(l10n.pkgFormOverstayFeeLabel),
                                  _buildCurrencyField(_overstayFeeCtrl),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _externalLabel(l10n.pkgFormOverstayIntervalLabel),
                                  _buildNumberField(_overstayIntervalCtrl, hint: '30'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        _externalLabel(l10n.pkgFormPriceLabel, required: true),
                        _buildCurrencyField(_priceCtrl),
                        const SizedBox(height: 6),
                        Text(
                          l10n.pkgFormPerVisitHelper,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                        ),
                      ],
                      const SizedBox(height: 14),

                      // Registration fee card
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () => setState(
                                () => _hasRegistrationFee = !_hasRegistrationFee,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: Checkbox(
                                      value: _hasRegistrationFee,
                                      activeColor: AppColors.accent,
                                      checkColor: Colors.black,
                                      onChanged: (v) => setState(
                                        () => _hasRegistrationFee = v ?? true,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      l10n.pkgFormApplyRegFee,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_hasRegistrationFee) ...[
                              const SizedBox(height: 10),
                              _externalLabel(l10n.pkgFormRegFeeModeLabel),
                              _buildDropdown<String>(
                                value: _registrationFeeMode,
                                items: [
                                  DropdownMenuItem(
                                    value: 'PER_PERSON',
                                    child: Text(l10n.pkgFormRegFeePerPerson),
                                  ),
                                  DropdownMenuItem(
                                    value: 'PER_PACKAGE',
                                    child: Text(l10n.pkgFormRegFeePerPackage),
                                  ),
                                ],
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _registrationFeeMode = v);
                                  }
                                },
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _registrationFeeMode == 'PER_PACKAGE'
                                    ? l10n.pkgFormRegFeePerPackageDesc
                                    : l10n.pkgFormRegFeePerPersonDesc,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11.5,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      _externalLabel(l10n.pkgFormApplicableToLabel),
                      _buildDropdown<String>(
                        value: _applicableTo,
                        items: [
                          DropdownMenuItem(
                            value: 'ALL',
                            child: Text(l10n.pkgFormApplicableAll),
                          ),
                          DropdownMenuItem(
                            value: 'NEW_ONLY',
                            child: Text(l10n.pkgFormApplicableNew),
                          ),
                          DropdownMenuItem(
                            value: 'EXISTING_ONLY',
                            child: Text(l10n.pkgFormApplicableExisting),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _applicableTo = v);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── CARD 3: PROMO & BUNDLING (EXPANDABLE) ──
                  _buildExpandableCard(
                    icon: LucideIcons.sparkles,
                    title: l10n.pkgFormPromoSection,
                    expanded: _promoExpanded,
                    onToggle: () => setState(() => _promoExpanded = !_promoExpanded),
                    children: [
                      _externalLabel(l10n.pkgFormOriginalPriceLabel),
                      _buildCurrencyField(_originalPriceCtrl),
                      const SizedBox(height: 12),
                      if (hasPtFeature)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _externalLabel(l10n.pkgFormBonusPtLabel),
                                  _buildNumberField(_bonusPtCtrl, hint: '0'),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _externalLabel(l10n.pkgFormBonusDaysLabel),
                                  _buildNumberField(_bonusDaysCtrl, hint: '0'),
                                ],
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _externalLabel(l10n.pkgFormBonusDaysLabel),
                        _buildNumberField(_bonusDaysCtrl, hint: '0'),
                      ],
                      const SizedBox(height: 12),
                      _externalLabel(l10n.pkgFormMemberCapacityLabel),
                      _buildNumberField(_capacityCtrl, hint: '1'),
                      const SizedBox(height: 4),
                      Text(
                        l10n.pkgFormMemberCapacityHelper,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                      ),
                      if (_parseInt(_capacityCtrl, fallback: 1) > 1) ...[
                        const SizedBox(height: 12),
                        _externalLabel(l10n.pkgFormPartnerCriteriaLabel),
                        _buildDropdown<String>(
                          value: _groupPartnerType,
                          items: [
                            DropdownMenuItem(
                              value: 'ANY',
                              child: Text(l10n.pkgFormPartnerAny),
                            ),
                            DropdownMenuItem(
                              value: 'NEW_ONLY',
                              child: Text(l10n.pkgFormPartnerNew),
                            ),
                            DropdownMenuItem(
                              value: 'EXISTING_ONLY',
                              child: Text(l10n.pkgFormPartnerExisting),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _groupPartnerType = v);
                          },
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.pkgFormAllowExtraMembers,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Switch(
                            value: _allowAddonMembers,
                            activeThumbColor: AppColors.accent,
                            onChanged: (v) => setState(() => _allowAddonMembers = v),
                          ),
                        ],
                      ),
                      if (_allowAddonMembers) ...[
                        const SizedBox(height: 8),
                        _externalLabel(l10n.pkgFormExtraMemberPriceLabel),
                        _buildCurrencyField(_extraMemberPriceCtrl),
                      ],
                      const SizedBox(height: 12),
                      _externalLabel(l10n.pkgFormCampaignQuotaLabel),
                      _buildNumberField(
                        _quotaCtrl,
                        hint: l10n.pkgFormCampaignQuotaHint,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── CARD 4: ADD-ONS & RENTALS (WHEN AVAILABLE) ──
                  if (_availableAddons.isNotEmpty) ...[
                    _buildExpandableCard(
                      icon: LucideIcons.gift,
                      title: l10n.pkgFormAddonsSection,
                      expanded: _addonsExpanded,
                      onToggle: () => setState(() => _addonsExpanded = !_addonsExpanded),
                      children: _availableAddons.map((addon) {
                        final id = (addon['id'] as num?)?.toInt() ?? 0;
                        final name = addon['name'] as String? ?? '';
                        final price = (addon['price'] as num?)?.toInt() ?? 0;
                        final selected = _selectedAddons[id];
                        final isSelected = selected != null;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.accent.withAlpha(18)
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.accent.withAlpha(90)
                                  : AppColors.borderSubtle,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                onTap: () => _toggleAddon(id),
                                child: Row(
                                  children: [
                                    Checkbox(
                                      value: isSelected,
                                      activeColor: AppColors.accent,
                                      checkColor: Colors.black,
                                      onChanged: (_) => _toggleAddon(id),
                                    ),
                                    Expanded(
                                      child: Text(
                                        name,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      formatCurrency(price.toDouble()),
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected) ...[
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    _miniModeChip(
                                      label: l10n.pkgFormAddonFree,
                                      selected: selected.pricingMode == 'FREE',
                                      onTap: () => setState(() {
                                        _selectedAddons[id] = _SelectedAddonState(
                                          addOnId: id,
                                          pricingMode: 'FREE',
                                        );
                                      }),
                                    ),
                                    const SizedBox(width: 8),
                                    _miniModeChip(
                                      label: l10n.pkgFormAddonDiscounted,
                                      selected: selected.pricingMode == 'DISCOUNTED',
                                      onTap: () => setState(() {
                                        _selectedAddons[id] = _SelectedAddonState(
                                          addOnId: id,
                                          pricingMode: 'DISCOUNTED',
                                        );
                                        _addonDiscountCtrls.putIfAbsent(
                                          id,
                                          () => TextEditingController(),
                                        );
                                      }),
                                    ),
                                    if (selected.pricingMode == 'DISCOUNTED') ...[
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextField(
                                          controller: _addonDiscountCtrls.putIfAbsent(
                                            id,
                                            () => TextEditingController(),
                                          ),
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [
                                            FilteringTextInputFormatter.digitsOnly,
                                          ],
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 13,
                                          ),
                                          decoration: _inputDeco(
                                            hint: l10n.pkgFormAddonDiscountPriceHint,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // ── CARD 5: PACKAGE STATUS ──
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: _isActive
                                    ? AppColors.accent.withAlpha(32)
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Icon(
                                LucideIcons.checkCircle2,
                                size: 16,
                                color: _isActive
                                    ? AppColors.accent
                                    : AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.pkgFormStatusSection,
                                    style: GoogleFonts.figtree(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  Text(
                                    _isActive ? l10n.commonActive : l10n.commonInactive,
                                    style: TextStyle(
                                      color: _isActive
                                          ? AppColors.accent
                                          : AppColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: _isActive,
                              activeThumbColor: AppColors.accent,
                              onChanged: (v) => setState(() => _isActive = v),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isActive
                              ? l10n.pkgFormStatusActiveDesc
                              : l10n.pkgFormStatusInactiveDesc,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (_isEdit) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.infoPillBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.infoPillText.withAlpha(60),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.info,
                            size: 16,
                            color: AppColors.infoPillText,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.pkgFormEditNotice,
                              style: const TextStyle(
                                color: AppColors.infoPillText,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // ── STICKY BOTTOM BAR ──
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: OutlinedButton(
                        onPressed: _saving ? null : () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          l10n.commonCancel,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: ElevatedButton(
                        onPressed: _saving
                            ? null
                            : () => _submit(
                                  hasPtFeature: hasPtFeature,
                                  hasSessionPackages: hasSessionPackages,
                                ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _saving
                              ? l10n.commonSaving
                              : (_isEdit
                                  ? l10n.pkgFormSaveChangesBtn
                                  : l10n.pkgFormSaveBtn),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleAddon(int id) {
    setState(() {
      if (_selectedAddons.containsKey(id)) {
        _selectedAddons.remove(id);
      } else {
        _selectedAddons[id] = _SelectedAddonState(
          addOnId: id,
          pricingMode: 'FREE',
        );
      }
    });
  }

  Widget _miniModeChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : AppColors.card,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildLivePreviewCard(
    AppLocalizations l10n,
    bool hasPtFeature,
    bool hasSessionPackages,
  ) {
    final name = _nameCtrl.text.trim();
    final price = _parseInt(_priceCtrl, fallback: 0);
    final originalPrice = _parseInt(_originalPriceCtrl, fallback: 0);
    final duration = _parseInt(_durationCtrl, fallback: 1).clamp(1, 120);
    final sessions = _parseInt(_totalSessionsCtrl, fallback: 10);
    final sessionDur = _parseInt(_sessionDurationCtrl, fallback: 60);
    final bonusPt = hasPtFeature ? _parseInt(_bonusPtCtrl, fallback: 0) : 0;
    final bonusDays = _parseInt(_bonusDaysCtrl, fallback: 0);
    final capacity = _parseInt(_capacityCtrl, fallback: 1);

    final hasDiscount = originalPrice > price && originalPrice > 0;
    final discountPct = hasDiscount
        ? (((originalPrice - price) / originalPrice) * 100).round()
        : 0;

    final String durationText;
    if (_pkgType == 'WEEK') {
      final unit = duration == 1 ? l10n.pkgUnitWeekSingular : l10n.pkgUnitWeekPlural;
      durationText = '$duration $unit';
    } else if (_pkgType == 'SESSION') {
      if (hasSessionPackages) {
        final monthUnit = duration == 1 ? l10n.pkgUnitMonthSingular : l10n.pkgUnitMonthPlural;
        durationText =
            '$sessions ${l10n.pkgUnitSessionsShort} × $sessionDur ${l10n.pkgUnitMinShort} · $duration $monthUnit';
      } else {
        durationText = l10n.pkgPerVisitDaily;
      }
    } else {
      final monthUnit = duration == 1 ? l10n.pkgUnitMonthSingular : l10n.pkgUnitMonthPlural;
      durationText = '$duration $monthUnit';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.accent.withAlpha(30),
            AppColors.accent.withAlpha(8),
            AppColors.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accent.withAlpha(72)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.pkgFormPreviewLabel,
                style: const TextStyle(
                  color: AppColors.accent,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _isActive
                      ? AppColors.successPillBg
                      : AppColors.error.withAlpha(28),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _isActive ? l10n.commonActive : l10n.commonInactive,
                  style: TextStyle(
                    color: _isActive ? AppColors.successPillText : AppColors.error,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            name.isEmpty ? l10n.pkgFormPreviewSampleName : name,
            style: GoogleFonts.figtree(
              color: name.isEmpty ? AppColors.textSecondary : AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          if (hasDiscount) ...[
            Row(
              children: [
                Text(
                  formatCurrency(originalPrice.toDouble()),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    decoration: TextDecoration.lineThrough,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.error.withAlpha(35),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    l10n.pkgDiscountOff(discountPct),
                    style: const TextStyle(
                      color: Color(0xFFF87171),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
          ],
          Text(
            formatCurrency(price.toDouble()),
            style: GoogleFonts.figtree(
              color: AppColors.accent,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            durationText,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (!_hasRegistrationFee)
                _previewPill(
                  l10n.pkgNoAdminFee,
                  bg: AppColors.successPillBg,
                  fg: AppColors.successPillText,
                )
              else if (_registrationFeeMode == 'PER_PACKAGE')
                _previewPill(
                  l10n.pkgAdminFeeOnce,
                  bg: AppColors.infoPillBg,
                  fg: AppColors.infoPillText,
                ),
              if (bonusPt > 0)
                _previewPill(
                  l10n.pkgBonusPtBadge(bonusPt),
                  bg: AppColors.accent,
                  fg: Colors.black,
                ),
              if (bonusDays > 0)
                _previewPill(
                  l10n.pkgBonusDaysBadge(bonusDays),
                  bg: AppColors.warningPillBg,
                  fg: AppColors.warningPillText,
                ),
              if (capacity > 1)
                _previewPill(
                  l10n.pkgCapacityBadge(capacity),
                  bg: AppColors.infoPillBg,
                  fg: AppColors.infoPillText,
                ),
              if (_applicableTo == 'NEW_ONLY')
                _previewPill(
                  l10n.pkgBadgeNewOnly,
                  bg: AppColors.infoPillBg,
                  fg: AppColors.infoPillText,
                )
              else if (_applicableTo == 'EXISTING_ONLY')
                _previewPill(
                  l10n.pkgBadgeExistingOnly,
                  bg: AppColors.warningPillBg,
                  fg: AppColors.warningPillText,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _previewPill(String text, {required Color bg, required Color fg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.accent.withAlpha(24),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 15, color: AppColors.accent),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.figtree(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildExpandableCard({
    required IconData icon,
    required String title,
    required bool expanded,
    required VoidCallback onToggle,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withAlpha(24),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(icon, size: 15, color: AppColors.accent),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.figtree(
                        color: AppColors.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(
                    expanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(height: 1, color: AppColors.borderSubtle),
                  const SizedBox(height: 14),
                  ...children,
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTypeSegmentedPills(
    AppLocalizations l10n,
    bool hasSessionPackages,
  ) {
    final options = [
      ('PERIOD', l10n.pkgFormTypePeriod),
      ('WEEK', l10n.pkgFormTypeWeek),
      (
        'SESSION',
        hasSessionPackages ? l10n.pkgFormTypeSession : l10n.pkgFormTypePerVisit,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: options.map((opt) {
          final selected = _pkgType == opt.$1;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _pkgType = opt.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
                decoration: BoxDecoration(
                  color: selected ? AppColors.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Text(
                  opt.$2,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? Colors.black : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _externalLabel(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          children: required
              ? const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: Color(0xFFF87171)),
                  ),
                ]
              : null,
        ),
      ),
    );
  }

  InputDecoration _inputDeco({String? hint, Widget? prefixIcon, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
      filled: true,
      fillColor: AppColors.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    );
  }

  Widget _buildCurrencyField(TextEditingController ctrl) {
    return TextFormField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      decoration: _inputDeco(
        hint: '0',
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 10, right: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: const Text(
                  'Rp',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnitNumberField({
    required TextEditingController controller,
    required String unit,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: validator,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      decoration: _inputDeco(
        hint: '1',
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 10, left: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                unit,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberField(TextEditingController ctrl, {String? hint}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      decoration: _inputDeco(hint: hint),
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.surface,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13.5),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _SelectedAddonState {
  final int addOnId;
  final String pricingMode; // 'FREE' | 'DISCOUNTED'

  _SelectedAddonState({
    required this.addOnId,
    required this.pricingMode,
  });
}
