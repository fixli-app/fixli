// lib/presentation/screens/faq_screen.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// En enkel datamodell för våra FAQ-items
class FaqItem {
  final String question;
  final String answer;
  const FaqItem({required this.question, required this.answer});
}

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  final List<FaqItem> _faqItems = const [
    FaqItem(
        question: 'Vad är Fixli?',
        answer: 'Fixli är en lokal plattform designad för att förenkla vardagen. Här kan du skapa uppdrag när du behöver hjälp med allt från montering och trädgårdsarbete till tekniksupport, eller själv hitta och utföra uppdrag för andra i ditt närområde.'
    ),
    FaqItem(
        question: 'Hur skapar jag ett uppdrag?',
        answer: 'Gå till Hem-skärmen och tryck på plusknappen (+). Fyll i en tydlig titel, en beskrivning, välj plats via kartan och ange vilken ersättning du erbjuder. Du kan även ladda upp en bild för att göra ditt uppdrag tydligare!'
    ),
    FaqItem(
        question: 'Jobbevakning & Notiser',
        answer: 'Vill du inte missa några jobb? Gå till menyn och välj "Jobbevakning". Där ställer du in ett geografiskt område. Så fort ett nytt jobb skapas inom din radie får du en pushnotis direkt i mobilen. Du får även notiser när någon svarar på dina inlägg eller skickar meddelanden.'
    ),
    FaqItem(
        question: 'Hur fungerar Chatt & Kommunikation?',
        answer: 'När du hittat en intressant fixare eller uppdragsgivare kan ni chatta direkt i appen. Detta är det säkraste sättet att stämma av detaljer, tider och pris innan ni ses. Chatten hittar du via pratbubblan i övre högra hörnet.'
    ),
    FaqItem(
        question: 'Forum & Community',
        answer: 'I vårt Forum kan du diskutera allt från återbruk till renoveringstips. Här gäller god ton och hjälpsamhet. Administratörer kan nåla viktig information (t.ex. regler) högst upp i kategorierna. Observera att vissa trådar kan vara låsta för kommentarer om de är av rent informativ karaktär.'
    ),
    FaqItem(
        question: 'Vad är "Utvald Fixare"?',
        answer: 'Utvalda Fixare är verifierade profiler som syns extra tydligt med en egen banner och badge. Som Utvald Fixare får du dessutom automatiska signaler (matchningar) så fort ett uppdrag publiceras som passar din profil, vilket ger dig ett försprång till nya jobb.'
    ),
    FaqItem(
        question: 'Hur fungerar uppdragsflödet?',
        answer: '1. Skapa ett uppdrag (status "Öppen").\n2. Andra användare anmäler intresse.\n3. Du kan starta en chatt med intressanta sökande. I chatten kan ni skapa ett videoavtal där ni muntligen kommer överens. Du kan sedan välja att godkänna eller neka avtalet. Godkänner du det blir avtalet bindande och uppdraget startar automatiskt.\n4. När jobbet är klart markerar du det som "Slutfört".\n5. Både du och Fixaren kan nu betygsätta varandra.'
    ),
    FaqItem(
        question: 'Hur länge är ett uppdrag synligt?',
        answer: 'Ett vanligt uppdrag är synligt i 30 dagar. Utvalda fixare, som hanteras av administratörer, kan vara synliga i upp till 365 dagar.'
    ),
    FaqItem(
        question: 'Hur hanterar jag mina uppdrag?',
        answer: 'Gå till "Min profil" i menyn. Under "Mina upplagda uppdrag" kan du se status på dina uppdrag. Svep ett uppdrag åt vänster för att få fram alternativ för att redigera eller radera det.'
    ),
    FaqItem(
        question: 'Ansvar, Skatter och Lagar',
        answer: 'Fixli är en plattform som förmedlar kontakt. Användarna är själva fullt ansvariga för att följa svenska lagar och regler gällande ersättning, skatter (t.ex. RUT/ROT-avdrag) och eventuella anställningsförhållanden. Vi uppmanar alla att agera ansvarsfullt och tar starkt avstånd från all form av svartarbete.'
    ),
  ];

  Future<void> _launchEmailApp(BuildContext context) async {
    const email = 'Fixli-konto@outlook.com';
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: 'subject=Fråga om Fixli Appen&body=Hej,\n\nJag har en fråga:\n',
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        throw 'Could not launch $emailUri';
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kunde inte öppna e-postappen. Kopiera adressen manuellt: $email'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // 🟢 Ny hjälpfunktion för att öppna webblänkar
  Future<void> _launchUrl(String url, BuildContext context) async {
    final Uri uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch $uri';
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kunde inte öppna länken.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vanliga frågor & Info'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          ..._faqItems.map((item) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 2, // Lite skugga för snyggare djup
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: Text(
                  item.question,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    child: Text(
                      item.answer,
                      style: const TextStyle(height: 1.5, fontSize: 14, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            );
          }), // .toList() behövs ej med spread operator (...) i nyare Dart, men funkar med också.

          const SizedBox(height: 30),
          const Divider(),
          const SizedBox(height: 20),

          Center(
            child: TextButton.icon(
              icon: const Icon(Icons.email_outlined),
              label: const Text('Kontakta oss på Fixli-konto@outlook.com'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.teal,
                textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              onPressed: () => _launchEmailApp(context),
            ),
          ),

          // 🟢 NY SEKTION MED LÄNKAR
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 12),

          // Använder Wrap för att garantera att det aldrig blir pixel overflow i bredd
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 16.0, // Mellanrum mellan länkarna i sidled
              runSpacing: 8.0, // Mellanrum i höjdled om de bryts
              children: [
                TextButton(
                  onPressed: () => _launchUrl('https://subsequent-light-d64.notion.site/Anv-ndarvillkor-f-r-Fixli-2521962d298780b88bcec47e5d7b35a7', context),
                  child: Text('Användarvillkor', style: TextStyle(color: Colors.red.shade700)),
                ),
                TextButton(
                  onPressed: () => _launchUrl('https://subsequent-light-d64.notion.site/Integritetspolicy-f-r-Fixli-2521962d298780a18606c78fedbc9d00', context),
                  child: Text('Integritetspolicy', style: TextStyle(color: Colors.red.shade700)),
                ),
                TextButton(
                  onPressed: () => _launchUrl('https://subsequent-light-d64.notion.site/FAQ-Vanliga-Fr-gor-Svar-f-r-Fixli-2521962d298780e9bfdefe01f72ff224', context),
                  child: Text('FAQ (Webb)', style: TextStyle(color: Colors.red.shade700)),
                ),
              ],
            ),
          ),
          // Extra utrymme längst ner för att det ska se luftigt ut
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}