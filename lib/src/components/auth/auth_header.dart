import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/src/widgets/extra/d_y.dart';

class AuthHeader extends StatelessWidget {
  final bool make;
  const AuthHeader(this.make, {super.key});

  @override
  Widget build(BuildContext ctx) => DY(
    crossAlignment: CrossAxisAlignment.center,
    children: [
      Icon(Icons.lock_outline, size: 80, color: const Color(0xFF4A9EFF)),
      const SizedBox(height: 8),

      Text(
        make ? 'Create account' : 'Welcome back',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 28, fontWeight: ctx.fw7),
      ),

      Text(
        make ? 'Sign up to get started' : 'Sign in to continue',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          color: Colors.grey[600],
          fontWeight: ctx.fw5,
        ),
      ),
    ],
  );
}
