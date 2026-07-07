import 'package:flutter_test/flutter_test.dart';
import 'package:ng_bank_logos/ng_bank_logos.dart';

void main() {
  group('NgBank json parsing', () {
    test('parses correctly', () {
      final json = {
        "name": "5TT Microfinance Bank",
        "aliases": ["5TT MFB"],
        "bankCode": "090832",
        "scCode": null,
        "category": "microfinance_banks",
        "logos": {
          "png": "https://cdn.jsdelivr.net/gh/Nigerian-Bank-Logos/ng-bank-logos@main/logos/ngn/png/microfinance-banks/5TT%20Microfinance%20Bank.png",
          "svg": "https://cdn.jsdelivr.net/gh/Nigerian-Bank-Logos/ng-bank-logos@main/logos/ngn/svg/microfinance-banks/5TT%20Microfinance%20Bank.svg"
        }
      };

      final bank = NgBank.fromJson(json);
      expect(bank.name, "5TT Microfinance Bank");
      expect(bank.aliases, ["5TT MFB"]);
      expect(bank.bankCode, "090832");
      expect(bank.scCode, isNull);
      expect(bank.category, NgBankCategory.microfinanceBanks);
      expect(bank.logos.png, contains("5TT%20Microfinance%20Bank.png"));
    });
  });
}
