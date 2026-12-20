import 'package:surviwer/core/widgets/async_action_button.dart';
import 'dart:typed_data';
import 'package:intl/intl.dart';
import '../../../../core/media/evidence_video.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../app/config/app_config.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/theme/app_colors.dart';

class SurveyDetailsPage extends ConsumerStatefulWidget {
  const SurveyDetailsPage({super.key, required this.survey});

  final Map<String, dynamic> survey;
  @override
  ConsumerState<SurveyDetailsPage> createState() => _SurveyDetailsPageState();
}

class _SurveyDetailsPageState extends ConsumerState<SurveyDetailsPage> {
  late Map<String, dynamic> survey;
  bool _sharing = false;
  String _syncState = 'Showing cached/list data';
  @override
  void initState() {
    super.initState();
    survey = widget.survey;
    _refresh();
  }

  Future<void> _refresh() async {
    if (survey['id'] == null) return;
    try {
      final response = await ref
          .read(apiClientProvider)
          .get<Map<String, dynamic>>(
            '/api/v1/surveys/${Uri.encodeComponent(survey['id'].toString())}',
          );
      final record = response.data?['survey'];
      if (mounted && record is Map<String, dynamic>)
        setState(() {
          survey = record;
          _syncState = 'Loaded from server';
        });
    } catch (_) {
      if (mounted)
        setState(
          () => _syncState =
              'Server unavailable; showing available data. Retry from the toolbar.',
        );
    }
  }

  Future<void> _runShare(Future<void> Function() action) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      await action();
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open sharing. Please try again.'),
          ),
        );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  String get _surveyDate {
    final raw = survey['survey_date']?.toString() ?? '';
    final date = DateTime.tryParse(raw);
    return date == null ? '—' : DateFormat('dd MMM yyyy').format(date);
  }

  String? _media(dynamic value) {
    if (value == null) return null;
    final raw = value.toString();
    if (!raw.startsWith('/storage/') &&
        !raw.startsWith('https://') &&
        !raw.startsWith('http://'))
      return null;
    final uri = Uri.tryParse(AppConfig.apiBaseUrl)?.resolve(raw);
    return uri != null &&
            uri.origin == Uri.parse(AppConfig.apiBaseUrl).origin &&
            uri.userInfo.isEmpty
        ? uri.toString()
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final vessel = survey['vessel'] as Map<String, dynamic>? ?? const {};
    final vesselName = vessel['name'] ?? survey['ship_name'] ?? '—';
    final imo = vessel['imo_number'] ?? survey['imo'] ?? '—';
    final calculations =
        survey['calculation_results'] as Map<String, dynamic>? ?? const {};
    final stationReadings = <String, dynamic>{};
    final rawReadings = survey['readings'];
    if (rawReadings is List)
      for (final reading in rawReadings.whereType<Map>()) {
        stationReadings[reading['station'].toString()] = reading['reading_m'];
      }
    if (rawReadings is Map)
      stationReadings.addAll(Map<String, dynamic>.from(rawReadings));
    final observations =
        (survey['observations'] as List<dynamic>?)?.whereType<Map>().toList() ??
        const <Map>[];
    final rows = <MapEntry<String, String>>[
      MapEntry('Synchronization', _syncState),
      MapEntry(
        'Calculation version',
        '${survey['calculation_version'] ?? 'Not recorded'}',
      ),
      for (final station in ['FP', 'FS', 'MP', 'MS', 'AP', 'AS'])
        MapEntry(
          '$station reading',
          stationReadings[station] == null
              ? 'Missing'
              : '${stationReadings[station]} m',
        ),
      MapEntry('Survey ID', '${survey['id'] ?? '—'}'),
      MapEntry('Vessel', '$vesselName'),
      MapEntry('IMO', '$imo'),
      MapEntry('Port', '${survey['port'] ?? '—'}'),
      MapEntry('Date', _surveyDate),
      MapEntry('Survey type', '${survey['survey_type'] ?? '—'}'),
      MapEntry('Status', '${survey['status'] ?? '—'}'),
      MapEntry(
        'Mean draft',
        '${calculations['quarter_mean_draft_m'] ?? '—'} m',
      ),
      MapEntry(
        'Final displacement',
        '${calculations['final_displacement_mt'] ?? '—'} MT',
      ),
      MapEntry('Cargo', '${calculations['cargo_mt'] ?? '—'} MT'),
      for (final observation in observations) ...[
        MapEntry(
          '${observation['station']} OCR raw text',
          '${observation['raw_ocr_text'] ?? 'Not recorded'}',
        ),
        MapEntry(
          '${observation['station']} source/model',
          '${observation['source'] ?? 'unknown'} / ${observation['model_version'] ?? 'unknown'}',
        ),
        MapEntry(
          '${observation['station']} captured',
          '${observation['captured_at'] ?? 'Not recorded'}',
        ),
        MapEntry(
          '${observation['station']} OCR confidence',
          '${observation['confidence'] ?? 'Uncalibrated'}',
        ),
        for (final review
            in (observation['reviews'] as List<dynamic>? ?? [])
                .whereType<Map>())
          MapEntry(
            '${observation['station']} review',
            '${review['action']} / ${review['reviewed_reading_m']} m / ${review['correction_reason'] ?? ''} / reviewer ${review['reviewer_id'] ?? 'unknown'} / ${review['reviewed_at']}',
          ),
        if (_media(observation['video_path']) != null)
          MapEntry(
            '${observation['station']} original video URL',
            _media(observation['video_path'])!,
          ),
      ],
    ];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        title: const Text('Survey Details'),
        actions: [
          if (survey['status'] == 'approved')
            AsyncIconButton(
              tooltip: 'Share approved PDF',
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: _sharing
                  ? null
                  : () => _runShare(() async {
                      try {
                        final bytes = await ref
                            .read(apiClientProvider)
                            .getBytes(
                              '/api/v1/surveys/${Uri.encodeComponent(survey['id'].toString())}/report.pdf',
                            );
                        await SharePlus.instance.share(
                          ShareParams(
                            files: [
                              XFile.fromData(
                                Uint8List.fromList(bytes),
                                mimeType: 'application/pdf',
                                name: 'approved-survey.pdf',
                              ),
                            ],
                          ),
                        );
                      } catch (error) {
                        if (context.mounted)
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Could not share report: $error'),
                            ),
                          );
                      }
                    }),
            ),
          AsyncIconButton(
            onPressed: _refresh,
            tooltip: 'Refresh audit record',
            icon: const Icon(Icons.refresh),
          ),
          AsyncIconButton(
            tooltip: 'Copy survey data',
            onPressed: _sharing
                ? null
                : () => _runShare(() async {
                    final text = rows
                        .map((row) => '${row.key}: ${row.value}')
                        .join('\n');
                    await Clipboard.setData(ClipboardData(text: text));
                    await SharePlus.instance.share(
                      ShareParams(title: 'Survey data', text: text),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Survey data copied for sharing.'),
                        ),
                      );
                    }
                  }),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            '$vesselName',
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$_surveyDate • ${survey['port'] ?? '—'}',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          ...observations
              .where((o) => _media(o['video_path']) != null)
              .map((o) => EvidenceVideo(source: _media(o['video_path'])!)),
          ...observations
              .where((o) => _media(o['image_path']) != null)
              .map(
                (o) => InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        appBar: AppBar(
                          title: Text('${o['station']} original evidence'),
                        ),
                        body: Center(
                          child: InteractiveViewer(
                            child: Image.network(_media(o['image_path'])!),
                          ),
                        ),
                      ),
                    ),
                  ),
                  child: Image.network(
                    _media(o['image_path'])!,
                    height: 160,
                    semanticLabel: '${o['station']} evidence photo',
                    errorBuilder: (_, error, stack) => const Text(
                      'Evidence unavailable — retry after reconnecting',
                    ),
                  ),
                ),
              ),
          const SizedBox(height: 18),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: rows
                  .map(
                    (row) => ListTile(
                      title: Text(
                        row.key,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      subtitle: SelectableText(
                        row.value,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
