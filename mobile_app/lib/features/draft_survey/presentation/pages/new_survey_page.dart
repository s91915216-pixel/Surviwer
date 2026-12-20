import 'package:surviwer/core/widgets/async_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../providers/active_survey_provider.dart';

class NewSurveyPage extends ConsumerStatefulWidget {
  const NewSurveyPage({super.key});

  @override
  ConsumerState<NewSurveyPage> createState() => _NewSurveyPageState();
}

class _NewSurveyPageState extends ConsumerState<NewSurveyPage> {
  late DateTime _surveyDate;
  late String _port;
  late String _country;
  late String _alongsideSide;
  late String _surveyType;
  late final TextEditingController _densityController;
  late final TextEditingController _blController;
  late final TextEditingController _shoreController;
  late final TextEditingController _remarksController;
  bool _savingDetails = false;

  static const _portDirectory = <String, List<String>>{
    'India': [
      'Mumbai Port',
      'Kandla Port',
      'JNPT Port',
      'Chennai Port',
      'Kochi Port',
      'Visakhapatnam Port',
    ],
    'Singapore': ['Port of Singapore'],
    'United Arab Emirates': ['Jebel Ali Port', 'Port Rashid'],
  };

  static const _surveyTypes = [
    'Draft Survey',
    'Pre-Loading',
    'Post-Discharge',
    'Interim Check',
  ];

  @override
  void initState() {
    super.initState();
    final state = ref.read(activeSurveyProvider);
    _surveyDate = state.surveyDate;
    _country = _portDirectory.entries
        .firstWhere(
          (entry) => entry.value.contains(state.port),
          orElse: () => _portDirectory.entries.first,
        )
        .key;
    _port = state.port.isNotEmpty
        ? state.port
        : _portDirectory[_country]!.first;
    _alongsideSide = state.alongsideSide;
    _surveyType = _surveyTypes.contains(state.surveyType)
        ? state.surveyType
        : _surveyTypes.first;
    _densityController = TextEditingController(
      text: state.density.toStringAsFixed(3),
    );
    _blController = TextEditingController(
      text: state.blCargoMt != null ? state.blCargoMt!.toStringAsFixed(0) : '',
    );
    _shoreController = TextEditingController(
      text: state.shoreScaleCargoMt != null
          ? state.shoreScaleCargoMt!.toStringAsFixed(0)
          : '',
    );
    _remarksController = TextEditingController(text: state.remarks);
  }

  @override
  void dispose() {
    _densityController.dispose();
    _blController.dispose();
    _shoreController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _surveyDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _surveyDate = picked);
    }
  }

  Future<void> _startCapture() async {
    if (_savingDetails) return;
    final density = double.tryParse(_densityController.text.trim());
    final blText = _blController.text.replaceAll(',', '').trim();
    final shoreText = _shoreController.text.replaceAll(',', '').trim();
    final blVal = blText.isEmpty ? null : double.tryParse(blText);
    final shoreVal = shoreText.isEmpty ? null : double.tryParse(shoreText);
    String? error;
    if (density == null ||
        !density.isFinite ||
        density < 0.990 ||
        density > 1.040) {
      error = 'Enter water density between 0.990 and 1.040 t/m³.';
    } else if (blText.isNotEmpty &&
        (blVal == null || !blVal.isFinite || blVal < 0)) {
      error =
          'Enter a finite, non-negative B/L cargo quantity, or leave it blank.';
    } else if (shoreText.isNotEmpty &&
        (shoreVal == null || !shoreVal.isFinite || shoreVal < 0)) {
      error =
          'Enter a finite, non-negative shore cargo quantity, or leave it blank.';
    }
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    setState(() => _savingDetails = true);
    try {
      await ref
          .read(activeSurveyProvider.notifier)
          .updateDetails(
            surveyDate: _surveyDate,
            port: _port,
            surveyType: _surveyType,
            alongsideSide: _alongsideSide,
            density: density!,
            blCargoMt: blVal,
            clearBlCargo: blVal == null,
            shoreScaleCargoMt: shoreVal,
            clearShoreCargo: shoreVal == null,
            remarks: _remarksController.text.trim(),
          );
      if (mounted) context.pushNamed(RouteNames.captureDrafts);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Draft could not be saved. Retry: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingDetails = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ship = ref.watch(activeSurveyProvider).ship;

    return Scaffold(
      backgroundColor: AppColors.primaryNavy,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        toolbarHeight: 56,
        centerTitle: true,
        title: const Text(
          'New Survey',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: AsyncIconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded, size: 24),
          tooltip: 'Back',
        ),
      ),
      body: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Survey Details • ${ship.name}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),

                const _FieldLabel(label: 'Survey Date', required: true),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 52,
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            DateFormat('dd MMM yyyy').format(_surveyDate),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.calendar_today_outlined,
                          color: AppColors.primaryNavy,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                const _FieldLabel(label: 'Country', required: true),
                const SizedBox(height: 8),
                _DropdownBox(
                  value: _country,
                  items: _portDirectory.keys.toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _country = v;
                        _port = _portDirectory[v]!.first;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),

                const _FieldLabel(label: 'Searchable Port', required: true),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _choosePort,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _port,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const Icon(Icons.search, color: AppColors.primaryNavy),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                const _FieldLabel(label: 'Alongside side', required: true),
                const SizedBox(height: 8),
                _DropdownBox(
                  value: _alongsideSide == 'starboard'
                      ? 'Starboard side alongside'
                      : 'Port side alongside',
                  items: const [
                    'Port side alongside',
                    'Starboard side alongside',
                  ],
                  onChanged: (v) => setState(
                    () => _alongsideSide = v == 'Starboard side alongside'
                        ? 'starboard'
                        : 'port',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _alongsideSide == 'starboard'
                      ? 'Capture order: FS → MS → AS → FP → MP → AP'
                      : 'Capture order: FP → MP → AP → FS → MS → AS',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),

                const _FieldLabel(label: 'Survey Type', required: true),
                const SizedBox(height: 8),
                _DropdownBox(
                  value: _surveyType,
                  items: _surveyTypes,
                  onChanged: (v) {
                    if (v != null) setState(() => _surveyType = v);
                  },
                ),
                const SizedBox(height: 16),

                const _FieldLabel(
                  label: 'Dock Water Density (t/m³)',
                  required: true,
                ),
                const SizedBox(height: 8),
                _InputBox(
                  controller: _densityController,
                  hint: '1.025',
                  suffix: 't/m³',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: 16),

                const _FieldLabel(label: 'Cargo Uplift as per B/L (Optional)'),
                const SizedBox(height: 8),
                _InputBox(
                  controller: _blController,
                  hint: 'e.g. 65000',
                  suffix: 'MT',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: 16),

                const _FieldLabel(
                  label: 'Cargo Figure as per Shore Scale (Optional)',
                ),
                const SizedBox(height: 8),
                _InputBox(
                  controller: _shoreController,
                  hint: 'e.g. 65190',
                  suffix: 'MT',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: 16),

                const _FieldLabel(label: 'Remarks (Optional)'),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: _remarksController,
                    maxLines: 3,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                      hintText: 'Enter survey remarks...',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: AsyncFilledButton(
                    onPressed: _savingDetails ? null : _startCapture,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.referenceActionBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: const Text(
                      'Start Capture',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _choosePort() async {
    final controller = TextEditingController();
    var query = '';
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final ports = (_portDirectory[_country] ?? const <String>[])
              .where((port) => port.toLowerCase().contains(query.toLowerCase()))
              .toList();
          return AlertDialog(
            title: Text('Choose port in $_country'),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    autofocus: true,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search port',
                    ),
                    onChanged: (value) => setDialogState(() => query = value),
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: ports
                          .map(
                            (port) => ListTile(
                              title: Text(port),
                              onTap: () => Navigator.pop(dialogContext, port),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              AsyncTextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
            ],
          );
        },
      ),
    );
    controller.dispose();
    if (selected != null && mounted) setState(() => _port = selected);
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        children: required
            ? const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: Color(0xFFD92D20)),
                ),
              ]
            : null,
      ),
    );
  }
}

class _DropdownBox extends StatelessWidget {
  const _DropdownBox({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.primaryNavy,
          ),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _InputBox extends StatelessWidget {
  const _InputBox({
    required this.controller,
    required this.hint,
    required this.suffix,
    required this.keyboardType,
  });

  final TextEditingController controller;
  final String hint;
  final String suffix;
  final TextInputType keyboardType;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
                hintText: hint,
                isDense: true,
              ),
            ),
          ),
          Text(
            suffix,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
