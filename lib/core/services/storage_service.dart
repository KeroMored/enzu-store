import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../errors/exceptions.dart';
import 'firebase_service.dart';

class StorageService {
  final FirebaseService _firebaseService;
  final Uuid _uuid = const Uuid();

  StorageService(this._firebaseService);

  Reference get _storage => _firebaseService.storage.ref();

  /// Get content type from file extension
  String _getContentType(String fileName) {
    final extension = fileName.toLowerCase().split('.').last;
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg'; // Default fallback
    }
  }

  /// Upload image to Firebase Storage
  /// Returns download URL
  Future<String> uploadImage({
    required Uint8List imageData,
    required String path,
    String? fileName,
  }) async {
    try {
      final String finalFileName = fileName ?? '${_uuid.v4()}.jpg';
      final Reference ref = _storage.child('$path/$finalFileName');

      // Detect content type from filename
      final contentType = _getContentType(finalFileName);

      // Upload with progress feedback
      final UploadTask uploadTask = ref.putData(
        imageData,
        SettableMetadata(
          contentType: contentType,
          cacheControl: 'public, max-age=31536000', // Cache for 1 year
        ),
      );

      // Log upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
        _firebaseService.logger.i('Upload progress: ${progress.toStringAsFixed(2)}%');
      });

      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      _firebaseService.logger.i('✅ Image uploaded successfully: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      _firebaseService.logger.e('❌ Failed to upload image', error: e);
      throw ServerException('Failed to upload image: $e');
    }
  }

  /// Upload multiple images with better error handling
  Future<List<String>> uploadImages({
    required List<Uint8List> imagesData,
    required String path,
  }) async {
    final List<String> urls = [];
    final List<String> errors = [];

    for (int i = 0; i < imagesData.length; i++) {
      try {
        _firebaseService.logger.i('Uploading image ${i + 1} of ${imagesData.length}...');
        final url = await uploadImage(imageData: imagesData[i], path: path);
        urls.add(url);
      } catch (e) {
        final errorMsg = 'Failed to upload image ${i + 1}: $e';
        errors.add(errorMsg);
        _firebaseService.logger.e(errorMsg);
      }
    }

    if (urls.isEmpty && imagesData.isNotEmpty) {
      throw ServerException('Failed to upload any images. Errors: ${errors.join(", ")}');
    }

    return urls;
  }

  /// Delete image from Firebase Storage
  Future<void> deleteImage(String imageUrl) async {
    try {
      final Reference ref = _firebaseService.storage.refFromURL(imageUrl);
      await ref.delete();
      _firebaseService.logger.i('✅ Image deleted successfully');
    } catch (e) {
      _firebaseService.logger.e('❌ Failed to delete image', error: e);
      throw ServerException('Failed to delete image: $e');
    }
  }

  /// Delete multiple images
  Future<void> deleteImages(List<String> imageUrls) async {
    for (final url in imageUrls) {
      try {
        await deleteImage(url);
      } catch (e) {
        _firebaseService.logger.e(
          'Failed to delete one of the images',
          error: e,
        );
        // Continue with other images
      }
    }
  }
}
