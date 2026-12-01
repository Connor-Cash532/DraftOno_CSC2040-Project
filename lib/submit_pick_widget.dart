import 'package:flutter/material.dart';

class SubmitPickWidget extends StatelessWidget{

  final void Function() makePick;

  const SubmitPickWidget({super.key, 
  required this.makePick});

  @override
  Widget build(BuildContext context) {
    return TextButton(
          key: const Key('SubmitPickButton'),
          style: ButtonStyle(
            foregroundColor: WidgetStateProperty.all<Color>(Colors.blue),
            backgroundColor: WidgetStateProperty.all<Color>(Colors.red),
          ),
          onPressed: makePick,
          child: const Text('Make Pick'),
        );
  }
}