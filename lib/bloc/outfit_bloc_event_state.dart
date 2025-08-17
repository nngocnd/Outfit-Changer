import 'dart:io';
import 'dart:typed_data';
import 'package:equatable/equatable.dart';

// --- EVENTS ---
abstract class OutfitEvent extends Equatable {
  const OutfitEvent();
  @override
  List<Object?> get props => [];
}

class ImageSelected extends OutfitEvent {
  final File? image;
  final bool isModelImage;
  const ImageSelected({required this.image, required this.isModelImage});
}

// Event khi thay đổi tùy chọn half-body/full-body
class OptionChanged extends OutfitEvent {
  final String newOption;
  const OptionChanged(this.newOption);
}

// Event khi thay đổi danh mục quần/áo/váy
class CategoryChanged extends OutfitEvent {
  final int newCategory;
  const CategoryChanged(this.newCategory);
}

class ProcessImages extends OutfitEvent {}
class SaveResultImage extends OutfitEvent {}

// --- STATES ---
class OutfitState extends Equatable {
  final File? modelImage;
  final File? clothImage;
  final Uint8List? outputImageBytes;
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final String? successMessage; 
  
  // Thêm các thuộc tính mới
  final String optionSelection;
  final int selectedCategory;

  const OutfitState({
    this.modelImage,
    this.clothImage,
    this.outputImageBytes,
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.successMessage,
    this.optionSelection = 'half-body', // Giá trị mặc định
    this.selectedCategory = 0,        // Giá trị mặc định
  });

  OutfitState copyWith({
    File? modelImage,
    File? clothImage,
    Uint8List? outputImageBytes,
    bool? isLoading,
    bool? isSaving,
    String? error,
    String? successMessage, 
    bool clearMessages = false,
    String? optionSelection,
    int? selectedCategory,
    bool clearError = false,
  }) {
    return OutfitState(
      modelImage: modelImage ?? this.modelImage,
      clothImage: clothImage ?? this.clothImage,
      outputImageBytes: outputImageBytes ?? this.outputImageBytes,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearMessages ? null : error,
      successMessage: clearMessages ? null : successMessage,
      optionSelection: optionSelection ?? this.optionSelection,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
  
  @override
  List<Object?> get props => [
        modelImage,
        clothImage,
        outputImageBytes,
        isLoading,
        isSaving,
        error,
        successMessage,
        optionSelection,
        selectedCategory,
      ];
}