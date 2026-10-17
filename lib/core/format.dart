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

/// Asia/Bangkok is a fixed UTC+7 offset (no DST).
DateTime toBangkok(DateTime d) => d.toUtc().add(const Duration(hours: 7));

/// e.g. `17 ต.ค. 2569` (Buddhist year).
String fmtDate(DateTime? d) {
  if (d == null) return '—';
  final b = toBangkok(d);
  return '${b.day} ${_thaiMonths[b.month - 1]} ${b.year + 543}';
}

/// e.g. `17 ต.ค. 2569 09:30 น.`
String fmtDateTime(DateTime? d) {
  if (d == null) return '—';
  final b = toBangkok(d);
  final hm =
      '${b.hour.toString().padLeft(2, '0')}:${b.minute.toString().padLeft(2, '0')}';
  return '${fmtDate(d)} $hm น.';
}

String fmtBaht(double v) => '${NumberFormat('#,##0').format(v)} บาท';

String relativeDays(DateTime d, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final days = DateTime(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime(n.year, n.month, n.day)).inDays;
  if (days == 0) return 'วันนี้';
  if (days == 1) return 'พรุ่งนี้';
  if (days == -1) return 'เมื่อวาน';
  return days > 0 ? 'อีก $days วัน' : '${-days} วันที่แล้ว';
}
