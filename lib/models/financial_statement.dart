import 'asset.dart';
import 'liability.dart';

class FinancialStatement {
  int salary;
  int passiveIncome;
  int taxes;
  int mortgagePayment;
  int carPayment;
  int creditCardPayment;
  int retailDebtPayment;
  int otherExpenses;
  int children;
  int childrenCostPerChild;
  int cash;

  List<Asset> assets = [];
  List<Liability> liabilities = [];

  FinancialStatement({
    required this.salary,
    this.passiveIncome = 0,
    required this.taxes,
    required this.mortgagePayment,
    required this.carPayment,
    required this.creditCardPayment,
    required this.retailDebtPayment,
    required this.otherExpenses,
    this.children = 0,
    required this.childrenCostPerChild,
    required this.cash,
  });

  int get totalIncome => salary + passiveIncome;

  int get totalExpenses {
    return taxes +
        mortgagePayment +
        carPayment +
        creditCardPayment +
        retailDebtPayment +
        otherExpenses +
        (children * childrenCostPerChild);
  }

  int get monthlyCashFlow => totalIncome - totalExpenses;

  bool get canEscapeRatRace => passiveIncome > totalExpenses;

  void receivePaycheck() {
    cash += monthlyCashFlow;
  }

  bool buyAsset(Asset asset) {
    if (cash < asset.downPayment) return false;
    cash -= asset.downPayment;
    assets.add(asset);
    passiveIncome += asset.cashFlow;
    if (asset.mortgage > 0) {
      liabilities.add(Liability(
        id: '${asset.id}_loan',
        name: '${asset.name} 贷款',
        balance: asset.mortgage,
        monthlyPayment: 0,
      ));
    }
    return true;
  }

  void sellAsset(Asset asset) {
    assets.removeWhere((a) => a.id == asset.id);
    passiveIncome -= asset.cashFlow;
    // 简化：按成本的一定比例回款
    cash += (asset.downPayment * 0.8).round();
  }

  void addChild() {
    children += 1;
  }

  void payDoodad(int amount) {
    cash -= amount;
    if (cash < 0) cash = 0;
  }

  void applyCharity() {
    // 慈善：下回合可用双骰等，这里简化记录
  }

  Map<String, dynamic> toJson() => {
        'salary': salary,
        'passiveIncome': passiveIncome,
        'taxes': taxes,
        'mortgagePayment': mortgagePayment,
        'carPayment': carPayment,
        'creditCardPayment': creditCardPayment,
        'retailDebtPayment': retailDebtPayment,
        'otherExpenses': otherExpenses,
        'children': children,
        'childrenCostPerChild': childrenCostPerChild,
        'cash': cash,
        'assets': assets.map((a) => a.toJson()).toList(),
        'liabilities': liabilities.map((l) => l.toJson()).toList(),
      };

  factory FinancialStatement.fromJson(Map<String, dynamic> json) {
    final fs = FinancialStatement(
      salary: json['salary'],
      passiveIncome: json['passiveIncome'] ?? 0,
      taxes: json['taxes'],
      mortgagePayment: json['mortgagePayment'],
      carPayment: json['carPayment'],
      creditCardPayment: json['creditCardPayment'],
      retailDebtPayment: json['retailDebtPayment'],
      otherExpenses: json['otherExpenses'],
      children: json['children'] ?? 0,
      childrenCostPerChild: json['childrenCostPerChild'],
      cash: json['cash'],
    );
    if (json['assets'] != null) {
      fs.assets = (json['assets'] as List).map((e) => Asset.fromJson(e)).toList();
    }
    if (json['liabilities'] != null) {
      fs.liabilities = (json['liabilities'] as List).map((e) => Liability.fromJson(e)).toList();
    }
    return fs;
  }
}
