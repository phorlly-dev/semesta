import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/src/widgets/main/custom_button.dart';
import 'package:semesta/src/widgets/extra/d_y.dart';
import 'package:semesta/src/widgets/extra/inputable.dart';

class SignIn extends StatefulWidget {
  final bool loading;
  final VoidCallback? onInvoke;
  const SignIn({super.key, this.loading = false, this.onInvoke});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  var _visible = false;

  @override
  Widget build(BuildContext context) => DY(
    spacing: 8,
    crossAlignment: CrossAxisAlignment.center,
    children: [
      Inputable(
        'email',
        icon: Icons.email_outlined,
        hint: 'Email cannot be blank',
        inputAction: TextInputAction.next,
        keyboardType: TextInputType.emailAddress,
        onSubmitted: (_) => context.scope.nextFocus(),
        validator: FormBuilderValidators.compose([
          FormBuilderValidators.required(errorText: 'Email is required'),
          FormBuilderValidators.email(errorText: 'Enter a valid email'),
        ]),
      ),

      Inputable(
        'password',
        obscureText: !_visible,
        hint: 'Password cannot be blank',
        icon: Icons.lock_outline_rounded,
        inputAction: TextInputAction.done,
        keyboardType: TextInputType.visiblePassword,
        onSubmitted: (_) => widget.onInvoke?.call(),
        suffix: IconButton(
          icon: Icon(
            _visible
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
          onPressed: () => setState(() => _visible = !_visible),
        ),
        validator: FormBuilderValidators.compose([
          FormBuilderValidators.required(errorText: 'Password is required'),
          FormBuilderValidators.minLength(
            6,
            errorText: 'Password must be at least 6 characters',
          ),
        ]),
      ),
      const SizedBox(height: 12),

      // Sign In Button
      CustomButton(
        enableShadow: true,
        color: context.primary,
        icon: Icons.login_rounded,
        label: widget.loading ? 'Signing In...' : 'Sign In',
        onPressed: widget.onInvoke,
      ),

      const SizedBox(height: 24),
    ],
  );

  @override
  void dispose() {
    _visible = false;
    super.dispose();
  }
}
