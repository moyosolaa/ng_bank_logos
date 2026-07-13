import 'package:flutter/material.dart';
import 'package:ng_bank_logos/ng_bank_logos.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NgBankLogos.instance.initialise();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NgBankLogos Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const BankListScreen(),
    );
  }
}

class BankListScreen extends StatefulWidget {
  const BankListScreen({super.key});

  @override
  State<BankListScreen> createState() => _BankListScreenState();
}

class _BankListScreenState extends State<BankListScreen> {
  NgBank? _selectedBank;
  List<NgBank> _banks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final banks = await NgBankLogos.instance.getAllBanks();
    setState(() {
      _banks = banks;
      _isLoading = false;
    });
  }

  // Create a dummy bank to demonstrate the error fallback UI
  final _dummyErrorBank = const NgBank(
    name: 'Dummy Microfinance Bank',
    aliases: ['Dummy MFB'],
    category: NgBankCategory.microfinanceBanks,
    logos: NgBankLogoUrls(
      png: 'https://example.com/not-found.png',
      svg: 'https://example.com/not-found.svg',
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NgBankLogos Showcase'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('1. Bottom Sheet Picker', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (_selectedBank != null) ...[
                    Row(
                      children: [
                        NgBankLogoImage.svg(_selectedBank!, width: 48, height: 48),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Selected: ${_selectedBank!.name}', style: const TextStyle(fontWeight: FontWeight.w600)),
                              Text('Category: ${_selectedBank!.category.name}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            final bank = await NgBankPickerBottomSheet.show(
                              context,
                              logoFormat: NgBankLogoFormat.svg, // Using SVG
                            );
                            if (bank != null) setState(() => _selectedBank = bank);
                          },
                          child: const Text('Pick Bank (SVG)'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final bank = await NgBankPickerBottomSheet.show(
                              context,
                              logoFormat: NgBankLogoFormat.png, // Using PNG
                            );
                            if (bank != null) setState(() => _selectedBank = bank);
                          },
                          child: const Text('Pick Bank (PNG)'),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 48),

                  const Text('2. Banks Showcase', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Showcasing SVG vs PNG formats below.'),
                  const SizedBox(height: 16),
                  
                  // Display first 5 banks showing both SVG and PNG side-by-side
                  ..._banks.take(5).map((bank) => Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Row(
                          children: [
                            Column(
                              children: [
                                NgBankLogoImage.svg(bank, width: 40, height: 40),
                                const Text('SVG', style: TextStyle(fontSize: 10, color: Colors.grey)),
                              ],
                            ),
                            const SizedBox(width: 16),
                            Column(
                              children: [
                                NgBankLogoImage.png(bank, width: 40, height: 40),
                                const Text('PNG', style: TextStyle(fontSize: 10, color: Colors.grey)),
                              ],
                            ),
                            const SizedBox(width: 16),
                            Expanded(child: Text(bank.name)),
                          ],
                        ),
                      )),

                  const Divider(height: 48),

                  const Text('3. Error Fallback UI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('When an image fails to load or is not provided, the widget automatically falls back to a default bank icon.'),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      NgBankLogoImage.svg(_dummyErrorBank, width: 56, height: 56),
                      const SizedBox(width: 16),
                      const Expanded(child: Text('<- Automatically generates a bank icon for missing logos')),
                    ],
                  ),
                  const SizedBox(height: 48),
                ],
              ),
            ),
    );
  }
}
