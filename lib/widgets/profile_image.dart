import 'dart:io';
import 'package:flutter/material.dart';

/// A widget that handles both network and local file images
/// Usage: ProfileImage(imageUrl: user.avatarUrl, radius: 28)
class ProfileImage extends StatelessWidget {
  final String imageUrl;
  final double radius;
  final BoxFit fit;

  const ProfileImage({
    super.key,
    required this.imageUrl,
    this.radius = 28,
    this.fit = BoxFit.cover,
  });

  ImageProvider _getImageProvider() {
    if (imageUrl.isEmpty) {
      // Return a placeholder
      return const AssetImage('assets/icons/meta_ai.png');
    } else if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      // Network image
      return NetworkImage(imageUrl);
    } else {
      // Local file
      return FileImage(File(imageUrl));
    }
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.grey[300],
      backgroundImage: imageUrl.isNotEmpty ? _getImageProvider() : null,
      child: imageUrl.isEmpty 
          ? Icon(Icons.person, size: radius, color: Colors.grey[600])
          : null,
    );
  }
}

/// Helper function to get the correct ImageProvider for any image URL/path
ImageProvider getImageProvider(String imageUrl) {
  if (imageUrl.isEmpty) {
    throw Exception('Image URL cannot be empty');
  } else if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
    return NetworkImage(imageUrl);
  } else {
    return FileImage(File(imageUrl));
  }
}

/// Widget for displaying images in containers (not CircleAvatar)
class CustomImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  const CustomImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return Container(
        width: width,
        height: height,
        color: Colors.grey[300],
        child: Icon(Icons.person, color: Colors.grey[600]),
      );
    }

    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: width,
            height: height,
            color: Colors.grey[300],
            child: Icon(Icons.error, color: Colors.grey[600]),
          );
        },
      );
    } else {
      return Image.file(
        File(imageUrl),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: width,
            height: height,
            color: Colors.grey[300],
            child: Icon(Icons.error, color: Colors.grey[600]),
          );
        },
      );
    }
  }
}
