class Liability {
  final String id;
  final String name;
  final int balance;
  final int monthlyPayment;

  Liability({
    required this.id,
    required this.name,
    required this.balance,
    required this.monthlyPayment,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'balance': balance,
        'monthlyPayment': monthlyPayment,
      };

  factory Liability.fromJson(Map<String, dynamic> json) => Liability(
        id: json['id'],
        name: json['name'],
        balance: json['balance'],
        monthlyPayment: json['monthlyPayment'],
      );
}
