// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'upload_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(UploadNotifier)
final uploadProvider = UploadNotifierProvider._();

final class UploadNotifierProvider
    extends $NotifierProvider<UploadNotifier, UploadState> {
  UploadNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'uploadProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$uploadNotifierHash();

  @$internal
  @override
  UploadNotifier create() => UploadNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UploadState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UploadState>(value),
    );
  }
}

String _$uploadNotifierHash() => r'c127d31b3134b426789d386f9445c9a12058473d';

abstract class _$UploadNotifier extends $Notifier<UploadState> {
  UploadState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<UploadState, UploadState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<UploadState, UploadState>,
              UploadState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
