import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'error_state.dart';

/// Shows [data] once [value] has a value, [loading] (a skeleton of the page)
/// while it loads and an [ErrorState] with retry if it fails.
///
/// During a refresh the previous data stays on screen.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    required this.loading,
    required this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(BuildContext context, T data) data;
  final WidgetBuilder loading;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => value.when(
    skipLoadingOnRefresh: true,
    data: (v) => data(context, v),
    loading: () => loading(context),
    error: (error, _) => ErrorState(onRetry: onRetry, error: error),
  );
}
