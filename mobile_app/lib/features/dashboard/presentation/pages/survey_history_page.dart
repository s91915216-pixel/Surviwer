import '../../../../core/errors/app_exception.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'dart:async';
import 'dart:convert';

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
  String _dataStatus = '';
  String _status = '';
  DateTimeRange? _dateRange;
  Timer? _searchDebounce;
  CancelToken? _requestToken;
  int _requestVersion = 0;
  @override
  void dispose() {
    _searchDebounce?.cancel();
    _requestToken?.cancel();
    _requestVersion++;
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({int page = 1}) async {
    final version = ++_requestVersion;
    _requestToken?.cancel();
    final requestToken = CancelToken();
    _requestToken = requestToken;
    setState(() => _loading = true);
    try {
      final response = await ref
          .read(apiClientProvider)
          .get<Map<String, dynamic>>(
            '/api/v1/surveys',
            cancelToken: requestToken,
            queryParameters: {
              'vessel_id': widget.vesselId,
              'per_page': 25,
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
          _surveys = list.whereType<Map<String, dynamic>>().toList();
          _page = page;
          _lastPage = (response.data?['last_page'] as num?)?.toInt() ?? 1;
          _dataStatus = 'Server records • page $_page of $_lastPage';
          _loading = false;
        });
      }
    } catch (error) {
      if (error is RequestCancelledException) return;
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
            .map((row) => jsonDecode(row.payloadJson))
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
            _surveys =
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
                        ? '${a['survey_date']}'.compareTo('${b['survey_date']}')
                        : '${b['survey_date']}'.compareTo(
                            '${a['survey_date']}',
                          ),
                  );
            _page = _lastPage = 1;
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
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
          IconButton(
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
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              onChanged: (value) {
                setState(() => _search = value);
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
                TextButton(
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
                  TextButton(
                    onPressed: () {
                      setState(() => _dateRange = null);
                      _load();
                    },
                    child: const Text('Clear dates'),
                  ),
              ],
            ),
            Text(_dataStatus),
            if (_lastPage > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _loading || _page <= 1
                        ? null
                        : () => _load(page: _page - 1),
                    child: const Text('Previous'),
                  ),
                  Text('$_page / $_lastPage'),
                  TextButton(
                    onPressed: _loading || _page >= _lastPage
                        ? null
                        : () => _load(page: _page + 1),
                    child: const Text('Next'),
                  ),
                ],
              ),
            const SizedBox(height: 16),
            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              )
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
                      '${survey['survey_date'] ?? '—'} • ${survey['port'] ?? '—'}',
                    ),
                    trailing: Text((survey['status'] ?? 'draft').toString()),
                    onTap: () => context.pushNamed(
                      RouteNames.surveyDetails,
                      extra: survey,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
