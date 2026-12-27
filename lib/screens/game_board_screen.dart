import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../widgets/board_painter.dart';
import 'financial_sheet_screen.dart';

class GameBoardScreen extends StatelessWidget {
  const GameBoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final player = game.currentPlayer;

    if (player == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('请先开始游戏')),
      );
    }

    final fs = player.statement;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          game.isInRatRace
              ? '${player.profession.name} · 第${game.turn}回合'
              : '快车道 · ${player.selectedDream}',
          style: TextStyle(fontSize: isLandscape ? 16 : 18),
        ),
        actions: [
          IconButton(
            tooltip: '财务报表',
            icon: const Icon(Icons.account_balance_wallet_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FinancialSheetScreen()),
              );
            },
          ),
          IconButton(
            tooltip: '重新开始',
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('确认重新开始？'),
                  content: const Text('当前进度将丢失。'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
                    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('确定')),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                await game.reset();
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            },
          ),
        ],
      ),
      body: isLandscape ? _buildLandscape(context, game, player, fs) : _buildPortrait(context, game, player, fs),
    );
  }

  /// 竖屏布局：上状态 → 中棋盘 → 下操作
  Widget _buildPortrait(BuildContext context, GameProvider game, dynamic player, dynamic fs) {
    return Column(
      children: [
        _buildStatusBar(game, fs),
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: CustomPaint(
              painter: BoardPainter(
                playerPosition: player.position,
                isInRatRace: game.isInRatRace,
                fastTrackPosition: player.fastTrackPosition,
              ),
              child: Container(),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: _buildControlPanel(context, game),
        ),
      ],
    );
  }

  /// 横屏布局：左棋盘 + 右状态与操作
  Widget _buildLandscape(BuildContext context, GameProvider game, dynamic player, dynamic fs) {
    return Row(
      children: [
        // 左侧棋盘
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: CustomPaint(
              painter: BoardPainter(
                playerPosition: player.position,
                isInRatRace: game.isInRatRace,
                fastTrackPosition: player.fastTrackPosition,
              ),
              child: Container(),
            ),
          ),
        ),
        // 右侧信息与操作
        Expanded(
          flex: 4,
          child: Column(
            children: [
              _buildStatusBar(game, fs, compact: true),
              Expanded(child: _buildControlPanel(context, game)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBar(GameProvider game, dynamic fs, {bool compact = false}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: compact ? 8 : 10),
      color: game.isInRatRace ? Colors.orange.shade50 : Colors.teal.shade50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _stat('现金', '${fs.cash}', compact: compact),
          _stat('月现金流', '${fs.monthlyCashFlow}', compact: compact),
          _stat('被动收入', '${fs.passiveIncome}', compact: compact),
          _stat('总支出', '${fs.totalExpenses}', compact: compact),
        ],
      ),
    );
  }

  Widget _buildControlPanel(BuildContext context, GameProvider game) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                game.lastEvent,
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (game.currentDeal != null &&
              (game.currentDeal!.type.name.toLowerCase().contains('deal'))) ...[
            Text(
              '当前机会：${game.currentDeal!.title}\n'
              '首付 ${game.currentDeal!.downPayment}  ·  月现金流 +${game.currentDeal!.cashFlow}',
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      final ok = game.tryBuyCurrentDeal();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(ok ? '购买成功！' : '现金不足，无法购买')),
                      );
                    },
                    child: const Text('购买'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => game.skipDeal(),
                    child: const Text('跳过'),
                  ),
                ),
              ],
            ),
          ] else ...[
            FilledButton.icon(
              onPressed: () => game.rollAndMove(),
              icon: const Icon(Icons.casino),
              label: Text(game.isInRatRace ? '掷骰子前进' : '快车道掷骰子'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _stat(String label, String value, {bool compact = false}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: TextStyle(fontSize: compact ? 11 : 12, color: Colors.grey)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: compact ? 13 : 15)),
      ],
    );
  }
}
