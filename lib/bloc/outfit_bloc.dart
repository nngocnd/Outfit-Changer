// lib/bloc/outfit_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'outfit_bloc_event_state.dart';
import '/services/api_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:saver_gallery/saver_gallery.dart';

// Import các service khác nếu cần (lưu ảnh,...)

class OutfitBloc extends Bloc<OutfitEvent, OutfitState> {
  final ApiService apiService;
  // Thêm các service khác ở đây

  OutfitBloc(this.apiService) : super(const OutfitState()) {
    on<ImageSelected>(_onImageSelected);
    on<OptionChanged>(_onOptionChanged); // Thêm handler
    on<CategoryChanged>(_onCategoryChanged); // Thêm handler
    on<ProcessImages>(_onProcessImages);
    on<SaveResultImage>(_onSaveResultImage);
  }

  void _onImageSelected(ImageSelected event, Emitter<OutfitState> emit) {
    if (event.isModelImage) {
      emit(state.copyWith(modelImage: event.image));
    } else {
      emit(state.copyWith(clothImage: event.image));
    }
  }

  // Handler cho việc thay đổi tùy chọn
  void _onOptionChanged(OptionChanged event, Emitter<OutfitState> emit) {
    emit(state.copyWith(optionSelection: event.newOption));
  }

  // Handler cho việc thay đổi danh mục
  void _onCategoryChanged(CategoryChanged event, Emitter<OutfitState> emit) {
    emit(state.copyWith(selectedCategory: event.newCategory));
  }

  Future<void> _onProcessImages(
    ProcessImages event,
    Emitter<OutfitState> emit,
  ) async {
    if (state.modelImage == null || state.clothImage == null) {
      emit(state.copyWith(error: 'Vui lòng chọn cả ảnh người mẫu và quần áo.'));
      return;
    }

    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      // Sử dụng state để lấy các tham số
      final String modelType =
          (state.optionSelection == 'half-body') ? 'hd' : 'dc';

      final resultBytes = await apiService.processImage(
        modelImage: state.modelImage!,
        clothImage: state.clothImage!,
        modelType: modelType,
        category: state.selectedCategory, // Lấy từ state
      );
      emit(state.copyWith(isLoading: false, outputImageBytes: resultBytes));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<bool> checkAndRequestPermissions({required bool skipIfExists}) async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return false; // Only Android and iOS platforms are supported
    }

    if (Platform.isAndroid) {
      final deviceInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = deviceInfo.version.sdkInt;

      if (skipIfExists) {
        // Read permission is required to check if the file already exists
        return sdkInt >= 33
            ? await Permission.photos.request().isGranted
            : await Permission.storage.request().isGranted;
      } else {
        // No read permission required for Android SDK 29 and above
        return sdkInt >= 29
            ? true
            : await Permission.storage.request().isGranted;
      }
    } else if (Platform.isIOS) {
      // iOS permission for saving images to the gallery
      return skipIfExists
          ? await Permission.photos.request().isGranted
          : await Permission.photosAddOnly.request().isGranted;
    }

    return false; // Unsupported platforms
  }

  Future<void> _onSaveResultImage(
    SaveResultImage event,
    Emitter<OutfitState> emit,
  ) async {
    if (state.outputImageBytes == null) {
      emit(state.copyWith(error: 'Không có ảnh để lưu.'));
      return;
    }

    emit(state.copyWith(isSaving: true, clearMessages: true));

    try {
      final granted = await checkAndRequestPermissions(skipIfExists: true);

      if (!granted) {
        emit(
          state.copyWith(
            isSaving: false,
            error: 'Cần cấp quyền truy cập thư viện để lưu ảnh.',
          ),
        );
        return;
      }

      final result = await SaverGallery.saveImage(
        state.outputImageBytes!,
        quality: 80,
        fileName: "outfit_${DateTime.now().millisecondsSinceEpoch}",
        androidRelativePath: "Pictures/OutfitChanger",
        skipIfExists: false,
      );

      if (result.isSuccess) {
        emit(
          state.copyWith(
            isSaving: false,
            successMessage: 'Ảnh đã được lưu thành công!',
          ),
        );
      } else {
        emit(
          state.copyWith(
            isSaving: false,
            error: 'Lưu ảnh thất bại: ${result.errorMessage}',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isSaving: false,
          error: 'Đã xảy ra lỗi: ${e.toString()}',
        ),
      );
    }
  }
}
