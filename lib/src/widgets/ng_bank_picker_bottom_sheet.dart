import 'package:flutter/material.dart';
import '../models/ng_bank.dart';
import '../api/ng_bank_logos_api.dart';
import 'ng_bank_logo_image.dart';

/// A premium bottom sheet for selecting a Nigerian Bank
class NgBankPickerBottomSheet extends StatefulWidget {
  /// The title displayed at the top of the bottom sheet.
  final String title;
  
  /// The hint text displayed in the search field.
  final String searchHint;
  
  /// The preferred format to render the bank logos (SVG or PNG).
  final NgBankLogoFormat logoFormat;
  
  /// Optional. If provided, filters the list to only show banks in this category.
  final NgBankCategory? categoryFilter;
  
  /// Optional. If provided, only banks whose codes are in this list will be shown.
  final List<String>? allowedBankCodes;
  
  /// Optional. The background color of the bottom sheet.
  final Color? backgroundColor;
  
  /// Optional. The text style for the title.
  final TextStyle? titleStyle;
  
  /// Optional. The text style for the search field hint.
  final TextStyle? searchHintStyle;
  
  /// Optional. The background color of the search input field.
  final Color? searchFieldFillColor;
  
  /// Optional. The color of the close (X) icon.
  final Color? closeIconColor;
  
  /// Optional. The text style for the bank names in the list.
  final TextStyle? bankNameStyle;
  
  /// Optional. The color of the loading indicator.
  final Color? loadingIndicatorColor;

  /// Creates a [NgBankPickerBottomSheet].
  const NgBankPickerBottomSheet({
    super.key,
    this.title = 'Select Bank',
    this.searchHint = 'Search banks...',
    this.logoFormat = NgBankLogoFormat.svg,
    this.categoryFilter,
    this.allowedBankCodes,
    this.backgroundColor,
    this.titleStyle,
    this.searchHintStyle,
    this.searchFieldFillColor,
    this.closeIconColor,
    this.bankNameStyle,
    this.loadingIndicatorColor,
  });

  /// Helper method to easily show this bottom sheet modal.
  /// 
  /// Returns a `Future` that resolves to the selected [NgBank], or `null` if the user dismissed the sheet.
  /// 
  /// You can customize the behavior by passing [categoryFilter] or [allowedBankCodes], 
  /// and customize the appearance via the styling parameters.
  static Future<NgBank?> show(
    BuildContext context, {
    String title = 'Select Bank',
    String searchHint = 'Search banks...',
    NgBankLogoFormat logoFormat = NgBankLogoFormat.svg,
    NgBankCategory? categoryFilter,
    List<String>? allowedBankCodes,
    ShapeBorder? shape,
    Color? backgroundColor,
    TextStyle? titleStyle,
    TextStyle? searchHintStyle,
    Color? searchFieldFillColor,
    Color? closeIconColor,
    TextStyle? bankNameStyle,
    Color? loadingIndicatorColor,
  }) {
    return showModalBottomSheet<NgBank>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: backgroundColor,
      shape: shape ?? const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => NgBankPickerBottomSheet(
        title: title,
        searchHint: searchHint,
        logoFormat: logoFormat,
        categoryFilter: categoryFilter,
        allowedBankCodes: allowedBankCodes,
        backgroundColor: backgroundColor,
        titleStyle: titleStyle,
        searchHintStyle: searchHintStyle,
        searchFieldFillColor: searchFieldFillColor,
        closeIconColor: closeIconColor,
        bankNameStyle: bankNameStyle,
        loadingIndicatorColor: loadingIndicatorColor,
      ),
    );
  }

  @override
  State<NgBankPickerBottomSheet> createState() => _NgBankPickerBottomSheetState();
}

class _NgBankPickerBottomSheetState extends State<NgBankPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<NgBank> _allBanks = [];
  List<NgBank> _filteredBanks = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _loadBanks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBanks() async {
    try {
      // Try to read synchronously from cache first for zero-latency loading
      List<NgBank>? banks = NgBankLogos.instance.cachedBanks;
      
      if (banks == null) {
        // Fallback to async loading if not initialized yet
        banks = widget.categoryFilter != null 
            ? await NgBankLogos.instance.getBanksByCategory(widget.categoryFilter!)
            : await NgBankLogos.instance.getAllBanks();
      } else if (widget.categoryFilter != null) {
        // Synchronous filtering if we used cachedBanks
        banks = banks.where((bank) => bank.category == widget.categoryFilter).toList();
      }
          
      // Filter by allowed bank codes if specified
      if (widget.allowedBankCodes != null && widget.allowedBankCodes!.isNotEmpty) {
        banks = banks.where((bank) {
          return widget.allowedBankCodes!.contains(bank.bankCode) || 
                 widget.allowedBankCodes!.contains(bank.scCode);
        }).toList();
      }
          
      if (mounted) {
        setState(() {
          _allBanks = banks!;
          _filteredBanks = banks;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredBanks = _allBanks.where((bank) {
        if (bank.name.toLowerCase().contains(query)) return true;
        for (final alias in bank.aliases) {
          if (alias.toLowerCase().contains(query)) return true;
        }
        return false;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Take up to 90% of screen height
    final height = MediaQuery.of(context).size.height * 0.9;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          _buildSearchBar(),
          const Divider(height: 1),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 24, right: 8, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            widget.title,
            style: widget.titleStyle ?? const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButton(
            icon: Icon(Icons.close, color: widget.closeIconColor),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: widget.searchHint,
          hintStyle: widget.searchHintStyle,
          prefixIcon: Icon(Icons.search, color: widget.searchHintStyle?.color),
          filled: true,
          fillColor: widget.searchFieldFillColor ?? Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(color: widget.loadingIndicatorColor),
      );
    }

    if (_error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            const Text('Failed to load banks'),
            TextButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _error = '';
                });
                _loadBanks();
              },
              child: const Text('Retry'),
            )
          ],
        ),
      );
    }

    if (_filteredBanks.isEmpty) {
      return Center(
        child: Text(
          'No banks found',
          style: TextStyle(color: Colors.grey.shade600),
        ),
      );
    }

    return ListView.builder(
      itemCount: _filteredBanks.length,
      itemBuilder: (context, index) {
        final bank = _filteredBanks[index];

        return ListTile(
          leading: NgBankLogoImage(
            bank: bank,
            format: widget.logoFormat,
            width: 40,
            height: 40,
          ),
          title: Text(
            bank.name,
            style: widget.bankNameStyle ?? const TextStyle(fontWeight: FontWeight.w500),
          ),
          onTap: () {
            Navigator.of(context).pop(bank);
          },
        );
      },
    );
  }
}
