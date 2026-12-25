/// Danışmanın neye kızıp sevineceği. Arayüzden bağımsız.
enum Verdict { over, better, onTrack, empty, noLimit }

Verdict judge({required int spent, int? limit, required int lastSpent}) {
  if (spent == 0) return Verdict.empty;
  if (limit != null && spent > limit) return Verdict.over;
  if (spent < lastSpent) return Verdict.better;
  return limit == null ? Verdict.noLimit : Verdict.onTrack;
}

/// Gelirin [share] kadarı. Büyük tutarlar 100 birime, küçükler 10 ya da 1
/// birime yuvarlanır; sonuç sıfır olacaksa limit konmaz.
int? defaultLimit(int? income, double share) {
  if (income == null || share <= 0) return null;
  final raw = income * share;
  final step = raw >= 1000000 ? 10000 : (raw >= 100000 ? 1000 : 100);
  final limit = (raw / step).round() * step;
  return limit == 0 ? null : limit;
}

/// Limitini oran olarak en çok aşan kalemin kimliği.
int? worstOver(Iterable<({int id, int spent, int? limit})> items) {
  int? id;
  var worst = 0.0;
  for (final item in items) {
    final limit = item.limit;
    if (limit == null || item.spent <= limit) continue;
    final ratio = limit == 0 ? double.infinity : item.spent / limit;
    if (ratio > worst) {
      worst = ratio;
      id = item.id;
    }
  }
  return id;
}
