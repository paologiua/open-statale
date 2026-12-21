import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:open_statale/data/scraping/scraping_unimi_data_source.dart';
import 'package:open_statale/data/unimi_data_source.dart';

part 'unimi_data_source_provider.g.dart';

/// The single place where the data source implementation is chosen.
/// Swap [ScrapingUnimiDataSource] for an API-based one here.
@Riverpod(keepAlive: true)
UnimiDataSource unimiDataSource(Ref ref) => ScrapingUnimiDataSource();
