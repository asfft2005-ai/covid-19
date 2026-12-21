import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:test123/const/const.dart';
import 'package:test123/data/covid_content.dart';

/// Opens the phone dialer for a helpline number.
Future<bool> callHelpline(String number) {
  return launchUrl(Uri(scheme: 'tel', path: number));
}

class InfoScreen extends StatelessWidget {
  const InfoScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.paragraphs,
    this.showHelpline = true,
  });

  final String title;
  final IconData icon;
  final List<String> paragraphs;
  final bool showHelpline;

  Future<void> _call(BuildContext context, String number) async {
    final bool opened = await callHelpline(number);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open the dialer for $number.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        title: Text(title),
      ),
      backgroundColor: const Color(0xFFEEEEEE),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(icon, size: 64, color: kPrimaryColor),
          const SizedBox(height: 16),
          for (final String paragraph in paragraphs) ...[
            Text(
              paragraph,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            const SizedBox(height: 12),
          ],
          if (showHelpline) ...[
            const SizedBox(height: 8),
            const Text(
              'Need help now? Tap a number to call.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: kPrimaryColor,
              ),
            ),
            const SizedBox(height: 8),
            for (final Helpline helpline in kHelplines)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.phone, color: kPrimaryColor),
                  title: Text(helpline.number),
                  subtitle: Text(helpline.label),
                  onTap: () => _call(context, helpline.number),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
