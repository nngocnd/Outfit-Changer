import 'package:flutter/material.dart';

class SaveImageButton extends StatelessWidget {
  final VoidCallback onPressed;

  final bool isSaving;

  const SaveImageButton({
    super.key,
    required this.onPressed,
    required this.isSaving,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: isSaving ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color.fromARGB(255, 159, 55, 179),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
      icon: isSaving
          ? Container(
              width: 20,
              height: 20,
              child: const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          // Hiển thị icon save khi ở trạng thái bình thường
          : const Icon(Icons.save_alt),
      label: Text(isSaving ? 'Đang lưu...' : 'Lưu ảnh'),
    );
  }
}