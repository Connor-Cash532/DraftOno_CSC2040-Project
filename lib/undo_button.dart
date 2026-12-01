import 'package:flutter/material.dart';
import 'dart:collection';
class UndoButton extends StatelessWidget{

  final void Function() _undoPickFunctionality;


  const UndoButton({super.key, 
  required this._undoPickFunctionality});


  @override
  Widget build(BuildContext context) {
    return TextButton(
            key: const Key('UndoPickButton'),
            onPressed: () {
              _undoPickFunctionality();
            },
            child: const Text('Undo'),
          );
  }
}