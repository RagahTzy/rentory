// lib/presentation/shared/button_label.dart
import 'package:flutter/material.dart';

/// Label tombol satu baris yang mengecil bila sempit (HP 360 dp / huruf besar),
/// bukan dipotong per huruf ("Pengembali│an").
class ButtonLabel extends StatelessWidget {
  final String text;
  const ButtonLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1, softWrap: false));
}
