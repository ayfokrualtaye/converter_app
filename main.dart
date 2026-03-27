import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Currency Converter Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const CurrencyConverterMaterialPage(),
    );
  }
}

class CurrencyConverterMaterialPage extends StatefulWidget {
  const CurrencyConverterMaterialPage({super.key});

  @override
  State<CurrencyConverterMaterialPage> createState() =>
      _CurrencyConverterMaterialPageState();
}

class _CurrencyConverterMaterialPageState
    extends State<CurrencyConverterMaterialPage> with TickerProviderStateMixin {
  double amount = 0.0;
  double convertedAmount = 0.0;
  String fromCurrency = 'USD';
  String toCurrency = 'EUR';
  bool isLoading = false;
  DateTime lastUpdated = DateTime.now();
  String? errorMessage;

  final TextEditingController amountController = TextEditingController();
  final ScrollController _historyScrollController = ScrollController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Optimized exchange rates with better precision
  static const Map<String, Map<String, double>> exchangeRates = {
    'USD': {
      'EUR': 0.85, 'GBP': 0.73, 'JPY': 110.0,
      'CAD': 1.25, 'AUD': 1.35, 'CHF': 0.88,
      'CNY': 6.45, 'INR': 74.0, 'BRL': 5.15,
    },
    'EUR': {
      'USD': 1.18, 'GBP': 0.86, 'JPY': 129.0,
      'CAD': 1.47, 'AUD': 1.59, 'CHF': 1.04,
      'CNY': 7.59, 'INR': 87.0, 'BRL': 6.06,
    },
    'GBP': {
      'USD': 1.37, 'EUR': 1.16, 'JPY': 150.0,
      'CAD': 1.71, 'AUD': 1.85, 'CHF': 1.21,
      'CNY': 8.82, 'INR': 101.0, 'BRL': 7.06,
    },
    'JPY': {
      'USD': 0.0091, 'EUR': 0.0078, 'GBP': 0.0067,
      'CAD': 0.0114, 'AUD': 0.0123, 'CHF': 0.0080,
      'CNY': 0.0586, 'INR': 0.67, 'BRL': 0.0468,
    },
    'CAD': {
      'USD': 0.80, 'EUR': 0.68, 'GBP': 0.58,
      'JPY': 88.0, 'AUD': 1.08, 'CHF': 0.70,
      'CNY': 5.16, 'INR': 59.0, 'BRL': 4.12,
    },
    'AUD': {
      'USD': 0.74, 'EUR': 0.63, 'GBP': 0.54,
      'JPY': 81.0, 'CAD': 0.93, 'CHF': 0.65,
      'CNY': 4.78, 'INR': 55.0, 'BRL': 3.81,
    },
    'CHF': {
      'USD': 1.14, 'EUR': 0.96, 'GBP': 0.83,
      'JPY': 125.0, 'CAD': 1.43, 'AUD': 1.54,
      'CNY': 7.33, 'INR': 84.0, 'BRL': 5.85,
    },
    'CNY': {
      'USD': 0.155, 'EUR': 0.132, 'GBP': 0.113,
      'JPY': 17.06, 'CAD': 0.194, 'AUD': 0.209,
      'CHF': 0.136, 'INR': 11.47, 'BRL': 0.798,
    },
    'INR': {
      'USD': 0.0135, 'EUR': 0.0115, 'GBP': 0.0099,
      'JPY': 1.49, 'CAD': 0.0169, 'AUD': 0.0182,
      'CHF': 0.0119, 'CNY': 0.0872, 'BRL': 0.0696,
    },
    'BRL': {
      'USD': 0.194, 'EUR': 0.165, 'GBP': 0.142,
      'JPY': 21.37, 'CAD': 0.243, 'AUD': 0.262,
      'CHF': 0.171, 'CNY': 1.25, 'INR': 14.37,
    },
  };

  final List<ConversionRecord> conversionHistory = [];

  @override
  void initState() {
    super.initState();
    amountController.addListener(_onAmountChanged);

    // Initialize animation
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    amountController.dispose();
    _animationController.dispose();
    _historyScrollController.dispose();
    super.dispose();
  }

  void _onAmountChanged() {
    final text = amountController.text.trim();
    setState(() {
      amount = double.tryParse(text) ?? 0.0;
      errorMessage = null;
    });
  }

  Future<void> convertCurrency() async {
    if (amount <= 0) {
      setState(() {
        errorMessage = 'Please enter a valid amount';
      });
      return;
    }

    if (!exchangeRates.containsKey(fromCurrency) ||
        !exchangeRates.containsKey(toCurrency)) {
      setState(() {
        errorMessage = 'Invalid currency selection';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      // Simulate API delay with error handling
      await Future.delayed(const Duration(milliseconds: 500));

      final rates = exchangeRates[fromCurrency];
      if (rates != null && rates.containsKey(toCurrency)) {
        final rate = rates[toCurrency]!;

        setState(() {
          convertedAmount = amount * rate;
          lastUpdated = DateTime.now();

          // Add to history
          conversionHistory.insert(0, ConversionRecord(
            fromCurrency: fromCurrency,
            toCurrency: toCurrency,
            amount: amount,
            convertedAmount: convertedAmount,
            timestamp: DateTime.now(),
            exchangeRate: rate,
          ));

          // Keep only last 10 conversions
          if (conversionHistory.length > 10) {
            conversionHistory.removeLast();
          }
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Conversion failed. Please try again.';
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  void swapCurrencies() {
    setState(() {
      final temp = fromCurrency;
      fromCurrency = toCurrency;
      toCurrency = temp;

      if (convertedAmount > 0) {
        amount = convertedAmount;
        amountController.text = amount.toStringAsFixed(2);
      }
    });
    convertCurrency();
  }

  void clearAll() {
    setState(() {
      amountController.clear();
      amount = 0.0;
      convertedAmount = 0.0;
      errorMessage = null;
    });
  }

  String _formatCurrency(double value) {
    return value.toStringAsFixed(2);
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inDays < 1) {
      return 'Today at ${_formatTime(dateTime)}';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${_formatTime(dateTime)}';
    }
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Widget _buildCurrencyCard({
    required String currency,
    required String label,
    required bool isFrom,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isFrom
                ? [Colors.blue.shade900, Colors.blue.shade700]
                : [Colors.purple.shade900, Colors.purple.shade700],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButton<String>(
                value: currency,
                dropdownColor: Colors.grey[900],
                underline: Container(),
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                isExpanded: true,
                style: const TextStyle(color: Colors.white),
                items: exchangeRates.keys.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Row(children: [
                        Text(
                          _getCurrencyFlag(value),
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          value,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _getCurrencyName(value),
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null && newValue != currency) {
                    setState(() {
                      if (isFrom) {
                        fromCurrency = newValue;
                      } else {
                        toCurrency = newValue;
                      }
                    });
                    if (amount > 0) {
                      convertCurrency();
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCurrencyFlag(String currency) {
    const flags = {
      'USD': '🇺🇸', 'EUR': '🇪🇺', 'GBP': '🇬🇧',
      'JPY': '🇯🇵', 'CAD': '🇨🇦', 'AUD': '🇦🇺',
      'CHF': '🇨🇭', 'CNY': '🇨🇳', 'INR': '🇮🇳',
      'BRL': '🇧🇷',
    };
    return flags[currency] ?? '🏳️';
  }

  String _getCurrencyName(String currency) {
    const names = {
      'USD': 'US Dollar',
      'EUR': 'Euro',
      'GBP': 'British Pound',
      'JPY': 'Japanese Yen',
      'CAD': 'Canadian Dollar',
      'AUD': 'Australian Dollar',
      'CHF': 'Swiss Franc',
      'CNY': 'Chinese Yuan',
      'INR': 'Indian Rupee',
      'BRL': 'Brazilian Real',
    };
    return names[currency] ?? currency;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _historyScrollController,
          padding: const EdgeInsets.all(16),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Currency Converter',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Real-time exchange rates',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurple.withOpacity(0.3),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        backgroundColor: Colors.deepPurple.shade800,
                        radius: 25,
                        child: const Icon(
                          Icons.monetization_on,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Error Message
                if (errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade900.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade700),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red.shade400),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            errorMessage!,
                            style: TextStyle(color: Colors.red.shade400),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Amount Input
                Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'AMOUNT',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            Text(
                              fromCurrency,
                              style: TextStyle(
                                color: Colors.deepPurple.shade300,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: false,
                          ),
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.attach_money,
                              size: 32,
                              color: Colors.grey.shade600,
                            ),
                            hintText: '0.00',
                            hintStyle: TextStyle(color: Colors.grey.shade700),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onSubmitted: (_) => convertCurrency(),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Currency Selection
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: _buildCurrencyCard(
                        currency: fromCurrency,
                        label: 'FROM',
                        isFrom: true,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.deepPurple,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurple.withOpacity(0.3),
                            blurRadius: 8,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: swapCurrencies,
                        icon: const Icon(
                          Icons.swap_horiz,
                          color: Colors.white,
                        ),
                        tooltip: 'Swap currencies',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildCurrencyCard(
                        currency: toCurrency,
                        label: 'TO',
                        isFrom: false,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Convert Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: (amount > 0 && !isLoading) ? convertCurrency : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 5,
                    ),
                    child: isLoading
                        ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'CONVERTING...',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.autorenew, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'CONVERT',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Result Display
                if (convertedAmount > 0)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.green.shade900.withOpacity(0.9),
                              Colors.green.shade700.withOpacity(0.9),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${_formatCurrency(amount)} $fromCurrency =',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${_formatCurrency(convertedAmount)} $toCurrency',
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '1 $fromCurrency = ${exchangeRates[fromCurrency]![toCurrency]!.toStringAsFixed(4)} $toCurrency',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.update,
                                  size: 12,
                                  color: Colors.white.withOpacity(0.6),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Updated: ${_formatDateTime(lastUpdated)}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.white.withOpacity(0.6),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 32),

                // Conversion History
                if (conversionHistory.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'RECENT CONVERSIONS',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                conversionHistory.clear();
                              });
                            },
                            icon: const Icon(Icons.clear_all, size: 16),
                            label: const Text('Clear'),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: conversionHistory.length,
                        itemBuilder: (context, index) {
                          final record = conversionHistory[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.deepPurple.shade100,
                                child: Text(
                                  record.fromCurrency,
                                  style: TextStyle(
                                    color: Colors.deepPurple.shade900,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                '${_formatCurrency(record.amount)} ${record.fromCurrency} → ${_formatCurrency(record.convertedAmount)} ${record.toCurrency}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                'Rate: ${record.exchangeRate.toStringAsFixed(4)} • ${_formatDateTime(record.timestamp)}',
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${record.exchangeRate.toStringAsFixed(4)}',
                                  style: TextStyle(
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: clearAll,
        backgroundColor: Colors.deepPurple,
        icon: const Icon(Icons.refresh),
        label: const Text('Clear'),
        tooltip: 'Clear all fields',
      ),
    );
  }
}

class ConversionRecord {
  final String fromCurrency;
  final String toCurrency;
  final double amount;
  final double convertedAmount;
  final DateTime timestamp;
  final double exchangeRate;

  ConversionRecord({
    required this.fromCurrency,
    required this.toCurrency,
    required this.amount,
    required this.convertedAmount,
    required this.timestamp,
    required this.exchangeRate,
  });
}