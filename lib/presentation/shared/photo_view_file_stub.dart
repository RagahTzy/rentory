import 'package:flutter/material.dart';

Widget localFileImage(String path, {double? height, required ImageErrorWidgetBuilder errorBuilder}) =>
    Image.network(path, height: height, width: double.infinity, fit: BoxFit.cover, errorBuilder: errorBuilder);
