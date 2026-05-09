import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tithe Easy',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide(color: Colors.grey),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide(color: Colors.green, width: 2),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const MyHomePage(title: 'Tithe Easy'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String _purposeSelected = 'Tithe';
  final TextEditingController _incomeController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  double _titheAmount = 0.0;
  bool _isProcessing = false;

  final List<String> _purposes = ['Tithe', 'Budget', 'Other'];

  void _calculateTithe() {
    final double? income = double.tryParse(_incomeController.text);
    if (income != null && income > 0) {
      setState(() {
        _titheAmount = income * 0.1; // 10% tithe
      });
    } else {
      setState(() {
        _titheAmount = 0.0;
      });
    }
  }

  void _processSubmit() {
    setState(() {
      _isProcessing = true;
    });
    // Simulate processing delay
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        _isProcessing = false;
      });
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Notification sent via WhatsApp to ${_mobileController.text}'),
          backgroundColor: Colors.green,
        ),
      );
      // Show report in a dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Transaction Report'),
            content: SingleChildScrollView(
              child: Text(
                'Purpose: $_purposeSelected\n'
                'Income: KSH ${_incomeController.text}\n'
                'Tithe Amount: KSH ${_titheAmount.toStringAsFixed(2)}\n'
                'Mobile Number: ${_mobileController.text}\n'
                'Status: Completed\n'
                'Date: ${DateTime.now().toString().substring(0, 16)}',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text(
          'Tithe Easy',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 4,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.green.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              const Text(
                'Easy Tithe & Contribution Manager',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Manage your tithes, budgets, and contributions with ease',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              
              // Purpose Selection
              const Text(
                'Select Purpose',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _purposeSelected,
                decoration: const InputDecoration(
                  labelText: 'Purpose',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category, color: Colors.green),
                ),
                items: _purposes.map((String purpose) {
                  return DropdownMenuItem<String>(
                    value: purpose,
                    child: Text(
                      purpose,
                      style: const TextStyle(fontSize: 16),
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _purposeSelected = newValue!;
                    _incomeController.clear();
                    _titheAmount = 0.0;
                  });
                },
              ),
              const SizedBox(height: 24),
              
              // Income Input (conditional)
              if (_purposeSelected == 'Tithe') ...[
                const Text(
                  'Enter Your Income',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _incomeController,
                  decoration: const InputDecoration(
                    labelText: 'Income Earned',
                    prefixText: 'KSH ',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.attach_money, color: Colors.green),
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => _calculateTithe(),
                ),
                const SizedBox(height: 16),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: Text(
                    'Tithe Amount (10%): KSH ${_titheAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _titheAmount > 0 ? Colors.green : Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),
              ] else if (_purposeSelected == 'Budget') ...[
                const Text(
                  'Enter Budget Amount',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _incomeController,
                  decoration: const InputDecoration(
                    labelText: 'Budget Amount',
                    prefixText: 'KSH ',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.account_balance_wallet, color: Colors.green),
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 24),
              ] else ...[
                const Text(
                  'Enter Contribution Amount',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _incomeController,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: 'KSH ',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.monetization_on, color: Colors.green),
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 24),
              ],
              
              // Mobile Number Input
              const Text(
                'Mobile Number for Notifications',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _mobileController,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  prefixText: '+',
                  border: OutlineInputBorder(),
                  hintText: 'Enter your mobile number (e.g., 2547XXXXXXX)',
                  suffixIcon: Icon(Icons.phone, color: Colors.green),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 32),
              
              // Process Button
              ElevatedButton(
                onPressed: _isProcessing ? null : _processSubmit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Process Transaction',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
              ),
              const SizedBox(height: 24),
              
              // Footer
              const Text(
                'Your contributions are securely processed',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}