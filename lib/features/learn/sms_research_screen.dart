import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/check_page.dart';
import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import 'sms_research_data.dart';

final _years = smsResearchMonths
    .map((month) => month.year)
    .toSet()
    .toList()
    .reversed
    .toList();
final _totalRecords = smsResearchMonths.fold(
  0,
  (total, month) => total + month.records,
);
final _totalSpam = smsResearchMonths.fold(
  0,
  (total, month) => total + month.spam,
);

class SmsResearchScreen extends StatefulWidget {
  const SmsResearchScreen({super.key});

  @override
  State<SmsResearchScreen> createState() => _SmsResearchScreenState();
}

class _SmsResearchScreenState extends State<SmsResearchScreen> {
  int _year = _years.first;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tt = Theme.of(context).textTheme;
    final format = NumberFormat.decimalPattern(l.localeName);
    final material = MaterialLocalizations.of(context);
    final firstMonth = smsResearchMonths.first;
    final lastMonth = smsResearchMonths.last;
    final months = smsResearchMonths
        .where((month) => month.year == _year)
        .toList();
    final chartMax = months.fold(
      1,
      (peak, month) => math.max(peak, month.spam),
    );
    final eligible = months.fold(0, (total, month) => total + month.eligible);
    final indicators = [
      (
        l.smsResearchReward,
        months.fold(0, (total, month) => total + month.reward),
      ),
      (
        l.smsResearchUrgency,
        months.fold(0, (total, month) => total + month.urgency),
      ),
      (
        l.smsResearchAccountSecurity,
        months.fold(0, (total, month) => total + month.accountSecurity),
      ),
      (
        l.smsResearchClickPrompt,
        months.fold(0, (total, month) => total + month.clickPrompt),
      ),
    ];

    return Scaffold(
      backgroundColor: UsisaColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PageBar(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                children: [
                  BackLink(l.backToLearn),
                  const SizedBox(height: 16),
                  Semantics(
                    header: true,
                    child: Text(l.smsResearchTitle, style: tt.headlineLarge),
                  ),
                  const SizedBox(height: 8),
                  Text(l.smsResearchTeaser, style: tt.bodyLarge),
                  const SizedBox(height: 16),
                  Text(
                    l.smsResearchTotals(
                      format.format(_totalRecords),
                      format.format(_totalSpam),
                    ),
                    style: tt.titleMedium,
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: DropdownMenu<int>(
                      key: const ValueKey('sms-research-year'),
                      label: Text(l.smsResearchYear),
                      initialSelection: _year,
                      dropdownMenuEntries: [
                        for (final year in _years)
                          DropdownMenuEntry(
                            value: year,
                            label: material.formatYear(DateTime(year)),
                          ),
                      ],
                      onSelected: (value) {
                        if (value != null) setState(() => _year = value);
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    header: true,
                    child: Text(l.smsResearchMonthly, style: tt.titleLarge),
                  ),
                  const SizedBox(height: 12),
                  for (final month in months)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Semantics(
                        container: true,
                        label:
                            '${material.formatMonthYear(DateTime(month.year, month.month))}, ${format.format(month.spam)}',
                        excludeSemantics: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    material.formatMonthYear(
                                      DateTime(month.year, month.month),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(format.format(month.spam)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: month.spam / chartMax,
                              color: UsisaColors.primary,
                              backgroundColor: UsisaColors.hairline,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Semantics(
                    header: true,
                    child: Text(l.smsResearchIndicators, style: tt.titleLarge),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    eligible == 0
                        ? l.smsResearchNoText
                        : l.smsResearchEligible(
                            format.format(eligible),
                            material.formatYear(DateTime(_year)),
                          ),
                  ),
                  if (eligible > 0)
                    for (final (label, count) in indicators)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(
                          children: [
                            Expanded(child: Text(label)),
                            const SizedBox(width: 12),
                            Text(format.format(count), style: tt.titleSmall),
                          ],
                        ),
                      ),
                  const SizedBox(height: 20),
                  Text(
                    l.smsResearchLimits(
                      material.formatMonthYear(
                        DateTime(firstMonth.year, firstMonth.month),
                      ),
                      material.formatMonthYear(
                        DateTime(lastMonth.year, lastMonth.month),
                      ),
                    ),
                    style: tt.bodySmall?.copyWith(color: UsisaColors.inkMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
