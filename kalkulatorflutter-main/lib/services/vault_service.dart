import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vault_item.dart';
import '../models/secret_code.dart';

class VaultService {
  static const String _vaultKey = 'vault_items';
  static const String _secretCodeKey = 'secret_code';
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<List<VaultItem>> getVaultItems() async {
    final prefs = await SharedPreferences.getInstance();
    final String? itemsJson = prefs.getString(_vaultKey);
    if (itemsJson == null) return [];

    final List<dynamic> items = json.decode(itemsJson);
    return items.map((item) => VaultItem.fromJson(item)).toList();
  }

  Future<void> addVaultItem(VaultItem item) async {
    final items = await getVaultItems();
    items.add(item);
    await _saveVaultItems(items);
  }

  Future<void> removeVaultItem(String id) async {
    final items = await getVaultItems();
    items.removeWhere((item) => item.id == id);
    await _saveVaultItems(items);
  }

  Future<void> _saveVaultItems(List<VaultItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final itemsJson = json.encode(items.map((item) => item.toJson()).toList());
    await prefs.setString(_vaultKey, itemsJson);
  }

  Future<bool> validateSecretCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    final String? secretCodeJson = prefs.getString(_secretCodeKey);
    if (secretCodeJson == null) return false;

    final secretCode = SecretCode.fromJson(json.decode(secretCodeJson));
    return code == secretCode.code;
  }

  Future<bool> isSecretCodeSet() async {
    final prefs = await SharedPreferences.getInstance();
    final String? secretCodeJson = prefs.getString(_secretCodeKey);
    if (secretCodeJson == null) return false;

    final secretCode = SecretCode.fromJson(json.decode(secretCodeJson));
    return secretCode.isSet;
  }
} 