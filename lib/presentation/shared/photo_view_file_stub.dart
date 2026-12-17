import 'package:flutter/material.dart';

/// Web tidak punya dart:io; path dari image_picker di web berupa URL blob
/// dan sudah ditangani Image.network di PhotoView.
Widget localFileImage(String path, {double? height, required ImageErrorWidgetBuilder errorBuilder}) =>
    Image.network(path, height: height, width: double.infinity, fit: BoxFit.cover, errorBuilder: errorBuilder);
