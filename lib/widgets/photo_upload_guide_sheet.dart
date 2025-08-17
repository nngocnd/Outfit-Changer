import 'package:flutter/material.dart';

class PhotoUploadGuideSheet extends StatelessWidget {
  final VoidCallback onSelectPhoto;

  const PhotoUploadGuideSheet({super.key, required this.onSelectPhoto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Chỉ chiếm chiều cao cần thiết
        children: [
          // Tiêu đề và nút đóng
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Chọn ảnh từ thư viện',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Hai ảnh ví dụ
          Row(
            children: [
              _buildExampleImage(
                'lib/assets/images/guides/good_photo.jpg', // Thay bằng đường dẫn của bạn
                Icons.check_circle,
                Colors.green,
              ),
              const SizedBox(width: 16),
              _buildExampleImage(
                'lib/assets/images/guides/bad_photo.jpg', // Thay bằng đường dẫn của bạn
                Icons.cancel,
                Colors.red,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Văn bản hướng dẫn
          const Text(
            'Đảm bảo ảnh rõ nét và chỉ có một người.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),

          // Nút chọn ảnh chính
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onSelectPhoto,
              icon: const Icon(Icons.photo_library),
              label: const Text('Chọn ảnh'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: const Color.fromARGB(255, 126, 51, 133), // Màu fuchsia/hồng
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Gợi ý
          const Text(
            'Khuyến nghị độ phân giải cao (.png, .jpg)',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // Widget con để xây dựng một ảnh ví dụ
  Widget _buildExampleImage(String imagePath, IconData icon, Color iconColor) {
    return Expanded(
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Container(color: Colors.grey[200], child: Center(child: Text("Ảnh ví dụ"))),
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: Icon(icon, color: iconColor, size: 32),
            ),
          ],
        ),
      ),
    );
  }
}