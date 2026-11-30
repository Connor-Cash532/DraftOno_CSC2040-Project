import 'package:flutter/material.dart';

import 'main.dart';
import 'team.dart';

// First screen of the app: choose 3-5 teams and name them before the draft.
class SetupPage extends StatefulWidget {
  const SetupPage({super.key, this.playMusic = false});

  final bool playMusic; // passed on to the draft page

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  static const int maxTeams = 5;

  int numTeams = 3;
  String? errorMessage;
  double maxSeconds = 120; // pick timer length; Slider values are doubles
  double salaryCap = 110; // default salary cap in millions
  final List<Color> selectedColors = List<Color>.generate( //stores each teams selected color
    maxTeams,
        (i) => teamColors[i],
  );

  // One text box controller per possible team. We keep all five so names
  // aren't lost if the user switches from 5 teams to 3 and back.
  final List<TextEditingController> nameControllers = List.generate(
    maxTeams,
    (i) => TextEditingController(text: 'Team ${i + 1}'),
  );

  @override
  void dispose() {
    for (final controller in nameControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  // Returns an error message, or null if every name is filled in and unique.
  String? validateNames() {
    final seen = <String>{};
    for (int i = 0; i < numTeams; i++) {
      final name = nameControllers[i].text.trim();
      if (name.isEmpty) {
        return 'Enter a name for team ${i + 1}.';
      }
      // Compare lowercase so "Bulls" and "bulls" count as the same name.
      if (!seen.add(name.toLowerCase())) {
        return 'Each team needs a different name. "$name" is used twice.';
      }
    }
    return null;
  }

  void startDraft() {
    final error = validateNames();

    if (error != null) {
      setState(() => errorMessage = error);
      return;
    }

    final teams = [
      for (int i = 0; i < numTeams; i++)
        Team(
          name: nameControllers[i].text.trim(),
          color: selectedColors[i],
        ),
    ];

    // Navigate to the draft page with the selected teams.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => DraftPage(
          teams: teams,
          maxSeconds: maxSeconds.round(),
          salaryCap: salaryCap.round(),
          playMusic: widget.playMusic,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Draft setup')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text('Number of teams', style: TextStyle(fontSize: 18)),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 3, label: Text('3')),
                  ButtonSegment(value: 4, label: Text('4')),
                  ButtonSegment(value: 5, label: Text('5')),
                ],
                selected: {numTeams},
                onSelectionChanged: (selection) {
                  setState(() {
                    numTeams = selection.first;

                    final usedColors = <Color>{};

                    for (int i = 0; i < numTeams; i++) {
                      if (usedColors.contains(selectedColors[i])) {
                        selectedColors[i] = teamColors.firstWhere(
                              (color) => !usedColors.contains(color),
                        );
                      }

                      usedColors.add(selectedColors[i]);
                    }

                    errorMessage = null;
                  });
                },
              ),
              const SizedBox(height: 24),
              const Text('Team names', style: TextStyle(fontSize: 18)),
              const SizedBox(height: 8),
              // Only show as many name boxes as there are teams.
              for (int i = 0; i < numTeams; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: nameControllers[i],
                          onChanged: (_) => setState(() => errorMessage = null),
                          decoration: InputDecoration(
                            border: const OutlineInputBorder(),
                            labelText: 'Team ${i + 1}',
                            prefixIcon: Icon(
                              Icons.circle,
                              color: selectedColors[i],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      DropdownButton<Color>(
                        value: selectedColors[i],
                        items: [
                          for (int j = 0; j < teamColors.length; j++)
                            if (teamColors[j] == selectedColors[i] ||
                                !selectedColors.take(numTeams).contains(teamColors[j]))
                              DropdownMenuItem<Color>(
                                value: teamColors[j],
                                child: Row(
                                  children: [
                                    Icon(Icons.circle, color: teamColors[j]),
                                    const SizedBox(width: 8),
                                    Text(teamColorNames[j]),
                                  ],
                                ),
                              ),
                        ],
                        onChanged: (color) {
                          if (color != null) {
                            setState(() {
                              selectedColors[i] = color;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              Text(
                'Pick timer: ${maxSeconds.round()} seconds',
                style: const TextStyle(fontSize: 18),
              ),
              // Timer length from 30 to 300 seconds in 15-second steps.
              Slider(
                key: const Key('timerSlider'),
                value: maxSeconds,
                min: 30,
                max: 300,
                divisions: 18,
                label: '${maxSeconds.round()} s',
                onChanged: (value) => setState(() => maxSeconds = value),
              ),
              const SizedBox(height: 24),

              const Text(
                'Salary Cap',
                style: TextStyle(fontSize: 18),
              ),

              const SizedBox(height: 8),

              Text(
                '\$${salaryCap.round()} Million',
                style: const TextStyle(fontSize: 18),
              ),

              Slider(
                key: const Key('salaryCapSlider'),
                value: salaryCap,
                min: 10,
                max: 200,
                divisions: 190,
                label: '\$${salaryCap.round()}M',
                onChanged: (value) => setState(() => salaryCap = value),
              ),
              const SizedBox(height: 12),
              if (errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    errorMessage!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),

              ElevatedButton(
                onPressed: startDraft,
                child: const Text('Start draft'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
