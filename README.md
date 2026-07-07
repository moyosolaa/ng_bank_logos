# ng_bank_logos

[![pub package](https://img.shields.io/pub/v/ng_bank_logos.svg)](https://pub.dev/packages/ng_bank_logos)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A comprehensive, production-ready Flutter package for fetching and displaying Nigerian bank logos and metadata. It is built on top of the open-source [Nigerian Bank Logos](https://github.com/Nigerian-Bank-Logos/ng-bank-logos) library.

With built-in UI components, zero-latency offline loading, and robust image caching, `ng_bank_logos` takes the hassle out of integrating bank selection into your fintech or e-commerce apps.

---

## Features

- **Zero-Latency Loading**: Ships with a pre-bundled snapshot of all Nigerian banks, guaranteeing instant loading even on the first launch without internet. It silently updates its cache in the background.
- **Ready-to-use UI Components**: Includes a beautiful, highly customizable modal bottom sheet (`NgBankPickerBottomSheet`) for bank selection.
- **Flawless Image Rendering**: Dedicated `NgBankLogoImage` widget automatically handles SVG parsing, PNG caching, and provides an elegant fallback UI for broken or missing images.
- **Extensive Querying API**: Search banks by name, filter by category (Commercial, Microfinance, Mobile Money, etc.), or look up by sort code.
- **Strongly Typed**: Full Dart models for all bank data including aliases and dynamic categories.

---

## Getting Started

Add the package to your `pubspec.yaml`:

```yaml
dependencies:
  ng_bank_logos: ^1.0.0
```

---

## Usage

### 1. Bank Picker Bottom Sheet
The easiest way to integrate bank selection into your app. This premium UI component includes a built-in search bar and automatically handles loading and error states.

```dart
import 'package:flutter/material.dart';
import 'package:ng_bank_logos/ng_bank_logos.dart';

void pickBank(BuildContext context) async {
  NgBank? selectedBank = await NgBankPickerBottomSheet.show(
    context,
    title: 'Select your Bank',
    searchHint: 'Search for banks...',
    logoFormat: NgBankLogoFormat.svg, 
    // Optional styling and filtering:
    // categoryFilter: NgBankCategory.commercialBanks,
    // allowedBankCodes: ['058', '044', '033'], // Only show GTB, Access, and UBA
    // backgroundColor: Colors.white,
  );

  if (selectedBank != null) {
    print('User selected: ${selectedBank.name} (${selectedBank.bankCode})');
  }
}
```

### 2. Displaying a Bank Logo
If you are building your own UI, you can use the `NgBankLogoImage` widget. It automatically manages network fetching, SVG rendering, caching, and error handling.

```dart
// Using SVG (Recommended for crispness)
NgBankLogoImage.svg(
  myBank,
  width: 48,
  height: 48,
)

// Using PNG (Cached efficiently)
NgBankLogoImage.png(
  myBank,
  width: 48,
  height: 48,
)
```

> **Note on Error Handling:** If a logo URL is broken or missing, the widget will gracefully fallback to a generic bank building icon rather than crashing or throwing errors.

### 3. Fetching Raw Data
You don't have to use the UI widgets. The API is entirely decoupled, allowing you to fetch the data for your own custom integrations or Bloc/Riverpod state managers.

```dart
// Fetch all 600+ registered banks
List<NgBank> allBanks = await NgBankLogos.instance.getAllBanks();

// Search banks by name or alias
List<NgBank> searchResults = await NgBankLogos.instance.searchBanks("Kuda");

// Find a specific bank by its CBN code
NgBank? bank = await NgBankLogos.instance.getBankByCode("058");

// Get all Microfinance banks
List<NgBank> mfbBanks = await NgBankLogos.instance.getBanksByCategory(NgBankCategory.microfinanceBanks);
```

---

## The `NgBank` Model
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

---

## Contributing
Contributions, issues, and feature requests are welcome! Feel free to check the [issues page](#).

## License
This project is MIT licensed. The underlying logo assets are maintained by the [Nigerian Bank Logos](https://github.com/Nigerian-Bank-Logos/ng-bank-logos) open-source community.
