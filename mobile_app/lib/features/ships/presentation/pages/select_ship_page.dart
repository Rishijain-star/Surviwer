import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/entities/ship.dart';

class SelectShipPage extends StatefulWidget {
  const SelectShipPage({super.key});

  @override
  State<SelectShipPage> createState() => _SelectShipPageState();
}

class _SelectShipPageState extends State<SelectShipPage> {
  int _selectedShipIndex = 0;

  static const _ships = <Ship>[
    Ship(name: 'MV Ocean Star', imo: '9823456', alignment: Alignment.topCenter),
    Ship(name: 'MV Sea Horizon', imo: '9745612', alignment: Alignment.center),
    Ship(
      name: 'MV Blue Ridge',
      imo: '9667321',
      alignment: Alignment.bottomCenter,
      showPlaceholder: true,
    ),
    Ship(
      name: 'MV Global Pearl',
      imo: '9812277',
      alignment: Alignment.bottomRight,
    ),
  ];

  @override
  Widget build(BuildContext context) {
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
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded, size: 24),
          tooltip: 'Back',
        ),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 360;
            final horizontalPadding = isCompact ? 12.0 : 16.0;

            return ListView.separated(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                14,
                horizontalPadding,
                AppSpacing.xl,
              ),
              itemCount: _ships.length + 1,
              separatorBuilder: (_, index) =>
                  SizedBox(height: index == 0 ? 14 : 10),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const _ShipSearchField();
                }

                final shipIndex = index - 1;
                return _ShipCard(
                  ship: _ships[shipIndex],
                  selected: shipIndex == _selectedShipIndex,
                  compact: isCompact,
                  onTap: () {
                    setState(() => _selectedShipIndex = shipIndex);
                    context.pushNamed(
                      RouteNames.shipParticulars,
                      extra: _ships[shipIndex],
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ShipSearchField extends StatelessWidget {
  const _ShipSearchField();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: TextField(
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
            borderSide: const BorderSide(color: AppColors.oceanBlue, width: 1.5),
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
            border: Border.all(
              color: borderColor,
              width: selected ? 1.5 : 1.0,
            ),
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
              _ShipThumbnail(ship: ship, compact: compact),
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
  const _ShipThumbnail({required this.ship, required this.compact});

  final Ship ship;
  final bool compact;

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
