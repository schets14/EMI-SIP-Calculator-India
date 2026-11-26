import 'package:flutter/material.dart';

class AppStrings {
  const AppStrings();

  String get appName => 'EMI SIP Calculator India';
  String get smartMoneyTools => 'Smart money tools';
  String get planAndDecide => 'Plan & decide';
  String get planAndDecideSub => 'Use scenarios before making a money decision';
  String get lowerLoanCost => 'Lower loan cost';
  String get lowerLoanCostSub =>
      'See how prepayment can change interest and tenure';
  String get growSavings => 'Grow savings';
  String get growSavingsSub => 'Estimate SIP and step-up SIP outcomes';
  String get reachGoal => 'Reach a goal';
  String get reachGoalSub => 'Find a monthly amount for your target';
  String get loanEmi => 'Loan EMI';
  String get loanEmiSub => 'EMI, interest & amortization';
  String get settings => 'Settings';
  String get history => 'Calculation history';
  String get historySub => 'View your recent calculations';
  String get favorites => 'Favorites';
  String get favoritesSub => 'Your saved calculators';
  String get privacy => 'Privacy';
  String get privacySub => 'Calculations are performed locally.';
  String get about => 'About EMI SIP Calculator India';
  String get aboutSub => 'Smart financial utilities';
  String get disclaimer =>
      'Financial calculations are estimates for planning and informational purposes. Verify rates, tax rules and product terms with the relevant institution before making decisions.';

  static String translate(BuildContext context, String english) => english;
}
