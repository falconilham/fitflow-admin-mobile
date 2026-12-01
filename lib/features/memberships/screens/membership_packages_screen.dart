import 'package:flutter/material.dart';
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
import '../../../shared/widgets/drawer_menu_button.dart';
import '../../../shared/widgets/feature_guide_banner.dart';
import 'add_edit_membership_package_screen.dart';

class MembershipPackagesScreen extends ConsumerStatefulWidget {
  const MembershipPackagesScreen({super.key});

  @override
  ConsumerState<MembershipPackagesScreen> createState() =>
      _MembershipPackagesScreenState();
}

class _MembershipPackagesScreenState
    extends ConsumerState<MembershipPackagesScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _statusFilter = 'ALL'; // 'ALL' | 'ACTIVE' | 'INACTIVE'
  String _sortBy = 'newest'; // 'newest' | 'oldest' | 'name_asc' | 'price_asc' | 'price_desc'
  bool _showGuide = false;

  bool _loading = true;
  String? _error;
  List<MembershipPackage> _packages = const [];
  final Set<int> _togglingIds = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
    if (gymId == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref.read(apiRepositoryProvider).getPackages(gymId);
      final filtered = list.where((p) => p.type != 'PT').toList();
      if (!mounted) return;
      setState(() {
        _packages = filtered;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final langCode = Localizations.localeOf(context).languageCode;
      setState(() {
        _error = ErrorHandler.parse(e, languageCode: langCode);
        _loading = false;
      });
    }
  }

  Future<void> _openEditor([MembershipPackage? existing]) async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => AddEditMembershipPackageScreen(existing: existing),
      ),
    );
    if (result == 'saved' || result == 'deleted') {
      await _load();
    }
  }

  Future<void> _toggleStatus(MembershipPackage pkg, bool nextActive) async {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    setState(() => _togglingIds.add(pkg.id));
    try {
      await ref
          .read(apiRepositoryProvider)
          .updatePackage(pkg.id, {'isActive': nextActive});
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nextActive ? l10n.pkgToggleActiveSuccess : l10n.pkgToggleInactiveSuccess,
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorHandler.parse(e, languageCode: langCode)),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _togglingIds.remove(pkg.id));
      }
    }
  }

  Future<void> _deletePackage(MembershipPackage pkg) async {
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
                l10n.pkgDeleteDesc(pkg.name),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13.5,
                  height: 1.45,
                ),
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        l10n.commonDelete,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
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
    try {
      await ref.read(apiRepositoryProvider).deletePackage(pkg.id);
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pkgDeletedSuccess),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorHandler.parse(e, languageCode: langCode)),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  List<MembershipPackage> _filteredAndSorted() {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = _packages.where((p) {
      if (_statusFilter == 'ACTIVE' && !p.isActive) return false;
      if (_statusFilter == 'INACTIVE' && p.isActive) return false;
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          (p.type ?? '').toLowerCase().contains(q) ||
          (p.description ?? '').toLowerCase().contains(q);
    }).toList();

    switch (_sortBy) {
      case 'oldest':
        filtered.sort((a, b) => a.id.compareTo(b.id));
        break;
      case 'name_asc':
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
      case 'price_asc':
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'newest':
      default:
        filtered.sort((a, b) => b.id.compareTo(a.id));
        break;
    }
    return filtered;
  }

  String _sortLabel(AppLocalizations l10n) {
    switch (_sortBy) {
      case 'oldest':
        return l10n.pkgSortOldest;
      case 'name_asc':
        return l10n.pkgSortNameAsc;
      case 'price_asc':
        return l10n.pkgSortPriceAsc;
      case 'price_desc':
        return l10n.pkgSortPriceDesc;
      case 'newest':
      default:
        return l10n.pkgSortNewest;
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
    final hasSessionPackages = AccessControl.hasSessionPackagesFeature(features);

    final allCount = _packages.length;
    final activeCount = _packages.where((p) => p.isActive).length;
    final inactiveCount = _packages.where((p) => !p.isActive).length;
    final visible = _filteredAndSorted();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const DrawerMenuButton(),
        title: Text(l10n.pkgMobileTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: () => setState(() => _showGuide = !_showGuide),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _showGuide ? AppColors.accent.withAlpha(30) : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _showGuide ? AppColors.accent.withAlpha(90) : AppColors.border,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.helpCircle,
                      size: 14,
                      color: _showGuide ? AppColors.accent : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      l10n.pkgGuidePill,
                      style: TextStyle(
                        color: _showGuide ? AppColors.accent : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header subtitle + primary CTA button + search + filters
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.pkgMobileSubtitle,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                if (_showGuide) ...[
                  const SizedBox(height: 10),
                  FeatureGuideBanner(
                    title: l10n.membershipGuideTitle,
                    summary: l10n.membershipGuideSummary,
                    margin: EdgeInsets.zero,
                    items: [
                      FeatureGuideItem(
                        icon: LucideIcons.calendar,
                        text: l10n.membershipGuidePeriod,
                      ),
                      FeatureGuideItem(
                        icon: LucideIcons.ticket,
                        text: l10n.membershipGuideSession,
                      ),
                      FeatureGuideItem(
                        icon: LucideIcons.sparkles,
                        text: l10n.membershipGuideExtras,
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () => _openEditor(),
                    icon: const Icon(LucideIcons.plus, size: 18),
                    label: Text(
                      l10n.pkgAddBtn,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: l10n.pkgSearchPlaceholder,
                    hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                    prefixIcon: const Icon(
                      LucideIcons.search,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(LucideIcons.x, size: 15, color: AppColors.textSecondary),
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.surface,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.accent),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final item in [
                        ('ALL', l10n.pkgFilterAllCount(allCount)),
                        ('ACTIVE', l10n.pkgFilterActiveCount(activeCount)),
                        ('INACTIVE', l10n.pkgFilterInactiveCount(inactiveCount)),
                      ]) ...[
                        _FilterPill(
                          label: item.$2,
                          selected: _statusFilter == item.$1,
                          onTap: () => setState(() => _statusFilter = item.$1),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.pkgCountLabel(visible.length),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    PopupMenuButton<String>(
                      initialValue: _sortBy,
                      color: AppColors.surface,
                      onSelected: (v) => setState(() => _sortBy = v),
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'newest', child: Text(l10n.pkgSortNewest)),
                        PopupMenuItem(value: 'oldest', child: Text(l10n.pkgSortOldest)),
                        PopupMenuItem(value: 'name_asc', child: Text(l10n.pkgSortNameAsc)),
                        PopupMenuItem(value: 'price_asc', child: Text(l10n.pkgSortPriceAsc)),
                        PopupMenuItem(value: 'price_desc', child: Text(l10n.pkgSortPriceDesc)),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.arrowUpDown,
                              size: 13,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _sortLabel(l10n),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              color: AppColors.accent,
              backgroundColor: AppColors.card,
              onRefresh: _load,
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.accent),
                    )
                  : _error != null
                      ? ListView(
                          children: [
                            const SizedBox(height: 100),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: AppColors.error),
                              ),
                            ),
                          ],
                        )
                      : visible.isEmpty
                          ? ListView(
                              children: [
                                const SizedBox(height: 100),
                                Center(
                                  child: Text(
                                    _packages.isEmpty
                                        ? l10n.pkgEmptyTitle
                                        : (_statusFilter == 'ACTIVE'
                                            ? l10n.pkgEmptyActive
                                            : _statusFilter == 'INACTIVE'
                                                ? l10n.pkgEmptyInactive
                                                : l10n.pkgEmptyFiltered),
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              itemCount: visible.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (_, idx) {
                                final pkg = visible[idx];
                                return _PackageCard(
                                  pkg: pkg,
                                  l10n: l10n,
                                  hasPtFeature: hasPtFeature,
                                  hasSessionPackages: hasSessionPackages,
                                  toggling: _togglingIds.contains(pkg.id),
                                  onToggleActive: (v) => _toggleStatus(pkg, v),
                                  onEdit: () => _openEditor(pkg),
                                  onDelete: () => _deletePackage(pkg),
                                );
                              },
                            ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.pkg,
    required this.l10n,
    required this.hasPtFeature,
    required this.hasSessionPackages,
    required this.toggling,
    required this.onToggleActive,
    required this.onEdit,
    required this.onDelete,
  });

  final MembershipPackage pkg;
  final AppLocalizations l10n;
  final bool hasPtFeature;
  final bool hasSessionPackages;
  final bool toggling;
  final ValueChanged<bool> onToggleActive;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String _formatDurationLabel() {
    if (pkg.type == 'SESSION') {
      if (hasSessionPackages) {
        final unit = pkg.durationMonths == 1
            ? l10n.pkgUnitMonthSingular
            : l10n.pkgUnitMonthPlural;
        final base =
            '${pkg.totalSessions ?? 0} ${l10n.pkgUnitSessionsShort} × ${pkg.sessionDuration ?? 60} ${l10n.pkgUnitMinShort} · ${pkg.durationMonths} $unit';
        if (pkg.overstayFee > 0) {
          return '$base · Rp ${formatPrice(pkg.overstayFee)}/${pkg.overstayInterval}m';
        }
        return base;
      }
      return l10n.pkgPerVisitDaily;
    }
    if (pkg.type == 'WEEK') {
      final unit = pkg.durationMonths == 1
          ? l10n.pkgUnitWeekSingular
          : l10n.pkgUnitWeekPlural;
      return '${pkg.durationMonths} $unit';
    }
    final unit = pkg.durationMonths == 1
        ? l10n.pkgUnitMonthSingular
        : l10n.pkgUnitMonthPlural;
    return '${pkg.durationMonths} $unit';
  }

  @override
  Widget build(BuildContext context) {
    final originalPrice = pkg.originalPrice ?? 0;
    final hasDiscount = originalPrice > pkg.price && originalPrice > 0;
    final discountPct = hasDiscount
        ? (((originalPrice - pkg.price) / originalPrice) * 100).round()
        : 0;

    return Opacity(
      opacity: pkg.isActive ? 1.0 : 0.75,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: pkg.isActive ? AppColors.border : AppColors.borderSubtle,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row: status + target pills on left, toggle switch on right
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _chip(
                        pkg.isActive ? l10n.commonActive : l10n.commonInactive,
                        bg: pkg.isActive
                            ? AppColors.successPillBg
                            : AppColors.error.withAlpha(28),
                        fg: pkg.isActive
                            ? AppColors.successPillText
                            : AppColors.error,
                      ),
                      if (pkg.applicableTo == 'NEW_ONLY')
                        _chip(
                          l10n.pkgBadgeNewOnly,
                          bg: AppColors.infoPillBg,
                          fg: AppColors.infoPillText,
                        )
                      else if (pkg.applicableTo == 'EXISTING_ONLY')
                        _chip(
                          l10n.pkgBadgeExistingOnly,
                          bg: AppColors.warningPillBg,
                          fg: AppColors.warningPillText,
                        ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 30,
                  child: Switch(
                    value: pkg.isActive,
                    activeThumbColor: AppColors.accent,
                    onChanged: toggling ? null : onToggleActive,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Title & description
            Text(
              pkg.name,
              style: GoogleFonts.figtree(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            if ((pkg.description ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(
                pkg.description!.trim(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  height: 1.35,
                ),
              ),
            ],
            const SizedBox(height: 10),

            // Price row (with strikethrough originalPrice + discount badge)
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
                  _chip(
                    l10n.pkgDiscountOff(discountPct),
                    bg: AppColors.error.withAlpha(35),
                    fg: const Color(0xFFF87171),
                  ),
                ],
              ),
              const SizedBox(height: 2),
            ],
            Text(
              formatCurrency(pkg.price.toDouble()),
              style: GoogleFonts.figtree(
                color: AppColors.accent,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),

            // Duration + Registration fee badge
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _formatDurationLabel(),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                  ),
                ),
                if (!pkg.hasRegistrationFee)
                  _chip(
                    l10n.pkgNoAdminFee,
                    bg: AppColors.successPillBg,
                    fg: AppColors.successPillText,
                  )
                else if (pkg.registrationFeeMode == 'PER_PACKAGE')
                  _chip(
                    l10n.pkgAdminFeeOnce,
                    bg: AppColors.infoPillBg,
                    fg: AppColors.infoPillText,
                  ),
              ],
            ),

            // Promo & Bundling Chips — bonusPt strictly gated by hasPtFeature!
            if ((hasPtFeature && pkg.bonusPtSessions > 0) ||
                pkg.bonusDays > 0 ||
                pkg.memberCapacity > 1 ||
                pkg.allowAddonMembers ||
                (pkg.campaignQuota ?? 0) > 0 ||
                pkg.includedAddOns.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (hasPtFeature && pkg.bonusPtSessions > 0)
                    _chip(
                      l10n.pkgBonusPtBadge(pkg.bonusPtSessions),
                      bg: AppColors.accent,
                      fg: Colors.black,
                    ),
                  if (pkg.bonusDays > 0)
                    _chip(
                      l10n.pkgBonusDaysBadge(pkg.bonusDays),
                      bg: AppColors.warningPillBg,
                      fg: AppColors.warningPillText,
                    ),
                  if (pkg.memberCapacity > 1)
                    _chip(
                      l10n.pkgCapacityBadge(pkg.memberCapacity),
                      bg: AppColors.infoPillBg,
                      fg: AppColors.infoPillText,
                    ),
                  if (pkg.allowAddonMembers)
                    _chip(
                      l10n.pkgExtraMemberBadge,
                      bg: AppColors.surface,
                      fg: AppColors.textSecondary,
                    ),
                  if ((pkg.campaignQuota ?? 0) > 0)
                    _chip(
                      l10n.pkgQuotaBadge(pkg.campaignQuota!),
                      bg: AppColors.surface,
                      fg: AppColors.textSecondary,
                    ),
                  for (final addon in pkg.includedAddOns)
                    _chip(
                      '${addon.name} (${addon.pricingMode == 'FREE' ? l10n.pkgFormAddonFree : formatCurrency((addon.discountedPrice ?? addon.price).toDouble())})',
                      bg: AppColors.accentPill,
                      fg: AppColors.accent,
                    ),
                ],
              ),
            ],

            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.borderSubtle),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(LucideIcons.pencil, size: 14),
                    label: Text(l10n.commonEdit),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: onDelete,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.error.withAlpha(24),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.error.withAlpha(65)),
                    ),
                    child: const Icon(
                      LucideIcons.trash2,
                      size: 16,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, {required Color bg, required Color fg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
