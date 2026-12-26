class SpeedResult {
  final double mbps;
  final double pingMs;
  final int bytes;
  final bool sample;
  const SpeedResult(this.mbps, this.pingMs, this.bytes, {this.sample = false});
}

typedef SpeedTick = void Function(double mbps, double pingMs, double fraction);
