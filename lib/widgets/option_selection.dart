import 'package:flutter/material.dart';

enum ClothingCategory { upper, lower, full }

class OptionSelection extends StatelessWidget {
  // Callback cho tùy chọn half/full
  final Function(String) onOptionSelected;
  final String currentOption;

  // Callback cho danh mục upper/lower/full
  final Function(int) onCategorySelected;
  final int currentCategory;

  const OptionSelection({
    super.key,
    required this.onOptionSelected,
    required this.currentOption,
    required this.onCategorySelected,
    required this.currentCategory,
  });

  @override
  Widget build(BuildContext context) {
    // Chuyển đổi int sang enum để dùng với SegmentedButton
    final categorySelection = ClothingCategory.values[currentCategory];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '3. Tùy chọn xử lý',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // 1. Chọn giữa Half-body và Full-body
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'half-body', label: Text('Nửa thân')),
                ButtonSegment(value: 'full-body', label: Text('Toàn thân')),
              ],
              selected: {currentOption},
              onSelectionChanged: (newSelection) {
                onOptionSelected(newSelection.first);
              },
            ),
            // 2. CHỈ HIỂN THỊ khi chọn "Full-body"
            if (currentOption == 'full-body') ...[
              const SizedBox(height: 16),
              const Text(
                'Loại trang phục (cho chế độ Toàn thân):',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SegmentedButton<ClothingCategory>(
                segments: const [
                  ButtonSegment(value: ClothingCategory.upper, label: Text('Áo')),
                  ButtonSegment(value: ClothingCategory.lower, label: Text('Quần')),
                  ButtonSegment(value: ClothingCategory.full, label: Text('Váy')),
                ],
                selected: {categorySelection},
                onSelectionChanged: (newSelection) {
                  // Gọi callback với index (0, 1, hoặc 2)
                  onCategorySelected(newSelection.first.index);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}