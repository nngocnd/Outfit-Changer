import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle; // Thêm vào
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '/widgets/photo_upload_guide_sheet.dart';

class ImageSelectionCard extends StatefulWidget {
  final String title;
  final String placeholderText;
  final List<String> sampleImagePaths;
  final Color themeColor;
  final void Function(File?)? onImageSelected;

  const ImageSelectionCard({
    super.key,
    required this.title,
    required this.placeholderText,
    required this.sampleImagePaths,
    this.themeColor = Colors.blue,
    this.onImageSelected,
  });

  @override
  State<ImageSelectionCard> createState() => _ImageSelectionCardState();
}

class _ImageSelectionCardState extends State<ImageSelectionCard> {
  File? _selectedImage;
  String? _selectedSamplePath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  // Hàm này sẽ hiển thị màn hình hướng dẫn
  Future<void> _pickFromGallery() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Quan trọng để bottom sheet có thể cao hơn 50% màn hình
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return PhotoUploadGuideSheet(
          onSelectPhoto: () {
            // 1. Đóng bottom sheet
            Navigator.pop(ctx); 
            // 2. Gọi logic chọn ảnh thật
            _pickImageFromGalleryLogic();
          },
        );
      },
    );
  }
  
  // Tách logic chọn ảnh ra một hàm riêng để giữ code sạch sẽ
  Future<void> _pickImageFromGalleryLogic() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final imageFile = File(pickedFile.path);
      setState(() {
        _selectedImage = imageFile;
        _selectedSamplePath = null;
      });
      widget.onImageSelected?.call(imageFile);
    }
  }

  Future<void> _selectSampleImage(String path) async {
    if (_selectedSamplePath == path) return;

    setState(() {
      _isLoading = true;
      _selectedSamplePath = path;
    });

    try {
      Uint8List imageBytes;

      // Thêm: Logic để phân biệt và tải dữ liệu ảnh
      if (path.startsWith('http')) {
        // Xử lý URL mạng
        final response = await http.get(Uri.parse(path));
        if (response.statusCode != 200) throw 'Failed to download image';
        imageBytes = response.bodyBytes;
      } else {
        // Xử lý asset cục bộ
        final byteData = await rootBundle.load(path);
        imageBytes = byteData.buffer.asUint8List();
      }

      final tempDir = await getTemporaryDirectory();
      final fileName = p.basename(path);
      final tempFile = File(p.join(tempDir.path, fileName));
      await tempFile.writeAsBytes(imageBytes);

      setState(() => _selectedImage = tempFile);
      widget.onImageSelected?.call(tempFile);
    } catch (e) {
      debugPrint("Error selecting sample image: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể tải ảnh mẫu: $e')));
      setState(() => _selectedSamplePath = null);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Card là widget container chính, tạo hiệu ứng nổi và bo góc.
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        // Column sắp xếp các thành phần theo chiều dọc.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Tiêu đề của Card (ví dụ: "1. Chọn Người Mẫu")
            Text(
              widget.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 24),

            // 2. Khung hiển thị ảnh chính đã chọn
            Center(
              child: AspectRatio(
                aspectRatio: 3 / 4, // Tỉ lệ khung hình
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  // Logic hiển thị: Tải -> Ảnh đã chọn -> Ảnh giữ chỗ
                  child:
                      _isLoading
                          ? Center(
                            child: CircularProgressIndicator(
                              color: widget.themeColor,
                            ),
                          )
                          : _selectedImage != null
                          ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _selectedImage!,
                              fit: BoxFit.cover,
                            ),
                          )
                          : Center(
                            child: Text(
                              widget.placeholderText,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Nút bấm để tải ảnh từ thư viện của thiết bị
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _pickFromGallery,
                icon: const Icon(Icons.photo_library),
                label: const Text('Tải ảnh từ thư viện'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  backgroundColor: widget.themeColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 4. Tiêu đề cho danh sách ảnh mẫu
            const Text(
              'Hoặc chọn từ ảnh mẫu:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),

            // 5. Danh sách các ảnh mẫu (cuộn ngang)
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: widget.sampleImagePaths.length,
                itemBuilder: (context, index) {
                  final imagePath = widget.sampleImagePaths[index];
                  final isSelected = imagePath == _selectedSamplePath;

                  // Mỗi ảnh mẫu là một GestureDetector để có thể bấm chọn.
                  return GestureDetector(
                    onTap: () => _selectSampleImage(imagePath),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        // Hiển thị viền nếu ảnh được chọn
                        border: Border.all(
                          color:
                              isSelected
                                  ? widget.themeColor
                                  : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        // Hiển thị ảnh từ mạng (http) hoặc từ asset
                        child:
                            imagePath.startsWith('http')
                                ? Image.network(
                                  imagePath,
                                  fit: BoxFit.cover,
                                  width: 100,
                                )
                                : Image.asset(
                                  imagePath,
                                  fit: BoxFit.cover,
                                  width: 100,
                                ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
