import 'package:flutter/material.dart';

import 'setup_page.dart';
import 'team.dart';
import 'dart:async';

class TimerWidget extends StatelessWidget{


  final int timeLeft;
  final void Function() _startTimer;
  final void Function() _resetTimer;
  final Timer? tim;

  const TimerWidget({
    required this.timeLeft,
    required this._resetTimer,
    required this._startTimer,
    required this.tim
  }); 


  @override
  Widget build(BuildContext context) {    
    return Container(
      //height: MediaQuery.of(context).size.height * 0.15,
      decoration: BoxDecoration(
        color: Colors.blue, 
        borderRadius: BorderRadius.circular(20.0), 
      ),
      child:
      Column(
        children: [
            Text(
              style: TextStyle( fontSize: MediaQuery.of(context).size.height * 0.05),
              timeLeft.toString(),
            ),
          SizedBox(
            child: Row(
              children: [
                Padding(padding: EdgeInsets.all(5.0),),
                TextButton(
                  onPressed: () {
                    _startTimer();
                  },
                  style: ButtonStyle( // Make pick that when pressed submits the ID entered in the text box to be the team pick
                    foregroundColor: WidgetStateProperty.all<Color>(Colors.blue),
                    backgroundColor: WidgetStateProperty.all<Color>(Colors.red)
                  ),
                  child: Text("Start"),
                ),
                Padding(padding: EdgeInsets.all(5.0),),
                TextButton(
                  onPressed: () {
                    _resetTimer();
                  },
                  style: ButtonStyle( // Make pick that when pressed submits the ID entered in the text box to be the team pick
                    foregroundColor: WidgetStateProperty.all<Color>(Colors.blue),
                    backgroundColor: WidgetStateProperty.all<Color>(Colors.red)
                  ),
                  child: Text("Reset"),
                ),
                Padding(padding: EdgeInsets.all(5.0),),
                TextButton(
                  onPressed: () {
                    tim?.cancel();
                  },
                  style: ButtonStyle( // Make pick that when pressed submits the ID entered in the text box to be the team pick
                    foregroundColor: WidgetStateProperty.all<Color>(Colors.blue),
                    backgroundColor: WidgetStateProperty.all<Color>(Colors.red),
                  ),
                  child: Text("Pause"),
                ),
                Padding(padding: EdgeInsets.all(5.0),),
              ],
            ),
          ),
          Padding(padding: EdgeInsets.all(5.0),),
        ],
      ),
    );
    
  }
}