import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
import 'member_detail_screen.dart';

class _RenewPromoState {
  _RenewPromoState({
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

class RenewMemberScreen extends ConsumerStatefulWidget {
  const RenewMemberScreen({super.key, required this.memberId});
  final int memberId;
  @override
  ConsumerState<RenewMemberScreen> createState() => _RenewMemberScreenState();
}

class _RenewMemberScreenState extends ConsumerState<RenewMemberScreen> {
  final _promoCtrl = TextEditingController();

  List<MembershipPackage> _packages = [];
  List<Trainer> _trainers = [];
  List<Map<String, dynamic>> _salesReps = [];
  Member? _member;
  GymSettings _settings = const GymSettings();

  int? _selectedPkg;
  int? _selectedTrainerId;
  int? _selectedSalesRepId;
  String _paymentMethod = 'Cash';
  bool _isAdditionalMonthMode = false;

  _RenewPromoState? _appliedPromo;
  bool _validatingPromo = false;
  String? _promoError;

  bool _loading = true;
  bool _submitting = false;

  Map<String, dynamic>? _feeBreakdown;
  bool _feeLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
    if (gymId == null) {
      setState(() => _loading = false);
      return;
    }
    try {
      final repo = ref.read(apiRepositoryProvider);
      final results = await Future.wait([
        repo.getPackages(gymId),
        repo.getMemberDetail(widget.memberId),
        repo.getGymSettings(gymId).catchError((_) => const GymSettings()),
        repo.getTrainers(gymId).catchError((_) => <Map<String, dynamic>>[]),
        repo.getSalesStaff(gymId).catchError((_) => <Map<String, dynamic>>[]),
      ]);
      if (!mounted) return;
      final pkgs = results[0] as List<MembershipPackage>;
      final member = results[1] as Member;
      final settings = results[2] as GymSettings;
      final trainerData = results[3] as List<Map<String, dynamic>>;
      final salesData = results[4] as List<Map<String, dynamic>>;

      setState(() {
        _packages = pkgs;
        _member = member;
        _settings = settings;
        _trainers = trainerData.map((t) => Trainer.fromJson(t)).toList();
        _salesReps = salesData;
        if (member.packageId != null) {
          _selectedPkg = member.packageId;
        } else if (pkgs.isNotEmpty) {
          _selectedPkg = pkgs.first.id;
        }
        _loading = false;
      });
      if (_selectedPkg != null) {
        await _fetchFeeBreakdown(_selectedPkg!);
      }
    } catch (e) {
      if (mounted) {
        final lang = Localizations.localeOf(context).languageCode;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ErrorHandler.parse(e, languageCode: lang)),
            backgroundColor: AppColors.error,
          ),
        );
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _fetchFeeBreakdown(int packageId) async {
    setState(() {
      _feeLoading = true;
      _feeBreakdown = null;
    });
    try {
      final result = await ref
          .read(apiRepositoryProvider)
          .calculateExtension(widget.memberId, packageId);
      if (mounted) setState(() => _feeBreakdown = result);
    } catch (_) {
      if (mounted) setState(() => _feeBreakdown = null);
    } finally {
      if (mounted) setState(() => _feeLoading = false);
    }
  }

  MembershipPackage? get _selectedPkgObj {
    if (_selectedPkg == null) return null;
    for (final p in _packages) {
      if (p.id == _selectedPkg) return p;
    }
    return null;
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
            purchaseType: 'RENEWAL',
          );
      if (!mounted) return;
      if (res['valid'] == true && res['promotion'] is Map) {
        final promoMap = Map<String, dynamic>.from(res['promotion'] as Map);
        final trainerId = (res['trainerId'] as num?)?.toInt();
        setState(() {
          _appliedPromo = _RenewPromoState(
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

  Future<void> _submit({required bool hasPtFeature}) async {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
    if (gymId == null) return;

    if (_isAdditionalMonthMode) {
      setState(() => _submitting = true);
      try {
        await ref.read(apiRepositoryProvider).extendMemberTime(
              widget.memberId,
              gymId: gymId,
              paymentMethod: _paymentMethod,
            );
        if (mounted) {
          ref.invalidate(memberDetailProvider(widget.memberId));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.memberRenewSuccess),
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
        if (mounted) setState(() => _submitting = false);
      }
      return;
    }

    if (_selectedPkg == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.memberSelectPackageToExtend)),
      );
      return;
    }

    final pkg = _selectedPkgObj;
    final hasBonusPt = hasPtFeature &&
        (((pkg?.bonusPtSessions ?? 0) > 0) ||
            ((_appliedPromo?.bonusPtSessions ?? 0) > 0));
    if (hasBonusPt &&
        _appliedPromo?.trainerId == null &&
        _selectedTrainerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.memberPtRequiredError),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final packageBasePrice =
        (_feeBreakdown?['packagePrice'] as num?)?.toInt() ?? pkg?.price ?? 0;
    final adminFee = (_feeBreakdown?['adminFee'] as num?)?.toInt() ?? 0;
    final promoDiscount = _appliedPromo?.discountAmount ?? 0;
    final finalPayable =
        (packageBasePrice + adminFee - promoDiscount).clamp(0, 1 << 30);

    setState(() => _submitting = true);
    try {
      await ref.read(apiRepositoryProvider).extendMembership(widget.memberId, {
        'gymId': gymId,
        'packageId': _selectedPkg,
        'paymentMethod': _paymentMethod,
        'pricePaid': finalPayable,
        if (hasPtFeature && _selectedTrainerId != null)
          'selectedTrainerId': _selectedTrainerId,
        if (_appliedPromo != null) 'promoCode': _appliedPromo!.code,
        if (_selectedSalesRepId != null) 'salesRepId': _selectedSalesRepId,
      });
      if (mounted) {
        ref.invalidate(memberDetailProvider(widget.memberId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.memberRenewSuccess),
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
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final primary = Theme.of(context).colorScheme.primary;
    final primaryContrast =
        primary.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    final authState = ref.watch(authProvider).valueOrNull;
    final gyms = ref.watch(myGymsProvider).valueOrNull ?? const <GymSimple>[];
    final features = AccessControl.resolveActiveFeatures(
      admin: authState?.admin,
      gyms: gyms,
      activeGymId: authState?.activeGymId,
    );
    final hasPtFeature = AccessControl.hasPtFeature(features);

    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: primary, strokeWidth: 2),
        ),
      );
    }

    final m = _member;
    final remainingSessions =
        ((m?.totalSessions ?? 0) - (m?.usedSessions ?? 0)).clamp(0, 1 << 20);
    bool isMemberExpired = false;
    if (m != null) {
      if (m.status.trim().toLowerCase() == 'expired') {
        isMemberExpired = true;
      } else if (m.endDate.isNotEmpty) {
        try {
          isMemberExpired = DateTime.parse(m.endDate).isBefore(DateTime.now());
        } catch (_) {}
      }
    }
    final isSessionMember =
        m != null && (m.packageType == 'SESSION' || (m.totalSessions ?? 0) > 0);
    final canUseAdditionalMonth =
        isSessionMember && isMemberExpired && remainingSessions > 0;

    final selectedPkgObj = _selectedPkgObj;
    final showPtSection = !_isAdditionalMonthMode &&
        hasPtFeature &&
        (((selectedPkgObj?.bonusPtSessions ?? 0) > 0) ||
            ((_appliedPromo?.bonusPtSessions ?? 0) > 0));

    final packageBasePrice = _isAdditionalMonthMode
        ? _settings.packageExtensionPrice
        : (_feeBreakdown?['packagePrice'] as num?)?.toInt() ??
            selectedPkgObj?.price ??
            0;
    final adminFee = _isAdditionalMonthMode
        ? 0
        : (_feeBreakdown?['adminFee'] as num?)?.toInt() ?? 0;
    final promoDiscount =
        _isAdditionalMonthMode ? 0 : (_appliedPromo?.discountAmount ?? 0);
    final finalPayable =
        (packageBasePrice + adminFee - promoDiscount).clamp(0, 1 << 30);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.memberExtendSection),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (m != null) _infoCard(l10n, m),
          const SizedBox(height: 12),

          if (canUseAdditionalMonth) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isAdditionalMonthMode ? primary : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.memberExtendModeSwitch(_settings.packageExtensionDays),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.memberExtendModeDesc(
                            formatPrice(_settings.packageExtensionPrice),
                          ),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _isAdditionalMonthMode,
                    activeThumbColor: primary,
                    onChanged: (v) => setState(() => _isAdditionalMonthMode = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          if (!_isAdditionalMonthMode) ...[
            Container(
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
                    l10n.memberSelectPackageSection.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  PackageAutocompleteField(
                    packages: _packages,
                    selectedPackageId: _selectedPkg,
                    hasPtFeature: hasPtFeature,
                    onSelected: (p) {
                      setState(() {
                        _selectedPkg = p.id;
                        _feeBreakdown = null;
                        _recalculatePromoDiscount(p);
                        if (!hasPtFeature ||
                            (p.bonusPtSessions == 0 &&
                                (_appliedPromo?.bonusPtSessions ?? 0) == 0)) {
                          _selectedTrainerId = null;
                        }
                      });
                      _fetchFeeBreakdown(p.id);
                    },
                  ),

                  // Promo Code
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
                                    l10n.memberPtBonusSummary(
                                      _appliedPromo!.bonusPtSessions,
                                    ),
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

                  if (showPtSection) ...[
                    const SizedBox(height: 16),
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
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                          ),
                          hint: Text(
                            l10n.memberPtHint,
                            style: const TextStyle(color: AppColors.textMuted),
                          ),
                          items: _trainers.map((t) {
                            return DropdownMenuItem<int>(
                              value: t.id,
                              child: Text(
                                '${t.name}${t.specialty != null && t.specialty!.isNotEmpty ? " (${t.specialty})" : ""}',
                              ),
                            );
                          }).toList(),
                          onChanged: _appliedPromo?.trainerId != null
                              ? null
                              : (v) => setState(() => _selectedTrainerId = v),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Payment & Sales Attribution Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'Cash',
                          child: Text(l10n.memberPaymentCash),
                        ),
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
                if (!_isAdditionalMonthMode && _salesReps.isNotEmpty) ...[
                  const SizedBox(height: 14),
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
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                        ),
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
              ],
            ),
          ),

          const SizedBox(height: 12),

          if (_selectedPkg != null || _isAdditionalMonthMode)
            _buildFeeBreakdown(
              l10n: l10n,
              primary: primary,
              packageBasePrice: packageBasePrice,
              adminFee: adminFee,
              promoDiscount: promoDiscount,
              finalPayable: finalPayable,
            ),

          const SizedBox(height: 20),

          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: primaryContrast,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _submitting ? null : () => _submit(hasPtFeature: hasPtFeature),
              icon: _submitting
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primaryContrast,
                      ),
                    )
                  : Icon(LucideIcons.refreshCw, size: 17, color: primaryContrast),
              label: Text(
                l10n.memberExtendSection,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildFeeBreakdown({
    required AppLocalizations l10n,
    required Color primary,
    required int packageBasePrice,
    required int adminFee,
    required int promoDiscount,
    required int finalPayable,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: _feeLoading && !_isAdditionalMonthMode
          ? Center(
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: primary),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.memberBillSummaryTitle,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 12),
                _row(
                  _isAdditionalMonthMode
                      ? l10n.memberExtendModeSwitch(_settings.packageExtensionDays)
                      : (_selectedPkgObj?.name ?? l10n.memberPackageLabel),
                  'Rp ${formatPrice(packageBasePrice)}',
                ),
                if (adminFee > 0)
                  _row(
                    l10n.memberRegistrationFeeLabel,
                    '+Rp ${formatPrice(adminFee)}',
                    valueColor: AppColors.error,
                  ),
                if (promoDiscount > 0)
                  _row(
                    '${l10n.memberPromoDiscountLabel} (${_appliedPromo?.code ?? ''})',
                    '-Rp ${formatPrice(promoDiscount)}',
                    valueColor: const Color(0xFF34D399),
                  ),
                const Divider(color: AppColors.border, height: 16),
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
                      'Rp ${formatPrice(finalPayable)}',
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
    );
  }

  Widget _infoCard(AppLocalizations l10n, Member m) {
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
            l10n.memberStatusCardTitle.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          _row(l10n.menuMember, m.name),
          _row(l10n.memberPackageLabel, m.packageName ?? '-'),
          _row(
            l10n.memberValidUntilLabel,
            formatDate(m.endDate),
            valueColor: AppColors.error,
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13.5),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
            ),
          ),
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
