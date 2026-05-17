import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BalanceNotifier extends ChangeNotifier {
  double _kwh = 0.0;

  double get kwh => _kwh;

  void add(double amount) {
    _kwh += amount;
    notifyListeners();
  }

  void reset() {
    _kwh = 0.0;
    notifyListeners();
  }
}

final balanceNotifier = BalanceNotifier();

class TokenService {
  final _supabase = Supabase.instance.client;

  Future<String> redeemToken(String enteredCode) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception("User not authenticated");
    String cleanCode = enteredCode
        .replaceAll(' ', '')
        .replaceAll(',', '')
        .trim();
    final tokenData = await _supabase
        .from('tokens')
        .select()
        .eq('token_value', cleanCode)
        .maybeSingle();

    if (tokenData == null) {
      throw Exception("This token code does not exist in the system.");
    }

    if (tokenData['is_used'] == true) {
      throw Exception("This token has already been redeemed.");
    }

    final prefix = cleanCode.substring(0, 4);
    final rateData = await _supabase
        .from('token_rates')
        .select('kwh_value')
        .eq('token_pattern', prefix)
        .maybeSingle();

    if (rateData == null) {
      throw Exception(
        "Invalid Token: No energy rate found for prefix '$prefix'.",
      );
    }

    final kwhToAdd = (rateData['kwh_value'] as num).toDouble();

    await _supabase
        .from('tokens')
        .update({'is_used': true, 'user_id': user.id})
        .eq('id', tokenData['id']);

    balanceNotifier.add(kwhToAdd);

    return 'Success! Added $kwhToAdd kWh to your balance.';
  }
}
