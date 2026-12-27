import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/profession.dart';
import '../models/financial_statement.dart';
import '../models/player.dart';
import '../models/asset.dart';
import '../models/deal.dart';
import '../data/deals_data.dart';
import '../services/save_service.dart';

class GameProvider with ChangeNotifier {
  Player? currentPlayer;
  bool isInRatRace = true;
  int turn = 1;
  String lastEvent = '';
  Deal? currentDeal;
  final Random _random = Random();
  final _uuid = const Uuid();

  // 局域网预留
  bool isHost = false;
  String? roomCode;
  List<Player> remotePlayers = [];

  Future<void> startGame(Profession profession, {String playerName = '玩家', String? dream}) async {
    final fs = FinancialStatement(
      salary: profession.salary,
      taxes: profession.taxes,
      mortgagePayment: profession.mortgagePayment,
      carPayment: profession.carPayment,
      creditCardPayment: profession.creditCardPayment,
      retailDebtPayment: profession.retailDebtPayment,
      otherExpenses: profession.otherExpenses,
      childrenCostPerChild: profession.childrenCost,
      cash: profession.startingCash,
    );

    currentPlayer = Player(
      id: _uuid.v4(),
      name: playerName,
      profession: profession,
      statement: fs,
      selectedDream: dream ?? dreams[_random.nextInt(dreams.length)],
    );
    isInRatRace = true;
    turn = 1;
    lastEvent = '游戏开始！你成为了「${profession.name}」。梦想：${currentPlayer!.selectedDream}';
    currentDeal = null;
    await _autoSave();
    notifyListeners();
  }

  Future<void> loadSavedGame() async {
    final data = await SaveService.loadGame();
    if (data == null) return;
    currentPlayer = Player.fromJson(data['player']);
    isInRatRace = data['isInRatRace'] ?? true;
    turn = data['turn'] ?? 1;
    lastEvent = data['lastEvent'] ?? '';
    notifyListeners();
  }

  Future<void> _autoSave() async {
    if (currentPlayer == null) return;
    await SaveService.saveGame(
      player: currentPlayer!,
      isInRatRace: isInRatRace,
      turn: turn,
      lastEvent: lastEvent,
    );
  }

  Future<void> reset() async {
    currentPlayer = null;
    isInRatRace = true;
    turn = 1;
    lastEvent = '';
    currentDeal = null;
    await SaveService.clearSave();
    notifyListeners();
  }

  /// 掷骰子并移动（老鼠赛跑 1 个骰子，快车道 2 个）
  Future<void> rollAndMove() async {
    if (currentPlayer == null) return;

    int steps;
    if (isInRatRace) {
      steps = _random.nextInt(6) + 1;
      currentPlayer!.position = (currentPlayer!.position + steps) % ratRaceBoard.length;
      lastEvent = '掷出 $steps 点，移动到「${ratRaceBoard[currentPlayer!.position].label}」';
      await _resolveSpace(ratRaceBoard[currentPlayer!.position]);
    } else {
      // 快车道
      final d1 = _random.nextInt(6) + 1;
      final d2 = _random.nextInt(6) + 1;
      steps = d1 + d2;
      currentPlayer!.fastTrackPosition = (currentPlayer!.fastTrackPosition + steps) % 24;
      lastEvent = '快车道掷出 $d1+$d2=$steps 点';
      // 简化：随机获得大买卖或梦想进度
      if (_random.nextBool()) {
        final deal = bigDeals[_random.nextInt(bigDeals.length)];
        currentDeal = deal;
        lastEvent += '\n出现大买卖机会：${deal.title}';
      }
    }

    // 经过或停留发工资格时发工资
    if (isInRatRace && (ratRaceBoard[currentPlayer!.position].type == BoardSpaceType.paycheck || steps >= 4)) {
      currentPlayer!.statement.receivePaycheck();
      lastEvent += '\n收到工资，月现金流 ${currentPlayer!.statement.monthlyCashFlow}';
    }

    turn++;
    checkEscape();
    await _autoSave();
    notifyListeners();
  }

  Future<void> _resolveSpace(BoardSpace space) async {
    switch (space.type) {
      case BoardSpaceType.opportunity:
        final isBig = _random.nextDouble() > 0.7;
        currentDeal = isBig
            ? bigDeals[_random.nextInt(bigDeals.length)]
            : smallDeals[_random.nextInt(smallDeals.length)];
        lastEvent += '\n机会卡：${currentDeal!.title}';
        break;
      case BoardSpaceType.market:
        currentDeal = marketDeals[_random.nextInt(marketDeals.length)];
        lastEvent += '\n市场：${currentDeal!.title}';
        break;
      case BoardSpaceType.doodad:
        final d = doodads[_random.nextInt(doodads.length)];
        currentPlayer!.statement.payDoodad(d.cost);
        lastEvent += '\n额外支出：${d.title}，花费 ${d.cost}';
        currentDeal = null;
        break;
      case BoardSpaceType.baby:
        currentPlayer!.statement.addChild();
        lastEvent += '\n喜事：家里添丁！孩子 +1';
        currentDeal = null;
        break;
      case BoardSpaceType.charity:
        lastEvent += '\n慈善：本回合可选择捐赠（简化跳过具体效果）';
        currentDeal = null;
        break;
      case BoardSpaceType.downsized:
        lastEvent += '\n裁员：本回合跳过发工资，并支付额外费用';
        currentPlayer!.statement.payDoodad(currentPlayer!.statement.totalExpenses);
        currentDeal = null;
        break;
      default:
        currentDeal = null;
    }
  }

  bool tryBuyCurrentDeal() {
    if (currentPlayer == null || currentDeal == null) return false;
    if (currentDeal!.type == DealType.doodad || currentDeal!.type == DealType.market) {
      // 市场或支出类不购买
      return false;
    }
    final deal = currentDeal!;
    final asset = Asset(
      id: deal.id + '_${DateTime.now().millisecondsSinceEpoch}',
      name: deal.title,
      type: deal.type == DealType.smallDeal ? '小生意' : '大买卖',
      cost: deal.cost,
      downPayment: deal.downPayment,
      mortgage: deal.mortgage,
      cashFlow: deal.cashFlow,
    );
    final success = currentPlayer!.statement.buyAsset(asset);
    if (success) {
      lastEvent = '成功买入「${deal.title}」，被动收入 +${deal.cashFlow}';
      currentDeal = null;
      checkEscape();
      _autoSave();
      notifyListeners();
    }
    return success;
  }

  void skipDeal() {
    currentDeal = null;
    lastEvent += '\n（已跳过本次机会）';
    notifyListeners();
  }

  void checkEscape() {
    if (currentPlayer == null) return;
    if (isInRatRace && currentPlayer!.statement.canEscapeRatRace) {
      isInRatRace = false;
      currentPlayer!.hasEscaped = true;
      // 进入快车道时记录目标：再增加约 5 万被动收入或购买梦想
      currentPlayer!.fastTrackCashFlowGoal = currentPlayer!.statement.passiveIncome + 50000;
      lastEvent += '\n\n🎉 恭喜！被动收入已超过总支出，成功逃出老鼠赛跑，进入快车道！\n目标：实现梦想「${currentPlayer!.selectedDream}」或让被动收入达到更高水平。';
      _autoSave();
      notifyListeners();
    }
  }

  // 局域网预留方法
  void createRoom() {
    isHost = true;
    roomCode = (_random.nextInt(9000) + 1000).toString();
    lastEvent = '房间已创建，房间号：$roomCode（局域网功能预留，当前为单机演示）';
    notifyListeners();
  }

  void joinRoom(String code) {
    roomCode = code;
    isHost = false;
    lastEvent = '尝试加入房间 $code（局域网功能预留）';
    notifyListeners();
  }
}
