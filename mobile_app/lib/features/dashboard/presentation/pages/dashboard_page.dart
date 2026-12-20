import 'package:surviwer/core/widgets/async_action_button.dart';
import '../widgets/survey_history_skeleton.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/storage/local_database/database_provider.dart';
import '../../../../core/storage/account_retention.dart';
import '../../../draft_survey/presentation/providers/active_survey_provider.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  List<_RecentSurvey> _recentSurveys = const [];
  Map<String, dynamic> _user = const {};
  bool _isLoading = true;
  bool _loggingOut = false;
  bool _openingDraft = false;
  static const _pageSize = 10;
  int _currentPage = 1;
  int _lastPage = 1;
  bool _loadingMore = false;
  bool _loadMoreFailed = false;
  bool _usingOfflineHistory = false;
  final _scrollController = ScrollController();

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.extentAfter < 200 &&
        !_isLoading &&
        !_loadingMore &&
        !_loadMoreFailed &&
        _currentPage < _lastPage) {
      _loadRecentSurveys(page: _currentPage + 1, syncFirst: false);
    }
  }

  List<_RecentSurvey> _mergeHistory(List<_RecentSurvey> next, bool append) {
    final records = <String, _RecentSurvey>{};
    for (final record in [if (append) ..._recentSurveys, ...next]) {
      records[record.data['id'].toString()] = record;
    }
    return records.values.toList();
  }

  String? _historyNotice;
  String _savedDraftSummary(String raw) {
    try {
      final payload = jsonDecode(raw) as Map<String, dynamic>;
      final checkpoint = payload['capture_checkpoint'] as Map<String, dynamic>;
      final count = (checkpoint['readings'] as Map).length;
      return '${payload['ship_name']} • $count/6 readings • ${_formatSurveyDate(payload['survey_date'])}';
    } catch (_) {
      return 'Saved on this device';
    }
  }

  String _searchQuery = '';
  bool _sortAscending = false;
  Timer? _searchDebounce;
  CancelToken? _requestToken;
  int _requestVersion = 0;
  @override
  void dispose() {
    _scrollController.dispose();
    _searchDebounce?.cancel();
    _requestToken?.cancel();
    _requestVersion++;
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadUser();
    _loadRecentSurveys();
  }

  Future<void> _loadUser() async {
    try {
      final response = await ref
          .read(apiClientProvider)
          .get<Map<String, dynamic>>('/api/v1/auth/me');
      if (mounted) {
        setState(
          () => _user =
              response.data?['user'] as Map<String, dynamic>? ?? const {},
        );
      }
    } catch (error) {
      if (error is ApiException &&
          (error.statusCode == 401 || error.statusCode == 403)) {
        await ref.read(apiClientProvider).clearAccessToken();
        await ref.read(apiClientProvider).clearCachedUser();
        if (mounted) context.goNamed(RouteNames.home);
        return;
      }
      final cached = await ref.read(apiClientProvider).readCachedUser();
      if (mounted) {
        if (cached != null &&
            await ref.read(apiClientProvider).hasValidOfflineSession()) {
          setState(() => _user = cached);
        } else {
          context.goNamed(RouteNames.home);
        }
      }
    }
  }

  Future<void> _logout() async {
    if (_loggingOut) return;
    setState(() => _loggingOut = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Log out and clear this device?'),
          content: const Text(
            'Local survey drafts, pending uploads and retained evidence will be removed. Sync pending records first if you need to keep them. Server records remain available.',
          ),
          actions: [
            AsyncTextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel'),
            ),
            AsyncTextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Log out and clear'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      try {
        await clearAccountData(ref.read(appDatabaseProvider));
      } catch (error) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Device data could not be cleared. Retry logout: $error',
              ),
            ),
          );
        return;
      }
      try {
        await ref
            .read(apiClientProvider)
            .post<dynamic>('/api/v1/auth/logout')
            .timeout(const Duration(seconds: 3));
      } catch (_) {
      } finally {
        await ref.read(apiClientProvider).clearAccessToken();
        await ref.read(apiClientProvider).clearCachedUser();
        ref.invalidate(activeSurveyProvider);
        if (mounted) context.goNamed(RouteNames.home);
      }
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  Future<void> _startNewSurvey() async {
    await context.pushNamed(RouteNames.selectShip);
    if (mounted) await _loadRecentSurveys();
  }

  Future<void> _loadRecentSurveys({int page = 1, bool syncFirst = true}) async {
    final append = page > 1;
    if (append && (_isLoading || _loadingMore || page > _lastPage)) return;
    final version = ++_requestVersion;
    final search = _searchQuery.trim();
    final ascending = _sortAscending;
    _requestToken?.cancel();
    final requestToken = CancelToken();
    _requestToken = requestToken;
    setState(() {
      _isLoading = !append;
      _loadingMore = append;
      _loadMoreFailed = false;
      if (!append) _historyNotice = null;
    });
    if (!append && _scrollController.hasClients) _scrollController.jumpTo(0);
    try {
      if (syncFirst) {
        await ref.read(activeSurveyProvider.notifier).syncPendingSurveys();
      }
    } catch (_) {}
    if (!mounted || version != _requestVersion) return;
    try {
      if (append && _usingOfflineHistory)
        throw StateError('Continue local history');
      final api = ref.read(apiClientProvider);
      final res = await api.get<Map<String, dynamic>>(
        '/api/v1/surveys',
        cancelToken: requestToken,
        queryParameters: {
          'per_page': _pageSize,
          'page': page,
          'order_by': 'created_at',
          if (search.isNotEmpty) 'search': search,
          'sort': ascending ? 'asc' : 'desc',
        },
      );
      final list = (res.data?['data'] as List<dynamic>?) ?? [];
      final mapped = list.whereType<Map<String, dynamic>>().map((s) {
        final vessel = s['vessel'] as Map<String, dynamic>?;
        return _RecentSurvey(
          data: s,
          vesselName: (vessel?['name'] ?? s['id'] ?? 'Survey').toString(),
          imo: (vessel?['imo_number'] ?? s['imo'] ?? '—').toString(),
          date: _formatSurveyDate(
            s['survey_date'],
            timestamp: s['created_at'] ?? s['updated_at'],
          ),
          surveyType: (s['survey_type'] ?? 'Draft Survey').toString(),
          status: (s['status'] ?? 'draft').toString(),
        );
      }).toList();

      final lastPage = (res.data?['last_page'] as num?)?.toInt() ?? 1;
      if (mounted && version == _requestVersion) {
        setState(() {
          _recentSurveys = _mergeHistory(mapped, append);
          _currentPage = (res.data?['current_page'] as num?)?.toInt() ?? page;
          _lastPage = lastPage < 1 ? 1 : lastPage;
          _usingOfflineHistory = false;
          _loadingMore = false;
          _isLoading = false;
        });
      }
    } catch (error) {
      if (!mounted ||
          version != _requestVersion ||
          error is RequestCancelledException)
        return;
      if (error is ApiException &&
          (error.statusCode == 401 || error.statusCode == 403)) {
        await ref.read(apiClientProvider).clearAccessToken();
        await ref.read(apiClientProvider).clearCachedUser();
        if (mounted && version == _requestVersion)
          context.goNamed(RouteNames.home);
        return;
      }
      if (append && !_usingOfflineHistory) {
        setState(() {
          _loadingMore = false;
          _loadMoreFailed = true;
        });
        return;
      }
      try {
        final db = ref.read(appDatabaseProvider);
        final rows = await db.select(db.surveyRecords).get();
        rows.sort((a, b) {
          final date = a.updatedAt.compareTo(b.updatedAt);
          final order = date == 0 ? a.id.compareTo(b.id) : date;
          return ascending ? order : -order;
        });
        final matching = rows.where((row) {
          if (row.status == 'capturing') return false;
          if (search.isEmpty) return true;
          try {
            final p = jsonDecode(row.payloadJson) as Map<String, dynamic>;
            return ['ship_name', 'imo', 'port', 'survey_type'].any(
              (key) =>
                  p[key]?.toString().toLowerCase().contains(
                    search.toLowerCase(),
                  ) ??
                  false,
            );
          } catch (_) {
            return false;
          }
        }).toList();
        final lastPage = matching.isEmpty
            ? 1
            : (matching.length / _pageSize).ceil();
        final localPage = page.clamp(1, lastPage).toInt();
        final mapped = matching
            .skip((localPage - 1) * _pageSize)
            .take(_pageSize)
            .map((row) {
              String shipName = row.shipId;
              String date = 'Offline';
              Map<String, dynamic> payload = const {};
              try {
                payload = jsonDecode(row.payloadJson) as Map<String, dynamic>;
                shipName = (payload['ship_name'] ?? row.shipId).toString();
                date = _formatSurveyDate(
                  payload['survey_date'],
                  timestamp: row.updatedAt.toIso8601String(),
                );
              } catch (_) {}
              return _RecentSurvey(
                data: {
                  ...payload,
                  'id': row.id,
                  'status': row.status,
                  'vessel': {'name': shipName, 'imo_number': payload['imo']},
                  if (payload['readings'] is Map)
                    'readings': (payload['readings'] as Map).entries
                        .map(
                          (entry) => {
                            'station': entry.key,
                            'reading_m': entry.value,
                          },
                        )
                        .toList(),
                },
                vesselName: shipName,
                imo: (payload['imo'] ?? '—').toString(),
                date: date,
                surveyType: (payload['survey_type'] ?? 'Draft Survey')
                    .toString(),
                status: row.status,
              );
            })
            .toList();
        if (mounted && version == _requestVersion) {
          setState(() {
            _recentSurveys = _mergeHistory(mapped, append);
            _currentPage = localPage;
            _lastPage = lastPage;
            _usingOfflineHistory = true;
            _loadingMore = false;
            _historyNotice =
                'Server unavailable. Showing saved surveys on this device.';
            _isLoading = false;
          });
        }
      } catch (_) {
        if (mounted && version == _requestVersion)
          setState(() {
            _isLoading = false;
            _loadingMore = false;
            _loadMoreFailed = append;
            _historyNotice =
                'Could not load surveys. Check your connection and refresh.';
          });
      }
    }
  }

  Future<void> _syncNow() async {
    final count = await ref
        .read(activeSurveyProvider.notifier)
        .syncPendingSurveys();
    await _loadRecentSurveys();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          count > 0
              ? 'Synced $count offline survey(s) to server.'
              : 'Sync checked. Open Pending synchronization to review any remaining records.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final savedDrafts = ref.watch(savedCaptureDraftsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AsyncFloatingActionButton.extended(
              heroTag: 'new-survey-fab',
              onPressed: _startNewSurvey,
              icon: const Icon(Icons.add_task),
              label: const Text('New Survey'),
            ),
            const SizedBox(width: 10),
            AsyncFloatingActionButton.extended(
              heroTag: 'quick-read-fab',
              backgroundColor: AppColors.teal,
              onPressed: _startNewSurvey,
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Quick Read Draft'),
            ),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        toolbarHeight: 56,
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: 16,
        actionsPadding: const EdgeInsets.only(right: 8),
        title: const Text(
          'Dashboard',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        actions: [
          AsyncIconButton(
            onPressed: () => context.push('/sync-status'),
            tooltip: 'Pending sync and errors',
            icon: const Icon(Icons.sync_problem, size: 24),
          ),
          AsyncIconButton(
            onPressed: () => context.pushNamed(RouteNames.profile),
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline_rounded, size: 24),
          ),
          AsyncIconButton(
            onPressed: _loggingOut ? null : _logout,
            tooltip: 'Log out',
            icon: const Icon(Icons.logout_rounded, size: 24),
          ),
          AsyncIconButton(
            onPressed: _loadRecentSurveys,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded, size: 24),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final isCompact = screenWidth < 360;
            final horizontalPadding = isCompact ? 14.0 : 18.0;
            final gridGap = isCompact ? 12.0 : 16.0;
            final actionAspectRatio = isCompact ? 1.12 : 1.20;
            final canManageShips =
                (_user['role'] ?? 'user').toString() != 'user';
            const actionIconSize = 32.0;
            const actionFontSize = 15.0;

            return RefreshIndicator(
              onRefresh: _loadRecentSurveys,
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  18,
                  horizontalPadding,
                  AppSpacing.xl + 90,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ProfileHeader(user: _user),
                    const SizedBox(height: 16),
                    if (savedDrafts.hasError)
                      const Text(
                        'Saved drafts could not be loaded. Retry opening this screen.',
                      ),
                    for (final draft in savedDrafts.asData?.value ?? [])
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.edit_note),
                          title: const Text('Continue saved draft'),
                          subtitle: Text(_savedDraftSummary(draft.payloadJson)),
                          enabled: !_openingDraft,
                          onTap: () async {
                            if (_openingDraft) return;
                            setState(() => _openingDraft = true);
                            try {
                              await ref
                                  .read(activeSurveyProvider.notifier)
                                  .resumeCapture(draft.id);
                              if (context.mounted) {
                                await context.pushNamed(
                                  RouteNames.captureDrafts,
                                );
                              }
                            } catch (error) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Draft could not be opened: $error',
                                    ),
                                  ),
                                );
                              }
                            } finally {
                              if (mounted)
                                setState(() => _openingDraft = false);
                            }
                          },
                        ),
                      ),
                    TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                          _isLoading = true;
                          _loadingMore = false;
                        });
                        _requestVersion++;
                        _requestToken?.cancel();
                        _searchDebounce?.cancel();
                        _searchDebounce = Timer(
                          const Duration(milliseconds: 350),
                          _loadRecentSurveys,
                        );
                      },
                      decoration: InputDecoration(
                        hintText: 'Search ship, IMO, port or survey type',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: AsyncIconButton(
                          tooltip: _sortAscending
                              ? 'Newest first'
                              : 'Oldest first',
                          onPressed: () {
                            setState(() => _sortAscending = !_sortAscending);
                            _loadRecentSurveys();
                          },
                          icon: Icon(
                            _sortAscending
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                          ),
                        ),
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: gridGap,
                      crossAxisSpacing: gridGap,
                      childAspectRatio: actionAspectRatio,
                      children: [
                        _DashboardAction(
                          label: 'New Survey',
                          icon: Icons.assignment_add,
                          highlighted: true,
                          iconSize: actionIconSize,
                          fontSize: actionFontSize,
                          onTap: _startNewSurvey,
                        ),
                        _DashboardAction(
                          label: 'Surveys',
                          icon: Icons.fact_check_outlined,
                          iconSize: actionIconSize,
                          fontSize: actionFontSize,
                          onTap: _loadRecentSurveys,
                        ),
                        if (canManageShips)
                          _DashboardAction(
                            label: 'Ships',
                            icon: Icons.directions_boat_outlined,
                            iconSize: actionIconSize,
                            fontSize: actionFontSize,
                            onTap: () =>
                                context.pushNamed(RouteNames.selectShip),
                          ),
                        _DashboardAction(
                          label: 'Sync',
                          icon: Icons.sync_rounded,
                          iconSize: actionIconSize,
                          fontSize: actionFontSize,
                          onTap: _syncNow,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Recent Surveys',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_historyNotice != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          _historyNotice!,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    if (_isLoading)
                      const SurveyHistorySkeleton()
                    else if (_recentSurveys.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          _historyNotice != null
                              ? 'No matching saved surveys on this device.'
                              : _searchQuery.trim().isEmpty
                              ? 'No surveys yet. Tap "New Survey" to start.'
                              : 'No surveys match your search.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    else
                      ..._recentSurveys.map(
                        (survey) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _RecentSurveyCard(
                            survey: survey,
                            onTap: () => context.pushNamed(
                              RouteNames.surveyDetails,
                              extra: survey.data,
                            ),
                          ),
                        ),
                      ),
                    if (_loadingMore)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: CircularProgressIndicator(
                            semanticsLabel: 'Loading more surveys',
                          ),
                        ),
                      ),
                    if (_loadMoreFailed)
                      Center(
                        child: AsyncTextButton.icon(
                          onPressed: () => _loadRecentSurveys(
                            page: _currentPage + 1,
                            syncFirst: false,
                          ),
                          icon: const Icon(Icons.refresh),
                          label: const Text(
                            'Could not load more. Tap to retry',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RecentSurvey {
  const _RecentSurvey({
    required this.data,
    required this.vesselName,
    required this.imo,
    required this.date,
    required this.surveyType,
    required this.status,
  });

  final Map<String, dynamic> data;
  final String vesselName;
  final String imo;
  final String date;
  final String surveyType;
  final String status;
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final Map<String, dynamic> user;

  @override
  Widget build(BuildContext context) {
    final name = (user['name'] ?? 'Surveyor').toString();
    final role = (user['role'] ?? 'surveyor').toString();
    final description = (user['profile_description'] ?? '').toString();
    final photoUrl = (user['photo_url'] ?? '').toString();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: const Color(0xFFE5F0FA),
            backgroundImage: photoUrl.isEmpty
                ? null
                : NetworkImage(
                    photoUrl.startsWith('http')
                        ? photoUrl
                        : '${AppConfig.apiBaseUrl}$photoUrl',
                  ),
            child: photoUrl.isEmpty
                ? const Icon(
                    Icons.person,
                    color: AppColors.primaryNavy,
                    size: 30,
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  role.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.oceanBlue,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          AsyncIconButton(
            onPressed: () => context.pushNamed(RouteNames.profile),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
    );
  }
}

class _DashboardAction extends StatelessWidget {
  const _DashboardAction({
    required this.label,
    required this.icon,
    required this.iconSize,
    required this.fontSize,
    this.highlighted = false,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final double iconSize;
  final double fontSize;
  final bool highlighted;
  final AsyncActionCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AsyncAction(
      onPressed: onTap,
      builder: (callback, busy) => Material(
        color: highlighted ? const Color(0xFFEDF6FF) : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: callback,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: highlighted ? AppColors.oceanBlue : AppColors.border,
                width: highlighted ? 1.5 : 1.0,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ButtonBusyContent(
                  busy: busy,
                  child: Icon(
                    icon,
                    size: iconSize,
                    color: highlighted
                        ? AppColors.oceanBlue
                        : AppColors.primaryNavy,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _formatSurveyDate(Object? dateValue, {Object? timestamp}) {
  final timestampValue = DateTime.tryParse(timestamp?.toString() ?? '');
  if (timestampValue != null) {
    return DateFormat('dd MMM yyyy, HH:mm').format(timestampValue.toLocal());
  }

  final date = DateTime.tryParse(dateValue?.toString() ?? '');
  if (date != null) {
    return DateFormat('dd MMM yyyy').format(date.toLocal());
  }

  final fallback = dateValue?.toString().trim();
  return fallback == null || fallback.isEmpty ? '—' : fallback;
}

class _RecentSurveyCard extends StatelessWidget {
  const _RecentSurveyCard({required this.survey, required this.onTap});

  final _RecentSurvey survey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4FE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.directions_boat_filled,
                color: AppColors.primaryNavy,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    survey.vesselName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'IMO: ${survey.imo}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${survey.date} • ${survey.surveyType}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: survey.status == 'approved'
                    ? const Color(0xFFDCFCE7)
                    : const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                survey.status.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: survey.status == 'approved'
                      ? const Color(0xFF15803D)
                      : AppColors.oceanBlue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
