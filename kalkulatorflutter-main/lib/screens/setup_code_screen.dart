import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/secret_code.dart';
import 'calculator_screen.dart';

class SetupCodeScreen extends StatefulWidget {
  const SetupCodeScreen({super.key});

  @override
  State<SetupCodeScreen> createState() => _SetupCodeScreenState();
}

class _SetupCodeScreenState extends State<SetupCodeScreen> {
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _confirmCodeController = TextEditingController();
  String _errorMessage = '';

  Future<void> _saveSecretCode() async {
    if (_codeController.text.isEmpty || _confirmCodeController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Kode tidak boleh kosong';
      });
      return;
    }

    if (_codeController.text != _confirmCodeController.text) {
      setState(() {
        _errorMessage = 'Kode tidak cocok';
      });
      return;
    }

    if (_codeController.text.length < 4) {
      setState(() {
        _errorMessage = 'Kode minimal 4 digit';
      });
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final secretCode = SecretCode(
      code: _codeController.text,
      isSet: true,
    );
    await prefs.setString('secret_code', json.encode(secretCode.toJson()));

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const CalculatorScreen()),
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    _confirmCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade900,
              Colors.blue.shade500,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 80,
                  color: Colors.white,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Buat Kode Rahasia',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Masukkan kode rahasia untuk mengakses vault',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: _codeController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'Masukkan kode rahasia',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 8,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _confirmCodeController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'Konfirmasi kode rahasia',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 8,
                ),
                if (_errorMessage.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      _errorMessage,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 14,
                      ),
                    ),
                  ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _saveSecretCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue.shade900,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 50,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Simpan Kode',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
} 