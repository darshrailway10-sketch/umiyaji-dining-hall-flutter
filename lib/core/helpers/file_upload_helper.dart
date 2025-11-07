import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/app_constants.dart';
import 'logger_helper.dart';
import 'toast_helper.dart';

class FileUploadHelper {
  static final ImagePicker _picker = ImagePicker();

  static Future<File?> pickImageFromGallery() async {
    try {
      if (await _requestPermission(Permission.photos)) {
        final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          return await _validateAndProcessFile(File(image.path));
        }
      }
    } catch (e) {
      LoggerHelper.error('Gallery pick error: $e');
      ToastHelper.showError('Failed to pick image from gallery');
    }
    return null;
  }

  static Future<File?> pickImageFromCamera() async {
    try {
      if (await _requestPermission(Permission.camera)) {
        final XFile? image = await _picker.pickImage(source: ImageSource.camera);
        if (image != null) {
          return await _validateAndProcessFile(File(image.path));
        }
      }
    } catch (e) {
      LoggerHelper.error('Camera pick error: $e');
      ToastHelper.showError('Failed to capture image');
    }
    return null;
  }

  static Future<List<File>> pickMultipleImages() async {
    try {
      if (await _requestPermission(Permission.photos)) {
        final List<XFile> images = await _picker.pickMultiImage();
        List<File> validFiles = [];
        
        for (XFile image in images) {
          File? validFile = await _validateAndProcessFile(File(image.path));
          if (validFile != null) {
            validFiles.add(validFile);
          }
        }
        return validFiles;
      }
    } catch (e) {
      LoggerHelper.error('Multiple pick error: $e');
      ToastHelper.showError('Failed to pick images');
    }
    return [];
  }

  static Future<bool> _requestPermission(Permission permission) async {
    final status = await permission.request();
    if (status.isDenied) {
      ToastHelper.showError('Permission denied');
      return false;
    }
    return status.isGranted;
  }

  static Future<File?> _validateAndProcessFile(File file) async {
    try {
      final fileSize = await file.length();
      final extension = file.path.split('.').last.toLowerCase();

      if (fileSize > AppConstants.maxFileSize) {
        ToastHelper.showError('File size exceeds 10MB limit');
        return null;
      }

      if (!AppConstants.allowedImageTypes.contains(extension)) {
        ToastHelper.showError('Invalid file type. Only JPG, PNG, GIF allowed');
        return null;
      }

      return file;
    } catch (e) {
      LoggerHelper.error('File validation error: $e');
      return null;
    }
  }
}