// lib/presentation/screens/verify_email_screen.dart
import 'package:flutter/material.dart';

class VerifyEmailScreen extends StatelessWidget {
  final String email;
  const VerifyEmailScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bekräfta din e-post'),
        automaticallyImplyLeading: false, // Ta bort tillbaka-pilen
      ),
      // ✅ KORRIGERING: Lade till 'SingleChildScrollView' och 'Center'
      // för att förhindra overflow på små skärmar.
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/fixli_logo.png', height: 150),
                const SizedBox(height: 24),
                Text(
                  'Kolla din inkorg!',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Vi har skickat en bekräftelselänk till:\n$email',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Klicka på länken i mejlet för att slutföra din registrering. Kom ihåg att kolla din skräppost.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    // Skicka användaren tillbaka till välkomstskärmen
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  child: const Text('Tillbaka till startsidan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}