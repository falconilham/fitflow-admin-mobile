import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../utils/format.dart';

/// Searchable autocomplete picker for [MembershipPackage] lists so forms stay
/// compact even when a gym has dozens of packages.
class PackageAutocompleteField extends StatefulWidget {
  const PackageAutocompleteField({
    super.key,
    required this.packages,
    required this.selectedPackageId,
    required this.onSelected,
    this.hasPtFeature = false,
  });

  final List<MembershipPackage> packages;
  final int? selectedPackageId;
  final ValueChanged<MembershipPackage> onSelected;
  final bool hasPtFeature;

  @override
  State<PackageAutocompleteField> createState() =>
      _PackageAutocompleteFieldState();
}

class _PackageAutocompleteFieldState extends State<PackageAutocompleteField> {
  final _searchCtrl = TextEditingController();
  final _focusNode = FocusNode();
  bool _isOpen = false;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  MembershipPackage? get _selectedPackage {
    if (widget.selectedPackageId == null) return null;
    for (final p in widget.packages) {
      if (p.id == widget.selectedPackageId) return p;
    }
    return null;
  }

  List<MembershipPackage> get _filteredPackages {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.packages;
    return widget.packages.where((p) {
      return p.name.toLowerCase().contains(q) ||
          (p.type ?? '').toLowerCase().contains(q) ||
          (p.description ?? '').toLowerCase().contains(q) ||
          p.price.toString().contains(q);
    }).toList();
  }

  String _formatPackageMeta(AppLocalizations l10n, MembershipPackage pkg) {
    final parts = <String>[];
    if (pkg.type == 'SESSION') {
      parts.add(l10n.memberGymSessionsCount(pkg.totalSessions ?? 0));
    } else if (pkg.type == 'PT') {
      parts.add(l10n.memberPtSessionsCount(pkg.totalSessions ?? 1));
    } else if (pkg.type == 'WEEK') {
      parts.add('${pkg.durationMonths} ${l10n.pkgUnitWeekPlural}');
    } else if (pkg.durationMonths == 0) {
      parts.add(l10n.pkgPerVisitDaily);
    } else {
      parts.add(l10n.memberMonthsCount(pkg.durationMonths));
    }

    if (pkg.isGroupPackage) {
      parts.add(l10n.memberCapacityPeople(pkg.memberCapacity));
    }
    if (widget.hasPtFeature && pkg.type != 'PT' && pkg.bonusPtSessions > 0) {
      parts.add(l10n.memberPtBonusCount(pkg.bonusPtSessions));
    }
    return parts.join(' • ');
  }

  void _openSearch() {
    setState(() {
      _isOpen = true;
      _query = '';
      _searchCtrl.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final primary = Theme.of(context).colorScheme.primary;
    final selected = _selectedPackage;
    final showDropdown = _isOpen || selected == null;
    final filtered = _filteredPackages;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selected != null && !_isOpen)
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: _openSearch,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: primary.withAlpha(24),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: primary.withAlpha(127), width: 1.5),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selected.name,
                          style: TextStyle(
                            color: primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatPackageMeta(l10n, selected),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Rp ${formatPrice(selected.price)}',
                        style: TextStyle(
                          color: primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.search,
                              size: 11,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.pkgAutocompleteChange,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

        if (showDropdown) ...[
          TextField(
            controller: _searchCtrl,
            focusNode: _focusNode,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              hintText: l10n.pkgAutocompleteHint,
              hintStyle: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13.5,
              ),
              filled: true,
              fillColor: AppColors.surface,
              prefixIcon: const Icon(
                LucideIcons.search,
                size: 17,
                color: AppColors.textMuted,
              ),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_query.isNotEmpty)
                    IconButton(
                      icon: const Icon(
                        Icons.clear_rounded,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    ),
                  if (selected != null)
                    IconButton(
                      icon: const Icon(
                        LucideIcons.chevronUp,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => setState(() => _isOpen = false),
                    ),
                ],
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: primary),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 11,
              ),
            ),
            onTap: () {
              if (!_isOpen) setState(() => _isOpen = true);
            },
            onChanged: (val) => setState(() {
              _isOpen = true;
              _query = val;
            }),
          ),
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 250),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: filtered.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 16,
                    ),
                    child: Center(
                      child: Text(
                        l10n.pkgAutocompleteEmpty,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      color: AppColors.borderSubtle,
                    ),
                    itemBuilder: (ctx, i) {
                      final pkg = filtered[i];
                      final isSelected = pkg.id == widget.selectedPackageId;
                      return InkWell(
                        onTap: () {
                          widget.onSelected(pkg);
                          setState(() {
                            _isOpen = false;
                            _query = '';
                            _searchCtrl.clear();
                          });
                          _focusNode.unfocus();
                        },
                        child: Container(
                          color: isSelected
                              ? primary.withAlpha(24)
                              : Colors.transparent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pkg.name,
                                      style: TextStyle(
                                        color: isSelected
                                            ? primary
                                            : AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _formatPackageMeta(l10n, pkg),
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Rp ${formatPrice(pkg.price)}',
                                style: TextStyle(
                                  color: isSelected
                                      ? primary
                                      : AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              if (isSelected) ...[
                                const SizedBox(width: 6),
                                Icon(
                                  LucideIcons.check,
                                  size: 15,
                                  color: primary,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ],
    );
  }
}
