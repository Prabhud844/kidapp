import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'data.dart';

/// Text-to-speech + speech recognition, using the phone's own Google voices.
class Voice extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();

  bool _ttsReady = false;
  bool? _sttOk;
  bool speaking = false;
  bool listening = false;
  double rate = 0.42;
  String lastError = '';

  void Function(String status)? _statusCb;
  void Function()? _errorCb;

  Future<void> init() async {
    if (_ttsReady) return;
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setPitch(1.15);
      await _tts.setVolume(1.0);
    } catch (_) {}
    _ttsReady = true;
  }

  Future<bool> sttAvailable() async {
    if (_sttOk == true) return true;
    try {
      _sttOk = await _stt.initialize(
        onError: (SpeechRecognitionError e) {
          lastError = e.errorMsg;
          _errorCb?.call();
        },
        onStatus: (String s) => _statusCb?.call(s),
      );
    } catch (e) {
      lastError = '$e';
      _sttOk = false;
    }
    return _sttOk ?? false;
  }

  Future<void> say(String lang, String text) async {
    if (text.trim().isEmpty) return;
    await init();
    speaking = true;
    notifyListeners();
    try {
      await _tts.setLanguage(Lang.of(lang).tts);
      final r = (lang == 'zh' || lang == 'hi') ? rate * 0.9 : rate;
      await _tts.setSpeechRate(r);
      await _tts.speak(text);
    } catch (e) {
      lastError = '$e';
    }
    speaking = false;
    notifyListeners();
  }

  Future<void> sayAll(List<Seg> segs) async {
    for (final s in segs) {
      await say(s.lang, s.text);
    }
  }

  /// Listens once. Returns null if the mic/recognizer is unavailable,
  /// '' if nothing was heard, otherwise the recognized text.
  Future<String?> listen(String lang, {int seconds = 6}) async {
    if (!await sttAvailable()) return null;
    final done = Completer<String>();
    var best = '';
    void finish() {
      if (!done.isCompleted) done.complete(best);
    }

    _statusCb = (s) {
      if (s == 'done' || s == 'notListening') {
        Future.delayed(const Duration(milliseconds: 500), finish);
      }
    };
    _errorCb = finish;

    listening = true;
    notifyListeners();
    try {
      await _stt.listen(
        onResult: (SpeechRecognitionResult r) {
          best = r.recognizedWords;
          if (r.finalResult) finish();
        },
        localeId: Lang.of(lang).stt,
        listenFor: Duration(seconds: seconds),
        pauseFor: const Duration(seconds: 3),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.confirmation,
        ),
      );
    } catch (e) {
      lastError = '$e';
      finish();
    }
    final res = await done.future
        .timeout(Duration(seconds: seconds + 4), onTimeout: () => best);
    listening = false;
    notifyListeners();
    try {
      if (_stt.isListening) await _stt.stop();
    } catch (_) {}
    _statusCb = null;
    _errorCb = null;
    return res;
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
    try {
      if (_stt.isListening) await _stt.cancel();
    } catch (_) {}
    speaking = false;
    listening = false;
    notifyListeners();
  }

  Future<bool> ttsHas(String lang) async {
    try {
      final r = await _tts.isLanguageAvailable(Lang.of(lang).tts);
      return r == true || r == 1;
    } catch (_) {
      return false;
    }
  }
}
