import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/outfit_bloc.dart';
import 'bloc/outfit_bloc_event_state.dart';
import 'widgets/image_selection_card.dart';
import 'widgets/image_processing.dart';
import 'widgets/result_image_view.dart';
import 'widgets/save_image_button.dart';
import 'widgets/option_selection.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Outfit Changer',
          style: TextStyle(
            fontWeight: FontWeight.bold, 
            color: Colors.black87,
          ),
        ),

        centerTitle: true,

        backgroundColor: Color(0xFFF7F2F8),

        elevation: 1.0,

        foregroundColor: Colors.black87,
      ),
      body: BlocConsumer<OutfitBloc, OutfitState>(
        listener: (context, state) {
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error!),
                backgroundColor: Colors.red,
              ),
            );
          }
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Chọn ảnh người mẫu
                ImageSelectionCard(
                  title: '1. Chọn Người Mẫu',
                  placeholderText: 'Ảnh Mẫu',
                  themeColor: Color(0xFF663AB7),
                  sampleImagePaths: const [
                    'lib/assets/images/models/01008_00.jpg',
                    'lib/assets/images/models/01861_00.jpg',
                    'lib/assets/images/models/049713_0.jpg',
                    'lib/assets/images/models/model_2.png',
                    'lib/assets/images/models/model_3.png',
                    'lib/assets/images/models/model_7.png',
                    'lib/assets/images/models/053700_0.jpg',
                    'lib/assets/images/models/049447_0.jpg',
                    'lib/assets/images/models/052964_0.jpg',
                    'lib/assets/images/models/053700_0.jpg',
                  ],
                  onImageSelected: (file) {
                    // Gửi Event đến BLoC
                    context.read<OutfitBloc>().add(
                      ImageSelected(image: file, isModelImage: true),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // 2. Chọn ảnh quần áo
                ImageSelectionCard(
                  title: '2. Chọn Trang Phục',
                  placeholderText: 'Trang Phục',
                  themeColor: Color(0xFF663AB7),
                  sampleImagePaths: const [
                    'lib/assets/images/cloths/00055_00.jpg',
                    'lib/assets/images/cloths/00151_00.jpg',
                    'https://images.unsplash.com/photo-1583743814966-8936f5b7be1a?q=80&w=300&auto=format&fit=crop',
                    'lib/assets/images/cloths/00470_00.jpg',
                    'lib/assets/images/cloths/03032_00.jpg',
                    'lib/assets/images/cloths/049920_1.jpg',
                    'lib/assets/images/cloths/07382_00.jpg',
                    'lib/assets/images/cloths/051412_1.jpg',
                    'lib/assets/images/cloths/052234_1.jpg',
                    'lib/assets/images/cloths/053786_1.jpg',
                  ],
                  onImageSelected: (file) {
                    context.read<OutfitBloc>().add(
                      ImageSelected(image: file, isModelImage: false),
                    );
                  },
                ),
                const SizedBox(height: 24),

                OptionSelection(
                  currentOption: state.optionSelection,
                  currentCategory: state.selectedCategory,
                  onOptionSelected: (option) {
                    context.read<OutfitBloc>().add(OptionChanged(option));
                  },
                  onCategorySelected: (category) {
                    context.read<OutfitBloc>().add(CategoryChanged(category));
                  },
                ),
                const SizedBox(height: 24),

                // 3. Nút xử lý
                ImageProcessing(
                  isLoading: state.isLoading,
                  onPressed: () {
                    context.read<OutfitBloc>().add(ProcessImages());
                  },
                ),
                const SizedBox(height: 24),

                // 4. Kết quả
                ResultImageView(
                  title: 'Kết Quả Cuối Cùng',
                  imageDataBytes: state.outputImageBytes,
                  placeholderUrl:
                      'https://placehold.co/600x800/dcfce7/14532d?text=Outfitted+Image',
                ),

                // 5. Nút lưu
                if (state.outputImageBytes != null) ...[
                  const SizedBox(height: 16),
                  SaveImageButton(
                    isSaving: state.isSaving,
                    onPressed: () {
                      context.read<OutfitBloc>().add(SaveResultImage());
                    },
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
