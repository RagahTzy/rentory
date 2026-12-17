import 'dart:io';

import 'package:flutter/material.dart';

Widget localFileImage(String path, {double? height, required ImageErrorWidgetBuilder errorBuilder}) =>
    Image.file(File(path), height: height, width: double.infinity, fit: BoxFit.cover, errorBuilder: errorBuilder);
