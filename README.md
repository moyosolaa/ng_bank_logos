# ng_bank_logos

[![pub package](https://img.shields.io/pub/v/ng_bank_logos.svg)](https://pub.dev/packages/ng_bank_logos)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Flutter Compatible](https://img.shields.io/badge/Platform-Flutter-02569B?logo=flutter)](https://flutter.dev/)

A Flutter package for fetching, caching, and displaying Nigerian bank logos and metadata. Built on top of the open-source [Nigerian Bank Logos](https://github.com/Nigerian-Bank-Logos/ng-bank-logos) repository, this package provides components and APIs to integrate bank selection into applications.

[![Data Updated](https://img.shields.io/badge/Bank_Data_Last_Updated-2026--07--06-blue.svg)](https://github.com/Nigerian-Bank-Logos/ng-bank-logos)   by   [![Nigerian Bank Logos](https://img.shields.io/badge/Nigerian_Bank_Logos-Repo-blue.svg)](https://github.com/Nigerian-Bank-Logos/ng-bank-logos)


---

## Features

- **Offline Loading**: Ships with a pre-bundled snapshot of Nigerian banks. It loads locally without internet access and updates the cache in the background.
- **UI Components**: Includes `NgBankPickerBottomSheet`, a modal bottom sheet with a search bar for selecting banks.
- **Image Rendering**: The `NgBankLogoImage` widget handles SVG parsing and PNG caching, with a fallback icon for missing or malformed images.
- **Typed Enums**: Use `NgBankCode` (e.g., `NgBankCode.gtBankPlc`) for compile-time safety and IDE autocomplete across registered banks.
- **API Access**: Query banks by name, filter by category (Commercial, Microfinance, Mobile Money, etc.), or look up by sort code.

---

## Installation

Add `ng_bank_logos` to your `pubspec.yaml`:

```yaml
dependencies:
  ng_bank_logos: ^1.0.0
```

Run the following command to install the package:
```bash
flutter pub get
```

---

## Initialization

To preload the bank data into memory and avoid asynchronous loading delays in the UI, initialize the package when your app starts:

```dart
import 'package:flutter/material.dart';
import 'package:ng_bank_logos/ng_bank_logos.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Preloads the cache into memory
  await NgBankLogos.instance.initialise();
  
  runApp(const MyApp());
}
```

---

## Usage Guide

### 1. The Bank Picker Bottom Sheet
A UI component that provides a searchable list of banks.

```dart
void pickBank(BuildContext context) async {
  NgBank? selectedBank = await NgBankPickerBottomSheet.show(
    context,
    title: 'Select Bank',
    searchHint: 'Search for banks...',
    logoFormat: NgBankLogoFormat.svg,
    
    // Optional styling and filtering:
    // categoryFilter: NgBankCategory.commercialBanks,
    // allowedBankCodes: ['058', '044', '033'], 
    // backgroundColor: Colors.white,
  );

  if (selectedBank != null) {
    print('Selected: ${selectedBank.name} (${selectedBank.bankCode})');
  }
}
```

### 2. Logo Images
If you are building a custom UI, use the `NgBankLogoImage` widget to manage network fetching, rendering, and fallback states.

```dart
// SVG format
NgBankLogoImage.svg(
  myBank,
  width: 48,
  height: 48,
)

// PNG format
NgBankLogoImage.png(
  myBank,
  width: 48,
  height: 48,
)
```

### 3. API & Data Fetching
The API allows you to fetch data for custom integrations or state management solutions.

```dart
// Fetch all registered banks
List<NgBank> allBanks = await NgBankLogos.instance.getAllBanks();

// Search banks by name or alias
List<NgBank> searchResults = await NgBankLogos.instance.searchBanks("Kuda");

// Find a bank using the typed enum (Async)
NgBank? gtb = await NgBankLogos.instance.getBankByEnum(NgBankCode.gtBankPlc);

// Access properties synchronously (requires initialization)
String? name = NgBankCode.accessBankNigeria.name;
NgBankLogoUrls? logos = NgBankCode.accessBankNigeria.logos;
NgBank? bank = NgBankCode.accessBankNigeria.bank;

// Find a specific bank by its CBN string code
NgBank? bank = await NgBankLogos.instance.getBankByCode("058");

// Get all Microfinance banks
List<NgBank> mfbBanks = await NgBankLogos.instance.getBanksByCategory(NgBankCategory.microfinanceBanks);
```

---

## Data Models

Every bank returned by the API is an instance of `NgBank`.

```dart
class NgBank {
  final String name;             // e.g. "Guaranty Trust Bank"
  final List<String> aliases;    // e.g. ["GTB", "GTBank"]
  final String? bankCode;        // e.g. "058"
  final String? scCode;
  final NgBankCategory category; // e.g. NgBankCategory.commercialBanks
  final NgBankLogoUrls logos;    // Contains .svg and .png string URLs
}
```

Available `NgBankCategory` enum values:
- `commercialBanks`
- `microfinanceBanks`
- `merchantBanks`
- `paymentServiceBanks`
- `financeCompanies`
- `mortgageBanks`
- `holdingCompanies`
- `nonInterestBanks`
- `mobileMoneyOperators`

---

## Contributing
Contributions and issues are welcome. Check the issue tracker to report bugs or suggest features.

## License
This project is MIT licensed. The underlying logo assets are maintained by the [Nigerian Bank Logos](https://github.com/Nigerian-Bank-Logos/ng-bank-logos) open-source repository.
