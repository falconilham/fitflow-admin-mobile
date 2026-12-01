import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../models/models.dart';

final apiRepositoryProvider = Provider<ApiRepository>((ref) => ApiRepository(ref));

class ApiRepository {
  ApiRepository(this._ref);
  final Ref _ref;

  // Auth
  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _ref.read(dioProvider).post('/admin/login', data: {
      'email': email,
      'password': password,
      'clientPlatform': 'mobile',
    });
    return res.data as Map<String, dynamic>;
  }

  Future<void> logout() async {
    await _ref.read(dioProvider).post('/admin/logout');
  }

  Future<AdminInfo> getMe() async {
    final res = await _ref.read(dioProvider).get('/admin/me');
    return AdminInfo.fromJson(res.data as Map<String, dynamic>);
  }

  // Dashboard
  Future<DashboardStats> getStats(int gymId) async {
    final res = await _ref.read(dioProvider).get('/admin/stats', queryParameters: {'gymId': gymId});
    final data = res.data as Map<String, dynamic>;
    return DashboardStats.fromJson(data);
  }

  Future<List<ExpiringMember>> getExpiringMembers(int gymId, {int limit = 5}) async {
    final res = await _ref.read(dioProvider).get(
      '/admin/members/expiring',
      queryParameters: {'gymId': gymId, 'limit': limit},
    );
    final data = res.data;
    if (data is! List) return [];
    return data.map((e) => ExpiringMember.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<GymSimple>> getMyGyms() async {
    final res = await _ref.read(dioProvider).get('/admin/my-gyms');
    final data = res.data;
    if (data is! List) return [];
    return data.map((e) => GymSimple.fromJson(e as Map<String, dynamic>)).toList();
  }

  // Members — parses multiple response shapes
  Future<Map<String, dynamic>> getMembersRaw(int gymId,
      {String? search, String? status, int page = 1, int limit = 10}) async {
    final res = await _ref.read(dioProvider).get('/admin/members', queryParameters: {
      'gymId': gymId,
      if (search != null && search.isNotEmpty) 'search': search,
      if (status != null && status != 'all') 'status': status,
      'page': page,
      'limit': limit,
    });
    return res.data as Map<String, dynamic>;
  }

  Future<({List<Member> members, int total})> getMembersPage(
    int gymId, {
    String? search,
    String? status,
    String? sortBy,
    String? sortOrder,
    int page = 1,
    int limit = 10,
  }) async {
    final res = await _ref.read(dioProvider).get('/admin/members', queryParameters: {
      'gymId': gymId,
      if (search != null && search.isNotEmpty) 'search': search,
      if (status != null && status != 'all') 'status': status,
      if (sortBy != null && sortBy.isNotEmpty) 'sortBy': sortBy,
      if (sortOrder != null && sortOrder.isNotEmpty) 'sortOrder': sortOrder,
      'page': page,
      'limit': limit,
    });
    final data = res.data;
    List<dynamic> rows;
    int total;
    if (data is List) {
      rows = data;
      total = rows.length;
    } else if (data is Map) {
      rows = data['data'] as List<dynamic>? ?? data['members'] as List<dynamic>? ?? [];
      final rawTotal = data['pagination']?['total'] ?? data['total'];
      total = rawTotal is num ? rawTotal.toInt() : rows.length;
    } else {
      rows = [];
      total = 0;
    }
    final parsed = rows.map((e) => Member.fromJson(e as Map<String, dynamic>)).toList();
    return (members: parsed, total: total);
  }

  Future<List<Member>> getMembers(int gymId,
      {String? search,
      String? status,
      String? sortBy,
      String? sortOrder,
      int page = 1,
      int limit = 10}) async {
    final res = await getMembersPage(
      gymId,
      search: search,
      status: status,
      sortBy: sortBy,
      sortOrder: sortOrder,
      page: page,
      limit: limit,
    );
    return res.members;
  }

  Future<int> getMembersTotal(int gymId, {String? search, String? status}) async {
    final res = await _ref.read(dioProvider).get('/admin/members', queryParameters: {
      'gymId': gymId,
      if (search != null && search.isNotEmpty) 'search': search,
      if (status != null && status != 'all') 'status': status,
      'page': 1, 'limit': 10,
    });
    final data = res.data;
    if (data is Map) {
      return data['pagination']?['total'] as int? ?? data['total'] as int? ?? 0;
    }
    return 0;
  }

  Future<Member> getMemberDetail(int memberId) async {
    final res = await _ref.read(dioProvider).get('/admin/members/$memberId');
    return Member.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> createMember(int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post('/admin/members', data: {...data, 'gymId': gymId});
  }

  Future<void> updateMember(int memberId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).put('/admin/members/$memberId', data: data);
  }

  Future<void> deleteMember(int memberId, {int? gymId}) async {
    await _ref.read(dioProvider).delete('/admin/members/$memberId',
        queryParameters: {if (gymId != null) 'gymId': gymId});
  }

  // Restore archived (soft-deleted) member — owner/super_admin only
  Future<void> restoreMember(int memberId, {int? gymId}) async {
    await _ref.read(dioProvider).post('/admin/members/$memberId/restore',
        queryParameters: {if (gymId != null) 'gymId': gymId});
  }

  // Permanently delete a member and all related history — owner/super_admin only
  Future<void> permanentDeleteMember(int memberId, {int? gymId}) async {
    await _ref.read(dioProvider).delete(
          '/admin/members/$memberId/permanent',
          queryParameters: {if (gymId != null) 'gymId': gymId},
        );
  }

  // Suspend / unsuspend member with optional reason + auto-reactivate date.
  // endDate: 'YYYY-MM-DD' string or null
  Future<void> suspendMember(
    int memberId, {
    required bool suspended,
    String? reason,
    String? endDate,
  }) async {
    await _ref.read(dioProvider).patch(
      '/admin/members/$memberId/suspend',
      data: {
        'suspended': suspended,
        if (suspended) 'reason': reason,
        if (suspended && endDate != null) 'endDate': endDate,
      },
    );
  }

  Future<void> importMembers(int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post('/admin/members/import', data: {...data, 'gymId': gymId});
  }

  Future<String> generateMemberId(int gymId) async {
    final res = await _ref.read(dioProvider).get('/admin/members/generate-id', queryParameters: {'gymId': gymId});
    return res.data['generatedId'] as String? ?? res.data['memberId'] as String? ?? '';
  }

  // Settings
  Future<GymSettings> getGymSettings(int gymId) async {
    final res = await _ref.read(dioProvider).get('/admin/settings', queryParameters: {'gymId': gymId});
    return GymSettings.fromJson(res.data as Map<String, dynamic>);
  }

  Future<GymSettings> updateGymSettings(int gymId, Map<String, dynamic> data) async {
    final res = await _ref.read(dioProvider).put('/admin/settings', data: {...data, 'gymId': gymId});
    return GymSettings.fromJson(res.data as Map<String, dynamic>);
  }

  // Calculate extension fee breakdown before submitting renewal
  // Returns: { packagePrice, adminFee, total, alreadyPaidAdminFee, packageName, packageType }
  Future<Map<String, dynamic>> calculateExtension(int memberId, int packageId) async {
    final res = await _ref.read(dioProvider).get(
      '/admin/members/$memberId/calculate-extension',
      queryParameters: {'packageId': packageId},
    );
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> extendMembership(
    int memberId,
    Map<String, dynamic> payload,
  ) async {
    final res = await _ref.read(dioProvider).post(
      '/admin/members/$memberId/extend-membership',
      data: payload,
    );
    if (res.data is Map<String, dynamic>) return res.data as Map<String, dynamic>;
    if (res.data is Map) return Map<String, dynamic>.from(res.data as Map);
    return {'success': true};
  }

  Future<Map<String, dynamic>> extendMemberTime(
    int memberId, {
    required int gymId,
    required String paymentMethod,
  }) async {
    final res = await _ref.read(dioProvider).post(
      '/admin/members/$memberId/extend-time',
      data: {
        'gymId': gymId,
        'paymentMethod': paymentMethod,
      },
    );
    if (res.data is Map<String, dynamic>) return res.data as Map<String, dynamic>;
    if (res.data is Map) return Map<String, dynamic>.from(res.data as Map);
    return {'success': true};
  }

  Future<List<Map<String, dynamic>>> getSalesStaff(int gymId) async {
    final res = await _ref.read(dioProvider).get(
      '/admin/sales/staff',
      queryParameters: {'gymId': gymId},
    );
    final data = res.data;
    if (data is! List) return [];
    return data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> validatePromotion({
    required String code,
    required int gymId,
    int? packageId,
    required int amount,
    required String purchaseType,
  }) async {
    final res = await _ref.read(dioProvider).post(
      '/api/v1/promotions/validate',
      data: {
        'code': code.trim().toUpperCase(),
        'gymId': gymId,
        if (packageId != null && packageId > 0) 'packageId': packageId,
        'amount': amount,
        'purchaseType': purchaseType,
      },
    );
    if (res.data is Map<String, dynamic>) return res.data as Map<String, dynamic>;
    if (res.data is Map) return Map<String, dynamic>.from(res.data as Map);
    return {};
  }

  // Packages
  Future<List<MembershipPackage>> getPackages(int gymId, {String? type}) async {
    final res = await _ref.read(dioProvider).get(
      '/admin/membership-packages',
      queryParameters: {
        'gymId': gymId,
        if (type != null && type.isNotEmpty) 'type': type,
      },
    );
    final data = res.data;
    if (data is! List) return [];
    return data.map((e) => MembershipPackage.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<MembershipPackage> createPackage(int gymId, Map<String, dynamic> data) async {
    final res = await _ref.read(dioProvider).post('/admin/membership-packages', data: {...data, 'gymId': gymId});
    return MembershipPackage.fromJson(res.data as Map<String, dynamic>);
  }

  Future<MembershipPackage> updatePackage(int id, Map<String, dynamic> data) async {
    final res = await _ref.read(dioProvider).put('/admin/membership-packages/$id', data: data);
    return MembershipPackage.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> deletePackage(int id) async {
    await _ref.read(dioProvider).delete('/admin/membership-packages/$id');
  }

  // Check-in — QR payload is JSON {userId, gymId, membershipId} or signed JWT qrToken
  Future<Map<String, dynamic>> checkInByQr(
    int gymId,
    int userId,
    int membershipId, {
    String? qrToken,
    String method = 'qr',
  }) async {
    final payload = <String, dynamic>{
      'gymId': gymId,
      'userId': userId,
      'membershipId': membershipId,
      'method': method,
    };
    if (qrToken != null && qrToken.isNotEmpty) {
      payload['qrToken'] = qrToken;
    }
    final res = await _ref.read(dioProvider).post('/admin/check-in', data: payload);
    if (res.data is! Map) return {'success': false, 'message': 'Invalid server response'};
    return res.data as Map<String, dynamic>;
  }

  Future<List<CheckInRecord>> getRecentCheckIns(int gymId, {int limit = 5}) async {
    final res = await _ref.read(dioProvider).get(
      '/admin/check-ins',
      queryParameters: {'gymId': gymId, 'limit': limit, 'status': 'granted'},
    );
    final data = res.data;
    List<dynamic> list;
    if (data is List) {
      list = data;
    } else if (data is Map) {
      list = data['data'] as List<dynamic>? ?? data['checkIns'] as List<dynamic>? ?? [];
    } else {
      list = [];
    }
    return list.map((e) => CheckInRecord.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ── Equipment ────────────────────────────────────────────────────────────
  Future<List<Equipment>> getEquipment(int gymId, {int page = 1, int limit = 10}) async {
    final res = await _ref.read(dioProvider).get('/admin/equipment', queryParameters: {
      'gymId': gymId,
      'page': page,
      'limit': limit,
    });
    final data = res.data;
    List<dynamic> rows;
    if (data is List) {
      rows = data;
    } else if (data is Map) {
      rows = data['data'] as List<dynamic>? ?? data['equipment'] as List<dynamic>? ?? [];
    } else {
      rows = [];
    }
    return rows.map((e) => Equipment.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> createEquipment(int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post('/admin/equipment', data: {...data, 'gymId': gymId});
  }

  Future<void> updateEquipment(int id, int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).put('/admin/equipment/$id', data: {...data, 'gymId': gymId});
  }

  Future<void> deleteEquipment(int id) async {
    await _ref.read(dioProvider).delete('/admin/equipment/$id');
  }

  // Store — Products
  Future<List<Product>> getProducts(int gymId) async {
    final res = await _ref.read(dioProvider).get('/admin/products', queryParameters: {'gymId': gymId});
    final data = res.data;
    List<dynamic> list;
    if (data is List) {
      list = data;
    } else if (data is Map) {
      list = data['data'] as List<dynamic>? ?? data['products'] as List<dynamic>? ?? [];
    } else {
      list = [];
    }
    return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> createProduct(Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post('/admin/products', data: data);
  }

  Future<void> updateProduct(int id, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).put('/admin/products/$id', data: data);
  }

  Future<void> deleteProduct(int id) async {
    await _ref.read(dioProvider).delete('/admin/products/$id');
  }

  Future<void> createTransaction(Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post('/admin/transactions', data: data);
  }

  Future<List<Map<String, dynamic>>> getTransactions(int gymId) async {
    final res = await _ref.read(dioProvider).get('/admin/transactions', queryParameters: {'gymId': gymId});
    final data = res.data;
    if (data is List) return data.cast<Map<String, dynamic>>();
    if (data is Map) return (data['data'] as List? ?? data['transactions'] as List? ?? []).cast<Map<String, dynamic>>();
    return [];
  }

  Future<List<Map<String, dynamic>>> getExpenses(int gymId) async {
    final res = await _ref.read(dioProvider).get('/admin/expenses', queryParameters: {'gymId': gymId});
    final data = res.data;
    if (data is List) return data.cast<Map<String, dynamic>>();
    if (data is Map) return (data['data'] as List? ?? []).cast<Map<String, dynamic>>();
    return [];
  }

  Future<void> createExpense(Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post('/admin/expenses', data: data);
  }

  Future<List<Map<String, dynamic>>> getManagers(int gymId) async {
    final res = await _ref.read(dioProvider).get('/admin/managers', queryParameters: {'gymId': gymId});
    final data = res.data;
    if (data is List) return data.cast<Map<String, dynamic>>();
    if (data is Map) return (data['data'] as List? ?? []).cast<Map<String, dynamic>>();
    return [];
  }

  Future<void> createManager(int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post('/admin/managers', data: {...data, 'gymId': gymId});
  }

  Future<void> updateManager(int id, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).put('/admin/managers/$id', data: data);
  }

  Future<void> deleteManager(int id) async {
    await _ref.read(dioProvider).delete('/admin/managers/$id');
  }

  Future<List<Map<String, dynamic>>> getTrainers(int gymId) async {
    final res = await _ref.read(dioProvider).get('/admin/trainers', queryParameters: {'gymId': gymId, 'limit': 100});
    final data = res.data;
    if (data is List) return data.cast<Map<String, dynamic>>();
    if (data is Map) return (data['data'] as List? ?? []).cast<Map<String, dynamic>>();
    return [];
  }

  Future<void> createTrainer(int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post('/admin/trainers', data: {...data, 'gymId': gymId});
  }

  Future<void> updateTrainer(int id, int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).put('/admin/trainers/$id', data: {...data, 'gymId': gymId});
  }

  Future<void> deleteTrainer(int id) async {
    await _ref.read(dioProvider).delete('/admin/trainers/$id');
  }

  Future<List<Map<String, dynamic>>> getSessions(int gymId) async {
    final res = await _ref.read(dioProvider).get('/admin/sessions', queryParameters: {'gymId': gymId});
    final data = res.data;
    if (data is List) return data.cast<Map<String, dynamic>>();
    if (data is Map) return (data['data'] as List? ?? []).cast<Map<String, dynamic>>();
    return [];
  }

  Future<void> createSession(Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post('/admin/sessions', data: data);
  }

  Future<void> updateSession(int id, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).put('/admin/sessions/$id', data: data);
  }

  Future<void> deleteSession(int id) async {
    await _ref.read(dioProvider).delete('/admin/sessions/$id');
  }

  Future<List<Map<String, dynamic>>> getActivity(int gymId, {int limit = 50}) async {
    final res = await _ref.read(dioProvider).get('/admin/activity-logs', queryParameters: {'gymId': gymId, 'limit': limit});
    final data = res.data;
    if (data is List) return data.cast<Map<String, dynamic>>();
    if (data is Map) return (data['data'] as List? ?? data['activityLogs'] as List? ?? []).cast<Map<String, dynamic>>();
    return [];
  }

  Future<List<Map<String, dynamic>>> getTrainerPackages(int gymId, {int? memberId, int? trainerId, String? status}) async {
    final res = await _ref.read(dioProvider).get('/admin/trainer-packages', queryParameters: {
      'gymId': gymId,
      if (memberId != null) 'memberId': memberId,
      if (trainerId != null) 'trainerId': trainerId,
      if (status != null) 'status': status,
    });
    final data = res.data;
    if (data is List) return data.cast<Map<String, dynamic>>();
    if (data is Map) return (data['data'] as List? ?? data['trainerPackages'] as List? ?? data['packages'] as List? ?? []).cast<Map<String, dynamic>>();
    return [];
  }

  Future<void> createTrainerPackage(int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post('/admin/trainer-packages', data: {...data, 'gymId': gymId});
  }

  Future<void> updateTrainerPackage(int id, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).put('/admin/trainer-packages/$id', data: data);
  }

  Future<void> deleteTrainerPackage(int id) async {
    await _ref.read(dioProvider).delete('/admin/trainer-packages/$id');
  }

  Future<Map<String, dynamic>> getRevenueAnalytics(int gymId, {String period = 'monthly'}) async {
    final res = await _ref.read(dioProvider).get('/admin/revenue', queryParameters: {'gymId': gymId, 'period': period});
    if (res.data is Map<String, dynamic>) return res.data as Map<String, dynamic>;
    return {};
  }

  // Revenue endpoint with full filter support — returns combined tx + expenses
  // shape: { summary, breakdown, pagination, transactions: [...] }
  Future<Map<String, dynamic>> getRevenueDetails(
    int gymId, {
    String? search,
    String? startDate,
    String? endDate,
    String? type,
    String? paymentMethod,
    String? status,
    int page = 1,
    int limit = 25,
  }) async {
    final res = await _ref.read(dioProvider).get('/admin/revenue', queryParameters: {
      'gymId': gymId,
      if (search != null && search.isNotEmpty) 'search': search,
      if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
      if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
      if (type != null && type != 'ALL') 'type': type,
      if (paymentMethod != null && paymentMethod != 'ALL') 'paymentMethod': paymentMethod,
      if (status != null) 'status': status,
      'page': page,
      'limit': limit,
    });
    if (res.data is Map<String, dynamic>) return res.data as Map<String, dynamic>;
    return {};
  }

  Future<void> archiveTransaction(int id) async {
    await _ref.read(dioProvider).delete('/admin/transactions/$id');
  }

  Future<void> restoreTransaction(int id) async {
    await _ref.read(dioProvider).post('/admin/transactions/$id/restore');
  }

  Future<void> archiveExpense(int id) async {
    await _ref.read(dioProvider).delete('/admin/expenses/$id');
  }

  Future<void> restoreExpense(int id) async {
    await _ref.read(dioProvider).post('/admin/expenses/$id/restore');
  }

  Future<Map<String, dynamic>> getPeakHours(int gymId) async {
    final res = await _ref.read(dioProvider).get('/admin/reports/peak-hours', queryParameters: {'gymId': gymId});
    if (res.data is Map<String, dynamic>) return res.data as Map<String, dynamic>;
    return {};
  }

  // Keep old method as alias for backward compat
  Future<Map<String, dynamic>> getReports(int gymId) => getPeakHours(gymId);

  // ── Member Session / Visit History (wallet usage logs) ───────────────────
  Future<List<SessionLog>> getMemberSessionHistory(int memberId) async {
    final res = await _ref.read(dioProvider).get('/admin/members/$memberId/session-history');
    final data = res.data;
    List<dynamic> rows;
    if (data is List) {
      rows = data;
    } else if (data is Map) {
      rows = data['data'] as List<dynamic>? ?? data['logs'] as List<dynamic>? ?? [];
    } else {
      rows = [];
    }
    return rows.map((e) => SessionLog.fromJson(e as Map<String, dynamic>)).toList();
  }

  // Manually log a visit (decrement balance)
  Future<Map<String, dynamic>> logMemberVisit(int memberId, {int? minutesUsed}) async {
    final res = await _ref.read(dioProvider).post(
      '/admin/members/$memberId/log-visit',
      data: {if (minutesUsed != null) 'minutesUsed': minutesUsed},
    );
    if (res.data is Map<String, dynamic>) return res.data as Map<String, dynamic>;
    return {};
  }

  // ── Leaderboard ──────────────────────────────────────────────────────────
  // category: 'check_ins' | 'spending' | 'sessions' | 'revenue'
  // period:   'month' | 'quarter' | 'half_year' | 'year'
  Future<List<LeaderboardEntry>> getLeaderboard(
    int gymId, {
    String category = 'check_ins',
    String period = 'month',
  }) async {
    final res = await _ref.read(dioProvider).get('/admin/leaderboard', queryParameters: {
      'gymId': gymId,
      'category': category,
      'period': period,
    });
    final data = res.data;
    List<dynamic> rows;
    if (data is List) {
      rows = data;
    } else if (data is Map) {
      rows = data['results'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    } else {
      rows = [];
    }
    return rows.map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ── Investor / Executive Report ──────────────────────────────────────────
  Future<InvestorReport> getInvestorReport(
    int gymId, {
    String? startDate,
    String? endDate,
  }) async {
    final res = await _ref.read(dioProvider).get(
      '/admin/reports/investor',
      queryParameters: {
        'gymId': gymId,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      },
    );
    if (res.data is Map<String, dynamic>) {
      return InvestorReport.fromJson(res.data as Map<String, dynamic>);
    }
    return const InvestorReport(
      grossRevenue: 0,
      totalExpenses: 0,
      netProfit: 0,
      profitMargin: 0,
      membershipRev: 0,
      personalTrainingRev: 0,
      posRev: 0,
      newMembers: 0,
      totalActiveMembers: 0,
      churnedMembers: 0,
      churnRate: 0,
    );
  }

  // ── Group Classes ──────────────────────────────────────────────────────────
  Future<List<GymClass>> getClasses(int gymId, {String? day, int? categoryId, int? trainerId, bool? isActive}) async {
    final res = await _ref.read(dioProvider).get(
      '/admin/classes',
      queryParameters: {
        'gymId': gymId,
        if (day != null) 'day': day,
        if (categoryId != null) 'categoryId': categoryId,
        if (trainerId != null) 'trainerId': trainerId,
        if (isActive != null) 'isActive': isActive,
      },
    );
    final data = res.data;
    if (data is! List) return [];
    return data.map((e) => GymClass.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> createClass(int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post('/admin/classes', data: {...data, 'gymId': gymId});
  }

  Future<void> updateClass(int classId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).put('/admin/classes/$classId', data: data);
  }

  Future<void> deleteClass(int classId) async {
    await _ref.read(dioProvider).delete('/admin/classes/$classId');
  }

  // Class Categories
  Future<List<ClassCategory>> getClassCategories(int gymId) async {
    final res = await _ref.read(dioProvider).get(
      '/admin/class-categories',
      queryParameters: {'gymId': gymId},
    );
    final data = res.data;
    if (data is! List) return [];
    return data.map((e) => ClassCategory.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> createClassCategory(int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post('/admin/class-categories', data: {...data, 'gymId': gymId});
  }

  Future<void> updateClassCategory(int catId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).put('/admin/class-categories/$catId', data: data);
  }

  Future<void> deleteClassCategory(int catId) async {
    await _ref.read(dioProvider).delete('/admin/class-categories/$catId');
  }

  // Roster / bookings & attendance
  Future<Map<String, dynamic>> getClassBookings(int classId) async {
    final res = await _ref.read(dioProvider).get('/admin/classes/$classId/bookings');
    final data = res.data as Map<String, dynamic>;
    
    final classObj = GymClass.fromJson(data['class'] as Map<String, dynamic>);
    final bookingsList = (data['bookings'] as List<dynamic>?)
            ?.map((e) => ClassBooking.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    
    final groupedMap = <String, List<ClassBooking>>{};
    if (data['grouped'] is Map) {
      final groupedRaw = data['grouped'] as Map<String, dynamic>;
      for (final key in groupedRaw.keys) {
        final list = (groupedRaw[key] as List<dynamic>?)
                ?.map((e) => ClassBooking.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
        groupedMap[key] = list;
      }
    }
    
    return {
      'class': classObj,
      'bookings': bookingsList,
      'grouped': groupedMap,
    };
  }

  Future<void> addClassMember(int classId, int memberId) async {
    await _ref.read(dioProvider).post(
      '/admin/classes/$classId/bookings',
      data: {'memberId': memberId},
    );
  }

  Future<void> cancelClassBooking(int classId, int bookingId) async {
    await _ref.read(dioProvider).delete('/admin/classes/$classId/bookings/$bookingId');
  }

  Future<void> markClassAttendance(int classId, int bookingId, String status) async {
    await _ref.read(dioProvider).post(
      '/admin/classes/$classId/bookings/$bookingId/attendance',
      data: {'status': status},
    );
  }

  // ── Announcements ────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getAnnouncements() async {
    final res = await _ref.read(dioProvider).get('/admin/announcements');
    final data = res.data;
    if (data is Map && data['data'] is List) {
      return List<Map<String, dynamic>>.from(data['data'] as List);
    }
    return [];
  }

  Future<void> createAnnouncement(Map<String, dynamic> payload) async {
    await _ref.read(dioProvider).post('/admin/announcements', data: payload);
  }

  Future<void> updateAnnouncement(int id, Map<String, dynamic> payload) async {
    await _ref.read(dioProvider).put('/admin/announcements/$id', data: payload);
  }

  Future<void> deleteAnnouncement(int id) async {
    await _ref.read(dioProvider).delete('/admin/announcements/$id');
  }

  // Staff Attendance
  Future<List<StaffSchedule>> getStaffAttendanceSchedules(int gymId) async {
    final res = await _ref.read(dioProvider).get('/attendance/schedule', queryParameters: {'gymId': gymId});
    final data = res.data;
    if (data is! List) return [];
    return data.map((e) => StaffSchedule.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> createStaffSchedule(int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post('/attendance/schedule', data: {...data, 'gymId': gymId});
  }

  Future<void> deleteStaffSchedule(int scheduleId) async {
    await _ref.read(dioProvider).delete('/attendance/schedule/$scheduleId');
  }

  Future<AttendanceStats> getAttendanceStatistics(int gymId, {String? startDate, String? endDate, String? staffId}) async {
    final dio = _ref.read(dioProvider);
    final responses = await Future.wait([
      dio.get('/attendance/history', queryParameters: {
        'gymId': gymId,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      }),
      dio.get('/attendance/schedule', queryParameters: {'gymId': gymId}),
    ]);

    final rawRecords = (responses[0].data is List) ? responses[0].data as List : const [];
    final rawSchedules = (responses[1].data is List) ? responses[1].data as List : const [];

    final filteredRecords = rawRecords.whereType<Map<String, dynamic>>().where((r) {
      if (staffId == null || staffId.isEmpty) return true;
      final adminId = (r['adminId'] as num?)?.toInt();
      final trainerId = (r['trainerId'] as num?)?.toInt();
      final recStaffId = adminId != null
          ? 'admin-$adminId'
          : (trainerId != null ? 'trainer-$trainerId' : '');
      return recStaffId == staffId;
    }).toList();

    final scheduleMap = <String, String>{};
    for (final s in rawSchedules.whereType<Map<String, dynamic>>()) {
      final adminId = (s['adminId'] as num?)?.toInt();
      final trainerId = (s['trainerId'] as num?)?.toInt();
      final sStaffId = adminId != null
          ? 'admin-$adminId'
          : (trainerId != null ? 'trainer-$trainerId' : '');
      final dow = (s['dayOfWeek'] as num?)?.toInt();
      final startTime = s['startTime']?.toString();
      if (sStaffId.isNotEmpty && dow != null && startTime != null) {
        scheduleMap['$sStaffId:$dow'] = startTime;
      }
    }

    int onTimeCount = 0;
    int lateCount = 0;
    final dailyCounts = <String, int>{};

    for (final r in filteredRecords) {
      final dateStr = r['date']?.toString() ?? '';
      if (dateStr.isNotEmpty) {
        dailyCounts[dateStr] = (dailyCounts[dateStr] ?? 0) + 1;
      }

      final adminId = (r['adminId'] as num?)?.toInt();
      final trainerId = (r['trainerId'] as num?)?.toInt();
      final recStaffId = adminId != null
          ? 'admin-$adminId'
          : (trainerId != null ? 'trainer-$trainerId' : '');
      final checkInDt = DateTime.tryParse(r['checkInTime']?.toString() ?? '')?.toLocal();

      bool isLate = false;
      if (checkInDt != null) {
        final dow = checkInDt.weekday % 7; // 0 = Sunday .. 6 = Saturday
        final schedStart = scheduleMap['$recStaffId:$dow'];
        if (schedStart != null) {
          final parts = schedStart.split(':');
          if (parts.length >= 2) {
            final sh = int.tryParse(parts[0]) ?? 0;
            final sm = int.tryParse(parts[1]) ?? 0;
            final checkMins = checkInDt.hour * 60 + checkInDt.minute;
            final schedMins = sh * 60 + sm;
            if (checkMins > schedMins) {
              isLate = true;
            }
          }
        }
      }
      if (isLate) {
        lateCount++;
      } else {
        onTimeCount++;
      }
    }

    final totalCheckIns = filteredRecords.length;
    final pieChartData = totalCheckIns == 0
        ? <PieChartData>[]
        : <PieChartData>[
            PieChartData(name: 'On Time', value: onTimeCount, color: '#22C55E'),
            PieChartData(name: 'Late', value: lateCount, color: '#EF4444'),
          ];

    final sortedDates = dailyCounts.keys.toList()..sort();
    final lineChartData = sortedDates
        .map((d) => LineChartData(date: d, checkIns: dailyCounts[d] ?? 0))
        .toList();

    return AttendanceStats(
      totalCheckIns: totalCheckIns,
      onTimeCount: onTimeCount,
      lateCount: lateCount,
      pieChartData: pieChartData,
      lineChartData: lineChartData,
    );
  }

  Future<List<StaffInfo>> getStaffMembers(int gymId) async {
    final res = await _ref.read(dioProvider).get('/attendance/staff', queryParameters: {'gymId': gymId});
    final data = res.data;
    if (data is! List) return [];
    return data.map((e) => StaffInfo.fromJson(e as Map<String, dynamic>)).toList();
  }

  // Notifications
  Future<List<InAppNotification>> getNotifications({int? gymId}) async {
    final res = await _ref.read(dioProvider).get('/admin/notifications', queryParameters: {
      if (gymId != null) 'gymId': gymId,
    });
    final data = res.data;
    if (data is! List) return [];
    return data.map((e) => InAppNotification.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<bool> markNotificationAsRead(int id) async {
    try {
      await _ref.read(dioProvider).put('/admin/notifications/$id/read');
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> markAllNotificationsAsRead({int? gymId}) async {
    try {
      await _ref.read(dioProvider).put('/admin/notifications/read-all', queryParameters: {
        if (gymId != null) 'gymId': gymId,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  // Leads CRM
  Future<Map<String, dynamic>> getLeads(
    int gymId, {
    String? stage,
    String? search,
  }) async {
    final res = await _ref.read(dioProvider).get(
      '/admin/leads',
      queryParameters: {
        'gymId': gymId,
        if (stage != null && stage.isNotEmpty && stage != 'ALL') 'stage': stage,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<void> createLead(int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post('/admin/leads', data: {...data, 'gymId': gymId});
  }

  Future<void> updateLead(int id, int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).put('/admin/leads/$id', data: {...data, 'gymId': gymId});
  }

  Future<void> deleteLead(int id, int gymId) async {
    await _ref.read(dioProvider).delete(
      '/admin/leads/$id',
      queryParameters: {'gymId': gymId},
    );
  }

  // Add-On & Rental
  Future<List<Map<String, dynamic>>> getAddonServices(int gymId) async {
    final res = await _ref.read(dioProvider).get(
      '/admin/addon-services',
      queryParameters: {'gymId': gymId},
    );
    final data = res.data;
    if (data is! List) return [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> createAddonService(int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post(
      '/admin/addon-services',
      data: {...data, 'gymId': gymId},
    );
  }

  Future<void> updateAddonService(int id, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).put('/admin/addon-services/$id', data: data);
  }

  Future<void> deleteAddonService(int id) async {
    await _ref.read(dioProvider).delete('/admin/addon-services/$id');
  }

  Future<List<Map<String, dynamic>>> getAddonUsages(int gymId) async {
    final res = await _ref.read(dioProvider).get(
      '/admin/addon-usage',
      queryParameters: {'gymId': gymId},
    );
    final raw = res.data;
    final list = raw is Map ? (raw['usages'] ?? raw['data'] ?? const []) : raw;
    if (list is! List) return [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> returnAddonUsage(int usageId) async {
    await _ref.read(dioProvider).put('/admin/addon-usage/$usageId/return');
  }

  // Promotions & Vouchers
  Future<List<Map<String, dynamic>>> getPromotions(int gymId) async {
    final res = await _ref.read(dioProvider).get(
      '/api/v1/promotions',
      queryParameters: {'gymId': gymId},
    );
    final raw = res.data;
    final list = raw is Map ? (raw['promotions'] ?? const []) : raw;
    if (list is! List) return [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> createPromotion(int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post(
      '/api/v1/promotions',
      data: {...data, 'gymId': gymId},
    );
  }

  Future<void> updatePromotion(int id, int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).put(
      '/api/v1/promotions/$id',
      data: {...data, 'gymId': gymId},
    );
  }

  Future<void> deletePromotion(int id, int gymId) async {
    await _ref.read(dioProvider).delete(
      '/api/v1/promotions/$id',
      queryParameters: {'gymId': gymId},
    );
  }

  // Cash Shifts & Drawer
  Future<Map<String, dynamic>> getCurrentCashShift(int gymId) async {
    final res = await _ref.read(dioProvider).get(
      '/admin/cash-shifts/current',
      queryParameters: {'gymId': gymId},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> getCashShifts(int gymId, {String? status}) async {
    final res = await _ref.read(dioProvider).get(
      '/admin/cash-shifts',
      queryParameters: {
        'gymId': gymId,
        if (status != null && status != 'ALL') 'status': status,
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<void> openCashShift(
    int gymId, {
    required int startingCash,
    String? notes,
  }) async {
    await _ref.read(dioProvider).post(
      '/admin/cash-shifts/open',
      data: {
        'gymId': gymId,
        'startingCash': startingCash,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
  }

  Future<void> closeCashShift(
    int gymId, {
    required int actualCash,
    int? shiftId,
    String? handoverNotes,
  }) async {
    await _ref.read(dioProvider).post(
      '/admin/cash-shifts/close',
      data: {
        'gymId': gymId,
        'actualCash': actualCash,
        if (shiftId != null) 'shiftId': shiftId,
        if (handoverNotes != null && handoverNotes.isNotEmpty)
          'handoverNotes': handoverNotes,
      },
    );
  }

  // Payroll & Payslips
  Future<Map<String, dynamic>> getPayrollRuns(int gymId) async {
    final res = await _ref.read(dioProvider).get(
      '/api/v1/payroll/runs',
      queryParameters: {'gymId': gymId},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<void> generatePayrollRun(int gymId, Map<String, dynamic> data) async {
    await _ref.read(dioProvider).post(
      '/api/v1/payroll/runs/generate',
      data: {...data, 'gymId': gymId},
    );
  }

  Future<void> approvePayrollRun(int id, int gymId) async {
    await _ref.read(dioProvider).post(
      '/api/v1/payroll/runs/$id/approve',
      data: {'gymId': gymId},
    );
  }

  Future<void> payPayrollRun(
    int id,
    int gymId, {
    String paymentMethod = 'Transfer',
  }) async {
    await _ref.read(dioProvider).post(
      '/api/v1/payroll/runs/$id/pay',
      data: {'gymId': gymId, 'paymentMethod': paymentMethod},
    );
  }

  Future<Map<String, dynamic>> getPayslips(int gymId, {String? search}) async {
    final res = await _ref.read(dioProvider).get(
      '/api/v1/payroll/payslips',
      queryParameters: {
        'gymId': gymId,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  // Payment Gateway
  Future<Map<String, dynamic>> getPaymentSettings(int gymId) async {
    final res = await _ref.read(dioProvider).get(
      '/api/v1/payments/settings',
      queryParameters: {'gymId': gymId},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> updatePaymentSettings(
    int gymId,
    Map<String, dynamic> data,
  ) async {
    final res = await _ref.read(dioProvider).put(
      '/api/v1/payments/settings',
      data: {...data, 'gymId': gymId},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<Map<String, dynamic>> testPaymentConnection(
    int gymId,
    Map<String, dynamic> data,
  ) async {
    final res = await _ref.read(dioProvider).post(
      '/api/v1/payments/test-connection',
      data: {...data, 'gymId': gymId},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  // Staff Attendance
  Future<Map<String, dynamic>?> getMyAttendance(int gymId) async {
    final res = await _ref.read(dioProvider).get(
      '/attendance/me',
      queryParameters: {'gymId': gymId},
    );
    if (res.data is Map) {
      return Map<String, dynamic>.from(res.data as Map);
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getAttendanceHistory(
    int gymId, {
    String? date,
  }) async {
    final res = await _ref.read(dioProvider).get(
      '/attendance/history',
      queryParameters: {
        'gymId': gymId,
        if (date != null && date.isNotEmpty) 'date': date,
      },
    );
    final data = res.data;
    if (data is! List) return [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> staffCheckIn(int gymId, {String? locationName}) async {
    await _ref.read(dioProvider).post(
      '/attendance/check-in',
      data: {
        'gymId': gymId,
        if (locationName != null) 'locationName': locationName,
      },
    );
  }

  Future<void> staffCheckOut(int gymId, {String? locationName}) async {
    await _ref.read(dioProvider).post(
      '/attendance/check-out',
      data: {
        'gymId': gymId,
        if (locationName != null) 'locationName': locationName,
      },
    );
  }
}

