enum QualityLevel { good, weak, veryWeak }

class StatsSample {
  const StatsSample({required this.lossPercent, required this.rttMs});

  final double lossPercent;
  final double rttMs;
}

/// One sample per second. A level changes only after [window] samples agree.
QualityLevel evaluateQuality(
  List<StatsSample> samples, {
  QualityLevel previous = QualityLevel.good,
  int window = 5,
}) {
  if (samples.length < window) return previous;
  final recent = samples.sublist(samples.length - window);

  bool all(bool Function(StatsSample s) test) => recent.every(test);

  if (all((s) => s.lossPercent > 15)) return QualityLevel.veryWeak;
  if (all((s) => s.lossPercent > 5 || s.rttMs > 400)) return QualityLevel.weak;
  if (all((s) => s.lossPercent <= 5 && s.rttMs <= 400)) return QualityLevel.good;
  return previous;
}