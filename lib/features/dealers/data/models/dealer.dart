class Dealer {
  const Dealer({
    required this.id,
    required this.name,
    required this.dealerType,
    required this.dealerTypeLabel,
    required this.defaultRate,
    required this.balance,
    required this.creditLimit,
    required this.availableCredit,
    required this.overLimit,
    required this.isActive,
    this.phone,
    this.gstin,
    this.address,
    this.city,
  });

  final String id;
  final String name;
  final String? phone;
  final String dealerType;
  final String dealerTypeLabel;
  final String defaultRate;
  final String? gstin;
  final String? address;
  final String? city;
  final double balance;
  final double creditLimit;
  final double availableCredit;
  final bool overLimit;
  final bool isActive;

  bool get billsAtWholesale => defaultRate == 'wholesale';

  factory Dealer.fromJson(Map<String, dynamic> json) {
    return Dealer(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      dealerType: json['dealerType'] as String,
      dealerTypeLabel:
          json['dealerTypeLabel'] as String? ?? json['dealerType'] as String,
      defaultRate: json['defaultRate'] as String? ?? 'manual',
      gstin: json['gstin'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
      balance: (json['balance'] as num?)?.toDouble() ?? 0,
      creditLimit: (json['creditLimit'] as num?)?.toDouble() ?? 0,
      availableCredit: (json['availableCredit'] as num?)?.toDouble() ?? 0,
      overLimit: json['overLimit'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}

class DealerType {
  const DealerType({
    required this.value,
    required this.label,
    required this.defaultRate,
  });

  final String value;
  final String label;
  final String defaultRate;

  factory DealerType.fromJson(Map<String, dynamic> json) {
    return DealerType(
      value: json['value'] as String,
      label: json['label'] as String,
      defaultRate: json['defaultRate'] as String,
    );
  }
}

class DealerTypes {
  const DealerTypes({required this.types, required this.defaultCreditLimit});

  final List<DealerType> types;
  final double defaultCreditLimit;

  factory DealerTypes.fromJson(Map<String, dynamic> json) {
    return DealerTypes(
      types: (json['types'] as List<dynamic>)
          .map((entry) => DealerType.fromJson(entry as Map<String, dynamic>))
          .toList(),
      defaultCreditLimit: (json['defaultCreditLimit'] as num?)?.toDouble() ?? 0,
    );
  }
}
