import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/api_repository.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/dashboard/providers/dashboard_providers.dart';
import '../../../data/models/models.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/error_handler.dart';
import '../../../shared/utils/format.dart';
import '../../../shared/widgets/package_autocomplete_field.dart';
import 'member_detail_screen.dart';

class EditMemberScreen extends ConsumerStatefulWidget {
  const EditMemberScreen({super.key, required this.memberId});
  final int memberId;
  @override
  ConsumerState<EditMemberScreen> createState() => _EditMemberScreenState();
}

class _EditMemberScreenState extends ConsumerState<EditMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _memberIdCtrl = TextEditingController();
  final _rfidCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  bool _loading = false;
  bool _fetching = true;
  bool _generatingId = false;
  GymSettings _settings = const GymSettings();

  Uint8List? _imageBytes;
  String? _base64Image;
  String? _existingPhotoUrl;
  List<Member> _allMembers = [];
  bool _isSharedPhone = false;
  int? _referenceMemberId;

  // New features: Change Password & Extend Membership
  bool _changePasswordMode = false;
  final _passwordCtrl = TextEditingController();

  bool _extendMode = false;
  int? _selectedPackageId;
  String _paymentMethod = 'Cash';
  List<MembershipPackage> _packages = [];
  Member? _member;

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
    super.dispose();
  }

  Future<void> _fetchData() async {
    final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
    try {
      final futures = [
        ref.read(apiRepositoryProvider).getMemberDetail(widget.memberId),
        if (gymId != null) ref.read(apiRepositoryProvider).getGymSettings(gymId).catchError((_) => const GymSettings()),
        if (gymId != null) ref.read(apiRepositoryProvider).getPackages(gymId).catchError((_) => <MembershipPackage>[]),
        if (gymId != null) ref.read(apiRepositoryProvider).getMembers(gymId, limit: 1000).catchError((_) => <Member>[]),
      ];
      final results = await Future.wait(futures);
      final m = results[0] as Member;
      _member = m;
      _nameCtrl.text = m.name;
      _emailCtrl.text = m.email;
      _phoneCtrl.text = m.phone ?? '';
      _memberIdCtrl.text = m.memberId ?? '';
      _rfidCtrl.text = m.rfidCardUid ?? '';
      _addressCtrl.text = m.address ?? '';
      _existingPhotoUrl = m.memberPhoto;
      _isSharedPhone = m.referenceMemberId != null;
      _referenceMemberId = m.referenceMemberId;
      
      if (results.length > 1) _settings = results[1] as GymSettings;
      
      if (results.length > 2) {
        _packages = results[2] as List<MembershipPackage>;
        if (m.packageId != null && _packages.any((p) => p.id == m.packageId)) {
          _selectedPackageId = m.packageId;
        } else if (_packages.isNotEmpty) {
          _selectedPackageId = _packages.first.id;
        }
      }
      if (results.length > 3) {
        _allMembers = results[3] as List<Member>;
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        final lang = Localizations.localeOf(context).languageCode;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.memberLoadError(ErrorHandler.parse(e, languageCode: lang))),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _fetching = false);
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

  void _showPhotoSourceBottomSheet() {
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
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: AppColors.accent),
              title: Text(l10n.commonGallery, style: const TextStyle(color: AppColors.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_settings.requireMemberId && _memberIdCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.memberIdRequired)));
      return;
    }
    if (_changePasswordMode && _passwordCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.memberPasswordRequired), backgroundColor: AppColors.error),
      );
      return;
    }
    if (_extendMode && _selectedPackageId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.memberSelectPackageToExtend), backgroundColor: AppColors.error),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final selectedPkg = _selectedPackageId != null
          ? _packages.firstWhere((p) => p.id == _selectedPackageId, orElse: () => _packages.first)
          : null;

      // For expired/completed/depleted SESSION packages, send renew:true so the backend
      // resets the session balance instead of stacking on top of the old quota.
      final isSessionPkg = selectedPkg?.type == 'SESSION';
      final memberExpired = _member != null &&
          (_member!.status == 'Expired' ||
           _member!.status == 'Completed' ||
           (_member!.remainingSessions != null && _member!.remainingSessions! <= 0) ||
           (_member!.endDate.isNotEmpty &&
            DateTime.tryParse(_member!.endDate)?.isBefore(DateTime.now()) == true));
      final useRenew = _extendMode && isSessionPkg && memberExpired;

      await ref.read(apiRepositoryProvider).updateMember(widget.memberId, {
        'name': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
        if (_memberIdCtrl.text.isNotEmpty) 'memberId': _memberIdCtrl.text.trim(),
        if (_rfidCtrl.text.isNotEmpty) 'rfidCardUid': _rfidCtrl.text.trim(),
        if (_base64Image != null) 'memberPhoto': _base64Image,
        'password': _changePasswordMode ? _passwordCtrl.text.trim() : null,
        if (useRenew) 'renew': true,
        if (!useRenew) 'extendDuration': _extendMode && selectedPkg != null ? selectedPkg.durationMonths : null,
        'paymentMethod': _extendMode ? _paymentMethod : null,
        'packageId': _extendMode ? _selectedPackageId : null,
        'pricePaid': _extendMode && selectedPkg != null ? selectedPkg.price : null,
        'isSharedPhone': _isSharedPhone,
        'referenceMemberId': _isSharedPhone ? _referenceMemberId : null,
      });

      if (mounted) {
        ref.invalidate(memberDetailProvider(widget.memberId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.memberUpdatedSuccess), backgroundColor: AppColors.success),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ErrorHandler.parse(e, languageCode: lang)),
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
    if (_fetching) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.accent, strokeWidth: 2)),
      );
    }

    final authState = ref.watch(authProvider).valueOrNull;
    final gyms = ref.watch(myGymsProvider).valueOrNull ?? const <GymSimple>[];
    final features = AccessControl.resolveActiveFeatures(
      admin: authState?.admin,
      gyms: gyms,
      activeGymId: authState?.activeGymId,
    );
    final hasPtFeature = AccessControl.hasPtFeature(features);
    final hasGateAccess = AccessControl.hasGateAccessFeature(features);

    final emailRequired = _settings.mandatoryContact == 'email';
    final phoneRequired = _settings.mandatoryContact == 'phone';
    final m = _member;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.memberEditTitle),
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
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.memberInfoSection.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 14),

                  _label(l10n.memberFullNameLabel),
                  TextFormField(
                    controller: _nameCtrl,
                    style: const TextStyle(color: AppColors.textPrimary),
                    validator: (v) => v!.isEmpty ? l10n.memberNameRequired : null,
                    decoration: InputDecoration(hintText: l10n.memberFullNameHint),
                  ),
                  const SizedBox(height: 14),

                  _label('${l10n.memberIdLabel}${_settings.requireMemberId ? ' *' : ' (${l10n.commonOptional})'}'),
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
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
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
                        activeColor: AppColors.accent,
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
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  if (_isSharedPhone) ...[
                    _label(l10n.memberRefMemberLabel),
                    Autocomplete<Member>(
                      initialValue: TextEditingValue(
                        text: _referenceMemberId != null && _allMembers.any((item) => item.id == _referenceMemberId)
                            ? _allMembers.firstWhere((item) => item.id == _referenceMemberId).name
                            : '',
                      ),
                      displayStringForOption: (Member option) => '${option.name} (${option.phone ?? l10n.memberNoPhone})',
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        final list = _allMembers.where((item) => item.id != widget.memberId);
                        if (textEditingValue.text.isEmpty) {
                          return list;
                        }
                        return list.where((Member option) {
                          return option.name.toLowerCase().contains(textEditingValue.text.toLowerCase()) ||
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
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            option.name,
                                            style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            option.phone ?? l10n.memberNoPhone,
                                            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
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
                      fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                        return TextFormField(
                          controller: textEditingController,
                          focusNode: focusNode,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: l10n.memberRefMemberHint,
                          ),
                          validator: (v) => _isSharedPhone && _referenceMemberId == null ? l10n.memberRefMemberRequired : null,
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                  ],

                  _label('${l10n.memberEmailLabel}${emailRequired ? ' *' : ' (${l10n.commonOptional})'}'),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: AppColors.textPrimary),
                    readOnly: _isSharedPhone,
                    validator: emailRequired && !_isSharedPhone ? (v) => v!.isEmpty ? l10n.memberEmailRequired : null : null,
                    decoration: InputDecoration(
                      hintText: emailRequired ? 'john@email.com' : '${l10n.memberEmailLabel} (${l10n.commonOptional})',
                    ),
                  ),
                  const SizedBox(height: 14),

                  _label('${l10n.memberPhoneLabel}${phoneRequired ? ' *' : ' (${l10n.commonOptional})'}'),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(color: AppColors.textPrimary),
                    readOnly: _isSharedPhone,
                    validator: phoneRequired && !_isSharedPhone ? (v) => v!.isEmpty ? l10n.memberPhoneRequired : null : null,
                    decoration: InputDecoration(
                      hintText: phoneRequired ? '08xxxxxxxxxx' : '${l10n.memberPhoneLabel} (${l10n.commonOptional})',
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

                  _label(l10n.memberPhotoLabel),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.surface,
                        backgroundImage: _imageBytes != null
                            ? MemoryImage(_imageBytes!)
                            : (_existingPhotoUrl != null && _existingPhotoUrl!.isNotEmpty)
                                ? NetworkImage(_existingPhotoUrl!) as ImageProvider
                                : null,
                        child: _imageBytes == null && (_existingPhotoUrl == null || _existingPhotoUrl!.isEmpty)
                            ? const Icon(Icons.person_rounded, size: 40, color: AppColors.textMuted)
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
                              label: Text(l10n.memberChooseNewPhoto),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.card,
                                foregroundColor: AppColors.textPrimary,
                                side: const BorderSide(color: AppColors.border),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.memberPhotoFormatHint,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (m != null) ...[
              const SizedBox(height: 16),
              _buildMembershipStatusCard(l10n, m, hasPtFeature),
            ],

            const SizedBox(height: 16),
            // Change Password Card
            Container(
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.memberChangePasswordSection.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Switch(
                        value: _changePasswordMode,
                        activeThumbColor: AppColors.accent,
                        onChanged: (val) {
                          setState(() {
                            _changePasswordMode = val;
                          });
                        },
                      ),
                    ],
                  ),
                  if (_changePasswordMode) ...[
                    const SizedBox(height: 10),
                    _label(l10n.memberNewPasswordLabel),
                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: true,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: l10n.memberNewPasswordHint,
                      ),
                      validator: (v) {
                        if (_changePasswordMode && (v == null || v.isEmpty)) {
                          return l10n.memberPasswordRequired;
                        }
                        if (_changePasswordMode && v!.length < 6) {
                          return l10n.memberPasswordMinLength;
                        }
                        return null;
                      },
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),
            // Extend Membership Card
            Container(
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.memberExtendSection.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Switch(
                        value: _extendMode,
                        activeThumbColor: AppColors.accent,
                        onChanged: (val) {
                          setState(() {
                            _extendMode = val;
                          });
                        },
                      ),
                    ],
                  ),
                  if (_extendMode) ...[
                    const SizedBox(height: 14),
                    _label(l10n.memberSelectPackageSection),
                    PackageAutocompleteField(
                      packages: _packages,
                      selectedPackageId: _selectedPackageId,
                      onSelected: (pkg) {
                        setState(() {
                          _selectedPackageId = pkg.id;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    _label(l10n.memberPaymentMethodLabel),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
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
                          items: const [
                            DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                            DropdownMenuItem(value: 'Transfer', child: Text('Transfer')),
                            DropdownMenuItem(value: 'QR', child: Text('QR Code')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _paymentMethod = val;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                      )
                    : Text(l10n.memberSaveChangesBtn),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipStatusCard(
    AppLocalizations l10n,
    Member m,
    bool hasPtFeature,
  ) {
    final status = m.displayStatus;
    final isExpired = status == 'Expired';
    final isSuspended = status == 'Suspended';

    final Color statusBg = isSuspended
        ? AppColors.warningPillBg
        : isExpired
            ? AppColors.error.withAlpha(28)
            : AppColors.successPillBg;
    final Color statusFg = isSuspended
        ? AppColors.warningPillText
        : isExpired
            ? const Color(0xFFF87171)
            : AppColors.successPillText;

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(LucideIcons.shieldCheck, size: 15, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Text(
                    l10n.memberStatusCardTitle.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusFg,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _statusRow(
            l10n.memberPackageLabel,
            m.packageName ?? '-',
            valueColor: AppColors.textPrimary,
          ),
          const SizedBox(height: 6),
          _statusRow(
            l10n.memberValidUntilLabel,
            formatDate(m.endDate),
            valueColor: isExpired ? AppColors.warning : AppColors.accent,
          ),
          if (m.packageType == 'SESSION' || m.hasVisitPackage || (m.totalSessions ?? 0) > 0) ...[
            const SizedBox(height: 6),
            _statusRow(
              l10n.memberRemainingGymSessions,
              '${m.remainingSessions ?? 0} / ${m.totalSessions ?? 0}',
              valueColor: AppColors.accent,
            ),
          ],
          if (hasPtFeature && (m.ptSessionTotal > 0 || m.remainingPtSessions > 0)) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.memberPtSessionsLabel,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                ),
                Row(
                  children: [
                    if (m.ptSessionTotal > 0)
                      Text(
                        '${m.ptSessionCompleted}/${m.ptSessionTotal}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    if (m.remainingPtSessions > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.accentPill,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          l10n.memberPtPkgLeft(m.remainingPtSessions),
                          style: const TextStyle(
                            color: AppColors.accent,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
          if (m.packageAddOns.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: AppColors.borderSubtle),
            const SizedBox(height: 10),
            Text(
              l10n.memberIncludedAddonsLabel,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: m.packageAddOns.map((addon) {
                final priceTag = addon.pricingMode == 'FREE'
                    ? l10n.pkgFormAddonFree
                    : formatCurrency((addon.discountedPrice ?? addon.price).toDouble());
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accentPill,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${addon.name} ($priceTag)',
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accent,
                  side: BorderSide(color: AppColors.accent.withAlpha(90)),
                  backgroundColor: AppColors.accent.withAlpha(24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(LucideIcons.rotateCw, size: 14),
                label: Text(l10n.membersExtendShort, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                onPressed: () => context.push('/members/${m.id}/renew'),
              ),
              if (m.phone != null && m.phone!.trim().isNotEmpty)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF25D366),
                    side: BorderSide(color: const Color(0xFF25D366).withAlpha(90)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(LucideIcons.messageCircle, size: 14),
                  label: const Text('WhatsApp', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  onPressed: () async {
                    final cleanPhone = formatWhatsAppNumber(m.phone!);
                    final gymName = ref.read(authProvider).valueOrNull?.admin?.gym?.name ?? 'FitFlow Gym';
                    final msg = Uri.encodeComponent(
                      'Halo ${m.name}! Membership Anda di $gymName berlaku hingga ${formatDate(m.endDate)}.',
                    );
                    final url = Uri.parse('https://wa.me/$cleanPhone?text=$msg');
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusRow(String label, String value, {required Color valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: valueColor, fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      );
}
