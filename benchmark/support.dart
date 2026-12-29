void measure(String label, int count, int Function(int) action) {
  int sample(int runs) {
    var checksum = 0;
    for (var index = 0; index < runs; index++) {
      checksum += action(index);
    }
    return checksum;
  }

  var checksum = sample(count ~/ 2);
  final samples = <double>[];
  for (var repetition = 0; repetition < 5; repetition++) {
    final watch = Stopwatch()..start();
    checksum += sample(count);
    watch.stop();
    samples.add(watch.elapsedTicks * 1e9 / watch.frequency / count);
  }
  samples.sort();
  print(
    '$label: ${samples[2].toStringAsFixed(1)} ns/op median of 5 × $count, checksum $checksum',
  );
}
