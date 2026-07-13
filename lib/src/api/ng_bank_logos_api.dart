import '../models/ng_bank.dart';
import '../models/ng_bank_code.dart';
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

  /// Returns true if the bank logos data has been loaded into memory.
  bool get isInitialised => _cachedBanks != null;

  /// Returns the cached list of banks synchronously, or null if not yet loaded.
  List<NgBank>? get cachedBanks => _cachedBanks;

  /// Pre-loads bank data into memory. 
  /// 
  /// Call this during app startup (e.g., in `main()`) to ensure the 
  /// [NgBankPickerBottomSheet] opens instantly without a loading spinner.
  Future<void> initialise() async {
    await getAllBanks();
  }

  /// Fetch all banks asynchronously. 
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

  /// Get a specific bank using its strongly typed enum.
  /// 
  /// This is the safest way to look up a bank and provides IDE autocomplete.
  Future<NgBank?> getBankByEnum(NgBankCode bankCode) async {
    return await getBankByCode(bankCode.code);
  }

  /// Get a list of banks filtered by their [NgBankCategory].
  /// 
  /// Useful for showing only Commercial Banks, Microfinance Banks, etc.
  Future<List<NgBank>> getBanksByCategory(NgBankCategory category) async {
    final banks = await getAllBanks();
    return banks.where((bank) => bank.category == category).toList();
  }
}

/// Extension to provide synchronous access to bank properties directly from the enum.
extension NgBankCodeExtension on NgBankCode {
  /// Synchronously fetches the full [NgBank] object from the memory cache.
  /// 
  /// Requires `NgBankLogos.instance.initialise()` to have been called during app startup.
  NgBank? get bank {
    final cached = NgBankLogos.instance.cachedBanks;
    if (cached == null) return null;
    try {
      return cached.firstWhere((b) => b.bankCode == code || b.scCode == code);
    } catch (_) {
      return null;
    }
  }

  /// Returns the bank name synchronously if the cache is populated.
  String? get name => bank?.name;

  /// Returns the category synchronously if the cache is populated.
  NgBankCategory? get category => bank?.category;

  /// Returns the bank logos synchronously if the cache is populated.
  NgBankLogoUrls? get logos => bank?.logos;

  /// Returns known aliases for the bank synchronously if the cache is populated.
  List<String>? get aliases => bank?.aliases;
}
