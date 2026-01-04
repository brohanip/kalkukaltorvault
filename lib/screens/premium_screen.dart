import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/premium_service.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  late final PremiumService _premiumService;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _premiumService = Provider.of<PremiumService>(context, listen: false);
    _premiumService.addListener(_onPremiumStatusChanged);
    _premiumService.loadProducts();
  }

  @override
  void dispose() {
    _premiumService.removeListener(_onPremiumStatusChanged);
    super.dispose();
  }

  void _onPremiumStatusChanged() {
    setState(() {
      _isLoading = _premiumService.purchasePending;
    });
    
    if (_premiumService.isPremium) {
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎉 Premium berhasil diaktifkan!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
      
      // Close screen after a delay
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      });
    }
  }

  Future<void> _handlePurchase() async {
    if (!_premiumService.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('In-app purchase tidak tersedia di device ini'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_premiumService.products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk premium belum tersedia. Silakan coba lagi nanti.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      setState(() {
        _isLoading = true;
      });
      
      await _premiumService.buyPremium();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleRestore() async {
    try {
      setState(() {
        _isLoading = true;
      });
      
      await _premiumService.restorePurchases();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pembelian sedang dipulihkan...'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Premium'),
        backgroundColor: Colors.amber.shade700,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.amber.shade100,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Premium Icon
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Icon(
                    Icons.workspace_premium,
                    size: 80,
                    color: Colors.amber.shade700,
                  ),
                ),
                
                // Title
                const Text(
                  'Upgrade ke Premium',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                
                const SizedBox(height: 10),
                
                // Subtitle
                Text(
                  'Nikmati pengalaman tanpa iklan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey.shade700,
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // Features List
                _buildFeatureItem(
                  Icons.block,
                  'Tanpa Iklan',
                  'Nikmati aplikasi tanpa gangguan iklan',
                ),
                _buildFeatureItem(
                  Icons.security,
                  'Keamanan Premium',
                  'Vault Anda lebih aman dan terlindungi',
                ),
                _buildFeatureItem(
                  Icons.speed,
                  'Performa Optimal',
                  'Aplikasi berjalan lebih cepat dan lancar',
                ),
                _buildFeatureItem(
                  Icons.star,
                  'Dukungan Prioritas',
                  'Dapatkan dukungan prioritas dari tim',
                ),
                
                const SizedBox(height: 40),
                
                // Price Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: Colors.amber.shade300,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      if (_premiumService.products.isNotEmpty) ...[
                        Text(
                          _premiumService.getPremiumProductPrice() ?? 'Loading...',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber.shade900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Pembelian sekali',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ] else ...[
                        const Text(
                          'Loading harga...',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Purchase Button
                ElevatedButton(
                  onPressed: _isLoading || _premiumService.isPremium
                      ? null
                      : _handlePurchase,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          _premiumService.isPremium
                              ? 'Anda sudah Premium'
                              : 'Beli Premium Sekarang',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
                
                const SizedBox(height: 15),
                
                // Restore Button
                TextButton(
                  onPressed: _isLoading ? null : _handleRestore,
                  child: const Text(
                    'Pulihkan Pembelian',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Terms
                Text(
                  'Dengan membeli, Anda menyetujui syarat dan ketentuan pembelian aplikasi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: Colors.amber.shade700,
              size: 28,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

