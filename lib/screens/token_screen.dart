import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:project_practice/services/token_service.dart';

class TokenScreen extends StatefulWidget {
  const TokenScreen({super.key});

  @override
  State<TokenScreen> createState() => _TokenScreenState();
}

class _TokenScreenState extends State<TokenScreen> {
  final _tokenController = TextEditingController();
  final _tokenService = TokenService();
  bool _isLoading = false;

  final List<String> _tokenList = [];
  void _addTokenToList() {
    final code = _tokenController.text.trim();
    if (code.isEmpty) {
      _showSnackBar('Please enter a token code', Colors.redAccent);
      return;
    }
    if (code.length < 20) {
      _showSnackBar('Token must be exactly 20 digits', Colors.orangeAccent);
      return;
    }
    if (_tokenList.contains(code)) {
      _showSnackBar('This token is already in your list', Colors.orangeAccent);
      return;
    }

    setState(() {
      _tokenList.insert(0, code);
      _tokenController.clear();
    });
  }

  Future<void> _handleRedeem(String code, int index) async {
    setState(() => _isLoading = true);

    try {
      String successMessage = await _tokenService.redeemToken(code);

      if (mounted) {
        setState(() {
          _tokenList.removeAt(index);
        });

        _showSuccessDialog(successMessage);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar(
          e.toString().replaceAll('Exception: ', ''),
          Colors.redAccent,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Recharge Token',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter Prepaid Token',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Stage multiple 20-digit recharge vouchers below. Swipe a row to delete it.',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(height: 25),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tokenController,
                    keyboardType: TextInputType.number,
                    maxLength: 20,
                    maxLengthEnforcement: MaxLengthEnforcement.enforced,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(
                      fontSize: 18,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: InputDecoration(
                      hintText: '00000000000000000000',
                      hintStyle: TextStyle(
                        color: Colors.grey[300],
                        letterSpacing: 1.5,
                      ),
                      prefixIcon: const Icon(Icons.bolt, color: Colors.blue),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      counterText: "",
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _addTokenToList,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Icon(Icons.add, size: 28),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            Expanded(
              child: _tokenList.isEmpty
                  ? Center(
                      child: Text(
                        'No tokens staged. Enter a code above.',
                        style: TextStyle(color: Colors.grey[400], fontSize: 15),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _tokenList.length,
                      itemBuilder: (context, index) {
                        final tokenCode = _tokenList[index];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Dismissible(
                            key: Key(tokenCode),
                            direction: DismissDirection.endToStart,
                            onDismissed: (direction) {
                              setState(() {
                                _tokenList.removeAt(index);
                              });
                              _showSnackBar(
                                'Token removed from list',
                                Colors.grey[700]!,
                              );
                            },
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20.0),
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.delete_sweep,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            child: Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.vpn_key_outlined,
                                  color: Colors.blue,
                                ),
                                title: Text(
                                  tokenCode,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                trailing: _isLoading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.blue,
                                        ),
                                      )
                                    : IconButton(
                                        icon: const Icon(
                                          Icons.offline_bolt,
                                          color: Colors.green,
                                          size: 28,
                                        ),
                                        tooltip: 'Redeem Now',
                                        onPressed: () =>
                                            _handleRedeem(tokenCode, index),
                                      ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 10),
            Text('Success', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Awesome',
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
