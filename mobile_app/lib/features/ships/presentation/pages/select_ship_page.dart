import 'package:surviwer/core/widgets/async_action_button.dart';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/local_database/app_database.dart'
    show ShipsCompanion, ShipParticularsCompanion;
import '../../../../core/storage/local_database/database_provider.dart';
import '../../domain/entities/ship.dart';

class SelectShipPage extends ConsumerStatefulWidget {
  const SelectShipPage({this.selectionOnly = false, super.key});

  final bool selectionOnly;

  @override
  ConsumerState<SelectShipPage> createState() => _SelectShipPageState();
}

class _SelectShipPageState extends ConsumerState<SelectShipPage> {
  List<Ship> _ships = const [];
  bool _isLoading = true;
  String _searchQuery = '';
  int _selectedShipIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadShips();
  }

  Future<void> _loadShips() async {
    setState(() => _isLoading = true);
    try {
      final api = ref.read(apiClientProvider);
      final rawList = <Map<String, dynamic>>[];
      var page = 1;
      while (true) {
        final res = await api.get<Map<String, dynamic>>(
          '/api/v1/vessels',
          queryParameters: {'per_page': 100, 'page': page},
        );
        final rows = res.data?['data'];
        if (rows is! List ||
            rows.any(
              (row) => row is! Map<String, dynamic> || row['id'] == null,
            )) {
          throw StateError('Invalid vessel list');
        }
        rawList.addAll(rows.cast<Map<String, dynamic>>());
        if (page >= ((res.data?['last_page'] as num?)?.toInt() ?? 1)) break;
        page++;
      }
      final loaded = rawList
          .whereType<Map<String, dynamic>>()
          .map(Ship.fromJson)
          .toList();

      final db = ref.read(appDatabaseProvider);
      await db.transaction(() async {
        final ids = rawList.map((item) => item['id'].toString()).toList();
        await (db.delete(
          db.shipParticulars,
        )..where((row) => row.shipId.isNotIn(ids))).go();
        await db.delete(db.ships).go();
        for (final item in rawList) {
          final id = (item['id'] ?? '').toString();
          if (id.isEmpty) continue;
          await db
              .into(db.shipParticulars)
              .insertOnConflictUpdate(
                ShipParticularsCompanion.insert(
                  id: 'vessel-profile:$id',
                  shipId: id,
                  payloadJson: jsonEncode(item),
                  updatedAt: DateTime.now().toUtc(),
                ),
              );
          await db
              .into(db.ships)
              .insertOnConflictUpdate(
                ShipsCompanion.insert(
                  id: id,
                  name: (item['name'] ?? '').toString(),
                  imoNumber: Value((item['imo_number'] ?? '').toString()),
                  updatedAt: DateTime.now().toUtc(),
                ),
              );
        }
      });
      if (mounted) {
        setState(() {
          _ships = loaded;
          _isLoading = false;
        });
      }
    } catch (_) {
      try {
        final db = ref.read(appDatabaseProvider);
        final cached = await db.select(db.ships).get();
        final loaded = <Ship>[];
        for (final row in cached) {
          final profile =
              await (db.select(db.shipParticulars)
                    ..where((t) => t.id.equals('vessel-profile:${row.id}')))
                  .getSingleOrNull();
          if (profile != null)
            loaded.add(
              Ship.fromJson(
                jsonDecode(profile.payloadJson) as Map<String, dynamic>,
              ),
            );
        }
        if (mounted) {
          setState(() {
            _ships = loaded;
            _isLoading = false;
          });
        }
      } catch (_) {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  List<Ship> get _filteredShips {
    if (_searchQuery.trim().isEmpty) return _ships;
    final q = _searchQuery.trim().toLowerCase();
    return _ships
        .where(
          (s) =>
              s.name.toLowerCase().contains(q) ||
              s.imo.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final visibleShips = _filteredShips;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        toolbarHeight: 56,
        centerTitle: true,
        title: const Text(
          'Select Ship',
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
        actions: [
          AsyncIconButton(
            onPressed: _loadShips,
            icon: const Icon(Icons.refresh_rounded, size: 22),
            tooltip: 'Refresh Ships',
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 360;
            final horizontalPadding = isCompact ? 12.0 : 16.0;

            if (_isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return RefreshIndicator(
              onRefresh: _loadShips,
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  14,
                  horizontalPadding,
                  AppSpacing.xl,
                ),
                itemCount: visibleShips.isEmpty ? 2 : visibleShips.length + 1,
                separatorBuilder: (_, index) =>
                    SizedBox(height: index == 0 ? 14 : 10),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _ShipSearchField(
                      onChanged: (val) => setState(() => _searchQuery = val),
                    );
                  }

                  if (visibleShips.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.directions_boat_outlined,
                            size: 36,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'No ships found.\nAdd a ship from the Web Admin Panel and pull to refresh.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final shipIndex = index - 1;
                  final ship = visibleShips[shipIndex];
                  return _ShipCard(
                    ship: ship,
                    selected: shipIndex == _selectedShipIndex,
                    compact: isCompact,
                    onTap: () {
                      setState(() => _selectedShipIndex = shipIndex);
                      if (widget.selectionOnly) {
                        context.pop(ship);
                      } else {
                        context.pushNamed(
                          RouteNames.shipParticulars,
                          extra: ship,
                        );
                      }
                    },
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ShipSearchField extends StatelessWidget {
  const _ShipSearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: TextField(
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: 'Search ship (Name/IMO)',
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.oceanBlue,
            size: 22,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 44,
            minHeight: 44,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          filled: true,
          fillColor: AppColors.surface,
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
            borderSide: const BorderSide(
              color: AppColors.oceanBlue,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShipCard extends StatelessWidget {
  const _ShipCard({
    required this.ship,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final Ship ship;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? AppColors.teal : AppColors.border;
    final backgroundColor = selected
        ? const Color(0xFFEFFFF7)
        : AppColors.surface;

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 76,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: selected ? 1.5 : 1.0),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A0B2D4F),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              _ShipThumbnail(ship: ship),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ship.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'IMO: ${ship.imo}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: selected ? AppColors.teal : const Color(0xFF8CA2B9),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShipThumbnail extends StatelessWidget {
  const _ShipThumbnail({required this.ship});

  final Ship ship;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 64,
        height: 52,
        child: ship.showPlaceholder
            ? const ColoredBox(color: Color(0xFFE1E8F1))
            : Image.asset(
                'assets/images/rinson-chory-2vPGGOU-wLA-unsplash.jpg',
                fit: BoxFit.cover,
                alignment: ship.alignment,
                filterQuality: FilterQuality.high,
              ),
      ),
    );
  }
}

// Keep jsonEncode reachable if needed for future offline table caching.
String encodeShipJson(Map<String, dynamic> map) => jsonEncode(map);
