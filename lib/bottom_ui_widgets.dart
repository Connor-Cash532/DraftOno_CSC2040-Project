// import 'package:flutter/material.dart';

// import 'setup_page.dart';
// import 'team.dart';
// class BottomUiWidgets extends StatelessWidget{
//   final int rounds;
//   final List<double> budgets;
//   final List<Team> teams;
//   final int totalPicks;
//   final List<int> pickOwners;
//   final int currentInd;
//   final List<dynamic> playerNames;
//   final Map<int, String> playerIds;
//   final Map<int, String> playerRatings;

//   @override
//   Widget build(BuildContext context) {
//     return Row(children: [ // Row is a widget that takes in children and places widgets horizontally
//                   Padding(padding: EdgeInsets.all(5.0),),
//                     Expanded( // expanded causes the child widgets to take up all available horizontal space
//                       child: buildTextField()
//                     ),
//                   Padding(padding: EdgeInsets.all(5.0),),

//                 TextButton(
//                   key: const Key('SubmitPickButton'),
//                   style: ButtonStyle(
//                     foregroundColor: WidgetStateProperty.all<Color>(Colors.blue),
//                     backgroundColor: WidgetStateProperty.all<Color>(Colors.red),
//                   ),
//                   onPressed: makePick,
//                   child: const Text('Make Pick'),
//                 ),

//                 const SizedBox(width: 5),

//                 TextButton(
//                   key: const Key('UndoPickButton'),
//                   onPressed: () {
//                     if (actionHistory.isEmpty) return;

//                     final lastAction = actionHistory.removeLast();

//                     if (lastAction == 'trade') {
//                       undoTrade();
//                     } else if (lastAction == 'pick' && ind > 0) {
//                       setState(() {
//                         ind--;

//                         final lastId = draftedIds.removeLast();
//                         final team = pickOwners[ind];
//                         final amount = checkIDSalary(lastId);

//                         if (amount >= 0) {
//                           teamBudgets[team] += amount / 1000000.0;
//                         }

//                         playerNames[ind] = '';
//                         playerIds.remove(ind);
//                         playerRatings.remove(ind);
//                         chosenPlayers.remove(lastId);
//                       });

//                       _resetTimer();
//                       _startTimer();
//                     }
//                   },
//                   child: const Text('Undo'),
//                 ),

//                 const SizedBox(width: 5),

//                 TradeWidget(timeLeft: timeLeft
//                 , startTimer: _startTimer
//                 , resetTimer: _resetTimer
//                 , tim: tim
//                 , teams: widget.teams
//                 , totalPicks: totalPicks
//                 , pickOwners: pickOwners
//                 , teamBudgets: teamBudgets
//                 , ind: ind
//                 , context: context
//                 , tradePicks: tradePicks),

//                 // Play/pause button for the background music
//                 if (music != null) ...[
//                   const SizedBox(width: 5),
//                   TextButton(
//                     key: const Key('MusicButton'),
//                     onPressed: () async {
//                       await music!.toggle();
//                       if (mounted) setState(() {});
//                     },
//                     child: Text(music!.isPlaying ? 'Pause Music' : 'Play Music'),
//                   ),
//                 ],

//                 const SizedBox(width: 5),
//                 TimerWidget(timeLeft: timeLeft, resetTimer: _resetTimer, startTimer: _startTimer, tim: tim)
//                                   ],
//                                 ),
//   }