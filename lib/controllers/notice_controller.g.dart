// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The full text of the notice at [url], downloaded while its page is open.

@ProviderFor(noticeDetail)
final noticeDetailProvider = NoticeDetailFamily._();

/// The full text of the notice at [url], downloaded while its page is open.

final class NoticeDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<NoticeDetail>,
          NoticeDetail,
          FutureOr<NoticeDetail>
        >
    with $FutureModifier<NoticeDetail>, $FutureProvider<NoticeDetail> {
  /// The full text of the notice at [url], downloaded while its page is open.
  NoticeDetailProvider._({
    required NoticeDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'noticeDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$noticeDetailHash();

  @override
  String toString() {
    return r'noticeDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<NoticeDetail> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<NoticeDetail> create(Ref ref) {
    final argument = this.argument as String;
    return noticeDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is NoticeDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$noticeDetailHash() => r'cb73249354e5c62bd2a7b397d105e81434302987';

/// The full text of the notice at [url], downloaded while its page is open.

final class NoticeDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<NoticeDetail>, String> {
  NoticeDetailFamily._()
    : super(
        retry: null,
        name: r'noticeDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The full text of the notice at [url], downloaded while its page is open.

  NoticeDetailProvider call(String url) =>
      NoticeDetailProvider._(argument: url, from: this);

  @override
  String toString() => r'noticeDetailProvider';
}
