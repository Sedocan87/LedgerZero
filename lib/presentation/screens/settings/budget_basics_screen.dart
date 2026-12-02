import 'package:flutter/material.dart';
import 'package:ledger_zero/l10n/app_localizations.dart';
import 'package:ledger_zero/presentation/widgets/common/adaptive.dart';

/// The envelope-budgeting explainer (Help > Budgeting basics). It used to
/// be an onboarding step; onboarding now goes straight to the first
/// account.
class BudgetBasicsScreen extends StatelessWidget {
  const BudgetBasicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.budgetBasicsTitle)),
      // A readable column on a wide window, the button below it; the
      // gutters scroll with the text.
      body: SafeArea(
        child: ContentWidthBuilder(
          builder: (context, gutter) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 24 + gutter),
                    child: Column(
                      children: [
                        Icon(
                          Icons.pie_chart,
                          size: 80,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 32),
                        Text(
                          l10n.budgetBasicsHeadline,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          l10n.budgetBasicsBody1,
                          style: const TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.budgetBasicsBody2,
                          style: const TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        _buildTip(
                          context,
                          title: l10n.budgetBasicsTipZeroTitle,
                          description: l10n.budgetBasicsTipZeroBody,
                        ),
                        const SizedBox(height: 16),
                        _buildTip(
                          context,
                          title: l10n.budgetBasicsTipFlexTitle,
                          description: l10n.budgetBasicsTipFlexBody,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24 + gutter),
                  child: ElevatedButton(
                    key: const Key('budgetBasics.done'),
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      l10n.gotIt,
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTip(
    BuildContext context, {
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(description),
        ],
      ),
    );
  }
}
