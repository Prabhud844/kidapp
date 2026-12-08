import 'dart:math';

import 'data.dart';

/// Everything Mimi says in lessons. Tamil is everyday Kongu (Coimbatore) style:
/// "கண்ணு", "பாக்கலாமுங்க", "செம்ம".
///
/// "stage" moves from Tamil-first (0) to mostly the learning language (2)
/// as the child collects stars in that language.
class Lines {
  static final _r = Random();
  static String _pick(List<String> l) => l[_r.nextInt(l.length)];

  static String call(String name) =>
      name.trim().isEmpty ? 'கண்ணு' : '${name.trim()} கண்ணு';

  static List<Seg> welcome(String name) => [
        Seg('ta',
            'வணக்கம் ${call(name)}! நான் மிமி. இன்னைக்கு என்ன கத்துக்கலாமுங்க? ஒரு படத்த தொடு!'),
      ];

  static List<Seg> intro(Word w, String name, int stage) {
    if (stage >= 2) return [Seg('ta', 'இது ${w.ta}!')];
    return [Seg('ta', '${call(name)}, இது என்ன தெரியுமா? ${w.ta}!')];
  }

  static List<Seg> lead(Lang l, int stage) {
    if (stage == 0) {
      return [
        Seg('ta',
            _pick(['${l.nameTa}ல இத எப்படி சொல்லுவாங்க தெரியுமா? கேளு!', '${l.nameTa}ல சொல்லுவோமா? நல்லா கேளு!']))
      ];
    }
    if (stage == 1) return [Seg('ta', '${l.nameTa}ல?')];
    switch (l.code) {
      case 'hi':
        return const [Seg('hi', 'सुनो!')];
      case 'zh':
        return const [Seg('zh', '听一听!')];
      default:
        return const [Seg('en', 'Listen!')];
    }
  }

  static List<Seg> ask(Lang l, int stage) {
    if (stage < 2) {
      return [Seg('ta', _pick(['இப்போ நீ சொல்லு கண்ணு!', 'நீயும் சொல்லு பாப்போம்!', 'உன் டர்ன், சொல்லு!']))];
    }
    switch (l.code) {
      case 'hi':
        return const [Seg('hi', 'अब तुम बोलो!')];
      case 'zh':
        return const [Seg('zh', '你说一说!')];
      default:
        return const [Seg('en', 'Your turn! Say it!')];
    }
  }

  static List<Seg> praise(Lang l, int stage) {
    final ta = Seg('ta', _pick(['சூப்பர் கண்ணு!', 'செம்ம!', 'அட்டகாசம்!', 'நல்லா சொன்ன!', 'அருமை அருமை!']));
    if (stage < 1) return [ta];
    switch (l.code) {
      case 'hi':
        return [const Seg('hi', 'शाबाश!'), if (stage < 2) ta];
      case 'zh':
        return [const Seg('zh', '真棒!'), if (stage < 2) ta];
      default:
        return [const Seg('en', 'Super!'), if (stage < 2) ta];
    }
  }

  static List<Seg> retry() => [
        Seg('ta', _pick(['பரவாயில்ல கண்ணு, இன்னொரு தடவ சொல்லு!', 'கிட்ட வந்துட்ட! மறுபடி கேளு…'])),
      ];

  static List<Seg> goodTry() => [
        Seg('ta', _pick(['சூப்பர் முயற்சி! இன்னொரு தடவ நல்லா கேட்டுக்கோ.', 'நல்ல முயற்சி கண்ணு! கேட்டுக்கோ.'])),
      ];

  static List<Seg> listenOnly() => const [
        Seg('ta', 'கேட்டுட்டு மனசுக்குள்ள சொல்லிப் பாரு!'),
      ];

  static List<Seg> lessonDone(int stars) => [
        Seg('ta',
            stars > 0 ? 'இன்னைக்கு $stars நட்சத்திரம் வாங்கிட்ட! செம்ம கண்ணு!' : 'நல்லா கேட்ட கண்ணு! நாளைக்கு இன்னும் சொல்லலாம்!'),
      ];

  static List<Seg> bye(String name) => [
        Seg('ta', 'இன்னைக்கு போதும் ${call(name)}. மிமிக்கு தூக்கம் வருது. நாளைக்கு பாக்கலாமுங்க! டாட்டா!'),
      ];

  static List<Seg> talkHello(String name) => [
        Seg('ta',
            'ஹாய் ${call(name)}! எப்படி இருக்க? எதாவது சொல்லு, நான் அதை இங்கிலீஷ், ஹிந்தி, சைனீஸ்ல சொல்லித் தரேன்! மைக் பட்டன அமுக்கு.'),
      ];

  static List<Seg> talkLocked() => const [
        Seg('ta', 'அம்மா அப்பா கிட்ட சொல்லி, மிமிய ஆன் பண்ண சொல்லு கண்ணு!'),
      ];

  static List<Seg> notHeard() => const [
        Seg('ta', 'எனக்கு கேக்கல கண்ணு. கொஞ்சம் சத்தமா சொல்லு!'),
      ];

  static List<Seg> noNet() => const [
        Seg('ta', 'மிமிக்கு இப்போ நெட் கிடைக்கல கண்ணு. அப்புறம் பேசலாம்!'),
      ];

  static List<Seg> noMic() => const [
        Seg('ta', 'மைக் வேலை செய்யல கண்ணு. அம்மா அப்பா கிட்ட காட்டு.'),
      ];
}
