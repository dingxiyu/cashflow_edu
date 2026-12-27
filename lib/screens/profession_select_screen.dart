import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/careers_data.dart';
import '../data/deals_data.dart';
import '../providers/game_provider.dart';
import 'game_board_screen.dart';

class ProfessionSelectScreen extends StatefulWidget {
  const ProfessionSelectScreen({super.key});

  @override
  State<ProfessionSelectScreen> createState() => _ProfessionSelectScreenState();
}

class _ProfessionSelectScreenState extends State<ProfessionSelectScreen> {
  String? selectedDream;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('选择职业与梦想')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: '选择你的梦想（进入快车道后的目标）',
                border: OutlineInputBorder(),
              ),
              value: selectedDream,
              items: dreams
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) => setState(() => selectedDream = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: careers.length,
              itemBuilder: (context, index) {
                final p = careers[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '工资 ${p.salary}  ·  月现金流约 ${p.monthlyCashFlow()}  ·  初始现金 ${p.startingCash}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    trailing: const Icon(Icons.play_arrow),
                    onTap: () async {
                      await context.read<GameProvider>().startGame(
                            p,
                            dream: selectedDream ?? dreams.first,
                          );
                      if (context.mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const GameBoardScreen()),
                        );
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
