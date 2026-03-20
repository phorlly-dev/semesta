import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/src/widgets/extra/d_x.dart';

class AuthFoooter extends StatelessWidget {
  final bool make;
  final VoidCallback? onPressed;
  const AuthFoooter(this.make, {super.key, this.onPressed});

  @override
  Widget build(BuildContext ctx) => DX(
    mainAlignment: MainAxisAlignment.center,
    crossAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        make ? 'Already have an account? ' : "Don't have an account? ",
        style: TextStyle(color: Colors.grey[500], fontWeight: ctx.fw6),
      ),
      TextButton(
        onPressed: onPressed,
        child: Text(
          make ? 'Sign In' : 'Sign Up',
          style: TextStyle(color: Color(0xFF4A9EFF), fontWeight: ctx.fw7),
        ),
      ),
    ],
  );
}
