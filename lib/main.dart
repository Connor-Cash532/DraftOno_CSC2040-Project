import 'dart:collection';
import 'dart:async';
import 'package:draft_ono_app/bottom_ui_widgets.dart';
import 'package:draft_ono_app/draft_grid.dart';
import 'package:draft_ono_app/team_headers.dart';
import 'package:draft_ono_app/timer_widg.dart';
import 'package:draft_ono_app/trade_widg.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';
import 'package:excel_plus/excel_plus.dart' hide Border;
import 'music.dart';
import 'setup_page.dart';
import 'team.dart';
import 'trade_record.dart';
 
Future <List<HashMap<String, dynamic>>> readExcel() async { // Function reads the file Master.xlsx in the assets folder
  WidgetsFlutterBinding.ensureInitialized();

  final data = await rootBundle.load('assets/Master.xlsx');
  List<HashMap<String, dynamic>> idAndSalaryList = [];
  final excel = Excel.decodeBytes(data.buffer.asUint8List());
  HashMap<String, String> ids = HashMap();
  HashMap<String, int> salary = HashMap();

  for (final row in excel.streamRowsAsMaps('Master')) {
    ids[row['ID'].toString()] = row['Player'];
    if(row['Salary'] is int){
      salary[row['ID'].toString()] = row['Salary'];
    } else{
        salary[row['ID'].toString()] = 999999999999;
    }

    final id = row['ID'].toString();

    double stat(String column) =>
        double.tryParse(row[column].toString()) ?? 0;

    final games = stat('G');
    final points = games > 0 ? stat('PTS') / games : 0;
    final rebounds = games > 0 ? stat('TRB') / games : 0;
    final assists = games > 0 ? stat('AST') / games : 0;

    final score = points + rebounds * 1.2 + assists * 1.5;

    if (score >= 40) {
      playerGrades[id] = 'S';
    } else if (score >= 30) {
      playerGrades[id] = 'A';
    } else if (score >= 23) {
      playerGrades[id] = 'B';
    } else if (score >= 16) {
      playerGrades[id] = 'C';
    } else if (score >= 9) {
      playerGrades[id] = 'D';
    } else {
      playerGrades[id] = 'F';
    }
  }
  idAndSalaryList.add(ids);
  idAndSalaryList.add(salary);
  return idAndSalaryList; //Function returns a hashmap with the ID as the key and player name as the value
}

late final HashMap<String, String> ids;
late final HashMap<String, int> salary;
final Map<String, String> playerGrades = {};

Future<void> main() async{
  List<HashMap<String, dynamic>> idAndSalaryList = await readExcel();
  ids = (idAndSalaryList)[0] as HashMap<String, String>;
  salary = (idAndSalaryList)[1] as HashMap<String, int>;

  runApp(const MainDraftPage());

}

class MainDraftPage extends StatelessWidget {
  const MainDraftPage({super.key});

  @override
  Widget build(BuildContext context) {
    // The app now opens on the setup page; it navigates to DraftPage
    // once the teams are chosen.
    return const MaterialApp(home: SetupPage(playMusic: true));
  }
}

class DraftPage extends StatefulWidget {
  const DraftPage({
    super.key,
    required this.teams,
    this.maxSeconds = 120,
    this.salaryCap = 110,
    this.playMusic = false,
  });

  final List<Team> teams; // teams chosen on the setup page (3 to 5)
  final int maxSeconds;   // pick timer length chosen on the setup page
  final int salaryCap;    // salary cap chosen on the setup page (in millions)
  final bool playMusic;   // true in the real app; tests leave it off (no audio device)

  @override
  State<DraftPage> createState() => _DraftPageState();
}

class _DraftPageState extends State<DraftPage> {
  static const int rounds = 10;

  late int numTeams;   // number of columns in the grid
  late int totalPicks; // numTeams * rounds
  DraftMusic? music;   // background music; null when music is turned off
  late List<int> pickOwners; // current owner of each pick
  late List<double> teamBudgets;  // each teams remaining money (millions)
  final List<TradeRecord> tradeHistory = []; // stores completed trades
  final List<String> actionHistory = []; // order of trades and selections

  // trades  current pick for a later pick + money
  bool tradePicks(int laterPickIndex, int money) {
    // Prevent trades after the draft is finished.
    if (ind >= totalPicks) return false;

    // only allow trades for picks that haven't happened yet
    if (laterPickIndex <= ind || laterPickIndex >= totalPicks) {
      return false;
    }

    // find current owners of both picks
    final currentTeam = pickOwners[ind];
    final otherTeam = pickOwners[laterPickIndex];

    // teams cant trade with themselves
    if (currentTeam == otherTeam) return false;

    // teams can only trade money they have
    if (money <= 0 || money > teamBudgets[otherTeam]) {
      return false;
    }

    setState(() {
      // exchnage ownership of the two picks
      pickOwners[ind] = otherTeam;
      pickOwners[laterPickIndex] = currentTeam;

      // transfer money between teams.
      teamBudgets[otherTeam] -= money;
      teamBudgets[currentTeam] += money;
    });

    // saves the completed trade
    tradeHistory.add(
      TradeRecord(
        currentPickIndex: ind,
        laterPickIndex: laterPickIndex,
        currentTeam: currentTeam,
        otherTeam: otherTeam,
        money: money,
      ),
    );
    actionHistory.add('trade');  // records action was a trade

    _resetTimer(); // reset the timer trade
    _startTimer();

    return true;
  }

  // reverse trade
  void undoTrade() {

    // stops if there are no trades to undo
    if (tradeHistory.isEmpty) return;

    // most recent trade
    final trade = tradeHistory.removeLast();

    setState(() {

      // gives both picks back to their previous owners
      pickOwners[trade.currentPickIndex] = trade.currentTeam;
      pickOwners[trade.laterPickIndex] = trade.otherTeam;

      // return to its previous owners
      teamBudgets[trade.currentTeam] -= trade.money;
      teamBudgets[trade.otherTeam] += trade.money;
    });

    _resetTimer();
    _startTimer();
  }

  // Snake draft order
  int teamIndexForPick(int pickIndex) {
    final round = pickIndex ~/ numTeams;
    final position = pickIndex % numTeams;

    if (round.isEven) {
      return position;
    } else {
      return numTeams - 1 - position;
    }
  }
  String checkIDPlayer(String id){
    if(ids.containsKey(id)){
      return ids[id] ?? 'Temp';
    }
    return "Temp";
  }

  int checkIDSalary(String id){
    if(salary.containsKey(id)){
      return salary[id] ?? 0;
    }
    return -1;
  }

  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();

    // start the background music when the draft begins (Story 14)
    if (widget.playMusic) {
      music = DraftMusic();
      music!.start().then((_) {
        if (mounted) setState(() {}); // update the button label
      });
    }

    numTeams = widget.teams.length;
    totalPicks = numTeams * rounds;

    // initialize snake draft pick ownership
    pickOwners = List.generate(
      totalPicks,
          (index) => teamIndexForPick(index),
    );

    // initialize each teams remaining budget
    teamBudgets = List.filled(
      numTeams,
      widget.salaryCap.toDouble(),
    );

    // convert salary cap from millions to dollars
  }

  @override
  void dispose() {
    _controller.dispose();
    tim?.cancel();     // stop the pick timer when the draft page closes
    music?.dispose();  // stop the music when the draft page closes
    super.dispose();
  }

  final idCotroller = TextEditingController();
  String tempId = "";
  List playerNames = <String>["", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ""];
  int ind = 0;
  Map<int, String> playerRatings = {}; // stores automatic letter grades
  List<String> draftedIds = []; // tracks IDs so undo removes the correct player
  Map<int, String> playerIds = {}; // player ID
  HashMap<String, String> chosenPlayers = HashMap<String, String>();

  String player = "";
  int playerSalary = 0;
  int teamNum = 0;
  // Handles player selection for both Enter and Make Pick.
  void makePick() {
    tempId = idCotroller.text.trim();
    player = checkIDPlayer(tempId);
    playerSalary = checkIDSalary(tempId);

    if (ind < totalPicks &&
        player != 'Temp' &&
        !chosenPlayers.containsKey(tempId)) {

      teamNum = pickOwners[ind];

      if (playerSalary < 0 ||
          playerSalary / 1000000.0 > teamBudgets[teamNum]) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Not enough salary cap space for this player.'),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        setState(() {
          chosenPlayers[tempId] = player;
          playerNames[ind] = player;
          playerIds[ind] = tempId;
          playerRatings[ind] = playerGrades[tempId] ?? 'F';
          draftedIds.add(tempId);
          teamBudgets[teamNum] -= playerSalary / 1000000.0;
          actionHistory.add('pick');
          ind++;
        });

        _resetTimer();
        _startTimer();

        // the last pick finishes the draft, so the music stops
        if (ind >= totalPicks) {
          music?.stop().then((_) {
            if (mounted) setState(() {});
          });
        }
      }
    } else if (player == 'Temp') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid Player ID. Please enter a valid ID.'),
          backgroundColor: Colors.red,
        ),
      );
    } else if (chosenPlayers.containsKey(tempId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This player has already been drafted!'),
          backgroundColor: Colors.red,
        ),
      );
    }

    idCotroller.clear();
    tempId = '';
  }


  void _startTimer(){
      tim?.cancel();
      tim = Timer.periodic(Duration(seconds: 1), (timer) {
        if(timeLeft > 0){
          setState(() {
            timeLeft--;
          });
        }
        else{
          timer.cancel();
        }
      });

  }

  void _resetTimer(){
    tim?.cancel();
    setState(() {
      timeLeft = MAX_SECONDS;
    });
  }

  late int timeLeft = MAX_SECONDS; // late so it can read MAX_SECONDS from the widget
  int get MAX_SECONDS => widget.maxSeconds; // set on the setup page (was a constant 120)
  Timer? tim;

  Widget buildTextField() => TextField( // widget for a text input box that saves the id and checks if it is valid.
            onChanged: (value) { // saves the content of the box
              tempId = value;
              //print(tempId);
            },
    //onSubmitted: (value) => print(value),
      onSubmitted: (value) => makePick(),
            key: Key('idTextField'),
            controller: idCotroller,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'ID',
              suffixIcon: IconButton(
                icon: Icon(Icons.close),
                onPressed: () => idCotroller.clear(),
              )
            ),
          );
    
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:
        Container(
          color: const Color(0xFFF5F6FA),
          child:
          Column( // Column is a widget that takes in children and places widgets vertically
            children: [
              Padding(padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TeamHeaders(teams: widget.teams, budgets: teamBudgets),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.65,
                      child: DraftGrid(teams: widget.teams, rounds: rounds, budgets: teamBudgets, totalPicks: totalPicks,
                        pickOwners: pickOwners, currentInd: ind, playerNames: playerNames, playerIds: playerIds,
                        playerRatings: playerRatings),
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Row(children: [ // Row is a widget that takes in children and places widgets horizontally
                  Padding(padding: EdgeInsets.all(5.0),),
                    Expanded( // expanded causes the child widgets to take up all available horizontal space
                      child: buildTextField()
                    ),
                  Padding(padding: EdgeInsets.all(5.0),),

                TextButton(
                  key: const Key('SubmitPickButton'),
                  style: ButtonStyle(
                    foregroundColor: WidgetStateProperty.all<Color>(Colors.blue),
                    backgroundColor: WidgetStateProperty.all<Color>(Colors.red),
                  ),
                  onPressed: makePick,
                  child: const Text('Make Pick'),
                ),

                const SizedBox(width: 5),

                TextButton(
                  key: const Key('UndoPickButton'),
                  onPressed: () {
                    if (actionHistory.isEmpty) return;

                    final lastAction = actionHistory.removeLast();

                    if (lastAction == 'trade') {
                      undoTrade();
                    } else if (lastAction == 'pick' && ind > 0) {
                      setState(() {
                        ind--;

                        final lastId = draftedIds.removeLast();
                        final team = pickOwners[ind];
                        final amount = checkIDSalary(lastId);

                        if (amount >= 0) {
                          teamBudgets[team] += amount / 1000000.0;
                        }

                        playerNames[ind] = '';
                        playerIds.remove(ind);
                        playerRatings.remove(ind);
                        chosenPlayers.remove(lastId);
                      });

                      _resetTimer();
                      _startTimer();
                    }
                  },
                  child: const Text('Undo'),
                ),

                const SizedBox(width: 5),

                TradeWidget(timeLeft: timeLeft
                , startTimer: _startTimer
                , resetTimer: _resetTimer
                , tim: tim
                , teams: widget.teams
                , totalPicks: totalPicks
                , pickOwners: pickOwners
                , teamBudgets: teamBudgets
                , ind: ind
                , context: context
                , tradePicks: tradePicks),

                // Play/pause button for the background music
                if (music != null) ...[
                  const SizedBox(width: 5),
                  TextButton(
                    key: const Key('MusicButton'),
                    onPressed: () async {
                      await music!.toggle();
                      if (mounted) setState(() {});
                    },
                    child: Text(music!.isPlaying ? 'Pause Music' : 'Play Music'),
                  ),
                ],

                const SizedBox(width: 5),
                TimerWidget(timeLeft: timeLeft, resetTimer: _resetTimer, startTimer: _startTimer, tim: tim)
                                  ],
                                ),
                ),
              ],
            ),
          ),
                      );
                    }
                  }
