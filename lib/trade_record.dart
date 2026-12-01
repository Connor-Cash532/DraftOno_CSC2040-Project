// trade record: used for reversing a trade
class TradeRecord {
  final int currentPickIndex; // current pick being traded right now
  final int laterPickIndex;   // later pick
  final int currentTeam;      // tram originally on the clock
  final int otherTeam;        // tram paying money for the current pick
  final int money;            // amount of money traded

  TradeRecord({
    required this.currentPickIndex,
    required this.laterPickIndex,
    required this.currentTeam,
    required this.otherTeam,
    required this.money,
  });
}