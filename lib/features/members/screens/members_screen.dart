import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/api_repository.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/dashboard/providers/dashboard_providers.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/error_handler.dart';
import '../../../shared/utils/format.dart';

final memberSearchProvider = StateProvider<String>((_) => '');
final memberStatusFilterProvider = StateProvider<String>((_) => 'all');
final memberSortProvider = StateProvider<String>((_) => 'createdAt');
final memberSortOrderProvider = StateProvider<String>((_) => 'desc');
final memberViewModeProvider = StateProvider<String>((_) => 'grid'); // 'grid' | 'table'

const _pageLimit = 20;

class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key});
  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  final _searchCtrl = TextEditingController();
  List<Member> _members = [];
  int _totalMembers = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 1;
  bool _fetching = false;
  int? _loggingVisitId;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _load({bool reset = false}) async {
    if (_fetching) return;
    final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
    if (gymId == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    _fetching = true;
    final page = reset ? 1 : _page;
    final search = ref.read(memberSearchProvider);
    final status = ref.read(memberStatusFilterProvider);
    final sortBy = ref.read(memberSortProvider);
    final sortOrder = ref.read(memberSortOrderProvider);

    try {
      final res = await ref.read(apiRepositoryProvider).getMembersPage(
            gymId,
            search: search,
            status: status,
            sortBy: sortBy,
            sortOrder: sortOrder,
            page: page,
            limit: _pageLimit,
          );
      if (!mounted) return;
      setState(() {
        _members = reset ? res.members : [..._members, ...res.members];
        _totalMembers = res.total;
        _page = page + 1;
        _hasMore = res.members.length == _pageLimit;
        _loading = false;
        _loadingMore = false;
      });
    } catch (e) {
      debugPrint('Members fetch error: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadingMore = false;
      });
    } finally {
      _fetching = false;
    }
  }

  void _refresh() {
    setState(() {
      _loading = true;
      _page = 1;
      _members = [];
      _hasMore = true;
    });
    ref.invalidate(dashboardStatsProvider);
    _load(reset: true);
  }

  void _onSearchChanged(String v) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(memberSearchProvider.notifier).state = v;
      _refresh();
    });
    setState(() {});
  }

  void _onStatusChanged(String s) {
    ref.read(memberStatusFilterProvider.notifier).state = s;
    _refresh();
  }

  void _onSortChanged(String by, String order) {
    ref.read(memberSortProvider.notifier).state = by;
    ref.read(memberSortOrderProvider.notifier).state = order;
    _refresh();
  }

  bool _isMemberActive(Member m) {
    if (m.suspended || m.isArchived) return false;
    final lower = m.status.trim().toLowerCase();
    if (lower == 'expired' || lower == 'deleted') return false;
    if (m.endDate.isNotEmpty) {
      try {
        final parsed = DateTime.parse(m.endDate);
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final end = DateTime(parsed.year, parsed.month, parsed.day);
        if (end.isBefore(today)) return false;
      } catch (_) {}
    }
    return lower == 'active';
  }

  Future<void> _handleLogVisit(Member m) async {
    if (_loggingVisitId != null) return;
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    setState(() => _loggingVisitId = m.id);
    try {
      final res = await ref.read(apiRepositoryProvider).logMemberVisit(m.id);
      if (!mounted) return;
      final total = (res['totalSessions'] as num?)?.toInt() ?? (m.totalSessions ?? 0);
      final used = (res['usedSessions'] as num?)?.toInt() ?? ((m.usedSessions ?? 0) + 1);
      final remaining = (total - used).clamp(0, total);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.membersLogVisitSuccess(m.name, remaining, total)),
          backgroundColor: AppColors.success,
        ),
      );
      _refresh();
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
        setState(() => _loggingVisitId = null);
      }
    }
  }

  Future<void> _handleSuspendToggle(Member m) async {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    final isSuspended = m.suspended;
    if (isSuspended) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            '${l10n.membersActivate} ${m.name}?',
            style: const TextStyle(color: AppColors.textPrimary),
          ),
          content: Text(
            m.name,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.black,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                l10n.membersActivate,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
      if (confirm != true) return;
      try {
        await ref.read(apiRepositoryProvider).suspendMember(m.id, suspended: false);
        _refresh();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l10n.membersActivate}: ${m.name}')),
          );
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
      }
    } else {
      final reasonCtrl = TextEditingController();
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            '${l10n.membersSuspend} ${m.name}',
            style: const TextStyle(color: AppColors.textPrimary),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                m.name,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: reasonCtrl,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                decoration: InputDecoration(
                  labelText: l10n.membersSuspend,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF59E0B),
                foregroundColor: Colors.black,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                l10n.membersSuspend,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
      if (confirm != true) return;
      try {
        await ref.read(apiRepositoryProvider).suspendMember(
              m.id,
              suspended: true,
              reason: reasonCtrl.text.trim().isNotEmpty ? reasonCtrl.text.trim() : null,
            );
        _refresh();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l10n.membersSuspend}: ${m.name}')),
          );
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
      }
    }
  }

  Future<void> _handleRestore(Member m) async {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    try {
      final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
      await ref.read(apiRepositoryProvider).restoreMember(m.id, gymId: gymId);
      _refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.membersRestoreBtn}: ${m.name}'),
            backgroundColor: AppColors.success,
          ),
        );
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
    }
  }

  Future<void> _handlePermanentDelete(Member m) async {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          l10n.membersPermanentDeleteTitle,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          l10n.membersPermanentDeleteDesc(m.name),
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.membersPermanentDeleteBtn,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
      await ref.read(apiRepositoryProvider).permanentDeleteMember(m.id, gymId: gymId);
      _refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.membersPermanentDeleteBtn}: ${m.name}')),
        );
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
    }
  }

  Future<void> _handleArchiveOrDelete(Member m) async {
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    final confirm = await showModalBottomSheet<bool>(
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
              const Icon(LucideIcons.trash2, color: AppColors.error, size: 22),
              const SizedBox(height: 12),
              Text(
                l10n.memberArchiveTitle,
                style: GoogleFonts.figtree(
                  color: AppColors.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.memberArchiveDesc(m.name),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(l10n.commonCancel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(
                        l10n.memberArchiveAction,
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
    if (confirm != true) return;
    try {
      final gymId = ref.read(authProvider).valueOrNull?.activeGymId;
      await ref.read(apiRepositoryProvider).deleteMember(m.id, gymId: gymId);
      _refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.memberArchiveSuccess),
            backgroundColor: AppColors.success,
          ),
        );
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
    }
  }

  void _showWaiverDetails(Member m) {
    final l10n = AppLocalizations.of(context)!;
    final primary = Theme.of(context).colorScheme.primary;
    final primaryContrast =
        primary.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              m.waiverAccepted ? LucideIcons.shieldCheck : LucideIcons.fileText,
              color: m.waiverAccepted ? AppColors.success : AppColors.error,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              l10n.memberWaiverTitle,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 17),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              m.name,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            if (m.memberId != null && m.memberId!.isNotEmpty)
              Text(
                'ID: ${m.memberId}',
                style: TextStyle(color: primary, fontSize: 12),
              ),
            const SizedBox(height: 12),
            _infoRow(
              l10n.memberWaiverStatusLabel,
              m.waiverAccepted ? l10n.memberWaiverSigned : l10n.memberWaiverUnsigned,
            ),
            _infoRow(
              l10n.memberParqLabel,
              m.parqHasCondition ? l10n.memberParqAlert : l10n.memberParqNormal,
            ),
            if (m.phone != null && m.phone!.isNotEmpty)
              _infoRow(l10n.memberContactLabel, m.phone!),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: primaryContrast,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              l10n.commonClose,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getSortLabel(AppLocalizations l10n, String by, String order) {
    if ((by == 'createdAt' || by == 'joinDate') && order == 'desc') {
      return l10n.membersSortNewest;
    }
    if ((by == 'createdAt' || by == 'joinDate') && order == 'asc') {
      return l10n.membersSortOldest;
    }
    if (by == 'name' && order == 'asc') return l10n.membersSortNameAsc;
    if (by == 'name' && order == 'desc') return l10n.membersSortNameDesc;
    if (by == 'endDate' && order == 'asc') return l10n.membersSortExpiring;
    return l10n.membersSortNewest;
  }

  PopupMenuItem<String> _sortMenuItem(
    String val,
    String label,
    bool isSelected,
    Color primary,
  ) {
    return PopupMenuItem<String>(
      value: val,
      child: Row(
        children: [
          Icon(
            isSelected ? Icons.check_rounded : Icons.radio_button_unchecked_rounded,
            size: 16,
            color: isSelected ? primary : AppColors.textMuted,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? primary : AppColors.textPrimary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final statusFilter = ref.watch(memberStatusFilterProvider);
    final sortBy = ref.watch(memberSortProvider);
    final sortOrder = ref.watch(memberSortOrderProvider);
    final viewMode = ref.watch(memberViewModeProvider);
    final authState = ref.watch(authProvider).valueOrNull;
    final admin = authState?.admin;
    final isOwner = admin?.isOwner ?? false;
    final isSales = admin?.isSales ?? false;
    final gyms = ref.watch(myGymsProvider).valueOrNull ?? const <GymSimple>[];
    final features = AccessControl.resolveActiveFeatures(
      admin: admin,
      gyms: gyms,
      activeGymId: authState?.activeGymId,
    );
    final hasSessionPackages = AccessControl.hasSessionPackagesFeature(features);
    final hasPtFeature = AccessControl.hasPtFeature(features);
    final stats = ref.watch(dashboardStatsProvider).valueOrNull;

    final primary = Theme.of(context).colorScheme.primary;
    final primaryContrast =
        primary.computeLuminance() > 0.5 ? Colors.black : Colors.white;

    final allBadge = stats != null
        ? (stats.totalMembers - stats.archivedMembers).clamp(0, stats.totalMembers)
        : null;

    final filterPills = <({String key, String label, int? count})>[
      (key: 'all', label: l10n.membersFilterAllShort, count: allBadge),
      (key: 'active', label: l10n.memberFilterActive, count: stats?.activeMembers),
      (key: 'expired', label: l10n.membersFilterExpiredShort, count: stats?.expiredMembers),
      (key: 'expiring', label: l10n.membersFilterExpiringShort, count: null),
      (key: 'suspended', label: l10n.memberFilterSuspended, count: stats?.suspendedMembers),
      (key: 'archived', label: l10n.memberFilterArchived, count: stats?.archivedMembers),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 768;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header Title + Compact Import + Full-Width Add CTA (matching Web Mobile 1:1) ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.menuMember,
                                style: GoogleFonts.figtree(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: isWide ? 28 : 25,
                                  height: 1.15,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.membersSubtitle,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!isSales) ...[
                          const SizedBox(width: 12),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(color: AppColors.border),
                              backgroundColor: AppColors.surface,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(LucideIcons.upload, size: 15),
                            label: Text(
                              l10n.membersImportShort,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12.5,
                              ),
                            ),
                            onPressed: () => context.push(AppRoutes.importMember),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: primaryContrast,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: Icon(LucideIcons.plus, size: 18, color: primaryContrast),
                        label: Text(
                          l10n.membersAddBtn,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        onPressed: () => context.push(AppRoutes.addMember),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Search Bar ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: TextField(
                  controller: _searchCtrl,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: l10n.membersSearchHint,
                    hintStyle: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 14,
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                    prefixIcon: const Icon(
                      LucideIcons.search,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear_rounded,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                            onPressed: () {
                              _searchCtrl.clear();
                              _onSearchChanged('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.borderSubtle),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.borderSubtle),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: primary),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                  ),
                  onChanged: _onSearchChanged,
                ),
              ),

              // ── Horizontal Filter Pills (matching Web Mobile 1:1) ──
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filterPills.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (ctx, idx) {
                    final pill = filterPills[idx];
                    final isSelected = statusFilter == pill.key;
                    final labelText = pill.count != null
                        ? '${pill.label} · ${pill.count}'
                        : pill.label;
                    return InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => _onStatusChanged(pill.key),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? primary.withAlpha(36)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isSelected
                                ? primary.withAlpha(115)
                                : AppColors.borderSubtle,
                          ),
                        ),
                        child: Text(
                          labelText,
                          style: TextStyle(
                            color: isSelected ? primary : AppColors.textSecondary,
                            fontSize: 12.5,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ── Count & Compact Sort Row ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.membersCountLabel(
                        _totalMembers > 0 ? _totalMembers : _members.length,
                      ),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isWide) ...[
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.borderSubtle),
                            ),
                            padding: const EdgeInsets.all(2),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(6),
                                  onTap: () => ref
                                      .read(memberViewModeProvider.notifier)
                                      .state = 'table',
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: viewMode == 'table'
                                          ? primary
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Icon(
                                      LucideIcons.list,
                                      size: 15,
                                      color: viewMode == 'table'
                                          ? primaryContrast
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  borderRadius: BorderRadius.circular(6),
                                  onTap: () => ref
                                      .read(memberViewModeProvider.notifier)
                                      .state = 'grid',
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: viewMode == 'grid'
                                          ? primary
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Icon(
                                      LucideIcons.layoutGrid,
                                      size: 15,
                                      color: viewMode == 'grid'
                                          ? primaryContrast
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        PopupMenuButton<String>(
                          color: AppColors.card,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          onSelected: (val) {
                            final parts = val.split(':');
                            _onSortChanged(parts[0], parts[1]);
                          },
                          itemBuilder: (ctx) => [
                            _sortMenuItem(
                              'createdAt:desc',
                              l10n.membersSortNewest,
                              (sortBy == 'createdAt' || sortBy == 'joinDate') &&
                                  sortOrder == 'desc',
                              primary,
                            ),
                            _sortMenuItem(
                              'createdAt:asc',
                              l10n.membersSortOldest,
                              (sortBy == 'createdAt' || sortBy == 'joinDate') &&
                                  sortOrder == 'asc',
                              primary,
                            ),
                            _sortMenuItem(
                              'name:asc',
                              l10n.membersSortNameAsc,
                              sortBy == 'name' && sortOrder == 'asc',
                              primary,
                            ),
                            _sortMenuItem(
                              'name:desc',
                              l10n.membersSortNameDesc,
                              sortBy == 'name' && sortOrder == 'desc',
                              primary,
                            ),
                            _sortMenuItem(
                              'endDate:asc',
                              l10n.membersSortExpiring,
                              sortBy == 'endDate' && sortOrder == 'asc',
                              primary,
                            ),
                          ],
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _getSortLabel(l10n, sortBy, sortOrder),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  LucideIcons.chevronDown,
                                  size: 15,
                                  color: AppColors.textPrimary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Members List / Grid / Table ──
              Expanded(
                child: _loading
                    ? Center(
                        child: CircularProgressIndicator(
                          color: primary,
                          strokeWidth: 2.5,
                        ),
                      )
                    : RefreshIndicator(
                        color: primary,
                        backgroundColor: AppColors.card,
                        onRefresh: () async => _refresh(),
                        child: _members.isEmpty
                            ? _buildEmptyState(l10n, primary, primaryContrast)
                            : (viewMode == 'table' && isWide)
                                ? _buildTableView(
                                    isOwner,
                                    hasSessionPackages,
                                    primary,
                                  )
                                : _buildListOrGridView(
                                    isWide: isWide,
                                    isOwner: isOwner,
                                    isSales: isSales,
                                    hasSessionPackages: hasSessionPackages,
                                    hasPtFeature: hasPtFeature,
                                    primary: primary,
                                    primaryContrast: primaryContrast,
                                  ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(
    AppLocalizations l10n,
    Color primary,
    Color primaryContrast,
  ) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 60),
        Center(
          child: Container(
            padding: const EdgeInsets.all(28),
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: primary.withAlpha(28),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(LucideIcons.search, size: 32, color: primary),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.membersEmptyTitle,
                  style: GoogleFonts.figtree(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.membersEmptyDesc,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: primaryContrast,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: Icon(LucideIcons.plus, size: 16, color: primaryContrast),
                  label: Text(
                    l10n.membersAddBtn,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  onPressed: () => context.push(AppRoutes.addMember),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildListOrGridView({
    required bool isWide,
    required bool isOwner,
    required bool isSales,
    required bool hasSessionPackages,
    required bool hasPtFeature,
    required Color primary,
    required Color primaryContrast,
  }) {
    final gymName = ref.read(authProvider).valueOrNull?.admin?.gym?.name ?? 'FitFlow Gym';

    if (isWide) {
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 440,
          mainAxisExtent: 265,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
        ),
        itemCount: _members.length + (_hasMore ? 1 : 0),
        itemBuilder: (ctx, i) {
          if (i == _members.length) {
            if (!_loadingMore) {
              _loadingMore = true;
              _load();
            }
            return Center(
              child: CircularProgressIndicator(color: primary, strokeWidth: 2),
            );
          }
          return _buildCardForMember(
            _members[i],
            gymName: gymName,
            isOwner: isOwner,
            isSales: isSales,
            hasSessionPackages: hasSessionPackages,
            hasPtFeature: hasPtFeature,
          );
        },
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: _members.length + (_hasMore ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (ctx, i) {
        if (i == _members.length) {
          if (!_loadingMore) {
            _loadingMore = true;
            _load();
          }
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: CircularProgressIndicator(color: primary, strokeWidth: 2),
            ),
          );
        }
        return _buildCardForMember(
          _members[i],
          gymName: gymName,
          isOwner: isOwner,
          isSales: isSales,
          hasSessionPackages: hasSessionPackages,
          hasPtFeature: hasPtFeature,
        );
      },
    );
  }

  Widget _buildCardForMember(
    Member m, {
    required String gymName,
    required bool isOwner,
    required bool isSales,
    required bool hasSessionPackages,
    required bool hasPtFeature,
  }) {
    return _MobileMemberCard(
      member: m,
      gymName: gymName,
      isOwner: isOwner,
      isSales: isSales,
      isActive: _isMemberActive(m),
      hasSessionPackages: hasSessionPackages,
      hasPtFeature: hasPtFeature,
      loggingVisit: _loggingVisitId == m.id,
      onOpenDetail: () async {
        await context.push('/members/${m.id}');
        _refresh();
      },
      onExtend: () async {
        await context.push('/members/${m.id}/renew');
        _refresh();
      },
      onEdit: () async {
        await context.push('/members/${m.id}/edit');
        _refresh();
      },
      onDeleteOrArchive: () => _handleArchiveOrDelete(m),
      onRestore: () => _handleRestore(m),
      onPermanentDelete: () => _handlePermanentDelete(m),
      onLogVisit: () => _handleLogVisit(m),
      onOpenHistory: () => context.push('/members/${m.id}/history'),
      onWaiverClick: () => _showWaiverDetails(m),
      onSuspendToggle: () => _handleSuspendToggle(m),
    );
  }

  Widget _buildTableView(
    bool isOwner,
    bool hasSessionPackages,
    Color primary,
  ) {
    final gymName = ref.read(authProvider).valueOrNull?.admin?.gym?.name ?? 'FitFlow Gym';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(AppColors.surface),
            headingTextStyle: GoogleFonts.outfit(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
            ),
            dataRowMaxHeight: 74,
            columnSpacing: 16,
            horizontalMargin: 16,
            columns: const [
              DataColumn(label: Text('MEMBER')),
              DataColumn(label: Text('MEMBER ID')),
              DataColumn(label: Text('STATUS')),
              DataColumn(label: Text('PAKET')),
              DataColumn(label: Text('EXPIRY / SISA')),
              DataColumn(label: Text('AKSI')),
            ],
            rows: _members.map((m) {
              return DataRow(
                onSelectChanged: (_) => context.push('/members/${m.id}'),
                cells: [
                  DataCell(
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.surface,
                          backgroundImage: m.memberPhoto != null && m.memberPhoto!.isNotEmpty
                              ? NetworkImage(m.memberPhoto!)
                              : null,
                          child: m.memberPhoto == null || m.memberPhoto!.isEmpty
                              ? Text(
                                  (m.name.isNotEmpty ? m.name[0] : '?').toLowerCase(),
                                  style: GoogleFonts.outfit(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                m.name,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (m.email.isNotEmpty)
                                Text(
                                  m.email,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  DataCell(
                    Text(
                      m.memberId ?? '-',
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _StatusBadge(status: m.displayStatus),
                        const SizedBox(width: 6),
                        _WaiverChip(
                          waiverAccepted: m.waiverAccepted,
                          parqHasCondition: m.parqHasCondition,
                        ),
                      ],
                    ),
                  ),
                  DataCell(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          m.packageName ?? '-',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        ),
                        if (m.packagePrice != null && m.packagePrice! > 0)
                          Text(
                            'Rp ${formatPrice(m.packagePrice!)}',
                            style: TextStyle(
                              color: primary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  ),
                  DataCell(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          m.endDate.isNotEmpty ? formatDate(m.endDate) : '-',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (m.phone != null && m.phone!.trim().isNotEmpty) ...[
                          IconButton(
                            icon: const Icon(
                              LucideIcons.messageCircle,
                              size: 16,
                              color: Color(0xFF25D366),
                            ),
                            onPressed: () => _launchWhatsApp(m, gymName),
                          ),
                        ],
                        IconButton(
                          icon: Icon(LucideIcons.refreshCw, size: 16, color: primary),
                          onPressed: () async {
                            await context.push('/members/${m.id}/renew');
                            _refresh();
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            LucideIcons.edit2,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () async {
                            await context.push('/members/${m.id}/edit');
                            _refresh();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

Future<void> _launchWhatsApp(Member member, String gymName) async {
  final rawPhone = member.phone;
  if (rawPhone == null || rawPhone.trim().isEmpty) return;
  final cleanPhone = formatWhatsAppNumber(rawPhone);
  final msg = Uri.encodeComponent(
    'Halo ${member.name}! Membership Anda di $gymName akan segera berakhir pada ${formatDate(member.endDate)}. '
    'Yuk perpanjang sekarang untuk menikmati promo spesial dan menjaga rutinitas latihan Anda tanpa jeda!',
  );
  final url = Uri.parse('https://wa.me/$cleanPhone?text=$msg');
  try {
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  } catch (_) {}
}

// ── Mobile Member Card (matching Web Mobile GymMembersPage 1:1) ───────────────

class _MobileMemberCard extends StatelessWidget {
  final Member member;
  final String gymName;
  final bool isOwner;
  final bool isSales;
  final bool isActive;
  final bool hasSessionPackages;
  final bool hasPtFeature;
  final bool loggingVisit;
  final VoidCallback onOpenDetail;
  final VoidCallback onExtend;
  final VoidCallback onEdit;
  final VoidCallback onDeleteOrArchive;
  final VoidCallback onRestore;
  final VoidCallback onPermanentDelete;
  final VoidCallback onLogVisit;
  final VoidCallback onOpenHistory;
  final VoidCallback onWaiverClick;
  final VoidCallback onSuspendToggle;

  const _MobileMemberCard({
    required this.member,
    required this.gymName,
    required this.isOwner,
    required this.isSales,
    required this.isActive,
    required this.hasSessionPackages,
    required this.hasPtFeature,
    required this.loggingVisit,
    required this.onOpenDetail,
    required this.onExtend,
    required this.onEdit,
    required this.onDeleteOrArchive,
    required this.onRestore,
    required this.onPermanentDelete,
    required this.onLogVisit,
    required this.onOpenHistory,
    required this.onWaiverClick,
    required this.onSuspendToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final m = member;
    final primary = Theme.of(context).colorScheme.primary;
    final primaryContrast =
        primary.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    final isArchived = m.isArchived;
    final isSessionPkg = hasSessionPackages && (m.totalSessions ?? 0) > 0;
    final totalSessions = m.totalSessions ?? 0;
    final usedSessions = m.usedSessions ?? 0;
    final remainingVisits = (totalSessions - usedSessions).clamp(0, totalSessions);
    final sessionRatio =
        totalSessions > 0 ? (usedSessions / totalSessions).clamp(0.0, 1.0) : 0.0;
    final hasPhone = m.phone != null && m.phone!.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onOpenDetail,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Top Row: Name + ID on Left, Status Pill + Waiver + ⋮ Menu on Right ──
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.name,
                          style: GoogleFonts.figtree(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 15.5,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          (m.memberId != null && m.memberId!.isNotEmpty)
                              ? m.memberId!
                              : '#${m.id}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _StatusBadge(status: m.displayStatus),
                      if (!isArchived) ...[
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: onWaiverClick,
                          child: _WaiverChip(
                            waiverAccepted: m.waiverAccepted,
                            parqHasCondition: m.parqHasCondition,
                          ),
                        ),
                        PopupMenuButton<String>(
                          color: AppColors.card,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 200),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          icon: const Icon(
                            LucideIcons.moreVertical,
                            size: 17,
                            color: AppColors.textSecondary,
                          ),
                          onSelected: (action) {
                            switch (action) {
                              case 'extend':
                                onExtend();
                                break;
                              case 'whatsapp':
                                _launchWhatsApp(m, gymName);
                                break;
                              case 'log_visit':
                                onLogVisit();
                                break;
                              case 'history':
                                onOpenHistory();
                                break;
                              case 'waiver':
                                onWaiverClick();
                                break;
                              case 'suspend':
                                onSuspendToggle();
                                break;
                            }
                          },
                          itemBuilder: (ctx) => [
                            PopupMenuItem<String>(
                              value: 'extend',
                              child: Row(
                                children: [
                                  Icon(LucideIcons.rotateCw, size: 16, color: primary),
                                  const SizedBox(width: 10),
                                  Text(
                                    l10n.memberExtendTooltip,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (hasPhone)
                              PopupMenuItem<String>(
                                value: 'whatsapp',
                                child: Row(
                                  children: [
                                    const Icon(
                                      LucideIcons.messageCircle,
                                      size: 16,
                                      color: Color(0xFF25D366),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      l10n.membersSendWhatsapp,
                                      style: const TextStyle(
                                        color: Color(0xFF25D366),
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (isSessionPkg && isActive)
                              PopupMenuItem<String>(
                                value: 'log_visit',
                                enabled: !loggingVisit && usedSessions < totalSessions,
                                child: Row(
                                  children: [
                                    Icon(
                                      LucideIcons.checkCircle2,
                                      size: 16,
                                      color: primary,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      l10n.membersLogVisit,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (isSessionPkg)
                              PopupMenuItem<String>(
                                value: 'history',
                                child: Row(
                                  children: [
                                    const Icon(
                                      LucideIcons.clock,
                                      size: 16,
                                      color: AppColors.textPrimary,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      l10n.membersVisitHistory,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            PopupMenuItem<String>(
                              value: 'waiver',
                              child: Row(
                                children: [
                                  Icon(
                                    LucideIcons.shieldCheck,
                                    size: 16,
                                    color: m.waiverAccepted
                                        ? const Color(0xFF38BDF8)
                                        : AppColors.error,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    l10n.memberWaiverTooltip,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!isSales)
                              PopupMenuItem<String>(
                                value: 'suspend',
                                child: Row(
                                  children: [
                                    Icon(
                                      m.suspended
                                          ? LucideIcons.checkCircle
                                          : LucideIcons.ban,
                                      size: 16,
                                      color: m.suspended
                                          ? const Color(0xFF10B981)
                                          : const Color(0xFFF59E0B),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      m.suspended
                                          ? l10n.membersActivate
                                          : l10n.membersSuspend,
                                      style: TextStyle(
                                        color: m.suspended
                                            ? const Color(0xFF10B981)
                                            : const Color(0xFFF59E0B),
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ── Package & Validity Info ──
              Text(
                (m.packageName != null && m.packageName!.isNotEmpty)
                    ? m.packageName!
                    : l10n.membersNoPackage,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                isSessionPkg
                    ? l10n.membersSessionsLeft(remainingVisits, totalSessions)
                    : m.endDate.isNotEmpty
                        ? l10n.membersValidUntil(formatDate(m.endDate))
                        : l10n.membersNoExpiry,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),

              if (hasPtFeature &&
                  (m.ptSessionTotal > 0 || m.remainingPtSessions > 0)) ...[
                const SizedBox(height: 6),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text(
                      '${l10n.memberPtSessionsLabel}:',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (m.ptSessionTotal > 0)
                      Text(
                        '${m.ptSessionCompleted}/${m.ptSessionTotal}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    if (m.remainingPtSessions > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: primary.withAlpha(32),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: primary.withAlpha(90)),
                        ),
                        child: Text(
                          l10n.memberPtPkgLeft(m.remainingPtSessions),
                          style: TextStyle(
                            color: primary,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ],

              if (m.suspended &&
                  m.suspensionReason != null &&
                  m.suspensionReason!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  m.suspensionReason!,
                  style: const TextStyle(
                    color: Color(0xFFF59E0B),
                    fontSize: 11.5,
                  ),
                ),
              ],

              if (isSessionPkg) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.membersSessionsUsedLabel,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    Text(
                      '$usedSessions / $totalSessions',
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: sessionRatio,
                    minHeight: 4,
                    backgroundColor: AppColors.borderSubtle,
                    valueColor: AlwaysStoppedAnimation(primary),
                  ),
                ),
              ],

              const SizedBox(height: 14),

              // ── Bottom Actions ──
              if (isArchived) ...[
                if (isOwner)
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3B82F6),
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(38),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(LucideIcons.rotateCcw, size: 15),
                          label: Text(
                            l10n.membersRestoreBtn,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          onPressed: onRestore,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFEF4444),
                            side: BorderSide(
                              color: const Color(0xFFEF4444).withAlpha(105),
                            ),
                            minimumSize: const Size.fromHeight(38),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(LucideIcons.trash2, size: 15),
                          label: Text(
                            l10n.membersPermanentDeleteBtn,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          onPressed: onPermanentDelete,
                        ),
                      ),
                    ],
                  ),
              ] else ...[
                if (isSessionPkg && isActive) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 38,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: primaryContrast,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: loggingVisit
                          ? SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: primaryContrast,
                              ),
                            )
                          : Icon(
                              LucideIcons.checkCircle2,
                              size: 15,
                              color: primaryContrast,
                            ),
                      label: Text(
                        l10n.membersLogVisit,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      onPressed: (loggingVisit || usedSessions >= totalSessions)
                          ? null
                          : onLogVisit,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  children: [
                    Expanded(
                      child: _CardActionButton(
                        icon: LucideIcons.rotateCw,
                        label: l10n.membersExtendShort,
                        backgroundColor: primary.withAlpha(30),
                        borderColor: primary.withAlpha(90),
                        foregroundColor: primary,
                        onTap: onExtend,
                      ),
                    ),
                    if (!isSales) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CardActionButton(
                          icon: LucideIcons.edit2,
                          label: l10n.commonEdit,
                          backgroundColor: AppColors.card,
                          borderColor: AppColors.border,
                          foregroundColor: AppColors.textPrimary,
                          onTap: onEdit,
                        ),
                      ),
                    ],
                    if (isOwner) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CardActionButton(
                          icon: LucideIcons.trash2,
                          label: l10n.commonDelete,
                          backgroundColor: const Color(0xFFEF4444).withAlpha(26),
                          borderColor: const Color(0xFFEF4444).withAlpha(60),
                          foregroundColor: const Color(0xFFF87171),
                          onTap: onDeleteOrArchive,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CardActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color borderColor;
  final Color foregroundColor;
  final VoidCallback onTap;

  const _CardActionButton({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.borderColor,
    required this.foregroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: foregroundColor),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foregroundColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Status Badges & Chips ───────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Color bg;
    Color fg;
    String label;

    switch (status.toLowerCase()) {
      case 'active':
        bg = const Color(0xFF10B981).withAlpha(35);
        fg = const Color(0xFF34D399);
        label = l10n.membersStatusActive;
        break;
      case 'suspended':
        bg = const Color(0xFFF59E0B).withAlpha(35);
        fg = const Color(0xFFFBBF24);
        label = l10n.membersStatusSuspended;
        break;
      case 'expired':
        bg = const Color(0xFFEF4444).withAlpha(35);
        fg = const Color(0xFFF87171);
        label = l10n.membersStatusExpired;
        break;
      case 'archived':
      case 'deleted':
        bg = Colors.white.withAlpha(20);
        fg = AppColors.textMuted;
        label = l10n.membersStatusArchived;
        break;
      default:
        bg = AppColors.accent.withAlpha(30);
        fg = AppColors.accent;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withAlpha(80)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _WaiverChip extends StatelessWidget {
  final bool waiverAccepted;
  final bool parqHasCondition;
  const _WaiverChip({
    required this.waiverAccepted,
    required this.parqHasCondition,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!waiverAccepted) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444).withAlpha(25),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFFEF4444).withAlpha(70)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.fileText, size: 9, color: Color(0xFFF87171)),
            const SizedBox(width: 3),
            Text(
              l10n.memberNoWaiverChip,
              style: const TextStyle(
                color: Color(0xFFF87171),
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    if (parqHasCondition) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFF59E0B).withAlpha(25),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFFF59E0B).withAlpha(70)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.alertTriangle, size: 9, color: Color(0xFFFBBF24)),
            const SizedBox(width: 3),
            Text(
              l10n.memberParqAlertChip,
              style: const TextStyle(
                color: Color(0xFFFBBF24),
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withAlpha(25),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: const Color(0xFF10B981).withAlpha(70)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.shieldCheck, size: 9, color: Color(0xFF34D399)),
          const SizedBox(width: 3),
          Text(
            l10n.memberWaiverChip,
            style: const TextStyle(
              color: Color(0xFF34D399),
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
