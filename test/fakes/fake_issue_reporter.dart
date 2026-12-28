import 'package:open_statale/diagnostics/issue_report.dart';
import 'package:open_statale/services/issue_reporter.dart';

/// Records the reports instead of sending them; fails with [failure] if
/// given.
class FakeIssueReporter implements IssueReporter {
  FakeIssueReporter({this.failure});

  final String? failure;
  final sent = <IssueReport>[];

  @override
  Future<SentReport> send(IssueReport report) async {
    if (failure case final message?) throw ReportFailedException(message);
    sent.add(report);
    return const SentReport(
      url: 'https://github.com/paologiua/open-statale/issues/7',
      number: 7,
      duplicate: false,
    );
  }
}
