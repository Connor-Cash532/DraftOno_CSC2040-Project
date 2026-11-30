import 'package:flutter/material.dart';

import 'setup_page.dart';
import 'team.dart';

class TeamHeaders extends StatelessWidget{
  final List<Team> teams;
  final List<double> budgets;

  const TeamHeaders({super.key, required this.teams, required this.budgets});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < teams.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(2.0),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                decoration: BoxDecoration(
                  color: teams[i].color,
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Column(
                  children: [
                    // team name
                    Text(
                      teams[i].name,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    // remaining salary cap
                    Text(
                      '\$${budgets[i].toStringAsFixed(2)}M remaining',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}