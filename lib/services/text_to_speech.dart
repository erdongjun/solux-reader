import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  static final TTSService _instance = TTSService._internal();
  factory TTSService() => _instance;
  TTSService._internal();

  FlutterTts? _flutterTts;
  bool _isInitialized = false;
  bool _isSpeaking = false;
  bool _isPaused = false;
  String? _currentText;

  List<String> _availableVoices = [];
  String _selectedVoice = '';
  double _speechRate = 0.5;
  double _pitch = 1.0;
  double _volume = 1.0;

  bool get isSpeaking => _isSpeaking;
  bool get isPaused => _isPaused;
  List<String> get availableVoices => _availableVoices;
  String get selectedVoice => _selectedVoice;
  double get speechRate => _speechRate;
  double get pitch => _pitch;
  double get volume => _volume;

  Future<void> initialize() async {
    if (_isInitialized) return;

    _flutterTts = FlutterTts();

    await _flutterTts!.setSharedInstance(true);
    await _flutterTts!.setLanguage('zh-CN');

    _flutterTts!.setStartHandler(() {
      _isSpeaking = true;
      _isPaused = false;
    });

    _flutterTts!.setCompletionHandler(() {
      _isSpeaking = false;
      _isPaused = false;
    });

    _flutterTts!.setCancelHandler(() {
      _isSpeaking = false;
      _isPaused = false;
    });

    _flutterTts!.setPauseHandler(() {
      _isPaused = true;
    });

    _flutterTts!.setProgressHandler((text, start, end, word) {});

    _isInitialized = true;
    await getVoices();
  }

  Future<void> getVoices() async {
    if (_flutterTts == null) return;

    try {
      final voices = await _flutterTts!.getVoices;
      if (voices != null && voices is List) {
        _availableVoices = voices.map((v) => v['name'] as String).toList();
        if (_availableVoices.isNotEmpty && _selectedVoice.isEmpty) {
          _selectedVoice = _availableVoices[0];
        }
      }
    } catch (e) {
      _availableVoices = [];
    }
  }

  Future<void> speak(String text) async {
    if (!_isInitialized) await initialize();

    if (_flutterTts == null) return;

    await stop();
    _currentText = text;

    await _flutterTts!.setSpeechRate(_speechRate);
    await _flutterTts!.setPitch(_pitch);
    await _flutterTts!.setVolume(_volume);

    if (_selectedVoice.isNotEmpty) {
      await _flutterTts!.setVoice({'name': _selectedVoice});
    }

    await _flutterTts!.speak(text);
    _isSpeaking = true;
    _isPaused = false;
  }

  Future<void> stop() async {
    if (_flutterTts == null) return;
    await _flutterTts!.stop();
    _isSpeaking = false;
    _isPaused = false;
    _currentText = null;
  }

  Future<void> pause() async {
    if (_flutterTts == null) return;
    await _flutterTts!.pause();
    _isPaused = true;
  }

  Future<void> resume() async {
    if (_flutterTts == null || _currentText == null) return;
    await _flutterTts!.speak(_currentText!);
    _isPaused = false;
  }

  Future<void> setVoice(String voice) async {
    _selectedVoice = voice;
    if (_flutterTts != null) {
      await _flutterTts!.setVoice({'name': voice});
    }
  }

  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate.clamp(0.0, 1.0);
    if (_flutterTts != null) {
      await _flutterTts!.setSpeechRate(_speechRate);
    }
  }

  Future<void> setPitch(double pitch) async {
    _pitch = pitch.clamp(0.5, 2.0);
    if (_flutterTts != null) {
      await _flutterTts!.setPitch(_pitch);
    }
  }

  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    if (_flutterTts != null) {
      await _flutterTts!.setVolume(_volume);
    }
  }

  Future<void> dispose() async {
    await stop();
    _isInitialized = false;
    _flutterTts = null;
  }
}
