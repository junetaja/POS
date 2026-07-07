import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/providers/dashboard_provider.dart';

class DashboardFilterWidget extends ConsumerWidget {
  const DashboardFilterWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(dashboardFilterProvider);

    return Wrap(
      spacing: 10,
      children: DashboardFilter.values.map((filter) {
        return ChoiceChip(
          color: WidgetStateProperty.all(Colors.white),
          selectedShadowColor: const Color(0xFFFF7A00),
          backgroundColor: const Color(0xFFFF7A00),
          selectedColor: const Color(0xFFFF7A00),
          avatarBorder: Border.all(),
          checkmarkColor: const Color(0xFFFF7A00),
          shadowColor: const Color(0xFFFF7A00),
          label: Text(filter.name),
          selected: selected == filter,
          onSelected: (_) {
            HapticFeedback.mediumImpact();
            ref.read(dashboardFilterProvider.notifier).state = filter;
          },
        );
      }).toList(),
    );
  }
}
