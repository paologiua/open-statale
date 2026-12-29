import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/student_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/student_data_view.dart';

/// Says that the portal answered without a part of the student's data, which
/// is not the same as having none. Offers to read it again, to report it and,
/// with [onOpenSite], to look on the site.
class PortalGap extends ConsumerStatefulWidget {
  const PortalGap({
    super.key,
    required this.title,
    required this.message,
    this.onOpenSite,
  });

  final String title;
  final String message;
  final VoidCallback? onOpenSite;

  @override
  ConsumerState<PortalGap> createState() => _PortalGapState();
}

class _PortalGapState extends ConsumerState<PortalGap> {
  var _retrying = false;

  Future<void> _retry() async {
    // The old data stays on screen meanwhile: only the button tells.
    setState(() => _retrying = true);
    await refreshStudent(ref);
    if (mounted) setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) => ErrorState(
    title: widget.title,
    message: widget.message,
    error: ref.watch(studentControllerProvider).value?.problem,
    retrying: _retrying,
    onRetry: _retry,
    siteLabel: widget.onOpenSite == null ? null : 'Vedi sul sito',
    onOpenSite: widget.onOpenSite,
  );
}
