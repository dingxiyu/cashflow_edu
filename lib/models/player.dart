import 'profession.dart';
import 'financial_statement.dart';

class Player {
  final String id;
  final String name;
  final Profession profession;
  final FinancialStatement statement;
  bool hasEscaped;
  int position; // 棋盘位置 0-23 (老鼠赛跑)
  int fastTrackPosition; // 快车道位置
  String? selectedDream;
  int fastTrackCashFlowGoal; // 进入快车道时的目标

  Player({
    required this.id,
    required this.name,
    required this.profession,
    required this.statement,
    this.hasEscaped = false,
    this.position = 0,
    this.fastTrackPosition = 0,
    this.selectedDream,
    this.fastTrackCashFlowGoal = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'profession': profession.toJson(),
        'statement': statement.toJson(),
        'hasEscaped': hasEscaped,
        'position': position,
        'fastTrackPosition': fastTrackPosition,
        'selectedDream': selectedDream,
        'fastTrackCashFlowGoal': fastTrackCashFlowGoal,
      };

  factory Player.fromJson(Map<String, dynamic> json) => Player(
        id: json['id'],
        name: json['name'],
        profession: Profession.fromJson(json['profession']),
        statement: FinancialStatement.fromJson(json['statement']),
        hasEscaped: json['hasEscaped'] ?? false,
        position: json['position'] ?? 0,
        fastTrackPosition: json['fastTrackPosition'] ?? 0,
        selectedDream: json['selectedDream'],
        fastTrackCashFlowGoal: json['fastTrackCashFlowGoal'] ?? 0,
      );
}
