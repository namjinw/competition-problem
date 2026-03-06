import 'package:flutter/material.dart';

class PhoneStateDialog extends StatefulWidget {
  const PhoneStateDialog({super.key});

  @override
  State<PhoneStateDialog> createState() => _PhoneStateDialogState();
}

class _PhoneStateDialogState extends State<PhoneStateDialog> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width,
      height: MediaQuery.sizeOf(context).height * 0.8,
      decoration: BoxDecoration(color: Colors.white),
    );
  }
}
