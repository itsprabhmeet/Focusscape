import 'package:flutter/material.dart';
import '../models/sound_layer.dart';
import '../engine/audio_engine.dart';
import '../../../data/ambient_preset_dao.dart';

class AmbientProvider extends ChangeNotifier {
  final AudioEngine _engine = AudioEngine();
  late List<SoundLayer> _layers;
  bool _initialized = false;
  bool _isLoading = true;
  final AmbientPresetDao _presetDao = AmbientPresetDao();

  // Saved presets cache
  List<Map<String, dynamic>> _savedPresets = [];

  AmbientProvider() {
    _layers = SoundLayer.defaultLayers();
    _init();
  }

  List<SoundLayer> get layers => _layers;
  bool get isLoading => _isLoading;
  AudioEngine get engine => _engine;
  List<Map<String, dynamic>> get savedPresets => _savedPresets;

  Future<void> _init() async {
    await _engine.init(_layers);
    await _refreshPresets();
    _isLoading = false;
    _initialized = true;
    notifyListeners();
  }

  void toggleLayer(int index) {
    if (!_initialized) return;
    _layers[index].isActive = !_layers[index].isActive;
    _engine.toggleLayer(_layers[index]);
    notifyListeners();
  }

  void setLayerVolume(int index, double volume) {
    _layers[index].volume = volume;
    if (_layers[index].isActive) {
      _engine.setLayerVolume(_layers[index].id, volume);
    }
    notifyListeners();
  }

  int get activeCount => _layers.where((l) => l.isActive).length;

  List<SoundLayer> get activeLayers => _layers.where((l) => l.isActive).toList();

  // ── Preset persistence ───────────────────────────────────────────

  /// Save the current mixer state as a named preset.
  Future<int> savePreset(String name) async {
    final layerMaps = _layers.map((l) => l.toMap()).toList();
    final id = await _presetDao.savePreset(name: name, layers: layerMaps);
    await _refreshPresets();
    notifyListeners();
    return id;
  }

  /// Load a saved preset and apply it to the mixer.
  Future<void> loadPreset(int presetId) async {
    final data = await _presetDao.loadPreset(presetId);
    if (data == null) return;

    final layerRows = data['layers'] as List<Map<String, dynamic>>;

    for (final layer in _layers) {
      // Find the matching row from the preset
      final match = layerRows.cast<Map<String, dynamic>?>().firstWhere(
            (row) => row?['sound_id'] == layer.id,
            orElse: () => null,
          );
      if (match != null) {
        final wasActive = layer.isActive;
        layer.applyFromMap(match);
        // Sync audio engine state
        if (layer.isActive && !wasActive) {
          _engine.toggleLayer(layer);
        } else if (!layer.isActive && wasActive) {
          _engine.toggleLayer(layer);
        }
        if (layer.isActive) {
          _engine.setLayerVolume(layer.id, layer.volume);
        }
      }
    }
    notifyListeners();
  }

  /// Delete a saved preset.
  Future<void> deletePreset(int presetId) async {
    await _presetDao.deletePreset(presetId);
    await _refreshPresets();
    notifyListeners();
  }

  Future<void> _refreshPresets() async {
    _savedPresets = await _presetDao.getAllPresets();
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }
}
