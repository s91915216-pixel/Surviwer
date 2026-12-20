import 'package:surviwer/core/widgets/async_action_button.dart';
import '../widgets/survey_history_skeleton.dart';
import '../../../../core/errors/app_exception.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'dart:async';
import 'dart:convert';
import 'package:intl/intl.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/local_database/database_provider.dart';

class SurveyHistoryPage extends ConsumerStatefulWidget {
  const SurveyHistoryPage({
    required this.vesselId,
    required this.vesselName,
    super.key,
  });

  final String vesselId;
  final String vesselName;

  @override
  ConsumerState<SurveyHistoryPage> createState() => _SurveyHistoryPageState();
}

class _SurveyHistoryPageState extends ConsumerState<SurveyHistoryPage> {
  List<Map<String, dynamic>> _surveys = const [];
  bool _loading = true;
  String _search = '';
  bool _ascending = false;
  int _page = 1, _lastPage = 1;
  bool _loadingMore = false;
  bool _loadMoreFailed = false;
  bool _offline = false;
  List<Map<String, dynamic>> _localHistory = [];
  final _scrollController = ScrollController();
  String _dataStatus = '';

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.extentAfter < 200 &&
        !_loading &&
        !_loadingMore &&
        !_loadMoreFailed &&
        _page < _lastPage) {
      _load(page: _page + 1);
    }
  }

  List<Map<String, dynamic>> _merge(
    List<Map<String, dynamic>> next,
    bool append,
  ) {
    final records = <String, Map<String, dynamic>>{};
    for (final record in [if (append) ..._surveys, ...next]) {
      records[record['id'].toString()] = record;
    }
    return records.values.toList();
  }

  String _date(Object? value) {
    final date = DateTime.tryParse(value?.toString() ?? '');
    return date == null ? '—' : DateFormat('dd MMM yyyy').format(date);
  }

  String _status = '';
  DateTimeRange? _dateRange;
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
    _load();
  }

  Future<void> _load({int page = 1}) async {
    final append = page > 1;
    if (append && (_loading || _loadingMore || page > _lastPage)) return;
    if (append && _offline) {
      setState(() {
        _surveys = _merge(
          _localHistory.skip((page - 1) * 10).take(10).toList(),
          true,
        );
        _page = page;
      });
      return;
    }
    final version = ++_requestVersion;
    _requestToken?.cancel();
    final requestToken = CancelToken();
    _requestToken = requestToken;
    setState(() {
      _loading = !append;
      _loadingMore = append;
      _loadMoreFailed = false;
    });
    if (!append && _scrollController.hasClients) _scrollController.jumpTo(0);
    try {
      final response = await ref
          .read(apiClientProvider)
          .get<Map<String, dynamic>>(
            '/api/v1/surveys',
            cancelToken: requestToken,
            queryParameters: {
              'vessel_id': widget.vesselId,
              'per_page': 10,
              'order_by': 'created_at',
              'page': page,
              if (_status.isNotEmpty) 'status': _status,
              if (_dateRange != null)
                'date_from': _dateRange!.start.toIso8601String().substring(
                  0,
                  10,
                ),
              if (_dateRange != null)
                'date_to': _dateRange!.end.toIso8601String().substring(0, 10),
              'sort': _ascending ? 'asc' : 'desc',
              if (_search.trim().isNotEmpty) 'search': _search.trim(),
            },
          );
      final list = (response.data?['data'] as List<dynamic>?) ?? const [];
      if (mounted && version == _requestVersion) {
        setState(() {
          _surveys = _merge(
            list.whereType<Map<String, dynamic>>().toList(),
            append,
          );
          _page = page;
          _lastPage = (response.data?['last_page'] as num?)?.toInt() ?? 1;
          _dataStatus = 'Server records';
          _offline = false;
          _loadingMore = false;
          _loading = false;
        });
      }
    } catch (error) {
      if (!mounted ||
          version != _requestVersion ||
          error is RequestCancelledException)
        return;
      if (append) {
        setState(() {
          _loadingMore = false;
          _loadMoreFailed = true;
        });
        return;
      }
      try {
        final rows = await ref
            .read(appDatabaseProvider)
            .select(ref.read(appDatabaseProvider).surveyRecords)
            .get();
        final local = rows
            .where(
              (row) =>
                  row.shipId == widget.vesselId &&
                  (_status.isEmpty || row.status == _status),
            )
            .map(
              (row) => {
                ...jsonDecode(row.payloadJson) as Map<String, dynamic>,
                'id': row.id,
                'status': row.status,
                'created_at': row.updatedAt.toIso8601String(),
              },
            )
            .whereType<Map<String, dynamic>>()
            .where((item) {
              if (_dateRange == null) return true;
              final date = DateTime.tryParse(
                item['survey_date']?.toString() ?? '',
              );
              return date != null &&
                  !date.isBefore(_dateRange!.start) &&
                  date.isBefore(_dateRange!.end.add(const Duration(days: 1)));
            })
            .toList();
        if (mounted && version == _requestVersion) {
          setState(() {
            _localHistory =
                local
                    .where(
                      (item) => item.values
                          .join(' ')
                          .toLowerCase()
                          .contains(_search.toLowerCase()),
                    )
                    .toList()
                  ..sort(
                    (a, b) => _ascending
                        ? '${a['created_at']}'.compareTo('${b['created_at']}')
                        : '${b['created_at']}'.compareTo('${a['created_at']}'),
                  );
            _surveys = _localHistory.take(10).toList();
            _page = 1;
            _lastPage = (_localHistory.length / 10).ceil().clamp(1, 1 << 30);
            _offline = true;
            _loadingMore = false;
            _dataStatus = 'Server unavailable — showing matching local records';
            _loading = false;
          });
        }
      } catch (_) {
        if (mounted && version == _requestVersion) {
          setState(() {
            _loading = false;
            _dataStatus =
                'Could not load server or local history. Pull to retry.';
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        title: Text('${widget.vesselName} History'),
        actions: [
          AsyncIconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
          AsyncIconButton(
            onPressed: () {
              setState(() => _ascending = !_ascending);
              _load();
            },
            tooltip: _ascending ? 'Newest first' : 'Oldest first',
            icon: Icon(_ascending ? Icons.arrow_upward : Icons.arrow_downward),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          key: PageStorageKey('survey-history-${widget.vesselId}'),
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              onChanged: (value) {
                setState(() {
                  _search = value;
                  _loading = true;
                  _loadingMore = false;
                });
                _requestVersion++;
                _requestToken?.cancel();
                _searchDebounce?.cancel();
                _searchDebounce = Timer(
                  const Duration(milliseconds: 350),
                  _load,
                );
              },
              decoration: const InputDecoration(
                hintText: 'Search port or survey type',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                DropdownButton<String>(
                  value: _status,
                  items: const [
                    DropdownMenuItem(value: '', child: Text('All statuses')),
                    DropdownMenuItem(value: 'draft', child: Text('Draft')),
                    DropdownMenuItem(
                      value: 'submitted',
                      child: Text('Submitted'),
                    ),
                    DropdownMenuItem(
                      value: 'under_review',
                      child: Text('Under review'),
                    ),
                    DropdownMenuItem(
                      value: 'approved',
                      child: Text('Approved'),
                    ),
                    DropdownMenuItem(
                      value: 'rejected',
                      child: Text('Rejected'),
                    ),
                  ],
                  onChanged: _loading
                      ? null
                      : (value) {
                          setState(() => _status = value ?? '');
                          _load();
                        },
                ),
                AsyncTextButton(
                  onPressed: () async {
                    final selected = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now().add(const Duration(days: 366)),
                      initialDateRange: _dateRange,
                    );
                    if (selected != null && mounted) {
                      setState(() => _dateRange = selected);
                      _load();
                    }
                  },
                  child: Text(
                    _dateRange == null
                        ? 'Date range'
                        : '${_dateRange!.start.toIso8601String().substring(0, 10)} — ${_dateRange!.end.toIso8601String().substring(0, 10)}',
                  ),
                ),
                if (_dateRange != null)
                  AsyncTextButton(
                    onPressed: () {
                      setState(() => _dateRange = null);
                      _load();
                    },
                    child: const Text('Clear dates'),
                  ),
              ],
            ),
            Text(_dataStatus),
            const SizedBox(height: 16),
            if (_loading)
              const SurveyHistorySkeleton()
            else if (_surveys.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('No surveys found for this ship.')),
              )
            else
              ..._surveys.map(
                (survey) => Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.assignment_outlined),
                    ),
                    title: Text(
                      (survey['survey_type'] ?? 'Draft Survey').toString(),
                    ),
                    subtitle: Text(
                      '${_date(survey['survey_date'])} • ${survey['port'] ?? '—'}',
                    ),
                    trailing: Text((survey['status'] ?? 'draft').toString()),
                    onTap: () => context.pushNamed(
                      RouteNames.surveyDetails,
                      extra: survey,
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
                  onPressed: () => _load(page: _page + 1),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Could not load more. Tap to retry'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
