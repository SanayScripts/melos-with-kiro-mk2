import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MapUserMarker extends StatelessWidget {
  final String profilePhotoUrl;
  final double size;
  final VoidCallback? onTap;

  const MapUserMarker({
    super.key,
    required this.profilePhotoUrl,
    this.size = 40.0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 4.0,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: profilePhotoUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey[300],
              child: const Icon(
                Icons.person,
                color: Colors.grey,
              ),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey[300],
              child: const Icon(
                Icons.person,
                color: Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }
}