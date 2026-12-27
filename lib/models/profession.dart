class Profession {
  final String id;
  final String name;
  final int salary;
  final int taxes;
  final int mortgagePayment;
  final int carPayment;
  final int creditCardPayment;
  final int retailDebtPayment;
  final int otherExpenses;
  final int childrenCost;
  final int savings;
  final int startingCash;

  const Profession({
    required this.id,
    required this.name,
    required this.salary,
    required this.taxes,
    required this.mortgagePayment,
    required this.carPayment,
    required this.creditCardPayment,
    required this.retailDebtPayment,
    required this.otherExpenses,
    required this.childrenCost,
    required this.savings,
    required this.startingCash,
  });

  int totalExpenses({int children = 0}) {
    return taxes +
        mortgagePayment +
        carPayment +
        creditCardPayment +
        retailDebtPayment +
        otherExpenses +
        (children * childrenCost);
  }

  int monthlyCashFlow({int children = 0}) {
    return salary - totalExpenses(children: children);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'salary': salary,
        'taxes': taxes,
        'mortgagePayment': mortgagePayment,
        'carPayment': carPayment,
        'creditCardPayment': creditCardPayment,
        'retailDebtPayment': retailDebtPayment,
        'otherExpenses': otherExpenses,
        'childrenCost': childrenCost,
        'savings': savings,
        'startingCash': startingCash,
      };

  factory Profession.fromJson(Map<String, dynamic> json) => Profession(
        id: json['id'],
        name: json['name'],
        salary: json['salary'],
        taxes: json['taxes'],
        mortgagePayment: json['mortgagePayment'],
        carPayment: json['carPayment'],
        creditCardPayment: json['creditCardPayment'],
        retailDebtPayment: json['retailDebtPayment'],
        otherExpenses: json['otherExpenses'],
        childrenCost: json['childrenCost'],
        savings: json['savings'],
        startingCash: json['startingCash'],
      );
}
