import 'package:flutter/material.dart';

import 'setup_page.dart';
import 'team.dart';
class DraftGrid extends StatelessWidget{
  final int rounds;
  final List<double> budgets;
  final List<Team> teams;
  final int totalPicks;
  final List<int> pickOwners;
  final int currentInd;
  final List<dynamic> playerNames;
  final Map<int, String> playerIds;
  final Map<int, String> playerRatings;

  const DraftGrid({super.key,
    required this.teams,
    required this.rounds,
    required this.budgets,
    required this.totalPicks,
    required this.pickOwners,
    required this.currentInd,
    required this.playerNames,
    required this.playerIds,
    required this.playerRatings
   });

  @override
  Widget build(BuildContext context) {
    final numTeams = teams.length;
    return GridView.builder( //Grid Widget
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: numTeams,
      crossAxisSpacing: 0,
      mainAxisSpacing: 0,
      mainAxisExtent: MediaQuery.of(context).size.height * 0.65 / rounds,
    ),
    // lowered from 0.085 to leave room for the team name row

    itemCount: totalPicks, //# of teams times 10
    shrinkWrap: true, //causes the grid to be not scrollable if it does not fit in the screen size
    itemBuilder: (context, index) {
      // teams in fixed columns
      final column = index % numTeams;
      final round = index ~/ numTeams;

      // snake draft order
      final pickIndex = round * numTeams +
          (round.isEven ? column : numTeams - 1 - column);

      final team = teams[pickOwners[pickIndex]]; // team that currently owns the pick
      final isPicked = pickIndex < currentInd;
      final isCurrentPick = pickIndex == currentInd;
          return Padding( //Padding widget that adds padding between the grid boxes
            padding: const EdgeInsets.all(2.0),
            child: Container( // grid item
              decoration: BoxDecoration(
                color: isPicked
                    ? Color.lerp(team.color, Colors.white, 0.15)!
                    : Color.lerp(team.color, Colors.white, 0.78)!,
                // thick border marks the pick currently on the clock
                border: isCurrentPick
                    ? Border.all(color: const Color(0xFF344054), width: 2.5)
                    : null,
                borderRadius: BorderRadius.circular(10.0), // rounds the edges for the grid item
              ),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 38,
                      child: Text(
                        '#${pickIndex + 1}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isPicked ? Colors.white : Colors.black54,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                    Text(
                      isPicked ? playerNames[pickIndex] : '',
                      key: Key("Grid $pickIndex"),
                      style: TextStyle(
                        color: isPicked ? Colors.white : Colors.black87,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Display the player's ID under their name.
                    if (isPicked)
                      Text(
                        playerIds[pickIndex] ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                if (isPicked)
                Container(
                width: 30,
                height: 30,
                margin: const EdgeInsets.only(right: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration
                  (color: Colors.black26,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                 playerRatings[pickIndex] ?? 'N/A',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
          },
        );
  }
}