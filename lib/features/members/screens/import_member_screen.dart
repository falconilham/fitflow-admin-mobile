import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/api_repository.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/error_handler.dart';
import '../../../shared/utils/format.dart';
import '../../../shared/widgets/package_autocomplete_field.dart';

class ImportMemberScreen extends ConsumerStatefulWidget {
  const ImportMemberScreen({super.key});
  @override
  ConsumerState<ImportMemberScreen> createState() => _ImportMemberScreenState();
}

class _ImportMemberScreenState extends ConsumerState<ImportMemberScreen> {
  final _memberIdCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _joinDateCtrl = TextEditingController();
  final _endDateCtrl = TextEditingController();
  final _txDateCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  List<MembershipPackage> _packages = [];
  int? _selectedPkg;
  int _pkgPrice = 0;
  bool _priceOverride = false;
  String _paymentMethod = 'Cash';
  bool _skipEmailVerification = true;
  bool _recordTransaction = false;
  bool _loading = false;
  bool _pkgLoading = true;
  bool _generatingId = false;
  GymSettings _settings = const GymSettings();

  @override
  void initState() {
    super.initState();
    _fetchInitial();
  }

  @override
  void dispose() {
    for (final c in [
      _memberIdCtrl,
      _nameCtrl,
      _emailCtrl,
      _phoneCtrl,
      _addressCtrl,
      _joinDateCtrl,
      _endDateCtrl,
      _txDateCtrl,
      _priceCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchInitial() async {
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
      ]);
      if (!mounted) return;
      setState(() {
        _packages = results[0] as List<MembershipPackage>;
        _settings = results[1] as GymSettings;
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
            content: Text(
              l10n.memberGenerateIdError(ErrorHandler.parse(e, languageCode: lang)),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _generatingId = false);
    }
  }

  Future<void> _pickDate(
    TextEditingController ctrl, {
    DateTime? minDate,
  }) async {
    final initial = DateTime.tryParse(ctrl.text.trim()) ?? DateTime.now();
    final safeInitial =
        (minDate != null && initial.isBefore(minDate)) ? minDate : initial;
    final picked = await showDatePicker(
      context: context,
      initialDate: safeInitial,
      firstDate: minDate ?? DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        ctrl.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  bool _validateDates() {
    final dateRe = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (!dateRe.hasMatch(_joinDateCtrl.text.trim()) ||
        !dateRe.hasMatch(_endDateCtrl.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Format tanggal harus YYYY-MM-DD')),
      );
      return false;
    }
    if (DateTime.parse(_endDateCtrl.text.trim())
        .isBefore(DateTime.parse(_joinDateCtrl.text.trim()))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End Date harus setelah Join Date')),
      );
      return false;
    }
    return true;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.memberNameRequired)),
      );
      return;
    }
    if (_settings.requireMemberId && _memberIdCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.memberIdRequired)),
      );
      return;
    }
    if (_joinDateCtrl.text.trim().isEmpty || _endDateCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Join Date dan End Date wajib diisi')),
      );
      return;
    }
    if (_selectedPkg == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.memberSelectPackageError)),
      );
      return;
    }
    if (!_validateDates()) return;

    final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
    if (gymId == null) return;

    final effectivePrice =
        _priceOverride ? (int.tryParse(_priceCtrl.text.trim()) ?? _pkgPrice) : _pkgPrice;
    final txDate = _recordTransaction && _txDateCtrl.text.trim().isNotEmpty
        ? _txDateCtrl.text.trim()
        : _joinDateCtrl.text.trim();

    setState(() => _loading = true);
    try {
      await ref.read(apiRepositoryProvider).importMembers(gymId, {
        if (_memberIdCtrl.text.trim().isNotEmpty)
          'memberId': _memberIdCtrl.text.trim(),
        'name': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
        'packageId': _selectedPkg,
        'price': effectivePrice,
        'priceOverride': _priceOverride,
        'paymentMethod': _paymentMethod,
        'joinDate': _joinDateCtrl.text.trim(),
        'endDate': _endDateCtrl.text.trim(),
        'skipEmailVerification': _skipEmailVerification,
        'recordTransaction': _recordTransaction,
        if (_recordTransaction) 'transactionDate': txDate,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.memberImportSuccess),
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
    final primary = Theme.of(context).colorScheme.primary;
    final primaryContrast =
        primary.computeLuminance() > 0.5 ? Colors.black : Colors.white;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.membersImportShort),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section(l10n.memberInfoSection, [
            _label(
              '${l10n.memberIdLabel}${_settings.requireMemberId ? ' *' : ' (${l10n.commonOptional})'}',
            ),
            Row(
              children: [
                Expanded(child: _field(_memberIdCtrl, l10n.memberIdHint)),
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
            const SizedBox(height: 12),
            _label(l10n.memberFullNameLabel),
            _field(_nameCtrl, l10n.memberFullNameHint),
            const SizedBox(height: 12),
            _label(l10n.memberEmailLabel),
            _field(_emailCtrl, 'john@email.com', type: TextInputType.emailAddress),
            const SizedBox(height: 12),
            _label(l10n.memberPhoneLabel),
            _field(_phoneCtrl, '08xxxxxxxxxx', type: TextInputType.phone),
            const SizedBox(height: 12),
            _label('${l10n.memberAddressLabel} (${l10n.commonOptional})'),
            _field(_addressCtrl, l10n.memberAddressHint, maxLines: 2),
          ]),
          const SizedBox(height: 12),

          _section('Tanggal Membership *', [
            _label('Join Date (YYYY-MM-DD) *'),
            _dateField(_joinDateCtrl, '2024-01-01', onPick: () => _pickDate(_joinDateCtrl)),
            const SizedBox(height: 12),
            _label('End Date (YYYY-MM-DD) *'),
            _dateField(
              _endDateCtrl,
              '2025-01-01',
              onPick: () => _pickDate(
                _endDateCtrl,
                minDate: DateTime.tryParse(_joinDateCtrl.text.trim()),
              ),
            ),
          ]),
          const SizedBox(height: 12),

          _section(l10n.memberSelectPackageSection, [
            if (_pkgLoading)
              Center(
                child: CircularProgressIndicator(color: primary, strokeWidth: 2),
              )
            else if (_packages.isEmpty)
              Text(
                l10n.memberNoPackages,
                style: const TextStyle(color: AppColors.textMuted),
              )
            else
              PackageAutocompleteField(
                packages: _packages,
                selectedPackageId: _selectedPkg,
                onSelected: (p) => setState(() {
                  _selectedPkg = p.id;
                  _pkgPrice = p.price;
                  if (!_priceOverride) {
                    _priceCtrl.text = p.price.toString();
                  }
                }),
              ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.memberImportPriceOverride,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                Switch(
                  value: _priceOverride,
                  activeThumbColor: primary,
                  onChanged: (v) => setState(() {
                    _priceOverride = v;
                    if (!v) _priceCtrl.text = _pkgPrice.toString();
                  }),
                ),
              ],
            ),
            if (_priceOverride) ...[
              const SizedBox(height: 8),
              _label(l10n.memberImportManualPrice),
              _field(_priceCtrl, formatPrice(_pkgPrice), type: TextInputType.number),
            ],
            const SizedBox(height: 14),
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
            const SizedBox(height: 14),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _skipEmailVerification,
              activeColor: primary,
              checkColor: Colors.black,
              title: Text(
                l10n.memberImportSkipVerify,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
              ),
              onChanged: (v) =>
                  setState(() => _skipEmailVerification = v ?? true),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _recordTransaction,
              activeColor: primary,
              checkColor: Colors.black,
              title: Text(
                l10n.memberImportRecordTx,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
              ),
              onChanged: (v) => setState(() {
                _recordTransaction = v ?? false;
                if (_recordTransaction && _txDateCtrl.text.isEmpty) {
                  _txDateCtrl.text = _joinDateCtrl.text;
                }
              }),
            ),
            if (_recordTransaction) ...[
              const SizedBox(height: 8),
              _label(l10n.memberImportTxDate),
              _dateField(
                _txDateCtrl,
                '2024-01-01',
                onPick: () => _pickDate(_txDateCtrl),
              ),
            ],
          ]),

          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: primaryContrast,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primaryContrast,
                      ),
                    )
                  : Text(
                      l10n.membersImportShort,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) => Container(
        margin: EdgeInsets.zero,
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

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          t,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      );

  Widget _field(
    TextEditingController ctrl,
    String hint, {
    TextInputType type = TextInputType.text,
    int maxLines = 1,
  }) =>
      TextField(
        controller: ctrl,
        keyboardType: type,
        maxLines: maxLines,
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: InputDecoration(hintText: hint),
      );

  Widget _dateField(
    TextEditingController ctrl,
    String hint, {
    required VoidCallback onPick,
  }) =>
      TextField(
        controller: ctrl,
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          suffixIcon: IconButton(
            icon: const Icon(LucideIcons.calendar, size: 18),
            color: AppColors.textSecondary,
            onPressed: onPick,
          ),
        ),
      );
}
