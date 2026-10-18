import '../models/funeral.dart';

/// Local stand-in for the backend's funeral matching: which shops fit the
/// patient's preferences, in what order, and the cheapest fitting package.

const _faiths = {'buddhist', 'christian', 'muslim'};

/// Places of worship of another faith are left out; everything else stays,
/// best fit first.
bool fits(Vendor v, FuneralPreferences p) =>
    v.kind != VendorKind.temple ||
    !_faiths.contains(p.religion) ||
    v.tags.contains(p.religion);

int _score(Vendor v, FuneralPreferences p) {
  final wanted = switch (v.kind) {
    VendorKind.temple => <String>{},
    VendorKind.coffin => {p.coffin},
    VendorKind.flower => {p.flowers},
    VendorKind.food => {p.food},
  };
  var score = v.tags.intersection(wanted).length * 2;
  if (p.budget == 'low' && v.tags.contains('budget')) score++;
  if (p.budget == 'premium' && v.tags.contains('premium')) score++;
  // Halal food is not optional for a Muslim funeral.
  if (p.religion == 'muslim' && v.kind == VendorKind.food) {
    score += v.tags.contains('halal') ? 3 : -3;
  }
  return score;
}

/// [vendors] (already with distances) that fit, best fit first; within a
/// fit, the cheapest first on a low budget, else the nearest.
List<Vendor> rankVendors(List<Vendor> vendors, FuneralPreferences p) {
  final kept = vendors.where((v) => fits(v, p)).toList();
  return kept..sort((a, b) {
    final s = _score(b, p) - _score(a, p);
    if (s != 0) return s;
    if (p.budget == 'low') {
      final c = a.price.compareTo(b.price);
      if (c != 0) return c;
    }
    return (a.distanceKm ?? 0).compareTo(b.distanceKm ?? 0);
  });
}

/// Per kind: the best fit, preferring near shops, then the cheapest.
Map<VendorKind, String> budgetPackage(
  List<Vendor> vendors,
  FuneralPreferences p,
) {
  final ranked = rankVendors(vendors, p);
  final picks = <VendorKind, String>{};
  for (final kind in VendorKind.values) {
    final ofKind = ranked.where((v) => v.kind == kind).toList();
    if (ofKind.isEmpty) continue;
    // Fit beats distance (halal food stays halal even if further away);
    // among equal fits, near shops, then the cheapest.
    final best = ofKind
        .map((v) => _score(v, p))
        .reduce((a, b) => a > b ? a : b);
    final fitting = ofKind.where((v) => _score(v, p) == best).toList()
      ..sort((a, b) {
        if (a.isNear != b.isNear) return a.isNear ? -1 : 1;
        return a.price.compareTo(b.price);
      });
    picks[kind] = fitting.first.id;
  }
  return picks;
}
