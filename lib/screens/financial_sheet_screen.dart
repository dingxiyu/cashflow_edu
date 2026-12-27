import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

class FinancialSheetScreen extends StatelessWidget {
  const FinancialSheetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<GameProvider>().currentPlayer;
    if (player == null) return const SizedBox();
    final fs = player.statement;

    return Scaffold(
      appBar: AppBar(title: const Text('财务报表')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section('收入', [
            _row('工资（主动收入）', fs.salary),
            _row('被动收入', fs.passiveIncome),
            _row('总收入', fs.totalIncome, bold: true),
          ]),
          _section('支出', [
            _row('税费', fs.taxes),
            _row('房贷月供', fs.mortgagePayment),
            _row('车贷', fs.carPayment),
            _row('信用卡', fs.creditCardPayment),
            _row('其他消费贷', fs.retailDebtPayment),
            _row('日常开支', fs.otherExpenses),
            _row('子女支出（${fs.children}人）', fs.children * fs.childrenCostPerChild),
            _row('总支出', fs.totalExpenses, bold: true),
          ]),
          _section('现金流与现金', [
            _row('月现金流', fs.monthlyCashFlow, bold: true, highlight: fs.monthlyCashFlow > 0),
            _row('手头现金', fs.cash, bold: true),
            _row(
              '逃出条件',
              fs.canEscapeRatRace ? '已达成' : '被动收入需 > ${fs.totalExpenses}',
              bold: true,
              highlight: fs.canEscapeRatRace,
            ),
          ]),
          _section('资产列表', [
            if (fs.assets.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('暂无资产，通过机会卡购买可产生被动收入的资产'),
              )
            else
              ...fs.assets.map((a) => _row('${a.name}（${a.type}）', a.cashFlow)),
          ]),
          if (player.selectedDream != null)
            _section('梦想', [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(player.selectedDream!, style: const TextStyle(fontSize: 16)),
              ),
            ]),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, dynamic value, {bool bold = false, bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                color: highlight ? Colors.green.shade700 : null,
              ),
            ),
          ),
          Text(
            value.toString(),
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: highlight ? Colors.green.shade700 : null,
            ),
          ),
        ],
      ),
    );
  }
}
