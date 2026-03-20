import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/extensions/date_time_extension.dart';
import 'package:semesta/public/extensions/string_extension.dart';
import 'package:semesta/public/functions/custom_toast.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/helpers/params_helper.dart';
import 'package:semesta/src/widgets/main/custom_button.dart';
import 'package:semesta/src/widgets/extra/dated_picker.dart';
import 'package:semesta/src/widgets/extra/d_y.dart';
import 'package:semesta/src/widgets/extra/avatar_editable.dart';
import 'package:semesta/src/widgets/extra/inputable.dart';

class SignUp extends StatefulWidget {
  final ValueChanged<File?>? onInvoke;
  final GlobalKey<FormBuilderState> _key;
  const SignUp(this._key, {super.key, this.onInvoke});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  var _ckpassword = '';
  final _key = 'avatar';
  var _visible = false;
  var _confirm = false;
  final _focus = FocusNode();
  final _uinput = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final form = widget._key;
    return DY(
      spacing: 8,
      crossAlignment: CrossAxisAlignment.center,
      children: [
        _withAction(
          (file, _) => AvatarEditable(
            MediaSource.file(file?.path ?? ''),
            onTap: () => context.imagePicker(_key, editable: false),
          ),
        ),

        Inputable(
          'name',
          maxLength: 50,
          focusNode: _focus,
          icon: Icons.person,
          hint: 'Name cannot be blank',
          inputAction: TextInputAction.next,
          onSubmitted: (_) => context.scope.nextFocus(),
          validator: FormBuilderValidators.compose([
            FormBuilderValidators.required(errorText: 'Name is required'),
            FormBuilderValidators.minLength(
              2,
              errorText: 'Name must be at least 2 characters',
            ),
          ]),
          onChanged: (value) {
            final name = value?.trim() ?? '';
            if (name.length >= 2) {
              final suggestion = name.toUsername;
              if (_uinput.text != suggestion) {
                _uinput.value = _uinput.value.copyWith(
                  text: suggestion,
                  selection: TextSelection.collapsed(offset: suggestion.length),
                  composing: TextRange.empty,
                );
              }
            } else if (name.isEmpty) {
              _uinput.clear();
            }
          },
        ),

        Inputable(
          'uname',
          maxLength: 56,
          label: 'Username',
          controller: _uinput,
          icon: Icons.person_outline,
          hint: 'Username cannot be blank',
          inputAction: TextInputAction.next,
          onSubmitted: (_) => context.scope.nextFocus(),
          validator: FormBuilderValidators.compose([
            FormBuilderValidators.required(errorText: 'Username is required'),
            FormBuilderValidators.minLength(
              2,
              errorText: 'Username must be at least 4 characters',
            ),
          ]),
          onChanged: (value) async {
            final v = value?.trim() ?? '';
            if (v.length >= 2) {
              final exists = await grepo.dataExisting(v);
              if (exists) {
                CustomToast.warning(
                  'Oops',
                  title: 'This username is already taken',
                  autoClose: 4,
                );
              }
            }
          },
        ),

        DatedPicker(
          'birthdate',
          lable: 'Birthdate',
          icon: Icons.date_range,
          inputAction: TextInputAction.next,
          onSubmitted: (_) => context.scope.nextFocus(),
          validator: FormBuilderValidators.compose([
            FormBuilderValidators.required(errorText: 'Birthdate is required'),
            (value) {
              if (value == null) return null; // already handled by 'required'

              if (value.toAge < 13) {
                return 'You must be at least 13 years old';
              }

              return null; // valid
            },
          ]),
        ),
        Inputable(
          'email',
          maxLength: 50,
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
          maxLength: 32,
          obscureText: !_visible,
          icon: Icons.lock_outline_rounded,
          hint: 'Password cannot be blank',
          inputAction: TextInputAction.next,
          onSubmitted: (_) => context.scope.nextFocus(),
          keyboardType: TextInputType.visiblePassword,
          onChanged: (value) {
            setState(() => _ckpassword = value ?? '');

            // Trigger revalidation of confirm when password changes
            form.currentState?.fields['confirm']?.validate();
          },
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

        _withAction(
          (file, _) => Inputable(
            'confirm',
            maxLength: 32,
            icon: Icons.lock_outline_rounded,
            inputAction: TextInputAction.done,
            hint: 'Confirm must be match password',
            onSubmitted: (_) => widget.onInvoke?.call(file),
            keyboardType: TextInputType.visiblePassword,
            obscureText: !_confirm,
            suffix: IconButton(
              icon: Icon(
                _confirm
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: context.hint,
              ),
              onPressed: () => setState(() => _confirm = !_confirm),
            ),
            validator: (val) {
              if (val == null || val.isEmpty) {
                return 'Please confirm your password';
              }

              if (val != _ckpassword) return 'Passwords do not match';

              return null;
            },
          ),
        ),

        const SizedBox(height: 12),

        // Sign Up Button
        _withAction(
          (file, loading) => CustomButton(
            enableShadow: true,
            icon: Icons.create_new_folder,
            label: loading ? 'Signing Up...' : 'Sign Up',
            color: context.secondary,
            onPressed: loading ? null : () => widget.onInvoke?.call(file),
          ),
        ),
      ],
    );
  }

  Widget _withAction(Widget Function(File? file, bool loading) builder) {
    return Obx(() {
      final file = grepo.cacheFor(_key).value;
      final loading = octrl.loading.value;

      return builder(file, loading);
    });
  }

  @override
  void dispose() {
    super.dispose();
    _uinput.clear();
    _ckpassword = '';
    _visible = false;
    _confirm = false;
    grepo.clearFor(_key);
  }
}
