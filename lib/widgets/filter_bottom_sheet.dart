import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/wallpaper.dart';
import '../providers/wallpaper_provider.dart';

class FilterBottomSheet extends ConsumerWidget {
  const FilterBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FilterBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(filterProvider);
    final notifier = ref.read(filterProvider.notifier);

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      minChildSize: 0.4,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1C1C1E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            _DragHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filters',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  TextButton(
                    onPressed: () {
                      notifier.reset();
                      Navigator.pop(context);
                    },
                    child: const Text('Reset', style: TextStyle(color: Color(0xFFFF6B6B))),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(20),
                children: [
                  _SectionLabel('Device Type'),
                  const SizedBox(height: 8),
                  _ChipGroup(
                    items: kWallpaperTypes,
                    selected: filter.type,
                    onSelect: (v) => notifier.setType(filter.type == v ? null : v),
                  ),
                  const SizedBox(height: 20),
                  _SectionLabel('Category'),
                  const SizedBox(height: 8),
                  _ChipGroup(
                    items: kWallpaperCategories,
                    selected: filter.category,
                    onSelect: (v) => notifier.setCategory(filter.category == v ? null : v),
                  ),
                  const SizedBox(height: 20),
                  _SectionLabel('Color'),
                  const SizedBox(height: 8),
                  _ColorChipGroup(
                    selected: filter.color,
                    onSelect: (v) => notifier.setColor(filter.color == v ? null : v),
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Apply Filters', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 12),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white70,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _ChipGroup extends StatelessWidget {
  final List<String> items;
  final String? selected;
  final ValueChanged<String> onSelect;

  const _ChipGroup({required this.items, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        final isSelected = selected == item;
        return ChoiceChip(
          label: Text(item),
          selected: isSelected,
          onSelected: (_) => onSelect(item),
          selectedColor: Theme.of(context).colorScheme.primary,
          labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.white70),
          backgroundColor: const Color(0xFF2C2C2E),
          side: BorderSide(color: isSelected ? Colors.transparent : Colors.white12),
        );
      }).toList(),
    );
  }
}

class _ColorChipGroup extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelect;

  const _ColorChipGroup({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: kWallpaperColors.map((color) {
        final isSelected = selected == color;
        final hex = kColorHexMap[color] ?? 0xFF888888;
        return GestureDetector(
          onTap: () => onSelect(color),
          child: Tooltip(
            message: color,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Color(hex),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.transparent,
                  width: 2.5,
                ),
                boxShadow: isSelected
                    ? [BoxShadow(color: Color(hex).withAlpha(153), blurRadius: 8, spreadRadius: 2)]
                    : null,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
