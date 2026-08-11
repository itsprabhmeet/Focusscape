import 'dart:typed_data';
import 'dart:math';
import 'dart:convert';

/// Generates synthetic WAV audio as in-memory data URIs.
/// Web-compatible — no filesystem access needed.
class AudioGenerator {
  static const int _sampleRate = 44100;
  static const int _channels = 1;
  static const int _bitsPerSample = 16;

  static bool _generated = false;
  static final Map<String, String> _audioUris = {};

  /// Generate all ambient and drum sounds. Call once on app startup.
  /// Returns a map of sound IDs to data URIs.
  static Future<Map<String, String>> ensureGenerated() async {
    if (_generated && _audioUris.isNotEmpty) return _audioUris;

    // Generate ambient loops (4 seconds each, they loop)
    _audioUris['rain'] = _toDataUri(_buildWav(_generateRain(4)));
    _audioUris['thunder'] = _toDataUri(_buildWav(_generateThunder(4)));
    _audioUris['cafe'] = _toDataUri(_buildWav(_generateCafe(4)));
    _audioUris['waves'] = _toDataUri(_buildWav(_generateWaves(4)));
    _audioUris['fire'] = _toDataUri(_buildWav(_generateFire(4)));
    _audioUris['wind'] = _toDataUri(_buildWav(_generateWind(4)));
    _audioUris['birds'] = _toDataUri(_buildWav(_generateBirds(4)));
    _audioUris['whitenoise'] = _toDataUri(_buildWav(_generateWhiteNoise(4)));

    // Generate drum samples (short one-shots)
    _audioUris['kick'] = _toDataUri(_buildWav(_generateKick()));
    _audioUris['snare'] = _toDataUri(_buildWav(_generateSnare()));
    _audioUris['hihat'] = _toDataUri(_buildWav(_generateHiHat()));
    _audioUris['clap'] = _toDataUri(_buildWav(_generateClap()));
    _audioUris['tom'] = _toDataUri(_buildWav(_generateTom()));
    _audioUris['rim'] = _toDataUri(_buildWav(_generateRim()));
    _audioUris['perc'] = _toDataUri(_buildWav(_generatePerc()));
    _audioUris['shaker'] = _toDataUri(_buildWav(_generateShaker()));

    _generated = true;
    return _audioUris;
  }

  // ── Ambient Sound Generators ──

  static Float64List _generateRain(int seconds) {
    final rng = Random(42);
    final len = _sampleRate * seconds;
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double sample = (rng.nextDouble() * 2 - 1) * 0.3;
      if (rng.nextInt(2000) == 0) {
        sample += sin(i * 0.15) * 0.5 * exp(-((i % 500) / 100.0));
      }
      data[i] = sample.clamp(-1.0, 1.0);
    }
    return _lowPass(data, 0.15);
  }

  static Float64List _generateThunder(int seconds) {
    final rng = Random(7);
    final len = _sampleRate * seconds;
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double t = i / _sampleRate;
      double sample = sin(2 * pi * 40 * t + sin(2 * pi * 3 * t) * 2) * 0.3;
      sample += (rng.nextDouble() * 2 - 1) * 0.15;
      double env = exp(-((t % 2) - 0.5).abs() * 1.5);
      data[i] = (sample * env).clamp(-1.0, 1.0);
    }
    return _lowPass(data, 0.08);
  }

  static Float64List _generateCafe(int seconds) {
    final rng = Random(13);
    final len = _sampleRate * seconds;
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double sample = (rng.nextDouble() * 2 - 1) * 0.2;
      if (rng.nextInt(5000) == 0) {
        sample += sin(i * 0.4) * 0.3;
      }
      data[i] = sample;
    }
    return _bandPass(data, 0.03, 0.2);
  }

  static Float64List _generateWaves(int seconds) {
    final len = _sampleRate * seconds;
    final rng = Random(21);
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double t = i / _sampleRate;
      double cycle = (sin(2 * pi * 0.12 * t) + 1) / 2;
      double noise = (rng.nextDouble() * 2 - 1) * cycle * 0.4;
      double tone = sin(2 * pi * 80 * t) * cycle * 0.1;
      data[i] = (noise + tone).clamp(-1.0, 1.0);
    }
    return _lowPass(data, 0.12);
  }

  static Float64List _generateFire(int seconds) {
    final rng = Random(33);
    final len = _sampleRate * seconds;
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double sample = (rng.nextDouble() * 2 - 1) * 0.15;
      if (rng.nextInt(800) == 0) {
        sample += (rng.nextDouble() * 2 - 1) * 0.6;
      }
      data[i] = sample;
    }
    return _lowPass(data, 0.25);
  }

  static Float64List _generateWind(int seconds) {
    final rng = Random(55);
    final len = _sampleRate * seconds;
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double t = i / _sampleRate;
      double mod = (sin(2 * pi * 0.07 * t) + 1) / 2;
      double sample = (rng.nextDouble() * 2 - 1) * mod * 0.35;
      data[i] = sample;
    }
    return _bandPass(data, 0.01, 0.15);
  }

  static Float64List _generateBirds(int seconds) {
    final rng = Random(77);
    final len = _sampleRate * seconds;
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double t = i / _sampleRate;
      double sample = 0;
      double chirpPhase = (t * 3.5) % 1.0;
      if (chirpPhase < 0.08) {
        double freq = 2000 + 1500 * sin(chirpPhase * 80);
        sample = sin(2 * pi * freq * t) * 0.25 * (1 - chirpPhase / 0.08);
      }
      sample += (rng.nextDouble() * 2 - 1) * 0.05;
      data[i] = sample.clamp(-1.0, 1.0);
    }
    return data;
  }

  static Float64List _generateWhiteNoise(int seconds) {
    final rng = Random(99);
    final len = _sampleRate * seconds;
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      data[i] = (rng.nextDouble() * 2 - 1) * 0.3;
    }
    return data;
  }

  // ── Drum Sample Generators ──

  static Float64List _generateKick() {
    final len = (_sampleRate * 0.3).round();
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double t = i / _sampleRate;
      double freq = 150 * exp(-t * 15) + 50;
      double env = exp(-t * 10);
      data[i] = (sin(2 * pi * freq * t) * env * 0.9).clamp(-1.0, 1.0);
    }
    return data;
  }

  static Float64List _generateSnare() {
    final rng = Random(1);
    final len = (_sampleRate * 0.2).round();
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double t = i / _sampleRate;
      double env = exp(-t * 18);
      double tone = sin(2 * pi * 200 * t) * 0.4;
      double noise = (rng.nextDouble() * 2 - 1) * 0.6;
      data[i] = ((tone + noise) * env).clamp(-1.0, 1.0);
    }
    return data;
  }

  static Float64List _generateHiHat() {
    final rng = Random(2);
    final len = (_sampleRate * 0.08).round();
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double t = i / _sampleRate;
      double env = exp(-t * 50);
      data[i] = ((rng.nextDouble() * 2 - 1) * env * 0.5).clamp(-1.0, 1.0);
    }
    return _highPass(data, 0.4);
  }

  static Float64List _generateClap() {
    final rng = Random(3);
    final len = (_sampleRate * 0.15).round();
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double t = i / _sampleRate;
      double env = 0;
      for (int b = 0; b < 3; b++) {
        double offset = b * 0.008;
        if (t >= offset) env += exp(-(t - offset) * 35) * 0.4;
      }
      data[i] = ((rng.nextDouble() * 2 - 1) * env).clamp(-1.0, 1.0);
    }
    return _bandPass(data, 0.1, 0.5);
  }

  static Float64List _generateTom() {
    final len = (_sampleRate * 0.3).round();
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double t = i / _sampleRate;
      double freq = 120 * exp(-t * 8) + 80;
      double env = exp(-t * 8);
      data[i] = (sin(2 * pi * freq * t) * env * 0.8).clamp(-1.0, 1.0);
    }
    return data;
  }

  static Float64List _generateRim() {
    final rng = Random(5);
    final len = (_sampleRate * 0.05).round();
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double t = i / _sampleRate;
      double env = exp(-t * 80);
      double tone = sin(2 * pi * 800 * t) * 0.5;
      double noise = (rng.nextDouble() * 2 - 1) * 0.3;
      data[i] = ((tone + noise) * env).clamp(-1.0, 1.0);
    }
    return data;
  }

  static Float64List _generatePerc() {
    final len = (_sampleRate * 0.15).round();
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double t = i / _sampleRate;
      double env = exp(-t * 20);
      double freq = 400 * exp(-t * 10) + 200;
      data[i] = (sin(2 * pi * freq * t) * env * 0.6).clamp(-1.0, 1.0);
    }
    return data;
  }

  static Float64List _generateShaker() {
    final rng = Random(8);
    final len = (_sampleRate * 0.12).round();
    final data = Float64List(len);
    for (int i = 0; i < len; i++) {
      double t = i / _sampleRate;
      double env = sin(pi * t / 0.12) * 0.4;
      data[i] = ((rng.nextDouble() * 2 - 1) * env).clamp(-1.0, 1.0);
    }
    return _highPass(data, 0.3);
  }

  // ── DSP Filters ──

  static Float64List _lowPass(Float64List data, double alpha) {
    final out = Float64List(data.length);
    out[0] = data[0];
    for (int i = 1; i < data.length; i++) {
      out[i] = out[i - 1] + alpha * (data[i] - out[i - 1]);
    }
    return out;
  }

  static Float64List _highPass(Float64List data, double alpha) {
    final lp = _lowPass(data, alpha);
    final out = Float64List(data.length);
    for (int i = 0; i < data.length; i++) {
      out[i] = data[i] - lp[i];
    }
    return out;
  }

  static Float64List _bandPass(Float64List data, double lo, double hi) {
    return _highPass(_lowPass(data, hi), lo);
  }

  // ── WAV Builder (in-memory) ──

  static Uint8List _buildWav(Float64List samples) {
    final numSamples = samples.length;
    final dataSize = numSamples * _channels * (_bitsPerSample ~/ 8);
    final fileSize = 36 + dataSize;

    final buffer = ByteData(44 + dataSize);
    int offset = 0;

    // RIFF header
    buffer.setUint8(offset++, 0x52); // R
    buffer.setUint8(offset++, 0x49); // I
    buffer.setUint8(offset++, 0x46); // F
    buffer.setUint8(offset++, 0x46); // F
    buffer.setUint32(offset, fileSize, Endian.little);
    offset += 4;
    buffer.setUint8(offset++, 0x57); // W
    buffer.setUint8(offset++, 0x41); // A
    buffer.setUint8(offset++, 0x56); // V
    buffer.setUint8(offset++, 0x45); // E

    // fmt chunk
    buffer.setUint8(offset++, 0x66); // f
    buffer.setUint8(offset++, 0x6D); // m
    buffer.setUint8(offset++, 0x74); // t
    buffer.setUint8(offset++, 0x20); // (space)
    buffer.setUint32(offset, 16, Endian.little);
    offset += 4;
    buffer.setUint16(offset, 1, Endian.little); // PCM
    offset += 2;
    buffer.setUint16(offset, _channels, Endian.little);
    offset += 2;
    buffer.setUint32(offset, _sampleRate, Endian.little);
    offset += 4;
    buffer.setUint32(offset, _sampleRate * _channels * (_bitsPerSample ~/ 8), Endian.little);
    offset += 4;
    buffer.setUint16(offset, _channels * (_bitsPerSample ~/ 8), Endian.little);
    offset += 2;
    buffer.setUint16(offset, _bitsPerSample, Endian.little);
    offset += 2;

    // data chunk
    buffer.setUint8(offset++, 0x64); // d
    buffer.setUint8(offset++, 0x61); // a
    buffer.setUint8(offset++, 0x74); // t
    buffer.setUint8(offset++, 0x61); // a
    buffer.setUint32(offset, dataSize, Endian.little);
    offset += 4;

    // Sample data
    for (int i = 0; i < numSamples; i++) {
      int sample = (samples[i] * 32767).round().clamp(-32768, 32767);
      buffer.setInt16(offset, sample, Endian.little);
      offset += 2;
    }

    return buffer.buffer.asUint8List();
  }

  /// Convert WAV bytes to a data URI for use with just_audio.
  static String _toDataUri(Uint8List wavBytes) {
    final b64 = base64Encode(wavBytes);
    return 'data:audio/wav;base64,$b64';
  }
}
