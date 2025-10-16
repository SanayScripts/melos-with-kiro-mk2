import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'custom_cache_manager.dart';

class ImageCacheService {
  static const Duration _cacheMaxAge = Duration(days: 7);
  static const int _maxImageSize = 800;
  static const int _imageQuality = 85;

  /// Get a cached network image widget with optimized settings
  static Widget getCachedNetworkImage({
    required String imageUrl,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
    BorderRadius? borderRadius,
  }) {
    Widget imageWidget = CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      maxWidthDiskCache: _maxImageSize,
      maxHeightDiskCache: _maxImageSize,
      cacheManager: CustomCacheManager.instance,
      placeholder: (context, url) => placeholder ?? _buildPlaceholder(width, height),
      errorWidget: (context, url, error) => errorWidget ?? _buildErrorWidget(width, height),
    );

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  /// Get a circular cached network image (commonly used for profile photos)
  static Widget getCircularCachedImage({
    required String imageUrl,
    required double radius,
    Widget? placeholder,
    Widget? errorWidget,
  }) {
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        maxWidthDiskCache: _maxImageSize,
        maxHeightDiskCache: _maxImageSize,
        cacheManager: CustomCacheManager.instance,
        placeholder: (context, url) => placeholder ?? _buildCircularPlaceholder(radius),
        errorWidget: (context, url, error) => errorWidget ?? _buildCircularErrorWidget(radius),
      ),
    );
  }

  /// Compress and optimize an image file for upload
  static Future<File> compressImage(File imageFile) async {
    try {
      // Read the image
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      
      if (image == null) {
        throw Exception('Failed to decode image');
      }

      // Calculate new dimensions while maintaining aspect ratio
      int width = image.width;
      int height = image.height;
      
      if (width > _maxImageSize || height > _maxImageSize) {
        if (width > height) {
          height = (height * _maxImageSize / width).round();
          width = _maxImageSize;
        } else {
          width = (width * _maxImageSize / height).round();
          height = _maxImageSize;
        }
      }

      // Resize the image
      img.Image resized = img.copyResize(image, width: width, height: height);

      // Encode as JPEG with specified quality
      List<int> compressedBytes = img.encodeJpg(resized, quality: _imageQuality);

      // Write to a new file
      final compressedFile = File('${imageFile.path}_compressed.jpg');
      await compressedFile.writeAsBytes(compressedBytes);

      return compressedFile;
    } catch (e) {
      // If compression fails, return original file
      return imageFile;
    }
  }

  /// Pick and compress an image from gallery or camera
  static Future<File?> pickAndCompressImage({
    required ImageSource source,
  }) async {
    try {
      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        maxWidth: _maxImageSize.toDouble(),
        maxHeight: _maxImageSize.toDouble(),
        imageQuality: _imageQuality,
      );

      if (pickedFile == null) return null;

      final file = File(pickedFile.path);
      return await compressImage(file);
    } catch (e) {
      return null;
    }
  }

  /// Clear image cache
  static Future<void> clearCache() async {
    await CustomCacheManager.instance.emptyCache();
  }

  /// Get cache size
  static Future<int> getCacheSize() async {
    return await CustomCacheManager.instance.store.getCacheSize();
  }

  // Private helper methods for building placeholder and error widgets
  static Widget _buildPlaceholder(double? width, double? height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
        ),
      ),
    );
  }

  static Widget _buildErrorWidget(double? width, double? height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Center(
        child: Icon(
          Icons.error_outline,
          color: Colors.grey,
          size: 32,
        ),
      ),
    );
  }

  static Widget _buildCircularPlaceholder(double radius) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
        ),
      ),
    );
  }

  static Widget _buildCircularErrorWidget(double radius) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Icon(
          Icons.person,
          color: Colors.grey,
          size: 32,
        ),
      ),
    );
  }
}