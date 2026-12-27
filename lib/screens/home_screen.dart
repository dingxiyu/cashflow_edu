import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../services/save_service.dart';
import 'profession_select_screen.dart';
import 'game_board_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _hasSave = false;

  @override
  void initState() {
    super.initState();
    _checkSave();
  }

  Future<void> _checkSave() async {
    final has = await SaveService.hasSave();
    if (mounted) setState(() => _hasSave = has);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              const Icon(Icons.account_balance, size: 72, color: Color(0xFF0D9488)),
              const SizedBox(height: 16),
              const Text(
                '现金流教育版',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                '结构高度还原 · 数值原创近似\n仅供财商教育学习 · 非官方产品',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, height: 1.4),
              ),
              const Spacer(),
              if (_hasSave)
                FilledButton.tonal(
                  onPressed: () async {
                    await context.read<GameProvider>().loadSavedGame();
                    if (context.mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const GameBoardScreen()),
                      );
                    }
                  },
                  child: const Text('继续上次游戏'),
                ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfessionSelectScreen()),
                  );
                },
                child: const Text('开始新游戏'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('游戏规则简述'),
                      content: const SingleChildScrollView(
                        child: Text(
                          '【老鼠赛跑】\n'
                          '1. 选择职业，获得初始现金与支出结构。\n'
                          '2. 掷骰子在棋盘上移动。\n'
                          '3. 经过发工资格时获得月现金流。\n'
                          '4. 通过购买资产增加被动收入。\n'
                          '5. 当被动收入 > 总支出时，逃出老鼠赛跑。\n\n'
                          '【快车道】\n'
                          '逃出后进入快车道，目标为实现梦想或进一步提升被动收入。\n\n'
                          '本游戏为教育模拟，卡牌内容完全原创。',
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('知道了'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('规则说明'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  context.read<GameProvider>().createRoom();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('局域网功能目前为预留接口，完整同步后续可扩展')),
                  );
                },
                child: const Text('局域网多人（预留）'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
