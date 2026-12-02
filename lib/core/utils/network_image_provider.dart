import 'package:flutter/material.dart';

ImageProvider? networkImageProvider(String? url) {
  final value = url?.trim();
  if (value == null || value.isEmpty) return null;

  final uri = Uri.tryParse(value);
  if (uri == null ||
      !const {'http', 'https'}.contains(uri.scheme.toLowerCase()) ||
      uri.host.isEmpty) {
    return null;
  }

  return NetworkImage(uri.toString());
}
