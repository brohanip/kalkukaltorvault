import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/vault_service.dart';
import '../services/premium_service.dart';
import 'vault_screen.dart';
import 'premium_screen.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _input = '';
  String _result = '';
  final VaultService _vaultService = VaultService();

  void _onDigitPress(String digit) {
    setState(() {
      _input += digit;
    });
  }

  void _onOperatorPress(String operator) {
    setState(() {
      _input += operator;
    });
  }

  void _onEqualPress() async {
    try {
      // Check if the input matches the secret code
      final isValid = await _vaultService.validateSecretCode(_input);
      if (isValid) {
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const VaultScreen()),
        );
        return;
      }

      // Regular calculator operation
      final result = _calculateResult();
      setState(() {
        _result = result.toString();
      });
    } catch (e) {
      setState(() {
        _result = 'Error';
      });
    }
  }

  double _calculateResult() {
    // Simple calculation for demonstration
    // In a real app, you'd want to use a proper expression parser
    final parts = _input.split(RegExp(r'[+\-*/]'));
    final operators = _input.split(RegExp(r'[0-9]')).where((s) => s.isNotEmpty).toList();
    
    double result = double.parse(parts[0]);
    for (int i = 0; i < operators.length; i++) {
      final nextNumber = double.parse(parts[i + 1]);
      switch (operators[i]) {
        case '+':
          result += nextNumber;
          break;
        case '-':
          result -= nextNumber;
          break;
        case '*':
          result *= nextNumber;
          break;
        case '/':
          result /= nextNumber;
          break;
      }
    }
    return result;
  }

  void _onClearPress() {
    setState(() {
      _input = '';
      _result = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final premiumService = Provider.of<PremiumService>(context, listen: false);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalkulator'),
        backgroundColor: Colors.blue.shade900,
        actions: [
          // Premium badge or button
          Consumer<PremiumService>(
            builder: (context, premium, child) {
              if (premium.isPremium) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: IconButton(
                    icon: const Icon(Icons.workspace_premium, color: Colors.amber),
                    tooltip: 'Premium Aktif',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PremiumScreen(),
                        ),
                      );
                    },
                  ),
                );
              }
              return IconButton(
                icon: const Icon(Icons.star_outline),
                tooltip: 'Upgrade ke Premium',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PremiumScreen(),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey.shade200,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _input,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _result,
                    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  _buildButtonRow(['7', '8', '9', '/']),
                  _buildButtonRow(['4', '5', '6', '*']),
                  _buildButtonRow(['1', '2', '3', '-']),
                  _buildButtonRow(['0', '.', '=', '+']),
                  _buildButtonRow(['C']),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtonRow(List<String> buttons) {
    return Expanded(
      child: Row(
        children: buttons.map((button) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: ElevatedButton(
                onPressed: () {
                  switch (button) {
                    case '=':
                      _onEqualPress();
                      break;
                    case 'C':
                      _onClearPress();
                      break;
                    default:
                      if (['+', '-', '*', '/'].contains(button)) {
                        _onOperatorPress(button);
                      } else {
                        _onDigitPress(button);
                      }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _getButtonColor(button),
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  button,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _getButtonColor(String button) {
    switch (button) {
      case '+':
      case '-':
      case '*':
      case '/':
        return Colors.orange;
      case '=':
        return Colors.green;
      case 'C':
        return Colors.red;
      default:
        return Colors.blue.shade900;
    }
  }
} 