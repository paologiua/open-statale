import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/data/unimi_data_source_provider.dart';

/// Runs [load] on the data source. If the single sign-on has expired, the
/// session is renewed with the saved credentials ("Resta connesso") and
/// [load] runs once more; without them the user goes back to the login. If
/// it can't be renewed for lack of network, that is the error.
Future<T> loadFromSource<T>(
  Ref ref,
  Future<T> Function(UnimiDataSource source) load,
) async {
  final auth = ref.read(authControllerProvider.notifier);
  try {
    return await load(ref.read(unimiDataSourceProvider));
  } on SessionExpiredException {
    if (await auth.renewSession()) {
      try {
        return await load(ref.read(unimiDataSourceProvider));
      } on SessionExpiredException {
        // Expired again at once: give up.
      }
    }
    auth.sessionExpired();
    rethrow;
  }
}
