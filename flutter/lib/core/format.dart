import 'package:intl/intl.dart';

const _thaiMonths = [
  'ม.ค.',
  'ก.พ.',
  'มี.ค.',
  'เม.ย.',
  'พ.ค.',
  'มิ.ย.',
  'ก.ค.',
  'ส.ค.',
  'ก.ย.',
  'ต.ค.',
  'พ.ย.',
  'ธ.ค.',
];

const _enMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Follows the app language (set by `LocaleNotifier`); Thai is the default.
/// [lang] overrides it for data-layer text built for a specific language.
bool _en([String? lang]) =>
    (lang ?? Intl.defaultLocale ?? 'th').startsWith('en');

/// Asia/Bangkok is a fixed UTC+7 offset (no DST).
DateTime toBangkok(DateTime d) => d.toUtc().add(const Duration(hours: 7));

/// TH: `17 ต.ค. 2569` (Buddhist year). EN: `17 Oct 2026`.
String fmtDate(DateTime? d, {String? lang}) {
  if (d == null) return '—';
  final b = toBangkok(d);
  if (_en(lang)) return '${b.day} ${_enMonths[b.month - 1]} ${b.year}';
  return '${b.day} ${_thaiMonths[b.month - 1]} ${b.year + 543}';
}

/// TH: `17 ต.ค. 2569 09:30 น.` EN: `17 Oct 2026, 09:30`.
String fmtDateTime(DateTime? d, {String? lang}) {
  if (d == null) return '—';
  final b = toBangkok(d);
  final hm =
      '${b.hour.toString().padLeft(2, '0')}:${b.minute.toString().padLeft(2, '0')}';
  return _en(lang)
      ? '${fmtDate(d, lang: lang)}, $hm'
      : '${fmtDate(d, lang: lang)} $hm น.';
}

String fmtBaht(double v) {
  final n = NumberFormat('#,##0', 'en').format(v);
  return _en() ? '฿$n' : '$n บาท';
}

String relativeDays(DateTime d, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final days = DateTime(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime(n.year, n.month, n.day)).inDays;
  if (_en()) {
    if (days == 0) return 'today';
    if (days == 1) return 'tomorrow';
    if (days == -1) return 'yesterday';
    return days > 0 ? 'in $days days' : '${-days} days ago';
  }
  if (days == 0) return 'วันนี้';
  if (days == 1) return 'พรุ่งนี้';
  if (days == -1) return 'เมื่อวาน';
  return days > 0 ? 'อีก $days วัน' : '${-days} วันที่แล้ว';
}
