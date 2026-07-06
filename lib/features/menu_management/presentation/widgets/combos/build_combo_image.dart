import 'dart:convert';
import 'package:flutter/material.dart';

Widget buildSmartImage({
  required String? imageValue,
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  Widget? placeholder,
  Map<String, String>? headers,
}) {
  placeholder ??= Center(child: Icon(Icons.image_not_supported, color: Colors.grey));

  if (imageValue == null || imageValue.isEmpty) return placeholder;

  // URL image
  if (imageValue.startsWith('http://') || imageValue.startsWith('https://')) {
    return Image.network(
      imageValue,
      width: width,
      height: height,
      fit: fit,
      headers: headers,
      errorBuilder: (_, _, _) => placeholder!,
      loadingBuilder: (context, child, progress) =>
      progress == null ? child : Center(child: CircularProgressIndicator()),
    );
  }

  // Base64 image
  try {
    final cleanBase64 = imageValue.startsWith('data:image')
        ? imageValue.split(',').last
        : imageValue;

    return Image.memory(
      base64Decode(cleanBase64),
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => placeholder!,
    );
  } catch (_) {
    return placeholder;
  }
}