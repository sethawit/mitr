import 'package:sentry_flutter/sentry_flutter.dart';

import 'config/app_config.dart';

/// Runs [app] under Sentry when the build names a DSN, and as is otherwise.
/// The release comes from the package info, which Sentry reads itself.
Future<void> runReportingCrashes(
  AppConfig config,
  Future<void> Function() app,
) async {
  final dsn = config.sentryDsn;
  if (dsn == null) return app();
  await SentryFlutter.init((o) {
    o.dsn = dsn;
    o.environment = config.environment.name;
    o.sendDefaultPii = false;
    o.attachScreenshot = false;
    o.attachViewHierarchy = false;
    o.beforeSend = scrubEvent;
  }, appRunner: app);
}

/// Mitr holds health and end-of-life records, so a report carries only the
/// stack: no request (its body and headers, including the bearer token), no
/// user, and no breadcrumbs, whose routes and URLs name people and records.
SentryEvent scrubEvent(SentryEvent event, Hint hint) {
  event.request = null;
  event.user = null;
  event.breadcrumbs = null;
  return event;
}
