// lib/presentation/screens/login_screen.dart

import 'package:fixli_app/data/repositories/auth_repository.dart';
import 'package:fixli_app/presentation/providers/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:flutter/gestures.dart'; // ✅ För klickbar text
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart'; // ✅ För att öppna mail-appen

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AuthRepository.pendingBanMessage != null) {
        _showBannedDialog(AuthRepository.pendingBanMessage!);
        AuthRepository.pendingBanMessage = null;
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      try {
        await ref.read(authProvider.notifier).login(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
      } catch (e) {
        if (!mounted) return;

        final errorMessage = e.toString();

        if (errorMessage.contains('avstängt') || errorMessage.contains('Fixli-konto')) {
          _showBannedDialog(errorMessage);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage.replaceAll('Exception: ', '')), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  // ✅ UPPDATERAD METOD: Gör e-posten klickbar och fixar mellanslag i mailet
  void _showBannedDialog(String rawMessage) {
    // Rensa bort "Exception:" etc.
    final cleanMessage = rawMessage.replaceAll('Exception: ', '').replaceAll('BannedException: ', '');

    // Dela upp texten vid e-postadressen för att kunna styla den
    final email = "Fixli-konto@outlook.com";
    final parts = cleanMessage.split(email);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Konto avstängt', style: TextStyle(color: Colors.red)),
        content: RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 16, color: Colors.black87), // Grundstil
            children: [
              TextSpan(text: parts[0]), // Texten före e-posten
              TextSpan(
                text: email,
                style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () async {
                    // ✅ HJÄLPFUNKTION: Kodar om mellanslag till %20 istället för +
                    String? encodeQueryParameters(Map<String, String> params) {
                      return params.entries
                          .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
                          .join('&');
                    }

                    // Skapa mail-länken med korrekt kodning
                    final Uri emailLaunchUri = Uri(
                      scheme: 'mailto',
                      path: email,
                      query: encodeQueryParameters({
                        'subject': 'Överklagan av avstängning',
                        'body': 'Hej Support,\n\nJag vill överklaga avstängningen av mitt konto.\n\nMin e-post: ${_emailController.text}\n\nMed vänlig hälsning,'
                      }),
                    );

                    try {
                      await launchUrl(emailLaunchUri);
                    } catch (e) {
                      debugPrint('Kunde inte öppna e-post: $e');
                    }
                  },
              ),
              if (parts.length > 1) TextSpan(text: parts[1]), // Texten efter e-posten (om någon)
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.error != null) {
        String errorMessage = next.error!;

        if (errorMessage.contains('avstängt') || errorMessage.contains('Fixli-konto')) {
          _showBannedDialog(errorMessage);
          return;
        }

        if (errorMessage.contains('Email not confirmed')) {
          errorMessage = 'Du måste bekräfta din e-postadress. Kolla din inkorg.';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
          );
        }
      }
    });

    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Logga in')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset('assets/fixli_logo.png', height: 180),
                const SizedBox(height: 40),
                Text(
                  'Välkommen tillbaka!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'E-post eller Användarnamn'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) => (value?.isEmpty ?? true) ? 'Fyll i din e-post eller ditt namn' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Lösenord'),
                  validator: (value) => (value?.isEmpty ?? true) ? 'Fyll i ditt lösenord' : null,
                ),
                const SizedBox(height: 24),
                if (authState.isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  ElevatedButton(
                    onPressed: _submit,
                    child: const Text('Logga in'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}