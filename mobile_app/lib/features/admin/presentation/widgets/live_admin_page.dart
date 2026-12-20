import 'package:surviwer/core/widgets/async_action_button.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/config/app_config.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/network/api_client.dart';

enum AdminSection { overview, fleet, users, surveys, stability }

class LiveAdminPage extends ConsumerStatefulWidget {
  const LiveAdminPage({super.key, required this.section});
  final AdminSection section;
  @override
  ConsumerState<LiveAdminPage> createState() => _LiveAdminPageState();
}

class _LiveAdminPageState extends ConsumerState<LiveAdminPage> {
  final _scroll = ScrollController();
  CancelToken? _request;
  List<Map<String, dynamic>> _records = [];
  Map<String, dynamic> _summary = {};
  bool _loading = true, _more = false;
  String? _error;
  int _page = 0, _lastPage = 1, _version = 0;

  String get _title => switch (widget.section) {
    AdminSection.overview => 'Administration',
    AdminSection.fleet => 'Fleet',
    AdminSection.users => 'Users & Surveyors',
    AdminSection.surveys => 'Surveys',
    AdminSection.stability => 'Hydrostatic Tables',
  };

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 200 &&
          !_loading &&
          !_more &&
          _error == null &&
          _page < _lastPage)
        _load(append: true);
    });
    _load();
  }

  @override
  void dispose() {
    _version++;
    _request?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({bool append = false}) async {
    if (append && (_loading || _more || _page >= _lastPage)) return;
    final version = ++_version;
    _request?.cancel();
    final request = CancelToken();
    _request = request;
    setState(() {
      _loading = !append;
      _more = append;
      _error = null;
    });
    if (!append && _scroll.hasClients) _scroll.jumpTo(0);
    final nextPage = append ? _page + 1 : 1;
    try {
      final endpoint = switch (widget.section) {
        AdminSection.overview => '/api/v1/admin/summary',
        AdminSection.users => '/api/v1/admin/users',
        AdminSection.surveys => '/api/v1/surveys',
        _ => '/api/v1/vessels',
      };
      final response = await ref
          .read(apiClientProvider)
          .get<Map<String, dynamic>>(
            endpoint,
            cancelToken: request,
            queryParameters: {
              'per_page': 10,
              'page': nextPage,
              if (widget.section == AdminSection.surveys) ...{
                'order_by': 'created_at',
                'sort': 'desc',
              },
            },
          );
      if (!mounted || version != _version) return;
      final data = response.data ?? {};
      final rows =
          data[widget.section == AdminSection.users ? 'users' : 'data'];
      if (widget.section == AdminSection.overview) {
        if (!data.containsKey('vessels')) throw StateError('Invalid summary');
      } else if (rows is! List) {
        throw StateError('Invalid records');
      }
      setState(() {
        _summary = data;
        final unique = <String, Map<String, dynamic>>{};
        for (final row in [
          if (append) ..._records,
          ...?(rows as List?)?.whereType<Map<String, dynamic>>(),
        ]) {
          unique[row['id'].toString()] = row;
        }
        _records = unique.values.toList();
        _page = nextPage;
        _lastPage = (data['last_page'] as num?)?.toInt() ?? 1;
      });
    } catch (_) {
      if (mounted && version == _version) {
        setState(
          () => _error =
              'Could not load live records. Check your connection and retry.',
        );
      }
    } finally {
      if (mounted && version == _version)
        setState(() {
          _loading = false;
          _more = false;
        });
    }
  }

  Future<void> _openWebAdmin() async {
    final page = switch (widget.section) {
      AdminSection.fleet => 'fleet.html',
      AdminSection.users => 'surveyors.html',
      AdminSection.surveys => 'surveys.html',
      AdminSection.stability => 'stability.html',
      _ => 'index.html',
    };
    try {
      final opened = await launchUrl(
        Uri.parse(AppConfig.apiBaseUrl).resolve('/admin/$page'),
        mode: LaunchMode.externalApplication,
      );
      if (!opened) throw StateError('No browser');
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open administration. Please try again.'),
          ),
        );
    }
  }

  Widget _record(Map<String, dynamic> record) {
    final isUser = widget.section == AdminSection.users;
    final isSurvey = widget.section == AdminSection.surveys;
    final vessel = record['vessel'] as Map?;
    final title = isSurvey
        ? (vessel?['name'] ?? record['id'])
        : (record['name'] ?? record['id']);
    final subtitle = isUser
        ? '${record['role'] ?? '—'} • ${record['approval_status'] ?? '—'} • ${record['is_active'] == true ? 'Active' : 'Inactive'}'
        : isSurvey
        ? '${record['survey_date']?.toString().split('T').first ?? '—'} • ${record['port'] ?? '—'} • ${record['status'] ?? '—'}'
        : 'IMO: ${record['imo_number'] ?? '—'} • ${record['hydrostatic_points_count'] ?? 'Unknown'} hydrostatic rows';
    return Card(
      child: ListTile(
        title: Text(title.toString()),
        subtitle: Text(subtitle),
        onTap: isSurvey
            ? () => context.pushNamed(RouteNames.surveyDetails, extra: record)
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      title: Text(_title),
      backgroundColor: AppColors.primaryNavy,
      foregroundColor: Colors.white,
      actions: [
        AsyncIconButton(
          tooltip: 'Profile',
          onPressed: () => context.pushNamed(RouteNames.profile),
          icon: const Icon(Icons.person_outline),
        ),
        AsyncIconButton(
          tooltip: 'Refresh',
          onPressed: () => _load(),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: RefreshIndicator(
      onRefresh: () => _load(),
      child: ListView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Live server records'),
          if (widget.section == AdminSection.overview)
            AsyncTextButton.icon(
              onPressed: () => context.pushNamed(RouteNames.dashboard),
              icon: const Icon(Icons.directions_boat_outlined),
              label: const Text('Open survey workspace'),
            ),
          const SizedBox(height: 8),
          AsyncOutlinedButton.icon(
            onPressed: _openWebAdmin,
            icon: const Icon(Icons.open_in_browser),
            label: const Text('Open web administration'),
          ),
          const Text(
            'Use web administration to edit, approve and manage records. Sign in there with your administrator account.',
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else ...[
            if (_error != null) ...[
              Text(_error!),
              AsyncTextButton(
                onPressed: () => _load(append: _page > 0 && _page < _lastPage),
                child: const Text('Retry'),
              ),
            ],
            if (widget.section == AdminSection.overview && _error == null) ...[
              for (final entry in const {
                'vessels': 'Vessels',
                'active_members': 'Active users & surveyors',
                'surveys_this_month': 'Surveys this month',
                'needs_review': 'Awaiting review',
              }.entries)
                Card(
                  child: ListTile(
                    title: Text(entry.value),
                    trailing: Text(_summary[entry.key]?.toString() ?? '—'),
                  ),
                ),
              for (final entry in const {
                RouteNames.adminFleet: 'Fleet',
                RouteNames.adminSurveyors: 'Users & Surveyors',
                RouteNames.adminSurveys: 'Surveys',
                RouteNames.adminStability: 'Hydrostatic Tables',
              }.entries)
                ListTile(
                  title: Text(entry.value),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.pushNamed(entry.key),
                ),
            ] else if (widget.section != AdminSection.overview) ...[
              if (_records.isEmpty && _error == null)
                const Text('No records found.'),
              ..._records.map(_record),
            ],
            if (_more)
              const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Loading more records',
                ),
              ),
          ],
        ],
      ),
    ),
  );
}
