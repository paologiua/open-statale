import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/student_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/models/student_data.dart';

/// Shows [builder] with the student's data, [loading] while it loads and an
/// error state with retry if it fails. Shared by every flow that shows
/// unimia data.
class StudentDataView extends ConsumerWidget {
  const StudentDataView({
    super.key,
    required this.builder,
    required this.loading,
  });

  final Widget Function(BuildContext context, StudentData data) builder;
  final WidgetBuilder loading;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncValueView(
    value: ref.watch(studentControllerProvider),
    data: builder,
    loading: loading,
    onRetry: () => ref.invalidate(studentControllerProvider),
  );
}

/// Downloads the student's data again.
Future<void> refreshStudent(WidgetRef ref) async {
  try {
    await ref.read(studentControllerProvider.notifier).refresh();
  } catch (_) {
    // StudentDataView shows the error.
  }
}

/// Pull-to-refresh that downloads the student's data again.
class StudentRefresh extends ConsumerWidget {
  const StudentRefresh({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppRefresh(onRefresh: () => refreshStudent(ref), child: child);
}
