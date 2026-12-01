import 'package:flutter/material.dart';
import 'dart:async';
import 'team.dart';
class TradeWidget extends StatelessWidget{

  final int timeLeft;
  final void Function() _startTimer;
  final void Function() _resetTimer;
  final Timer? tim;
  final List<Team> teams;
  final int totalPicks;
  final List<int> pickOwners;
  final List<double> teamBudgets;
  final int ind;
  final BuildContext context;
  final bool Function(int, int) tradePicks;

  const TradeWidget({super.key,
  required this.timeLeft, 
  required this._startTimer,
  required this._resetTimer,
  required this.tim,
  required this.teams,
  required this.totalPicks,
  required this.pickOwners,
  required this.teamBudgets,
  required this.ind,
  required this.context,
  required this.tradePicks,});




  Future<void> showTradeDialog() async {
    if (ind >= totalPicks) return;

    final currentTeam = pickOwners[ind];
    final moneyController = TextEditingController();

    // Find future picks owned by other teams
    final availablePicks = [
      for (int i = ind + 1; i < totalPicks; i++)
        if (pickOwners[i] != currentTeam) i,
    ];

    if (availablePicks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No available picks to trade.'),
        ),
      );
      moneyController.dispose();
      return;
    }

    int selectedPick = availablePicks.first;
    String? tradeError;

    // Remember whether the timer was running
    final wasRunning = tim?.isActive ?? false;
    tim?.cancel();

    final traded = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final otherTeam = pickOwners[selectedPick];

            return AlertDialog(
              title: const Text('Trade Pick'),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Pick #${ind + 1}: '
                            '${teams[currentTeam].name}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),
                      const Text('Trade for:'),

                      DropdownButton<int>(
                        isExpanded: true,
                        value: selectedPick,
                        items: [
                          for (final pick in availablePicks)
                            DropdownMenuItem<int>(
                              value: pick,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.circle,
                                    color: teams[pickOwners[pick]].color,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Pick #${pick + 1} - '
                                          '${teams[pickOwners[pick]].name}',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              selectedPick = value;
                              tradeError = null;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 12),

                      Text(
                        '${teams[otherTeam].name} has '
                            '\$${teamBudgets[otherTeam].toStringAsFixed(2)}M available.',
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: moneyController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Money (in millions)',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) {
                          setDialogState(() => tradeError = null);
                        },
                      ),

                      const SizedBox(height: 16),
                      const Divider(),

                      const Text(
                        'Trade Summary',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        '${teams[currentTeam].name} receives '
                            'Pick #${selectedPick + 1} and '
                            '\$${moneyController.text.isEmpty ? "0" : moneyController.text}M.',
                      ),

                      const SizedBox(height: 8),

                      Text(
                        '${teams[otherTeam].name} receives '
                            'Pick #${ind + 1}.',
                      ),

                      if (tradeError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            tradeError!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: () {
                    final money = int.tryParse(
                      moneyController.text.trim(),
                    );

                    if (money == null || money <= 0) {
                      setDialogState(() {
                        tradeError = 'Enter a positive whole number.';
                      });
                      return;
                    }

                    if (money > teamBudgets[otherTeam]) {
                      setDialogState(() {
                        tradeError = 'This team does not have enough money.';
                      });
                      return;
                    }

                    final success = tradePicks(selectedPick, money);

                    if (success) {
                      Navigator.pop(dialogContext, true);
                    } else {
                      setDialogState(() {
                        tradeError = 'This trade is not valid.';
                      });
                    }
                  },
                  child: const Text('Confirm Trade'),
                ),
              ],
            );
          },
        );
      },
    );

    // Resume the timer after cancellation only if it was running before
    if (context.mounted && traded != true && wasRunning) {
      _startTimer();
    }

    moneyController.dispose();
  }


  
  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: showTradeDialog,
      child: const Text('Trade'),
    );
  }
}