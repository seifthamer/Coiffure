import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_input/phone_input_package.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/models/user_profile.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_sheet.dart';
import '../../core/widgets/sb_phone_field.dart';
import '../../core/widgets/sb_text_field.dart';
import '../../core/widgets/sb_toast.dart';
import '../staff/staff_actions.dart';
import 'admin_repository.dart';

Future<void> showAddEmployeeSheet(
  BuildContext context,
  WidgetRef ref, {
  UserProfile? person,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _AddEmployeeSheet(person: person),
  );
}

class _AddEmployeeSheet extends ConsumerStatefulWidget {
  const _AddEmployeeSheet({this.person});

  final UserProfile? person;

  @override
  ConsumerState<_AddEmployeeSheet> createState() => _AddEmployeeSheetState();
}

class _AddEmployeeSheetState extends ConsumerState<_AddEmployeeSheet> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final PhoneController _phone;
  final _password = TextEditingController();
  String? _nameError;
  String? _emailError;
  String? _phoneError;
  String? _passwordError;
  String? _formError;
  bool _obscure = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final person = widget.person;
    _name = TextEditingController(text: person?.fullName ?? '');
    _email = TextEditingController(text: person?.email ?? '');
    _phone = PhoneController(phoneNumberFrom(person?.phone));
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final nameErrorText = nameError(_name.text, l10n);
    final emailErrorText = emailError(_email.text, l10n);
    final phone = tunisiaPhone(_phone.value);
    final phoneErrorText = phone == null ? l10n.invalidPhone : null;
    final editing = widget.person != null;
    final passwordErrorText = !editing || _password.text.isNotEmpty
        ? passwordError(_password.text, l10n)
        : null;
    setState(() {
      _nameError = nameErrorText;
      _emailError = emailErrorText;
      _phoneError = phoneErrorText;
      _passwordError = passwordErrorText;
      _formError = null;
    });
    if (nameErrorText != null ||
        emailErrorText != null ||
        phoneErrorText != null ||
        passwordErrorText != null) {
      return;
    }
    setState(() => _loading = true);
    final person = widget.person;
    final email = _email.text.trim().toLowerCase();
    try {
      if (person == null) {
        await ref
            .read(adminRepositoryProvider)
            .createEmployee(
              fullName: _name.text.trim(),
              email: email,
              phone: phone!,
              password: _password.text,
            );
      } else {
        await ref
            .read(adminRepositoryProvider)
            .updateEmployee(
              person.id,
              fullName: _name.text.trim(),
              email: email,
              phone: phone,
              password: _password.text.isEmpty ? null : _password.text,
            );
      }
      buzz();
      ref.invalidate(teamProvider('pending'));
      ref.invalidate(teamProvider('active'));
      ref.invalidate(teamProvider('disabled'));
      if (!mounted) return;
      if (person == null) {
        showSbToast(context, l10n.employeeAdded, kind: SbToastKind.success);
      }
      Navigator.pop(context);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _formError = apiErrorText(l10n, error));
    } catch (error) {
      if (!mounted) return;
      setState(() => _formError = apiErrorText(l10n, error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return SbSheet(
      title: widget.person == null ? l10n.addEmployee : l10n.editEmployee,
      children: [
          SbTextField(
            controller: _name,
            label: l10n.fullNameLabel,
            errorText: _nameError,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: AppSpace.sm),
          SbTextField(
            controller: _email,
            label: l10n.emailLabel,
            errorText: _emailError,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpace.sm),
          SbPhoneField(
            controller: _phone,
            label: l10n.phoneLabel,
            hint: l10n.phoneHint,
            errorText: _phoneError,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpace.sm),
          SbTextField(
            controller: _password,
            label: widget.person == null
                ? l10n.passwordLabel
                : l10n.passwordOptional,
            hint: l10n.passwordTooShort,
            errorText: _passwordError,
            obscure: _obscure,
            obscureLabel: _obscure ? l10n.showPassword : l10n.hidePassword,
            onToggleObscure: () => setState(() => _obscure = !_obscure),
          ),
          if (_formError != null) ...[
            const SizedBox(height: AppSpace.sm),
            Text(
              _formError!,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.clay),
            ),
          ],
          const SizedBox(height: AppSpace.md),
          SbButton(
            label: l10n.save,
            loading: _loading,
            onPressed: _loading ? null : _submit,
          ),
      ],
    );
  }
}
