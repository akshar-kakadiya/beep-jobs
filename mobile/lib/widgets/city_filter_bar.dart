import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Horizontal scrollable bar of city filter chips.
class CityFilterBar extends StatelessWidget {
  const CityFilterBar({
    super.key,
    required this.cities,
    required this.selectedCity,
    required this.onCitySelected,
  });

  final List<String> cities;
  final String? selectedCity;
  final ValueChanged<String?> onCitySelected;

  @override
  Widget build(BuildContext context) {
    final items = <String?>[null, ...cities];

    return SizedBox(
      height: 44,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              _buildChip(items[i]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String? city) {
    final isAll = city == null;
    final isSelected = isAll ? selectedCity == null : selectedCity == city;
    final label = isAll ? 'All Cities' : city;
    final isRemote = city?.toLowerCase() == 'remote';

    return FilterChip(
      key: ValueKey('city_chip_${city ?? 'all'}'),
      selected: isSelected,
      showCheckmark: false,
      avatar: isAll
          ? Icon(
              Icons.public_rounded,
              size: 16,
              color: isSelected ? Colors.white : AppTheme.inkSecondary,
            )
          : isRemote
              ? Icon(
                  Icons.wifi_tethering_rounded,
                  size: 16,
                  color: isSelected ? Colors.white : AppTheme.emeraldAccent,
                )
              : null,
      label: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected ? Colors.white : AppTheme.inkPrimary,
        ),
      ),
      selectedColor: AppTheme.primaryIndigo,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: isSelected ? AppTheme.primaryIndigo : AppTheme.cardBorder,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      onSelected: (_) => onCitySelected(city),
    );
  }
}
