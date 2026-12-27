enum DealType { smallDeal, bigDeal, market, doodad, charity, downsized, baby }

class Deal {
  final String id;
  final DealType type;
  final String title;
  final String description;
  final int cost;
  final int downPayment;
  final int mortgage;
  final int cashFlow;
  final String? symbol;
  final int? shares;

  const Deal({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.cost,
    required this.downPayment,
    required this.mortgage,
    required this.cashFlow,
    this.symbol,
    this.shares,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'description': description,
        'cost': cost,
        'downPayment': downPayment,
        'mortgage': mortgage,
        'cashFlow': cashFlow,
        'symbol': symbol,
        'shares': shares,
      };

  factory Deal.fromJson(Map<String, dynamic> json) => Deal(
        id: json['id'],
        type: DealType.values.firstWhere((e) => e.name == json['type']),
        title: json['title'],
        description: json['description'],
        cost: json['cost'],
        downPayment: json['downPayment'],
        mortgage: json['mortgage'],
        cashFlow: json['cashFlow'],
        symbol: json['symbol'],
        shares: json['shares'],
      );
}
