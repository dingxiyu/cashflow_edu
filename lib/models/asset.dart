class Asset {
  final String id;
  final String name;
  final String type;
  final int cost;
  final int downPayment;
  final int mortgage;
  final int cashFlow;

  Asset({
    required this.id,
    required this.name,
    required this.type,
    required this.cost,
    required this.downPayment,
    required this.mortgage,
    required this.cashFlow,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'cost': cost,
        'downPayment': downPayment,
        'mortgage': mortgage,
        'cashFlow': cashFlow,
      };

  factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json['id'],
        name: json['name'],
        type: json['type'],
        cost: json['cost'],
        downPayment: json['downPayment'],
        mortgage: json['mortgage'],
        cashFlow: json['cashFlow'],
      );
}
