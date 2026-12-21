import 'package:flutter/widgets.dart';
import 'package:open_statale/services/recaptcha_solver.dart';

/// Answers every reCAPTCHA at once with [token], or gives up when it is null.
class FakeRecaptchaSolver implements RecaptchaSolver {
  FakeRecaptchaSolver({this.token = 'test-token'});

  final String? token;
  int solved = 0;

  @override
  Future<String?> solve(BuildContext context) async {
    solved++;
    return token;
  }
}
