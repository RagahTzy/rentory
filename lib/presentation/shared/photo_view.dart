import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:rentory/core/theme/app_icons.dart';

import 'photo_view_file_stub.dart' if (dart.library.io) 'photo_view_file_io.dart';

class PhotoView extends StatelessWidget {
  final String path;
  final double? height;
  const PhotoView(this.path, {super.key, this.height});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget broken(BuildContext _, Object _, StackTrace? _) => Container(
          height: height,
          color: theme.colorScheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.image, size: 32, color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
              const SizedBox(height: 8),
              Text('Foto tidak tersedia', style: theme.textTheme.bodySmall),
            ],
          ),
        );
    final isUrl = kIsWeb || path.startsWith('http') || path.startsWith('blob:');
    return isUrl
        ? Image.network(path, height: height, width: double.infinity, fit: BoxFit.cover, errorBuilder: broken)
        : localFileImage(path, height: height, errorBuilder: broken);
  }
}
