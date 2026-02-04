import 'dart:io';

import 'package:flutter/widgets.dart';

ImageProvider<Object>? imageProviderFromPath(String? path) {
  if (path == null || path.trim().isEmpty) return null;
  return FileImage(File(path));
}
