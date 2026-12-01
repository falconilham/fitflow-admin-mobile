class AdminInfo {
  final int id;
  final String name;
  final String email;
  final String role;
  final int? gymId;
  final GymInfo? gym;
  final List<GymInfo> ownedGyms;
  final List<String>? permissions;

  AdminInfo({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.gymId,
    this.gym,
    this.ownedGyms = const [],
    this.permissions,
  });

  bool get isOwner {
    final r = role.toLowerCase();
    return r == 'owner' || r == 'super_admin' || r == 'superadmin';
  }

  bool get isSales => role.trim().toLowerCase() == 'sales';

  String get roleBadgeLabel {
    switch (role.trim().toLowerCase()) {
      case 'owner':
        return 'OWNER';
      case 'super_admin':
      case 'superadmin':
        return 'SUPER ADMIN';
      case 'admin':
        return 'ADMIN';
      case 'manager':
        return 'MANAGER';
      case 'sales':
        return 'SALES';
      case 'cashier':
        return 'CASHIER';
      case 'receptionist':
        return 'RECEPTIONIST';
      case 'staff':
        return 'STAFF';
      default:
        final normalized = role.trim().replaceAll('_', ' ');
        return normalized.isEmpty ? 'ADMIN' : normalized.toUpperCase();
    }
  }

  String? get gymName => gym?.name;

  factory AdminInfo.fromJson(Map<String, dynamic> json) {
    final rawGym = json['gym'] ?? json['Gym'];
    final rawOwned = (json['ownedGyms'] ?? json['OwnedGyms']) as List?;
    final rawPerms = json['permissions'] as List?;
    return AdminInfo(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? '',
      gymId: (json['gymId'] as num?)?.toInt(),
      gym: rawGym is Map<String, dynamic>
          ? GymInfo.fromJson(rawGym)
          : (rawGym is Map
              ? GymInfo.fromJson(Map<String, dynamic>.from(rawGym))
              : null),
      ownedGyms: rawOwned
              ?.whereType<Map>()
              .map((e) => GymInfo.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      permissions: rawPerms?.map((e) => e.toString()).toList(),
    );
  }
}

List<String>? _parseFeatureKeys(dynamic rawFeatures) {
  if (rawFeatures is! List) return null;
  final keys = <String>[];
  for (final item in rawFeatures) {
    if (item is String && item.trim().isNotEmpty) {
      keys.add(item.trim());
    } else if (item is Map) {
      final key = item['feature']?.toString().trim() ?? '';
      if (key.isNotEmpty) keys.add(key);
    }
  }
  return keys;
}

class GymInfo {
  final int id;
  final String name;
  final String? logo;
  final String? primaryColor;
  final String? secondaryColor;
  final List<String>? features;
  GymInfo({
    this.id = 0,
    required this.name,
    this.logo,
    this.primaryColor,
    this.secondaryColor,
    this.features,
  });
  factory GymInfo.fromJson(Map<String, dynamic> json) => GymInfo(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name'] as String? ?? '',
        logo: json['logo'] as String?,
        primaryColor: json['primaryColor'] as String?,
        secondaryColor: json['secondaryColor'] as String?,
        features: _parseFeatureKeys(json['features']),
      );
}

class GymSimple {
  final int id;
  final String name;
  final String? logo;
  final String? primaryColor;
  final String? secondaryColor;
  final List<String>? features;

  GymSimple({
    required this.id,
    required this.name,
    this.logo,
    this.primaryColor,
    this.secondaryColor,
    this.features,
  });

  factory GymSimple.fromJson(Map<String, dynamic> json) {
    return GymSimple(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      logo: json['logo'] as String?,
      primaryColor: json['primaryColor'] as String?,
      secondaryColor: json['secondaryColor'] as String?,
      features: _parseFeatureKeys(json['features']),
    );
  }
}

class GymBranding {
  final String name;
  final String? logo;
  final String? primaryColor;
  final String? secondaryColor;
  final bool hasWhiteLabel;

  const GymBranding({
    required this.name,
    this.logo,
    this.primaryColor,
    this.secondaryColor,
    this.hasWhiteLabel = false,
  });
}

class AccessControl {
  static GymBranding resolveGymBranding({
    required AdminInfo? admin,
    required List<GymSimple> gyms,
    required int? activeGymId,
    GymSettings? settings,
    String defaultName = 'FitFlow Gym',
  }) {
    final features = resolveActiveFeatures(
      admin: admin,
      gyms: gyms,
      activeGymId: activeGymId,
    );
    final hasWhiteLabel = features?.any(
          (f) {
            final lower = f.toLowerCase();
            return lower == 'white_label' || lower == 'whitelabel';
          },
        ) ??
        false;

    GymSimple? matchedSimple;
    GymInfo? matchedInfo;
    if (activeGymId != null) {
      for (final g in gyms) {
        if (g.id == activeGymId) {
          matchedSimple = g;
          break;
        }
      }
      if (admin != null) {
        for (final g in admin.ownedGyms) {
          if (g.id == activeGymId) {
            matchedInfo = g;
            break;
          }
        }
        if (matchedInfo == null &&
            admin.gym != null &&
            (admin.gym!.id == activeGymId || admin.gym!.id == 0)) {
          matchedInfo = admin.gym;
        }
      }
    }
    matchedInfo ??= admin?.gym;

    final resolvedName = (settings != null && settings.name.isNotEmpty)
        ? settings.name
        : (matchedSimple?.name.isNotEmpty == true
            ? matchedSimple!.name
            : (matchedInfo?.name.isNotEmpty == true
                ? matchedInfo!.name
                : defaultName));

    return GymBranding(
      name: resolvedName,
      logo: settings?.logo ?? matchedSimple?.logo ?? matchedInfo?.logo,
      primaryColor: settings?.primaryColor ??
          matchedSimple?.primaryColor ??
          matchedInfo?.primaryColor,
      secondaryColor: settings?.secondaryColor ??
          matchedSimple?.secondaryColor ??
          matchedInfo?.secondaryColor,
      hasWhiteLabel: hasWhiteLabel,
    );
  }

  static List<String>? resolveActiveFeatures({
    required AdminInfo? admin,
    required List<GymSimple> gyms,
    required int? activeGymId,
  }) {
    if (activeGymId != null) {
      for (final g in gyms) {
        if (g.id == activeGymId && g.features != null) return g.features;
      }
      if (admin != null) {
        for (final g in admin.ownedGyms) {
          if (g.id == activeGymId && g.features != null) return g.features;
        }
        if (admin.gym != null &&
            (admin.gym!.id == activeGymId || admin.gym!.id == 0) &&
            admin.gym!.features != null) {
          return admin.gym!.features;
        }
      }
    }
    return admin?.gym?.features;
  }

  static bool canAccess({
    required AdminInfo? admin,
    required List<String>? gymFeatures,
    String? feature,
    String? permission,
    List<String>? roles,
  }) {
    if (admin == null) return false;
    final roleLower = admin.role.toLowerCase();

    if (roles != null && !roles.contains(roleLower)) {
      return false;
    }

    final isPrivileged = admin.isOwner;
    final permToCheck = permission ?? feature;
    if (!isPrivileged && permToCheck != null && admin.permissions != null) {
      final hasPerm = admin.permissions!
          .any((p) => p.toLowerCase() == permToCheck.toLowerCase());
      if (!hasPerm) return false;
    }

    if (feature != null && gymFeatures != null) {
      final hasFeature =
          gymFeatures.any((f) => f.toLowerCase() == feature.toLowerCase());
      if (!hasFeature) return false;
    }

    return true;
  }

  static bool hasPtFeature(List<String>? gymFeatures) {
    if (gymFeatures == null) return false;
    return gymFeatures.any((f) {
      final lower = f.toLowerCase();
      return lower == 'pt_packages' || lower == 'sessions';
    });
  }

  static bool hasSessionPackagesFeature(List<String>? gymFeatures) {
    if (gymFeatures == null) return false;
    return gymFeatures.any((f) => f.toLowerCase() == 'session_packages');
  }

  static bool hasGateAccessFeature(List<String>? gymFeatures) {
    if (gymFeatures == null) return false;
    return gymFeatures.any((f) => f.toLowerCase() == 'gate_access');
  }
}

class OnboardingStatus {
  final bool requireProfile;
  final bool hasProfile;
  final bool hasPackage;
  final bool hasPtPackage;
  final bool hasMember;
  final bool hasCheckIn;
  final int coreCompletedSteps;
  final int coreTotalSteps;
  final bool isCoreCompleted;
  final int completedSteps;
  final int totalSteps;
  final bool isCompleted;

  const OnboardingStatus({
    this.requireProfile = false,
    this.hasProfile = false,
    this.hasPackage = false,
    this.hasPtPackage = false,
    this.hasMember = false,
    this.hasCheckIn = false,
    this.coreCompletedSteps = 0,
    this.coreTotalSteps = 3,
    this.isCoreCompleted = false,
    this.completedSteps = 0,
    this.totalSteps = 3,
    this.isCompleted = false,
  });

  factory OnboardingStatus.fromJson(Map<String, dynamic> json) {
    final requireProfile = json['requireProfile'] == true;
    final hasProfile = json['hasProfile'] == true;
    final hasPackage = json['hasPackage'] == true;
    final hasPtPackage = json['hasPtPackage'] == true || json['hasPtPackages'] == true;
    final hasMember = json['hasMember'] == true;
    final hasCheckIn = json['hasCheckIn'] == true;
    final fallbackCore = [
      if (requireProfile) hasProfile,
      hasPackage,
      hasMember,
      hasCheckIn,
    ].where((e) => e).length;
    final defaultCoreTotal = requireProfile ? 4 : 3;
    final coreCompleted =
        (json['coreCompletedSteps'] as num?)?.toInt() ?? fallbackCore;
    final coreTotal =
        (json['coreTotalSteps'] as num?)?.toInt() ?? defaultCoreTotal;
    return OnboardingStatus(
      requireProfile: requireProfile,
      hasProfile: hasProfile,
      hasPackage: hasPackage,
      hasPtPackage: hasPtPackage,
      hasMember: hasMember,
      hasCheckIn: hasCheckIn,
      coreCompletedSteps: coreCompleted,
      coreTotalSteps: coreTotal,
      isCoreCompleted: json['isCoreCompleted'] == true ||
          coreCompleted >= coreTotal,
      completedSteps: (json['completedSteps'] as num?)?.toInt() ?? coreCompleted,
      totalSteps: (json['totalSteps'] as num?)?.toInt() ?? coreTotal,
      isCompleted: json['isCompleted'] == true,
    );
  }
}

class DashboardStats {
  final int totalMembers;
  final int activeMembers;
  final int expiredMembers;
  final int suspendedMembers;
  final int archivedMembers;
  final int dailyCheckIns;
  final int qrCheckIns;
  final int manualCheckIns;
  final int currentlyInside;
  final List<int> todayHourlyCheckIns;
  final double revenue;
  final double expenses;
  final double dailyExpenses;
  final String? gymExpiryDate;
  final String? gymStatus;
  final OnboardingStatus? onboardingStatus;

  const DashboardStats({
    required this.totalMembers,
    required this.activeMembers,
    this.expiredMembers = 0,
    this.suspendedMembers = 0,
    this.archivedMembers = 0,
    required this.dailyCheckIns,
    this.qrCheckIns = 0,
    this.manualCheckIns = 0,
    this.currentlyInside = 0,
    this.todayHourlyCheckIns = const [],
    this.revenue = 0.0,
    required this.expenses,
    this.dailyExpenses = 0.0,
    this.gymExpiryDate,
    this.gymStatus,
    this.onboardingStatus,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    final expenses = (json['expenses'] ?? json['totalExpenses'] ?? 0) as num;
    final revenue = (json['revenue'] ?? 0) as num;
    final dailyExpenses = (json['dailyExpenses'] ?? 0) as num;
    final rawHourly = json['todayHourlyCheckIns'] as List<dynamic>? ?? const [];
    final rawOnboarding = json['onboardingStatus'];
    return DashboardStats(
      totalMembers: (json['totalMembers'] as num?)?.toInt() ?? 0,
      activeMembers: (json['activeMembers'] as num?)?.toInt() ?? 0,
      expiredMembers: (json['expiredMembers'] as num?)?.toInt() ?? 0,
      suspendedMembers: (json['suspendedMembers'] as num?)?.toInt() ?? 0,
      archivedMembers: (json['archivedMembers'] as num?)?.toInt() ?? 0,
      dailyCheckIns: (json['dailyCheckIns'] as num?)?.toInt() ?? 0,
      qrCheckIns: (json['qrCheckIns'] as num?)?.toInt() ?? 0,
      manualCheckIns: (json['manualCheckIns'] as num?)?.toInt() ?? 0,
      currentlyInside: (json['currentlyInside'] as num?)?.toInt() ?? 0,
      todayHourlyCheckIns: rawHourly.map((e) => (e as num?)?.toInt() ?? 0).toList(),
      revenue: revenue.toDouble(),
      expenses: expenses.toDouble(),
      dailyExpenses: dailyExpenses.toDouble(),
      gymExpiryDate: json['gymExpiryDate'] as String?,
      gymStatus: json['gymStatus'] as String?,
      onboardingStatus: rawOnboarding is Map<String, dynamic>
          ? OnboardingStatus.fromJson(rawOnboarding)
          : null,
    );
  }
}

class ExpiringMember {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String photo;
  final String endDate;
  final int daysLeft;

  const ExpiringMember({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.photo,
    required this.endDate,
    required this.daysLeft,
  });

  factory ExpiringMember.fromJson(Map<String, dynamic> json) {
    return ExpiringMember(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Unknown',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      photo: json['photo'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      daysLeft: (json['daysLeft'] as num?)?.toInt() ?? 0,
    );
  }
}

class Member {
  final int id;
  final String name;
  final String? memberId;
  final String status;
  final bool suspended;
  final String? suspensionReason;
  final String? suspensionEndDate;
  final String email;
  final String? phone;
  final String? memberPhoto;
  final String? address;
  final String joinDate;
  final String endDate;
  final int? packageId;
  final String? packageName;
  final int? packagePrice;
  final int? userId;
  final int? referenceMemberId;
  // Wallet / quota balance fields
  final int? totalSessions;
  final int? usedSessions;
  final int? totalMinutes;
  final int? usedMinutes;
  final int? sessionDuration;
  final bool hasVisitPackage;
  // Remaining trainer (PT) sessions from active TrainerPackages
  final int remainingPtSessions;
  // Total & completed PT (TrainingSession) history
  final int ptSessionTotal;
  final int ptSessionCompleted;
  final bool waiverAccepted;
  final bool parqHasCondition;
  final String? rfidCardUid;
  final String? packageType;
  final bool checkedInToday;
  final bool isInsideGym;
  final List<PackageIncludedAddOn> packageAddOns;
  final List<Map<String, dynamic>> activeRentals;

  Member({
    required this.id,
    required this.name,
    this.memberId,
    required this.status,
    required this.suspended,
    this.suspensionReason,
    this.suspensionEndDate,
    required this.email,
    this.phone,
    this.memberPhoto,
    this.address,
    required this.joinDate,
    required this.endDate,
    this.packageId,
    this.packageName,
    this.packagePrice,
    this.userId,
    this.referenceMemberId,
    this.totalSessions,
    this.usedSessions,
    this.totalMinutes,
    this.usedMinutes,
    this.sessionDuration,
    this.hasVisitPackage = false,
    this.remainingPtSessions = 0,
    this.ptSessionTotal = 0,
    this.ptSessionCompleted = 0,
    this.waiverAccepted = false,
    this.parqHasCondition = false,
    this.rfidCardUid,
    this.packageType,
    this.checkedInToday = false,
    this.isInsideGym = false,
    this.packageAddOns = const [],
    this.activeRentals = const [],
  });

  bool get isArchived => status.toLowerCase() == 'deleted';

  String get displayStatus {
    if (isArchived) return 'Archived';
    if (suspended) return 'Suspended';
    bool dateExpired = false;
    try {
      final end = DateTime.parse(endDate);
      final today = DateTime.now();
      final endDay = DateTime(end.year, end.month, end.day);
      final todayDay = DateTime(today.year, today.month, today.day);
      dateExpired = endDay.isBefore(todayDay);
    } catch (_) {}
    if (status.toLowerCase() == 'expired' || dateExpired) return 'Expired';
    return status;
  }

  int? get remainingSessions {
    if (totalSessions == null) return null;
    return (totalSessions! - (usedSessions ?? 0)).clamp(0, totalSessions!);
  }

  int? get remainingMinutes {
    if (totalMinutes == null) return null;
    return (totalMinutes! - (usedMinutes ?? 0)).clamp(0, totalMinutes!);
  }

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      memberId: json['memberId'] as String?,
      status: json['status'] as String? ?? 'Inactive',
      suspended: json['suspended'] as bool? ?? false,
      suspensionReason: json['suspensionReason'] as String?,
      suspensionEndDate: json['suspensionEndDate'] as String?,
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      memberPhoto: json['memberPhoto'] as String?,
      address: json['address'] as String?,
      joinDate: json['joinDate'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      packageId: (json['packageId'] as num?)?.toInt(),
      packageName: json['packageName'] ?? (json['MembershipPackage']?['name']),
      packagePrice: (json['packagePrice'] as num?)?.toInt() ?? (json['MembershipPackage']?['price'] as num?)?.toInt(),
      userId: (json['userId'] as num?)?.toInt(),
      referenceMemberId: (json['referenceMemberId'] as num?)?.toInt(),
      totalSessions: (json['totalSessions'] as num?)?.toInt(),
      usedSessions: (json['usedSessions'] as num?)?.toInt(),
      totalMinutes: (json['totalMinutes'] as num?)?.toInt(),
      usedMinutes: (json['usedMinutes'] as num?)?.toInt(),
      sessionDuration: (json['sessionDuration'] as num?)?.toInt(),
      hasVisitPackage: json['hasVisitPackage'] as bool? ?? false,
      remainingPtSessions: (json['remainingSessions'] as num?)?.toInt() ?? 0,
      ptSessionTotal: (json['ptSessionTotal'] as num?)?.toInt() ?? 0,
      ptSessionCompleted: (json['ptSessionCompleted'] as num?)?.toInt() ?? 0,
      waiverAccepted: json['waiverAccepted'] as bool? ?? false,
      parqHasCondition: json['parqHasCondition'] as bool? ?? false,
      rfidCardUid: json['rfidCardUid'] as String?,
      packageType: json['packageType'] as String? ?? (json['MembershipPackage']?['type'] as String?),
      checkedInToday: json['checkedInToday'] as bool? ?? false,
      isInsideGym: json['isInsideGym'] as bool? ?? false,
      packageAddOns: ((json['packageAddOns'] as List?) ??
              (json['MembershipPackage']?['includedAddOns'] as List?) ??
              const [])
          .whereType<Map>()
          .map((e) => PackageIncludedAddOn.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      activeRentals: ((json['activeRentals'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
    );
  }
}

class SessionLog {
  final int id;
  final String timestamp;
  final int duration;
  final String? adminName;
  final String? packageName;

  const SessionLog({
    required this.id,
    required this.timestamp,
    required this.duration,
    this.adminName,
    this.packageName,
  });

  factory SessionLog.fromJson(Map<String, dynamic> json) {
    return SessionLog(
      id: (json['id'] as num?)?.toInt() ?? 0,
      timestamp: json['timestamp'] as String? ?? json['createdAt'] as String? ?? '',
      duration: (json['duration'] as num?)?.toInt() ?? 0,
      adminName: json['adminName'] as String?,
      packageName: json['packageName'] as String?,
    );
  }
}

class LeaderboardEntry {
  final int rank;
  final String name;
  final String? photo;
  final int score;
  final int? entityId;

  const LeaderboardEntry({
    required this.rank,
    required this.name,
    this.photo,
    required this.score,
    this.entityId,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Unknown',
      photo: json['photo'] as String?,
      score: (json['score'] as num?)?.toInt() ?? 0,
      entityId: (json['entityId'] as num?)?.toInt(),
    );
  }
}

class InvestorReport {
  final double grossRevenue;
  final double totalExpenses;
  final double netProfit;
  final double profitMargin;
  final double membershipRev;
  final double personalTrainingRev;
  final double posRev;
  final int newMembers;
  final int totalActiveMembers;
  final int churnedMembers;
  final double churnRate;
  final String? periodStart;
  final String? periodEnd;

  const InvestorReport({
    required this.grossRevenue,
    required this.totalExpenses,
    required this.netProfit,
    required this.profitMargin,
    required this.membershipRev,
    required this.personalTrainingRev,
    required this.posRev,
    required this.newMembers,
    required this.totalActiveMembers,
    required this.churnedMembers,
    required this.churnRate,
    this.periodStart,
    this.periodEnd,
  });

  factory InvestorReport.fromJson(Map<String, dynamic> json) {
    final fh = (json['financialHealth'] as Map?) ?? const {};
    final rd = (json['revenueDistribution'] as Map?) ?? const {};
    final gm = (json['growthMetrics'] as Map?) ?? const {};
    final period = (json['period'] as Map?) ?? const {};

    double asDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    int asInt(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    return InvestorReport(
      grossRevenue: asDouble(fh['grossRevenue']),
      totalExpenses: asDouble(fh['totalExpenses']),
      netProfit: asDouble(fh['netProfit']),
      profitMargin: asDouble(fh['profitMargin']),
      membershipRev: asDouble(rd['membership']),
      personalTrainingRev: asDouble(rd['personalTraining']),
      posRev: asDouble(rd['posAndRetail']),
      newMembers: asInt(gm['newMembers']),
      totalActiveMembers: asInt(gm['totalActiveMembers']),
      churnedMembers: asInt(gm['churnedMembers']),
      churnRate: asDouble(gm['churnRate']),
      periodStart: period['start'] as String?,
      periodEnd: period['end'] as String?,
    );
  }
}

int? _parseNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return num.tryParse(trimmed)?.toInt();
  }
  return null;
}

bool? _parseNullableBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final lower = value.trim().toLowerCase();
    if (lower == 'true' || lower == '1') return true;
    if (lower == 'false' || lower == '0') return false;
  }
  return null;
}

class PackageIncludedAddOn {
  final int id;
  final int addOnId;
  final String name;
  final String icon;
  final String type;
  final int price;
  final String pricingMode; // 'FREE' | 'DISCOUNTED'
  final int? discountedPrice;

  const PackageIncludedAddOn({
    this.id = 0,
    required this.addOnId,
    this.name = '',
    this.icon = 'Footprints',
    this.type = 'RENTAL',
    this.price = 0,
    this.pricingMode = 'FREE',
    this.discountedPrice,
  });

  factory PackageIncludedAddOn.fromJson(Map<String, dynamic> json) {
    final nested = json['AddOnService'] is Map
        ? Map<String, dynamic>.from(json['AddOnService'] as Map)
        : null;
    return PackageIncludedAddOn(
      id: _parseNullableInt(json['id']) ?? 0,
      addOnId:
          _parseNullableInt(json['addOnId']) ??
          _parseNullableInt(json['id']) ??
          0,
      name: json['name'] as String? ?? nested?['name'] as String? ?? '',
      icon: json['icon'] as String? ?? nested?['icon'] as String? ?? 'Footprints',
      type: json['type'] as String? ?? nested?['type'] as String? ?? 'RENTAL',
      price:
          _parseNullableInt(json['price']) ??
          _parseNullableInt(nested?['price']) ??
          0,
      pricingMode: json['pricingMode'] as String? ?? 'FREE',
      discountedPrice: _parseNullableInt(json['discountedPrice']),
    );
  }

  Map<String, dynamic> toPayloadJson() {
    return {
      'addOnId': addOnId,
      'pricingMode': pricingMode,
      if (pricingMode == 'DISCOUNTED' && discountedPrice != null)
        'discountedPrice': discountedPrice,
    };
  }
}

class MembershipPackage {
  final int id;
  final String name;
  final int durationMonths;
  final int price;
  final int? originalPrice;
  final String? type;
  final String? description;
  final bool hasRegistrationFee;
  final int? totalSessions;
  final int? sessionDuration;
  final bool isActive;
  final int memberCapacity;
  final int bonusPtSessions;
  final int bonusDays;
  final String? registrationFeeMode;
  final String applicableTo;
  final String groupPartnerType;
  final bool allowAddonMembers;
  final int? addonPricePerMember;
  final int? campaignQuota;
  final int overstayTolerance;
  final int overstayFee;
  final int overstayInterval;
  final List<PackageIncludedAddOn> includedAddOns;

  MembershipPackage({
    required this.id,
    required this.name,
    required this.durationMonths,
    required this.price,
    this.originalPrice,
    this.type,
    this.description,
    this.hasRegistrationFee = true,
    this.totalSessions,
    this.sessionDuration,
    this.isActive = true,
    this.memberCapacity = 1,
    this.bonusPtSessions = 0,
    this.bonusDays = 0,
    this.registrationFeeMode = 'PER_PERSON',
    this.applicableTo = 'ALL',
    this.groupPartnerType = 'ANY',
    this.allowAddonMembers = false,
    this.addonPricePerMember,
    this.campaignQuota,
    this.overstayTolerance = 0,
    this.overstayFee = 0,
    this.overstayInterval = 30,
    this.includedAddOns = const [],
  });

  bool get isGroupPackage => memberCapacity > 1;
  bool get hasPtSessions => type == 'PT' || bonusPtSessions > 0;
  bool hasPtSessionsFor(bool ptEnabled) =>
      ptEnabled && (type == 'PT' || bonusPtSessions > 0);

  factory MembershipPackage.fromJson(Map<String, dynamic> json) {
    final rawAddOns = (json['includedAddOns'] as List?) ??
        (json['PackageAddOns'] as List?) ??
        const [];
    return MembershipPackage(
      id: _parseNullableInt(json['id']) ?? 0,
      name: json['name'] as String? ?? '',
      durationMonths: _parseNullableInt(json['durationMonths']) ?? 1,
      price: _parseNullableInt(json['price']) ?? 0,
      originalPrice: _parseNullableInt(json['originalPrice']),
      type: json['type'] as String?,
      description: json['description'] as String?,
      hasRegistrationFee: _parseNullableBool(json['hasRegistrationFee']) ?? true,
      totalSessions: _parseNullableInt(json['totalSessions']),
      sessionDuration:
          _parseNullableInt(json['sessionDuration']) ??
          _parseNullableInt(json['defaultDuration']),
      isActive: _parseNullableBool(json['isActive']) ?? true,
      memberCapacity: _parseNullableInt(json['memberCapacity']) ?? 1,
      bonusPtSessions: _parseNullableInt(json['bonusPtSessions']) ?? 0,
      bonusDays: _parseNullableInt(json['bonusDays']) ?? 0,
      registrationFeeMode:
          json['registrationFeeMode'] as String? ?? 'PER_PERSON',
      applicableTo: json['applicableTo'] as String? ?? 'ALL',
      groupPartnerType: json['groupPartnerType'] as String? ?? 'ANY',
      allowAddonMembers: _parseNullableBool(json['allowAddonMembers']) ?? false,
      addonPricePerMember: _parseNullableInt(json['addonPricePerMember']),
      campaignQuota: _parseNullableInt(json['campaignQuota']),
      overstayTolerance: _parseNullableInt(json['overstayTolerance']) ?? 0,
      overstayFee: _parseNullableInt(json['overstayFee']) ?? 0,
      overstayInterval: _parseNullableInt(json['overstayInterval']) ?? 30,
      includedAddOns: rawAddOns
          .whereType<Map>()
          .map(
            (e) => PackageIncludedAddOn.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList(),
    );
  }
}

class Trainer {
  final int id;
  final String name;
  final String? specialty;
  final String? image;
  final String status;
  final double? rating;

  Trainer({
    required this.id,
    required this.name,
    this.specialty,
    this.image,
    this.status = 'Active',
    this.rating,
  });

  factory Trainer.fromJson(Map<String, dynamic> json) {
    return Trainer(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      specialty: json['specialty'] as String?,
      image: json['image'] as String?,
      status: json['status'] as String? ?? 'Active',
      rating: (json['rating'] as num?)?.toDouble(),
    );
  }
}

class GymSettings {
  final int id;
  final String name;
  final String? logo;
  final String primaryColor;
  final String secondaryColor;
  final String? address;
  final String? phone;
  final String? email;
  final int registrationFee;
  final int reRegistrationFee;
  final int inactivityGracePeriod;
  final String mandatoryContact;
  final bool requireMemberId;
  final String? memberIdPrefix;
  final double taxRate;
  final int packageExtensionDays;
  final int packageExtensionPrice;

  const GymSettings({
    this.id = 0,
    this.name = '',
    this.logo,
    this.primaryColor = '#bef264',
    this.secondaryColor = '#1a1a1a',
    this.address,
    this.phone,
    this.email,
    this.registrationFee = 0,
    this.reRegistrationFee = 0,
    this.inactivityGracePeriod = 3,
    this.mandatoryContact = 'none',
    this.requireMemberId = false,
    this.memberIdPrefix = 'MEM-',
    this.taxRate = 0.0,
    this.packageExtensionDays = 30,
    this.packageExtensionPrice = 100000,
  });

  factory GymSettings.fromJson(Map<String, dynamic> json) {
    return GymSettings(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      logo: json['logo'] as String?,
      primaryColor: json['primaryColor'] as String? ?? '#bef264',
      secondaryColor: json['secondaryColor'] as String? ?? '#1a1a1a',
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      registrationFee: (json['registrationFee'] as num?)?.toInt() ?? 0,
      reRegistrationFee: (json['reRegistrationFee'] as num?)?.toInt() ?? 0,
      inactivityGracePeriod: (json['inactivityGracePeriod'] as num?)?.toInt() ?? 3,
      mandatoryContact: json['mandatoryContact'] as String? ?? 'none',
      requireMemberId: json['requireMemberId'] as bool? ?? false,
      memberIdPrefix: json['memberIdPrefix'] as String? ?? 'MEM-',
      taxRate: (json['taxRate'] as num?)?.toDouble() ?? 0.0,
      packageExtensionDays: _parseNullableInt(json['packageExtensionDays']) ?? 30,
      packageExtensionPrice: _parseNullableInt(json['packageExtensionPrice']) ?? 100000,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'primaryColor': primaryColor,
      'secondaryColor': secondaryColor,
      'address': address,
      'phone': phone,
      'email': email,
      'registrationFee': registrationFee,
      'reRegistrationFee': reRegistrationFee,
      'inactivityGracePeriod': inactivityGracePeriod,
      'mandatoryContact': mandatoryContact,
      'requireMemberId': requireMemberId,
      'memberIdPrefix': memberIdPrefix,
      'taxRate': taxRate,
    };
  }
}

class Product {
  final int id;
  final String name;
  final int price;
  final int stock;
  final String category;
  final String? description;
  final String? imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    required this.category,
    this.description,
    this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      category: json['category'] as String? ?? 'Other',
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String? ?? json['image'] as String?,
    );
  }
}

class CheckInRecord {
  final int id;
  final String memberName;
  final String? memberPhoto;
  final String checkedInAt;
  final String? packageName;
  final String? method;
  final String? status;

  CheckInRecord({
    required this.id,
    required this.memberName,
    this.memberPhoto,
    required this.checkedInAt,
    this.packageName,
    this.method,
    this.status,
  });

  factory CheckInRecord.fromJson(Map<String, dynamic> json) {
    return CheckInRecord(
      id: (json['id'] as num?)?.toInt() ?? 0,
      memberName: json['memberName'] as String? ?? json['name'] as String? ?? 'Unknown',
      memberPhoto: json['memberPhoto'] as String?,
      checkedInAt: json['checkedInAt'] as String? ??
          json['timestamp'] as String? ??
          json['createdAt'] as String? ??
          '',
      packageName: json['packageName'] as String? ??
          (json['Member']?['MembershipPackage']?['name'] as String?),
      method: json['method'] as String?,
      status: json['status'] as String?,
    );
  }
}

class GymClass {
  final int id;
  final int gymId;
  final String title;
  final String? description;
  final String trainer;
  final int? trainerId;
  final int? categoryId;
  final String day;
  final String time;
  final String duration;
  final int capacity;
  final int booked;
  final String? color;
  final bool isActive;
  final String? categoryName;
  final String? categoryColor;

  GymClass({
    required this.id,
    required this.gymId,
    required this.title,
    this.description,
    required this.trainer,
    this.trainerId,
    this.categoryId,
    required this.day,
    required this.time,
    required this.duration,
    required this.capacity,
    required this.booked,
    this.color,
    required this.isActive,
    this.categoryName,
    this.categoryColor,
  });

  factory GymClass.fromJson(Map<String, dynamic> json) {
    final categoryJson = json['category'] as Map<String, dynamic>?;
    return GymClass(
      id: (json['id'] as num?)?.toInt() ?? 0,
      gymId: (json['gymId'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      trainer: json['trainer'] as String? ?? '',
      trainerId: (json['trainerId'] as num?)?.toInt(),
      categoryId: (json['categoryId'] as num?)?.toInt(),
      day: json['day'] as String? ?? 'Monday',
      time: json['time'] as String? ?? '08:00',
      duration: json['duration'] as String? ?? '60',
      capacity: (json['capacity'] as num?)?.toInt() ?? 10,
      booked: (json['booked'] as num?)?.toInt() ?? 0,
      color: json['color'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      categoryName: categoryJson?['name'] as String?,
      categoryColor: categoryJson?['color'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'trainerId': trainerId,
      'categoryId': categoryId,
      'day': day,
      'time': time,
      'duration': duration,
      'capacity': capacity,
      'color': color,
      'isActive': isActive,
    };
  }
}

class ClassCategory {
  final int id;
  final int gymId;
  final String name;
  final String? color;

  ClassCategory({
    required this.id,
    required this.gymId,
    required this.name,
    this.color,
  });

  factory ClassCategory.fromJson(Map<String, dynamic> json) {
    return ClassCategory(
      id: (json['id'] as num?)?.toInt() ?? 0,
      gymId: (json['gymId'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      color: json['color'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'color': color,
    };
  }
}

class ClassBooking {
  final int id;
  final int classId;
  final int memberId;
  final int gymId;
  final String status; // 'booked' | 'waitlist' | 'attended' | 'no_show' | 'cancelled'
  final int? waitlistPosition;
  final String bookedAt;
  final String? cancelledAt;
  final String? attendedAt;
  final String? cancelledBy;
  final String? memberName;
  final String? memberPhoto;
  final String? memberIdString;

  ClassBooking({
    required this.id,
    required this.classId,
    required this.memberId,
    required this.gymId,
    required this.status,
    this.waitlistPosition,
    required this.bookedAt,
    this.cancelledAt,
    this.attendedAt,
    this.cancelledBy,
    this.memberName,
    this.memberPhoto,
    this.memberIdString,
  });

  factory ClassBooking.fromJson(Map<String, dynamic> json) {
    final memberJson = json['member'] as Map<String, dynamic>?;
    return ClassBooking(
      id: (json['id'] as num?)?.toInt() ?? 0,
      classId: (json['classId'] as num?)?.toInt() ?? 0,
      memberId: (json['memberId'] as num?)?.toInt() ?? 0,
      gymId: (json['gymId'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'booked',
      waitlistPosition: (json['waitlistPosition'] as num?)?.toInt(),
      bookedAt: json['bookedAt'] as String? ?? json['createdAt'] as String? ?? '',
      cancelledAt: json['cancelledAt'] as String?,
      attendedAt: json['attendedAt'] as String?,
      cancelledBy: json['cancelledBy'] as String?,
      memberName: memberJson?['name'] as String?,
      memberPhoto: memberJson?['memberPhoto'] as String?,
      memberIdString: memberJson?['memberId'] as String?,
    );
  }
}

class Equipment {
  final int id;
  final String name;
  final String? brand;
  final String category;
  final String status;

  const Equipment({
    required this.id,
    required this.name,
    this.brand,
    required this.category,
    required this.status,
  });

  factory Equipment.fromJson(Map<String, dynamic> json) {
    return Equipment(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      brand: json['brand'] as String?,
      category: json['category'] as String? ?? 'General',
      status: json['status'] as String? ?? 'Active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'brand': brand,
      'category': category,
      'status': status,
    };
  }
}

class StaffSchedule {
  final int id;
  final String staffId;
  final String staffName;
  final String role;
  final String dayOfWeek;
  final String startTime;
  final String endTime;

  StaffSchedule({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.role,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
  });

  factory StaffSchedule.fromJson(Map<String, dynamic> json) {
    const dayNames = [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
    ];

    final rawDay = json['dayOfWeek'];
    String resolvedDay = '';
    if (rawDay is int && rawDay >= 0 && rawDay < dayNames.length) {
      resolvedDay = dayNames[rawDay];
    } else if (rawDay is num) {
      final idx = rawDay.toInt();
      resolvedDay = (idx >= 0 && idx < dayNames.length) ? dayNames[idx] : idx.toString();
    } else if (rawDay is String) {
      final idx = int.tryParse(rawDay);
      resolvedDay = (idx != null && idx >= 0 && idx < dayNames.length) ? dayNames[idx] : rawDay;
    }

    final adminMap = json['Admin'] as Map<String, dynamic>?;
    final trainerMap = json['Trainer'] as Map<String, dynamic>?;
    final adminId = (json['adminId'] as num?)?.toInt();
    final trainerId = (json['trainerId'] as num?)?.toInt();

    final resolvedStaffId = json['staffId']?.toString() ??
        (adminId != null
            ? 'admin-$adminId'
            : (trainerId != null ? 'trainer-$trainerId' : ''));
    final resolvedStaffName = (json['staffName'] as String?) ??
        (adminMap?['name'] as String?) ??
        (adminMap?['email'] as String?) ??
        (trainerMap?['name'] as String?) ??
        'Staff';
    final resolvedRole = (json['role'] as String?) ??
        (adminMap?['role'] as String?) ??
        ((trainerId != null || trainerMap != null) ? 'trainer' : 'admin');

    return StaffSchedule(
      id: (json['id'] as num?)?.toInt() ?? 0,
      staffId: resolvedStaffId,
      staffName: resolvedStaffName,
      role: resolvedRole,
      dayOfWeek: resolvedDay,
      startTime: json['startTime']?.toString() ?? '',
      endTime: json['endTime']?.toString() ?? '',
    );
  }
}

class PieChartData {
  final String name;
  final int value;
  final String color;

  PieChartData({required this.name, required this.value, required this.color});

  factory PieChartData.fromJson(Map<String, dynamic> json) {
    return PieChartData(
      name: json['name'] as String? ?? '',
      value: (json['value'] as num?)?.toInt() ?? 0,
      color: json['color'] as String? ?? '#888888',
    );
  }
}

class LineChartData {
  final String date;
  final int checkIns;

  LineChartData({required this.date, required this.checkIns});

  factory LineChartData.fromJson(Map<String, dynamic> json) {
    return LineChartData(
      date: json['date'] as String? ?? '',
      checkIns: (json['checkIns'] as num?)?.toInt() ?? 0,
    );
  }
}

class AttendanceStats {
  final int totalCheckIns;
  final int onTimeCount;
  final int lateCount;
  final List<PieChartData> pieChartData;
  final List<LineChartData> lineChartData;

  AttendanceStats({
    required this.totalCheckIns,
    required this.onTimeCount,
    required this.lateCount,
    required this.pieChartData,
    required this.lineChartData,
  });

  factory AttendanceStats.fromJson(Map<String, dynamic> json) {
    return AttendanceStats(
      totalCheckIns: (json['totalCheckIns'] as num?)?.toInt() ?? 0,
      onTimeCount: (json['onTimeCount'] as num?)?.toInt() ?? 0,
      lateCount: (json['lateCount'] as num?)?.toInt() ?? 0,
      pieChartData: (json['pieChartData'] as List?)?.map((e) => PieChartData.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      lineChartData: (json['lineChartData'] as List?)?.map((e) => LineChartData.fromJson(e as Map<String, dynamic>)).toList() ?? [],
    );
  }
}

class StaffInfo {
  final String id;
  final String name;
  final String role;
  final String? email;

  StaffInfo({required this.id, required this.name, required this.role, this.email});

  factory StaffInfo.fromJson(Map<String, dynamic> json) {
    return StaffInfo(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      role: json['role'] as String? ?? '',
      email: json['email'] as String?,
    );
  }
}

class InAppNotification {
  final int id;
  final int gymId;
  final int? userId;
  final int? adminId;
  final String title;
  final String message;
  final bool isRead;
  final String? type;
  final String? link;
  final DateTime? createdAt;

  InAppNotification({
    required this.id,
    required this.gymId,
    this.userId,
    this.adminId,
    required this.title,
    required this.message,
    required this.isRead,
    this.type,
    this.link,
    this.createdAt,
  });

  factory InAppNotification.fromJson(Map<String, dynamic> json) {
    return InAppNotification(
      id: (json['id'] as num?)?.toInt() ?? 0,
      gymId: (json['gymId'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt(),
      adminId: (json['adminId'] as num?)?.toInt(),
      title: json['title'] as String? ?? 'Notifikasi',
      message: json['message'] as String? ?? '',
      isRead: json['isRead'] == true || json['isRead'] == 1,
      type: json['type'] as String?,
      link: json['link'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  InAppNotification copyWith({bool? isRead}) {
    return InAppNotification(
      id: id,
      gymId: gymId,
      userId: userId,
      adminId: adminId,
      title: title,
      message: message,
      isRead: isRead ?? this.isRead,
      type: type,
      link: link,
      createdAt: createdAt,
    );
  }
}