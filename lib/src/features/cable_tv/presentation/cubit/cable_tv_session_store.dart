import 'package:lazervault/core/cache/session_page_store.dart';
import '../../domain/entities/cable_tv_provider_entity.dart';
import '../../domain/entities/tv_package_entity.dart';

/// What the cable-TV screens already know, kept across opens.
///
/// `CableTVCubit` is a factory registration, so the provider grid and each
/// provider's package list showed a loader on every open over rows the user had
/// just seen, then re-fetched the same catalogue. Both lists live here now so a
/// cubit paints them at once and refreshes behind — the same stale-while-
/// revalidate shape the data-bundles plans use. In memory only (no JSON codecs
/// on the entities); the first open after a cold start still shows a loader.

/// The cable-TV provider catalogue (DSTV, GOtv, Startimes…). One scope.
final SessionPageStore<CableTVProviderEntity> cableProvidersStore =
    SessionPageStore<CableTVProviderEntity>(
  'cable_tv_providers',
  staleAfter: const Duration(minutes: 30),
);

/// A provider's package list, scoped by providerId. A bouquet list changes
/// rarely, so it is still shown well after staleAfter; that flag only tells the
/// cubit to refresh — which it does on every open anyway.
final SessionPageStore<TVPackageEntity> cablePackagesStore =
    SessionPageStore<TVPackageEntity>(
  'cable_tv_packages',
  staleAfter: const Duration(minutes: 30),
);
