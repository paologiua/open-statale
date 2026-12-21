import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:open_statale/controllers/source_loader.dart';
import 'package:open_statale/models/uni_event.dart';

part 'events_controller.g.dart';

/// The labs, seminars and other events of the registration service.
@riverpod
Future<List<UniEvent>> events(Ref ref) =>
    loadFromSource(ref, (source) => source.fetchEvents());
