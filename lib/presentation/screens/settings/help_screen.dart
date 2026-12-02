import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger_zero/core/constants/app_links.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/screens/settings/external_links.dart';
import 'package:ledger_zero/presentation/screens/settings/widgets/centered_list_view.dart';

class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.helpAndSupport)),
      body: CenteredListView(
        children: [
          ListTile(
            leading: const Icon(Icons.question_answer),
            title: Text(l10n.faq),
            subtitle: Text(l10n.faqSubtitle),
            onTap: () {
              context.pushNamed('faq');
            },
          ),
          ListTile(
            key: const Key('help.budgetBasics'),
            leading: const Icon(Icons.pie_chart),
            title: Text(l10n.budgetBasicsTitle),
            subtitle: Text(l10n.budgetBasicsSubtitle),
            onTap: () {
              context.pushNamed('budget-basics');
            },
          ),
          ListTile(
            leading: const Icon(Icons.book),
            title: Text(l10n.userGuide),
            subtitle: Text(l10n.userGuideSubtitle),
            onTap: () {
              context.pushNamed('user-guide');
            },
          ),
          const Divider(),
          ListTile(
            key: const Key('help.contactSupport'),
            leading: const Icon(Icons.email),
            title: Text(l10n.contactSupport),
            subtitle: const Text(AppLinks.supportEmail),
            onTap: () => contactSupport(context, ref),
          ),
        ],
      ),
    );
  }
}
