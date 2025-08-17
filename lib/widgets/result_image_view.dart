import 'dart:typed_data';
import 'package:flutter/material.dart';

class ResultImageView extends StatelessWidget {
  final String title;
  final String placeholderUrl;
  final Uint8List? imageDataBytes;

  const ResultImageView({
    super.key,
    required this.title,
    required this.placeholderUrl,
    this.imageDataBytes,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias, // Giúp bo tròn các widget con bên trong
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(height: 24),
            AspectRatio(
              aspectRatio: 3 / 4,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  // Sửa đổi: Logic để chọn hiển thị ảnh kết quả hoặc ảnh giữ chỗ
                  child: imageDataBytes != null
                      ? Image.memory( // Nếu có dữ liệu ảnh, hiển thị nó
                          imageDataBytes!,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Center(child: Text('Lỗi hiển thị ảnh')),
                        )
                      : Image.network( // Nếu không, hiển thị ảnh giữ chỗ
                          placeholderUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Center(child: Text('Không thể tải ảnh')),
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