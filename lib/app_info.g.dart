// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_info.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `main` で読み込んだ値で上書きして渡す。

@ProviderFor(packageInfo)
final packageInfoProvider = PackageInfoProvider._();

/// `main` で読み込んだ値で上書きして渡す。

final class PackageInfoProvider
    extends $FunctionalProvider<PackageInfo, PackageInfo, PackageInfo>
    with $Provider<PackageInfo> {
  /// `main` で読み込んだ値で上書きして渡す。
  PackageInfoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'packageInfoProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$packageInfoHash();

  @$internal
  @override
  $ProviderElement<PackageInfo> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PackageInfo create(Ref ref) {
    return packageInfo(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PackageInfo value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PackageInfo>(value),
    );
  }
}

String _$packageInfoHash() => r'a0a2ab2ba069dfbbec5924c41c359e0d38db3acf';

/// GitHub Releases にある最新バージョン。

@ProviderFor(latestRelease)
final latestReleaseProvider = LatestReleaseProvider._();

/// GitHub Releases にある最新バージョン。

final class LatestReleaseProvider
    extends $FunctionalProvider<AsyncValue<Version>, Version, FutureOr<Version>>
    with $FutureModifier<Version>, $FutureProvider<Version> {
  /// GitHub Releases にある最新バージョン。
  LatestReleaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'latestReleaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$latestReleaseHash();

  @$internal
  @override
  $FutureProviderElement<Version> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Version> create(Ref ref) {
    return latestRelease(ref);
  }
}

String _$latestReleaseHash() => r'390e97cf2c7fd1dd021af36cb2ea523a11a8a85a';

/// インストール中のものより新しいバージョン (無ければ null)。

@ProviderFor(availableUpdate)
final availableUpdateProvider = AvailableUpdateProvider._();

/// インストール中のものより新しいバージョン (無ければ null)。

final class AvailableUpdateProvider
    extends $FunctionalProvider<Version?, Version?, Version?>
    with $Provider<Version?> {
  /// インストール中のものより新しいバージョン (無ければ null)。
  AvailableUpdateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'availableUpdateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$availableUpdateHash();

  @$internal
  @override
  $ProviderElement<Version?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Version? create(Ref ref) {
    return availableUpdate(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Version? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Version?>(value),
    );
  }
}

String _$availableUpdateHash() => r'7e348ff7190570a84e0a956edd40788a41e5328e';
