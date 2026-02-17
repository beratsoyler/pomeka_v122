import 'package:flutter/material.dart';

import '../services/pomeka_engineering_calculator.dart';

/// How to run: `flutter run` (supports hot reload for this screen).
class PomekaEngineeringScreen extends StatefulWidget {
  const PomekaEngineeringScreen({super.key});

  @override
  State<PomekaEngineeringScreen> createState() =>
      _PomekaEngineeringScreenState();
}

class _PomekaEngineeringScreenState extends State<PomekaEngineeringScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _areaController =
      TextEditingController(text: '45.5');
  final TextEditingController _targetTempController =
      TextEditingController(text: '22.0');

  final PomekaEngineeringCalculator _calculator = PomekaEngineeringCalculator();

  int _segmentIndex = 1;
  double _spacingCm = 15;
  FloorType _floorType = FloorType.ceramicTile;

  @override
  void dispose() {
    _searchController.dispose();
    _areaController.dispose();
    _targetTempController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final area = double.tryParse(_areaController.text) ?? 0;
    final targetTemp = double.tryParse(_targetTempController.text) ?? 0;
    final result = _calculator.calculate(
      areaM2: area,
      targetTempC: targetTemp,
      spacingCm: _spacingCm,
      floorType: _floorType,
    );

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _EngineeringBottomNav(
        selectedIndex: 0,
        onTap: (_) {},
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _EngineeringHeader(
                        onMoonTap: () {},
                        onHistoryTap: () {},
                      ),
                      const SizedBox(height: 20),
                      _SearchBar(controller: _searchController),
                      const SizedBox(height: 20),
                      _SegmentedControl(
                        index: _segmentIndex,
                        onChanged: (value) {
                          setState(() => _segmentIndex = value);
                        },
                      ),
                      const SizedBox(height: 26),
                      _SectionHeader(
                        title: 'ROOM PARAMETERS',
                        action: IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.tune_rounded),
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _InputGrid(
                        children: [
                          _ParameterCard(
                            title: 'AREA (M²)',
                            icon: Icons.square_foot_rounded,
                            controller: _areaController,
                            suffix: 'm²',
                            onChanged: (_) => setState(() {}),
                          ),
                          _ParameterCard(
                            title: 'TARGET TEMP (°C)',
                            icon: Icons.thermostat_rounded,
                            controller: _targetTempController,
                            suffix: '°C',
                            onChanged: (_) => setState(() {}),
                          ),
                          _DropdownCard<double>(
                            title: 'PIPE SPACING (CM)',
                            icon: Icons.unfold_more_rounded,
                            value: _spacingCm,
                            items: const [10.0, 12.5, 15.0, 17.5, 20.0],
                            labelBuilder: (value) => value.toString(),
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => _spacingCm = value);
                            },
                          ),
                          _DropdownCard<FloorType>(
                            title: 'FLOOR TYPE',
                            icon: Icons.layers_rounded,
                            value: _floorType,
                            items: FloorType.values,
                            labelBuilder: _floorTypeLabel,
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => _floorType = value);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _CalculationOutputCard(result: result),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.download_rounded),
                              label: const Text('Export Report'),
                              style: FilledButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                textStyle: textTheme.titleMedium,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          _IconSurfaceButton(
                            icon: Icons.share_rounded,
                            onTap: () {},
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      _SectionHeader(
                        title: 'RECENT CALCULATIONS',
                        action: TextButton(
                          onPressed: () {},
                          child: const Text('View All'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 120,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: const [
                            _RecentCalculationCard(
                              timeLabel: '2h ago',
                              title: 'Villa Master Bath',
                              subtitle: 'Hydronic • 15cm',
                            ),
                            _RecentCalculationCard(
                              timeLabel: 'Yesterday',
                              title: 'Office Lobby A',
                              subtitle: 'Electric • 10cm',
                            ),
                            _RecentCalculationCard(
                              timeLabel: 'Sep 02',
                              title: 'Guest Suite',
                              subtitle: 'Hydronic • 12cm',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 96),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _floorTypeLabel(FloorType type) {
    switch (type) {
      case FloorType.ceramicTile:
        return 'Ceramic Tile';
      case FloorType.laminate:
        return 'Laminate';
      case FloorType.hardwood:
        return 'Hardwood';
      case FloorType.carpet:
        return 'Carpet';
    }
  }
}

class _EngineeringHeader extends StatelessWidget {
  final VoidCallback onMoonTap;
  final VoidCallback onHistoryTap;

  const _EngineeringHeader({
    required this.onMoonTap,
    required this.onHistoryTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        _IconSurfaceButton(
          icon: Icons.nights_stay_rounded,
          onTap: onMoonTap,
        ),
        const Spacer(),
        Column(
          children: [
            Text(
              'POMEKA',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    letterSpacing: 2,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'ENGINEERING',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    letterSpacing: 3,
                    color: colorScheme.primary,
                  ),
            ),
          ],
        ),
        const Spacer(),
        _IconSurfaceButton(
          icon: Icons.history_rounded,
          onTap: onHistoryTap,
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;

  const _SearchBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          border: InputBorder.none,
          icon: Icon(Icons.search_rounded, color: colorScheme.primary),
          hintText: 'Search formulas & projects…',
        ),
      ),
    );
  }
}

class _SegmentedControl extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const _SegmentedControl({
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final labels = ['SIMPLE', 'ENGINEER', 'EXPERT'];

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final selected = i == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? colorScheme.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          )
                        ]
                      : null,
                ),
                child: Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Widget action;

  const _SectionHeader({
    required this.title,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
              ),
        ),
        const Spacer(),
        action,
      ],
    );
  }
}

class _InputGrid extends StatelessWidget {
  final List<Widget> children;

  const _InputGrid({required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 520;
        return GridView.count(
          crossAxisCount: isWide ? 4 : 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.5,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          children: children,
        );
      },
    );
  }
}

class _ParameterCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final TextEditingController controller;
  final String suffix;
  final ValueChanged<String>? onChanged;

  const _ParameterCard({
    required this.title,
    required this.icon,
    required this.controller,
    required this.suffix,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: onChanged,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              Text(
                suffix,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(width: 8),
              Icon(icon, color: colorScheme.onSurfaceVariant),
            ],
          ),
        ],
      ),
    );
  }
}

class _DropdownCard<T> extends StatelessWidget {
  final String title;
  final IconData icon;
  final T value;
  final List<T> items;
  final String Function(T value) labelBuilder;
  final ValueChanged<T?> onChanged;

  const _DropdownCard({
    required this.title,
    required this.icon,
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<T>(
                    value: value,
                    isDense: true,
                    items: items
                        .map(
                          (item) => DropdownMenuItem<T>(
                            value: item,
                            child: Text(
                              labelBuilder(item),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: onChanged,
                  ),
                ),
              ),
              Icon(icon, color: colorScheme.onSurfaceVariant),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalculationOutputCard extends StatelessWidget {
  final PomekaEngineeringResult result;

  const _CalculationOutputCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary.withValues(alpha: 0.06),
            colorScheme.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CALCULATION OUTPUT',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ID: #${result.calculationId}',
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
              const Spacer(),
              if (result.isOptimal)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'OPTIMAL',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'TOTAL PIPE LENGTH',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  letterSpacing: 1.6,
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                result.totalPipeLengthM.toStringAsFixed(1),
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'meters',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: colorScheme.outlineVariant),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  color: colorScheme.primary,
                  label: 'HEAT LOAD',
                  value: result.heatLoadKw.toStringAsFixed(1),
                  unit: 'kW',
                ),
              ),
              Expanded(
                child: _MetricTile(
                  color: Colors.orange,
                  label: 'PRESSURE LOSS',
                  value: result.pressureLossMbar.toStringAsFixed(0),
                  unit: 'mbar',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final Color color;
  final String label;
  final String value;
  final String unit;

  const _MetricTile({
    required this.color,
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(width: 6),
                Text(
                  unit,
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _RecentCalculationCard extends StatelessWidget {
  final String timeLabel;
  final String title;
  final String subtitle;

  const _RecentCalculationCard({
    required this.timeLabel,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: 170,
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                timeLabel,
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
              const Spacer(),
              Icon(Icons.folder_outlined, color: colorScheme.outline),
            ],
          ),
          const Spacer(),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _EngineeringBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _EngineeringBottomNav({
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 10,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _NavItem(
              icon: Icons.calculate_rounded,
              label: 'Calc',
              isSelected: selectedIndex == 0,
              onTap: () => onTap(0),
            ),
            _NavItem(
              icon: Icons.workspaces_outline,
              label: 'Projects',
              isSelected: selectedIndex == 1,
              onTap: () => onTap(1),
            ),
            const SizedBox(width: 42),
            _NavItem(
              icon: Icons.bookmark_border_rounded,
              label: 'Saved',
              isSelected: selectedIndex == 2,
              onTap: () => onTap(2),
            ),
            _NavItem(
              icon: Icons.grid_view_rounded,
              label: 'Menu',
              isSelected: selectedIndex == 3,
              onTap: () => onTap(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = isSelected ? colorScheme.primary : colorScheme.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconSurfaceButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconSurfaceButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.surface,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: colorScheme.primary),
        ),
      ),
    );
  }
}
