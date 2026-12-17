import 'package:flutter/material.dart';

class ButtonLabel extends StatelessWidget {
  final String text;
  const ButtonLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1, softWrap: false));
}
