import 'package:flutter/material.dart';

class IdFieldWidget extends StatelessWidget{

  final void Function() makePick;
  final TextEditingController idController;

  const IdFieldWidget({super.key, 
  required this.makePick,
  required this.idController});

  @override
  Widget build(BuildContext context) {
    String tempId = '';
    return TextField( // widget for a text input box that saves the id and checks if it is valid.
            onChanged: (value) { // saves the content of the box
              tempId = value;
              //print(tempId);
            },
    //onSubmitted: (value) => print(value),
      onSubmitted: (value) => makePick(),
            key: Key('idTextField'),
            controller: idController,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'ID',
              suffixIcon: IconButton(
                icon: Icon(Icons.close),
                onPressed: () => idController.clear(),
              )
            ),
          );
  }
}