import '../models/ng_bank.dart';
import '../services/ng_bank_logos_manager.dart';

/// The main entry point for the NgBankLogos package.
class NgBankLogos {
  final NgBankLogosManager _manager = NgBankLogosManager();
  List<NgBank>? _cachedBanks;

  // Private constructor for singleton
  NgBankLogos._();
  
  static final NgBankLogos _instance = NgBankLogos._();
  
  /// Get the singleton instance.
  static NgBankLogos get instance => _instance;

  /// Fetch all banks. 
  /// 
  /// This will return the cached version if already loaded in memory,
  /// otherwise it will use the manager to load from local storage or network.
  /// 
  /// - [forceRefresh]: If true, forces a network fetch ignoring memory cache.
  /// - [allowedBankCodes]: If provided, filters the returned list to only include banks whose `bankCode` or `scCode` is in this list.
  Future<List<NgBank>> getAllBanks({
    bool forceRefresh = false,
    List<String>? allowedBankCodes,
  }) async {
    if (_cachedBanks == null || forceRefresh) {
      _cachedBanks = await _manager.fetchBanks(forceRefresh: forceRefresh);
    }
    
    List<NgBank> banks = List<NgBank>.from(_cachedBanks!);
    
    if (allowedBankCodes != null && allowedBankCodes.isNotEmpty) {
      banks = banks.where((bank) {
        return allowedBankCodes.contains(bank.bankCode) || 
               allowedBankCodes.contains(bank.scCode);
      }).toList();
    }
    
    return banks;
  }

  /// Search for banks by name or alias.
  /// 
  /// The [query] is case-insensitive. Returns a list of banks that match.
  Future<List<NgBank>> searchBanks(String query) async {
    final banks = await getAllBanks();
    final lowerQuery = query.toLowerCase();
    
    return banks.where((bank) {
      if (bank.name.toLowerCase().contains(lowerQuery)) return true;
      for (final alias in bank.aliases) {
        if (alias.toLowerCase().contains(lowerQuery)) return true;
      }
      return false;
    }).toList();
  }

  /// Get a specific bank by its Central Bank code or sort code.
  /// 
  /// Returns the [NgBank] if found, otherwise returns `null`.
  Future<NgBank?> getBankByCode(String code) async {
    final banks = await getAllBanks();
    try {
      return banks.firstWhere((bank) => bank.bankCode == code || bank.scCode == code);
    } catch (e) {
      return null;
    }
  }

  /// Get a list of banks filtered by their [NgBankCategory].
  /// 
  /// Useful for showing only Commercial Banks, Microfinance Banks, etc.
  Future<List<NgBank>> getBanksByCategory(NgBankCategory category) async {
    final banks = await getAllBanks();
    return banks.where((bank) => bank.category == category).toList();
  }
}
