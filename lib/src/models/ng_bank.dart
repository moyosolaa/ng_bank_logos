/// Categories of Nigerian Banks as defined by the Central Bank of Nigeria.
enum NgBankCategory {
  /// Standard commercial banks.
  commercialBanks,
  /// Microfinance institutions.
  microfinanceBanks,
  /// Merchant banking institutions.
  merchantBanks,
  /// Payment service banks (e.g., mobile money operators with banking licenses).
  paymentServiceBanks,
  /// Financial companies and institutions.
  financeCompanies,
  /// Mortgage and loan institutions.
  mortgageBanks,
  /// Financial holding companies.
  holdingCompanies,
  /// Non-interest (e.g., Islamic) banks.
  nonInterestBanks,
  /// Mobile money operators and wallets.
  mobileMoneyOperators,
  /// Unknown or unclassified institutions.
  unknown;

  /// Parses a string representation from the JSON data into a strongly typed [NgBankCategory].
  static NgBankCategory fromString(String category) {
    switch (category) {
      case 'commercial_banks':
      case 'commercial-banks':
        return NgBankCategory.commercialBanks;
      case 'microfinance_banks':
      case 'microfinance-banks':
        return NgBankCategory.microfinanceBanks;
      case 'merchant_banks':
      case 'merchant-banks':
        return NgBankCategory.merchantBanks;
      case 'payment_service_banks':
      case 'payment-service-banks':
        return NgBankCategory.paymentServiceBanks;
      case 'finance_companies':
      case 'finance-companies':
        return NgBankCategory.financeCompanies;
      case 'mortgage_banks':
      case 'mortgage-banks':
        return NgBankCategory.mortgageBanks;
      case 'holding_companies':
      case 'holding-companies':
        return NgBankCategory.holdingCompanies;
      case 'non_interest_banks':
      case 'non-interest-banks':
        return NgBankCategory.nonInterestBanks;
      case 'mobile_money_operators':
      case 'mobile-money-operators':
        return NgBankCategory.mobileMoneyOperators;
      default:
        return NgBankCategory.unknown;
    }
  }
}

/// Contains the SVG and PNG logo URLs for an [NgBank].
class NgBankLogoUrls {
  /// URL to the PNG version of the logo.
  final String png;
  
  /// URL to the SVG version of the logo.
  final String svg;

  /// Creates a [NgBankLogoUrls] instance.
  const NgBankLogoUrls({
    required this.png,
    required this.svg,
  });

  /// Creates a [NgBankLogoUrls] from a JSON map.
  factory NgBankLogoUrls.fromJson(Map<String, dynamic> json) {
    return NgBankLogoUrls(
      png: json['png'] as String? ?? '',
      svg: json['svg'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'png': png,
      'svg': svg,
    };
  }
}

/// Represents a Nigerian Bank and its associated metadata.
class NgBank {
  /// The official name of the bank.
  final String name;
  
  /// Alternative names or acronyms (e.g., ["GTB", "GTBank"]).
  final List<String> aliases;
  
  /// The Central Bank of Nigeria (CBN) code for this bank, if available.
  final String? bankCode;
  
  /// The sort code for this bank, if available.
  final String? scCode;
  
  /// The category of this bank (e.g., Commercial, Microfinance).
  final NgBankCategory category;
  
  /// The logo URLs for this bank.
  final NgBankLogoUrls logos;

  /// Creates an [NgBank] instance.
  const NgBank({
    required this.name,
    required this.aliases,
    this.bankCode,
    this.scCode,
    required this.category,
    required this.logos,
  });

  /// Creates an [NgBank] from a JSON map.
  factory NgBank.fromJson(Map<String, dynamic> json) {
    final rawAliases = json['aliases'] as List<dynamic>?;
    return NgBank(
      name: json['name'] as String? ?? '',
      aliases: rawAliases?.map((e) => e.toString()).toList() ?? [],
      bankCode: json['bankCode'] as String?,
      scCode: json['scCode'] as String?,
      category: NgBankCategory.fromString(json['category'] as String? ?? ''),
      logos: NgBankLogoUrls.fromJson(json['logos'] as Map<String, dynamic>? ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'aliases': aliases,
      'bankCode': bankCode,
      'scCode': scCode,
      'category': category.name,
      'logos': logos.toJson(),
    };
  }
}
