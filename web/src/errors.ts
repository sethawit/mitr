import * as Sentry from '@sentry/react'

// Staff screens show patients' names, wishes and passing notices, so reports
// keep the stack and the page path only.
export function installErrorReporting() {
  const dsn = import.meta.env.VITE_SENTRY_DSN
  if (!dsn) return
  Sentry.init({
    dsn,
    environment: import.meta.env.MODE,
    dataCollection: {
      userInfo: false,
      cookies: false,
      httpHeaders: false,
      httpBodies: [],
      urlQueryParams: false,
    },
    beforeBreadcrumb: () => null,
    beforeSend: scrub,
  })
}

export function scrub<E extends Sentry.ErrorEvent>(event: E): E {
  if (event.request) {
    event.request = { url: event.request.url?.split('?')[0].replace(/\/memorial\/[^/]+/, '/memorial/:slug') }
  }
  delete event.user
  delete event.breadcrumbs
  return event
}
