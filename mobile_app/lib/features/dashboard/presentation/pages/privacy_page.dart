import 'package:surviwer/core/widgets/async_action_button.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/config/app_config.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Privacy and evidence storage')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SelectableText(
          'Camera and photos\nCamera access is requested when you capture a draft mark. Photo selection uses the device picker. Images, short silent videos, OCR text, confirmed readings, corrections and timestamps form the survey audit evidence.\n\nAccess and sharing\nYour organization processes this information for vessel surveys. Server access follows account role and vessel assignment. Using Share PDF sends the selected report to the recipient or app you choose.\n\nOffline storage\nSurvey records and retained evidence are stored in this app’s private device storage. Credentials are stored using the platform secure-storage service. Android app backup is disabled. Devices used for sensitive surveys should have a screen lock and device encryption enabled. Temporary camera/picker files may also be managed by the operating system.\n\nRetention and deletion\nThe app keeps pending uploads until acknowledgment from the server. Confirmed logout explicitly offers to clear retained device records and media, including pending work. Account deletion requires server acknowledgment. Accounts that own audit records require an administrator retention/deactivation process; server records are not silently erased. Your organization must define and communicate its server retention period.\n\nContact\nContact your assigned administrator for access, correction, retention and account-deletion requests.',
        ),
        const SizedBox(height: 20),
        AsyncTextButton(
          onPressed: () async {
            final uri = Uri.parse(AppConfig.privacyPolicyUrl);
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          },
          child: const Text('Open published privacy information'),
        ),
      ],
    ),
  );
}
