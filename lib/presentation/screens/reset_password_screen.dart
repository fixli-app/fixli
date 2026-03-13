// lib/presentation/screens/reset_password_screen.dart
import 'package:fixli_app/data/repositories/auth_repository.dart';
import 'package:fixli_app/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ResetPasswordScreen extends StatefulWidget {
  final bool isFromProfile;

  const ResetPasswordScreen({super.key, this.isFromProfile = false});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pwd = TextEditingController();
  final _pwd2 = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _pwd.dispose();
    _pwd2.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    try {
      final newPassword = _pwd.text.trim();

      if (widget.isFromProfile) {
        await locator<AuthRepository>().changePasswordInApp(newPassword);
      } else {
        await Supabase.instance.client.auth.updateUser(
          UserAttributes(password: newPassword),
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ditt lösenord har ändrats!'), backgroundColor: Colors.green),
      );

      // ✅ TILLAGD LOGIK: Logga ut användaren oavsett
      // Detta tvingar dem att logga in på nytt med det nya lösenordet.
      await locator<AuthRepository>().logout();

      // Navigeringen till WelcomeScreen hanteras nu automatiskt av
      // vår nya lyssnare i main.dart (eftersom logout() anropades).

    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fel: ${e.message}'), backgroundColor: Colors.red),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ett oväntat fel inträffade'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Byt lösenord')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                if (!widget.isFromProfile)
                  const Text(
                    'Ange ett nytt lösenord för ditt konto.',
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 24),

                TextFormField(
                  controller: _pwd,
                  decoration: const InputDecoration(labelText: 'Nytt lösenord'),
                  obscureText: true,
                  validator: (v) {
                    if ((v ?? '').isEmpty) return 'Fyll i ett lösenord';
                    if ((v ?? '').length < 6) return 'Minst 6 tecken';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pwd2,
                  decoration: const InputDecoration(labelText: 'Bekräfta nytt lösenord'),
                  obscureText: true,
                  validator: (v) {
                    if (v != _pwd.text) return 'Lösenorden matchar inte';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const CircularProgressIndicator()
                        : const Text('Spara nytt lösenord'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}