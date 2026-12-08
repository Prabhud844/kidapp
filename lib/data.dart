import 'package:flutter/material.dart';

/// A language the app can speak / listen in.
class Lang {
  final String code;
  final String nameTa; // how Mimi says the language name in Tamil
  final String label; // shown on screen
  final String badge;
  final String tts; // flutter_tts language tag
  final String stt; // speech_to_text locale id
  final Color color;

  const Lang(this.code, this.nameTa, this.label, this.badge, this.tts, this.stt,
      this.color);

  static const ta = Lang('ta', 'தமிழ்', 'தமிழ்', 'த', 'ta-IN', 'ta_IN',
      Color(0xFFE65100));
  static const en = Lang('en', 'இங்கிலீஷ்', 'English', 'A', 'en-IN', 'en_IN',
      Color(0xFF1565C0));
  static const hi =
      Lang('hi', 'ஹிந்தி', 'हिंदी', 'अ', 'hi-IN', 'hi_IN', Color(0xFF2E7D32));
  static const zh =
      Lang('zh', 'சைனீஸ்', '中文', '中', 'zh-CN', 'zh_CN', Color(0xFFC62828));

  static const learning = [en, hi, zh];
  static const all = [ta, en, hi, zh];

  static Lang of(String code) {
    switch (code) {
      case 'ta':
        return ta;
      case 'hi':
        return hi;
      case 'zh':
        return zh;
      default:
        return en;
    }
  }
}

/// One spoken piece: text in a single language (so the right voice reads it).
class Seg {
  final String lang;
  final String text;
  final String? note; // e.g. pinyin shown under Chinese text
  const Seg(this.lang, this.text, [this.note]);
}

/// One concept taught in all four languages.
class Word {
  final String id;
  final String emoji;
  final String ta;
  final String en;
  final String hi;
  final String zh;
  final String py; // pinyin
  final List<String> alts; // extra accepted answers (e.g. digits)

  const Word(this.id, this.emoji, this.ta, this.en, this.hi, this.zh, this.py,
      [this.alts = const []]);

  String text(String lang) {
    switch (lang) {
      case 'ta':
        return ta;
      case 'hi':
        return hi;
      case 'zh':
        return zh;
      default:
        return en;
    }
  }
}

class Topic {
  final String id;
  final String emoji;
  final String ta;
  final Color color;
  final List<Word> words;
  const Topic(this.id, this.emoji, this.ta, this.color, this.words);
}

const topics = <Topic>[
  Topic('animals', '🐘', 'மிருகங்கள்', Color(0xFFFFCC80), [
    Word('elephant', '🐘', 'யானை', 'Elephant', 'हाथी', '大象', 'dàxiàng'),
    Word('cat', '🐱', 'பூனை', 'Cat', 'बिल्ली', '猫', 'māo'),
    Word('dog', '🐶', 'நாய்', 'Dog', 'कुत्ता', '狗', 'gǒu'),
    Word('cow', '🐄', 'மாடு', 'Cow', 'गाय', '牛', 'niú'),
    Word('lion', '🦁', 'சிங்கம்', 'Lion', 'शेर', '狮子', 'shīzi'),
    Word('monkey', '🐒', 'குரங்கு', 'Monkey', 'बंदर', '猴子', 'hóuzi'),
    Word('fish', '🐟', 'மீன்', 'Fish', 'मछली', '鱼', 'yú'),
    Word('bird', '🐦', 'குருவி', 'Bird', 'चिड़िया', '鸟', 'niǎo'),
    Word('rabbit', '🐰', 'முயல்', 'Rabbit', 'खरगोश', '兔子', 'tùzi'),
    Word('horse', '🐴', 'குதிரை', 'Horse', 'घोड़ा', '马', 'mǎ'),
  ]),
  Topic('fruits', '🍎', 'பழங்கள்', Color(0xFFFFAB91), [
    Word('apple', '🍎', 'ஆப்பிள்', 'Apple', 'सेब', '苹果', 'píngguǒ'),
    Word('banana', '🍌', 'வாழைப்பழம்', 'Banana', 'केला', '香蕉', 'xiāngjiāo'),
    Word('mango', '🥭', 'மாம்பழம்', 'Mango', 'आम', '芒果', 'mángguǒ'),
    Word('orange', '🍊', 'ஆரஞ்சு', 'Orange', 'संतरा', '橙子', 'chéngzi'),
    Word('grapes', '🍇', 'திராட்சை', 'Grapes', 'अंगूर', '葡萄', 'pútáo'),
    Word('watermelon', '🍉', 'தர்பூசணி', 'Watermelon', 'तरबूज', '西瓜',
        'xīguā'),
  ]),
  Topic('colours', '🎨', 'கலர்கள்', Color(0xFFB39DDB), [
    Word('red', '🔴', 'சிவப்பு', 'Red', 'लाल', '红色', 'hóngsè'),
    Word('blue', '🔵', 'நீலம்', 'Blue', 'नीला', '蓝色', 'lánsè'),
    Word('green', '🟢', 'பச்சை', 'Green', 'हरा', '绿色', 'lǜsè'),
    Word('yellow', '🟡', 'மஞ்சள்', 'Yellow', 'पीला', '黄色', 'huángsè'),
    Word('black', '⚫', 'கருப்பு', 'Black', 'काला', '黑色', 'hēisè'),
    Word('white', '⚪', 'வெள்ளை', 'White', 'सफ़ेद', '白色', 'báisè'),
  ]),
  Topic('numbers', '🔢', 'எண்கள்', Color(0xFF80DEEA), [
    Word('one', '1️⃣', 'ஒன்னு', 'One', 'एक', '一', 'yī', ['1']),
    Word('two', '2️⃣', 'ரெண்டு', 'Two', 'दो', '二', 'èr', ['2', '两']),
    Word('three', '3️⃣', 'மூணு', 'Three', 'तीन', '三', 'sān', ['3']),
    Word('four', '4️⃣', 'நாலு', 'Four', 'चार', '四', 'sì', ['4']),
    Word('five', '5️⃣', 'அஞ்சு', 'Five', 'पाँच', '五', 'wǔ', ['5']),
    Word('six', '6️⃣', 'ஆறு', 'Six', 'छह', '六', 'liù', ['6', 'छः']),
    Word('seven', '7️⃣', 'ஏழு', 'Seven', 'सात', '七', 'qī', ['7']),
    Word('eight', '8️⃣', 'எட்டு', 'Eight', 'आठ', '八', 'bā', ['8']),
    Word('nine', '9️⃣', 'ஒம்பது', 'Nine', 'नौ', '九', 'jiǔ', ['9']),
    Word('ten', '🔟', 'பத்து', 'Ten', 'दस', '十', 'shí', ['10']),
  ]),
  Topic('body', '👀', 'உடம்பு', Color(0xFFF8BBD0), [
    Word('eye', '👁️', 'கண்ணு', 'Eye', 'आँख', '眼睛', 'yǎnjing'),
    Word('nose', '👃', 'மூக்கு', 'Nose', 'नाक', '鼻子', 'bízi'),
    Word('ear', '👂', 'காது', 'Ear', 'कान', '耳朵', 'ěrduo'),
    Word('mouth', '👄', 'வாய்', 'Mouth', 'मुँह', '嘴巴', 'zuǐba'),
    Word('hand', '✋', 'கை', 'Hand', 'हाथ', '手', 'shǒu'),
    Word('foot', '🦶', 'கால்', 'Foot', 'पैर', '脚', 'jiǎo'),
  ]),
  Topic('daily', '🥛', 'தினமும்', Color(0xFFA5D6A7), [
    Word('water', '💧', 'தண்ணி', 'Water', 'पानी', '水', 'shuǐ'),
    Word('milk', '🥛', 'பால்', 'Milk', 'दूध', '牛奶', 'niúnǎi'),
    Word('eat', '🍛', 'சாப்பிடு', 'Eat', 'खाना', '吃', 'chī'),
    Word('sleep', '😴', 'தூங்கு', 'Sleep', 'सोना', '睡觉', 'shuìjiào'),
    Word('play', '⚽', 'விளையாடு', 'Play', 'खेलना', '玩', 'wán'),
    Word('hello', '👋', 'வணக்கம்', 'Hello', 'नमस्ते', '你好', 'nǐ hǎo'),
    Word('thanks', '🙏', 'நன்றி', 'Thank you', 'धन्यवाद', '谢谢', 'xièxie',
        ['thanks', 'शुक्रिया']),
  ]),
];

final List<Word> allWords = [for (final t in topics) ...t.words];
