import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

void main() => runApp(const KidzWorldApp());

const Color navy = Color(0xFF263B69);
const Color yellow = Color(0xFFFFB938);
const Color mint = Color(0xFF43C6AC);
const Color pink = Color(0xFFFF7185);
const Color purple = Color(0xFF8C78D9);
const Color cream = Color(0xFFFFF1D9);
const Color ink = Color(0xFF24324B);

/// Localised string from a JSON {"ar": ..., "en": ...} map.
String loc(Map<String, dynamic>? m, bool en, String fallbackAr, String fallbackEn) {
  if (m == null) return en ? fallbackEn : fallbackAr;
  final v = m[en ? 'en' : 'ar'];
  if (v is String && v.isNotEmpty) return v;
  return en ? fallbackEn : fallbackAr;
}

String tr(bool en, String ar, String eng) => en ? eng : ar;

/// Content loaded from assets/content/content_bilingual.json, with
/// hard-coded fallbacks identical to the JSON so the app still works
/// if the asset cannot be read (e.g. in a test environment).
class ContentData {
  final List<Map<String, dynamic>> characters;
  final List<Map<String, dynamic>> lessons;
  final List<Map<String, dynamic>> stories;
  final List<String> safetyAr;
  final List<String> safetyEn;
  const ContentData({
    required this.characters,
    required this.lessons,
    required this.stories,
    required this.safetyAr,
    required this.safetyEn,
  });

  static const fallback = ContentData(
    characters: [
      {'id': 'lulu', 'name': {'ar': 'لولو', 'en': 'Lulu'}, 'species': {'ar': 'أسد', 'en': 'Lion'}, 'role': {'ar': 'الشجاعة والقيادة', 'en': 'Courage and leadership'}},
      {'id': 'mimi', 'name': {'ar': 'ميمي', 'en': 'Mimi'}, 'species': {'ar': 'أرنب', 'en': 'Rabbit'}, 'role': {'ar': 'اللطف والتعاون', 'en': 'Kindness and teamwork'}},
      {'id': 'zuzu', 'name': {'ar': 'زوزو', 'en': 'Zuzu'}, 'species': {'ar': 'بومة', 'en': 'Owl'}, 'role': {'ar': 'حب المعرفة', 'en': 'Curiosity and learning'}},
      {'id': 'bunduq', 'name': {'ar': 'بندق', 'en': 'Bunduq'}, 'species': {'ar': 'دب', 'en': 'Bear'}, 'role': {'ar': 'الصبر والمثابرة', 'en': 'Patience and persistence'}},
    ],
    lessons: [
      {'id': 'ar_letters_01', 'section': 'letters', 'title': {'ar': 'حرف الألف', 'en': 'Letter A'}, 'body': {'ar': 'أ مثل أسد 🦁. انطق الحرف بصوت واضح، ثم ابحث عن أشياء أخرى تبدأ به.', 'en': 'A is for Apple 🍎. Say the sound clearly, then find other words that begin with A.'}},
      {'id': 'science_plant_01', 'section': 'science', 'title': {'ar': 'كيف ينمو النبات؟', 'en': 'How Does a Plant Grow?'}, 'body': {'ar': 'يحتاج النبات إلى الماء والهواء وضوء الشمس لينمو. راقب نبتة صغيرة كل يوم.', 'en': 'A plant needs water, air and sunlight to grow. Observe a small plant every day.'}},
      {'id': 'value_honesty_01', 'section': 'islamic_values', 'title': {'ar': 'الصدق', 'en': 'Honesty'}, 'body': {'ar': 'الصدق أن نقول الحقيقة ونحافظ على الأمانة. الصدق يبني الثقة بيننا.', 'en': 'Honesty means telling the truth and being trustworthy. It helps people trust one another.'}},
    ],
    stories: [
      {'id': 'story_lulu', 'title': {'ar': 'لولو والأمانة', 'en': 'Lulu and Honesty'}, 'summary': {'ar': 'تعلم لولو أن يعيد الشيء إلى صاحبه.', 'en': 'Lulu learns to return what belongs to others.'}},
      {'id': 'story_mimi', 'title': {'ar': 'ميمي والصديق الجديد', 'en': 'Mimi’s New Friend'}, 'summary': {'ar': 'كيف نرحب بالآخرين ونحترم اختلافهم.', 'en': 'How to welcome others and respect differences.'}},
      {'id': 'story_zuzu', 'title': {'ar': 'زوزو يحب القراءة', 'en': 'Zuzu Loves Reading'}, 'summary': {'ar': 'قصة صغيرة عن حب المعرفة.', 'en': 'A little story about loving knowledge.'}},
      {'id': 'story_bunduq', 'title': {'ar': 'بندق يتعلم الصبر', 'en': 'Bunduq Learns Patience'}, 'summary': {'ar': 'كل شيء جميل يحتاج وقتاً ومحاولة.', 'en': 'Good things take time and practice.'}},
    ],
    safetyAr: [
      'لا توجد دردشة بين الأطفال في النسخة الأولى.',
      'لا توجد مشاركة عامة أو ملفات شخصية للأطفال.',
      'لا تجمع النسخة التجريبية بيانات شخصية.',
      'ينبغي إشراف ولي الأمر على استخدام الطفل.',
    ],
    safetyEn: [
      'No child-to-child chat in the first release.',
      'No public sharing or child profiles.',
      'The demo does not collect personal data.',
      'Parent or guardian supervision is recommended.',
    ],
  );

  factory ContentData.fromJson(Map<String, dynamic> j) {
    List<Map<String, dynamic>> list(String key) =>
        ((j[key] as List?) ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final safety = j['safety'] as Map<String, dynamic>?;
    return ContentData(
      characters: list('characters').isEmpty ? fallback.characters : list('characters'),
      lessons: list('lessons').isEmpty ? fallback.lessons : list('lessons'),
      stories: list('stories').isEmpty ? fallback.stories : list('stories'),
      safetyAr: ((safety?['ar'] as List?) ?? []).map((e) => e.toString()).toList(),
      safetyEn: ((safety?['en'] as List?) ?? []).map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic>? lessonById(String id) {
    for (final l in lessons) {
      if (l['id'] == id) return l;
    }
    return null;
  }
}

/// Full short story texts (bilingual), each ending in a positive value.
/// The JSON only stores summaries, so the full text lives here, in the
/// same characters, values and tone as the specification.
const Map<String, Map<String, String>> storyTexts = {
  'story_lulu': {
    'ar': 'في يومٍ مشمس، وجد لولو الأسد كرةً حمراء جميلة في الحديقة.\n\nفرح لولو بالكرة، لكنه تذكّر أن الكرة ليست له، فقال: «يجب أن أبحث عن صاحبها».\n\nسأل لولو أصدقاءه، حتى وجد صديقه الصغير الذي فقد كرته، فأعادها إليه بابتسامة.\n\nفرح الصديق كثيراً، وشكر لولو وقال: «أنت صديق أمين!»\n\nتعلّم لولو أن الأمانة تجعلنا محبوبين، وأن إعادة الشيء إلى صاحبه خُلقٌ جميل. 🌟',
    'en': 'On a sunny day, Lulu the lion found a beautiful red ball in the garden.\n\nLulu was happy, but he remembered the ball was not his, so he said: “I must find its owner.”\n\nHe asked his friends until he found the little friend who had lost his ball, and he returned it with a smile.\n\nHis friend was so happy and said: “You are an honest friend!”\n\nLulu learned that honesty makes us loved, and returning things to their owners is a beautiful value. 🌟',
  },
  'story_mimi': {
    'ar': 'انتقل أرنبٌ جديد إلى الغابة، وكان اسمه رامي، ولم يعرف أحداً.\n\nرحّبت به ميمي الأرنب وقالت: «أهلاً بك! هل تلعب معنا؟»\n\nلعب رامي مع ميمي وأصدقائها، وتعلّم ألعاباً جديدة، وضحك الجميع معاً.\n\nفي نهاية اليوم قال رامي: «شكراً يا ميمي، أنتِ جعلتِ يومي جميلاً».\n\nتعلّمت ميمي أن الترحيب بالآخرين واحترام اختلافهم يجعل العالم أجمل. 🌟',
    'en': 'A new rabbit moved to the forest. His name was Rami, and he knew nobody.\n\nMimi the rabbit welcomed him and said: “Welcome! Will you play with us?”\n\nRami played with Mimi and her friends, learned new games, and everyone laughed together.\n\nAt the end of the day Rami said: “Thank you, Mimi, you made my day beautiful.”\n\nMimi learned that welcoming others and respecting differences makes the world better. 🌟',
  },
  'story_zuzu': {
    'ar': 'كان زوزو البومة يحب القراءة كثيراً، وكان يقرأ كل ليلة قبل النوم.\n\nفي يومٍ سأله أصدقاؤه: «لماذا تقرأ كل يوم يا زوزو؟»\n\nأجاب زوزو: «الكتب تأخذني إلى عوالم جديدة، وتعلّمني أشياء رائعة!»\n\nقرأ زوزو لأصدقائه قصةً عن النجوم، فأحبّوا القراءة مثله.\n\nتعلّم الجميع أن حب المعرفة يفتح لنا أبواباً كثيرة، وأن القراءة مغامرة جميلة. 🌟',
    'en': 'Zuzu the owl loved reading very much, and he read every night before bed.\n\nOne day his friends asked: “Why do you read every day, Zuzu?”\n\nZuzu answered: “Books take me to new worlds and teach me wonderful things!”\n\nZuzu read his friends a story about the stars, and they loved reading just like him.\n\nEveryone learned that loving knowledge opens many doors, and reading is a beautiful adventure. 🌟',
  },
  'story_bunduq': {
    'ar': 'أراد بندق الدب أن يزرع شجرة تفاح، فزرع بذرةً صغيرة في حديقته.\n\nسقى بندق البذرة كل يوم، وانتظر وانتظر، لكن الشجرة لم تكبر بسرعة.\n\nقال بندق: «لن أستسلم! سأستمر في السقي والعناية».\n\nبعد وقتٍ طويل، نمت الشجرة وأثمرت تفاحاً لذيذاً، ففرح بندق وأطعم أصدقاءه.\n\nتعلّم بندق أن الصبر والمثابرة يجعلان أحلامنا تتحقق، وأن كل شيء جميل يحتاج وقتاً. 🌟',
    'en': 'Bunduq the bear wanted to plant an apple tree, so he planted a small seed in his garden.\n\nBunduq watered the seed every day and waited and waited, but the tree did not grow quickly.\n\nBunduq said: “I will not give up! I will keep watering and caring for it.”\n\nAfter a long time, the tree grew and gave delicious apples, and Bunduq happily shared them with his friends.\n\nBunduq learned that patience and persistence make our dreams come true, and that every good thing takes time. 🌟',
  },
};

/// 3D character art (PNG/JPG) + emoji fallback for each character id.
const Map<String, (String, String)> characterArt = {
  'lulu': ('assets/characters/lulu_lion_3d.png', '🦁'),
  'mimi': ('assets/characters/mimi_rabbit_3d.png', '🐰'),
  'zuzu': ('assets/characters/zuzu_owl_3d.jpg', '🦉'),
  'bunduq': ('assets/characters/bunduq_bear_3d.png', '🐻'),
};

String ageGroupLabel(bool en, int age) {
  if (age <= 5) return tr(en, '٣–٥ سنوات: حروف وألوان وعدّ', 'Ages 3–5: letters, colours and counting');
  if (age <= 8) return tr(en, '٦–٨ سنوات: قراءة وجمع وعلوم', 'Ages 6–8: reading, adding and science');
  return tr(en, '٩–١٢ سنة: مفردات ومسائل ومشاريع', 'Ages 9–12: words, puzzles and projects');
}

class KidzWorldApp extends StatefulWidget {
  const KidzWorldApp({super.key});
  @override
  State<KidzWorldApp> createState() => _KidzWorldAppState();
}

class _KidzWorldAppState extends State<KidzWorldApp> {
  bool english = false;
  int age = 6;
  int stars = 0;
  ContentData content = ContentData.fallback;

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  Future<void> _loadContent() async {
    try {
      final raw = await rootBundle.loadString('assets/content/content_bilingual.json');
      final data = ContentData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (mounted) setState(() => content = data);
    } catch (_) {
      // Fallback content (identical to the JSON) is already in use.
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'KIDZ WORLD',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: cream,
          colorScheme: ColorScheme.fromSeed(seedColor: navy, primary: navy, secondary: yellow),
          fontFamily: 'Arial',
        ),
        home: MainShell(
          english: english,
          age: age,
          stars: stars,
          content: content,
          onLanguage: () => setState(() => english = !english),
          onAge: (v) => setState(() => age = v),
          onEarnStar: () => setState(() => stars += 1),
        ),
      );
}

class MainShell extends StatefulWidget {
  final bool english;
  final int age;
  final int stars;
  final ContentData content;
  final VoidCallback onLanguage;
  final ValueChanged<int> onAge;
  final VoidCallback onEarnStar;
  const MainShell({
    super.key,
    required this.english,
    required this.age,
    required this.stars,
    required this.content,
    required this.onLanguage,
    required this.onAge,
    required this.onEarnStar,
  });
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selected = 0;
  @override
  Widget build(BuildContext context) {
    final en = widget.english;
    final screens = [
      HomeScreen(en: en, age: widget.age, stars: widget.stars, content: widget.content, onAge: widget.onAge, onEarnStar: widget.onEarnStar),
      ExploreScreen(en: en, content: widget.content),
      StoriesScreen(en: en, content: widget.content),
      ParentsScreen(en: en, content: widget.content),
    ];
    return Directionality(
      textDirection: en ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(children: [
                ClipOval(
                  child: Container(
                    width: 44,
                    height: 44,
                    color: navy,
                    child: SvgPicture.asset(
                      'assets/icons/app_mark.svg',
                      width: 44,
                      height: 44,
                      placeholderBuilder: (_) => const Text('🌟', style: TextStyle(fontSize: 24)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('KIDZ WORLD', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: navy, letterSpacing: 1)),
                    Text(tr(en, 'عالم مليان تعلُّم ومرح', 'A world full of learning and fun'), style: const TextStyle(fontSize: 11, color: ink)),
                  ]),
                ),
                IconButton(onPressed: widget.onLanguage, icon: const Icon(Icons.language, color: navy)),
                TextButton(onPressed: widget.onLanguage, child: Text(en ? 'عربي' : 'EN')),
              ]),
            ),
            Expanded(child: IndexedStack(index: selected, children: screens)),
          ]),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selected,
          onDestinationSelected: (v) => setState(() => selected = v),
          backgroundColor: Colors.white,
          indicatorColor: yellow.withOpacity(.35),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.home_rounded), label: tr(en, 'الرئيسية', 'Home')),
            NavigationDestination(icon: const Icon(Icons.explore_rounded), label: tr(en, 'اكتشف', 'Explore')),
            NavigationDestination(icon: const Icon(Icons.auto_stories_rounded), label: tr(en, 'القصص', 'Stories')),
            NavigationDestination(icon: const Icon(Icons.family_restroom_rounded), label: tr(en, 'للأهل', 'Parents')),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final bool en;
  final int age;
  final int stars;
  final ContentData content;
  final ValueChanged<int> onAge;
  final VoidCallback onEarnStar;
  const HomeScreen({super.key, required this.en, required this.age, required this.stars, required this.content, required this.onAge, required this.onEarnStar});

  @override
  Widget build(BuildContext context) {
    final lettersLesson = content.lessonById('ar_letters_01');
    final scienceLesson = content.lessonById('science_plant_01');
    final valueLesson = content.lessonById('value_honesty_01');
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 22), children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [navy, Color(0xFF526BA6)]),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: navy.withOpacity(.18), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr(en, 'أهلاً يا بطل! 👋', 'Hey, superstar! 👋'), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text(tr(en, 'جاهز نلعب ونتعلم حاجة جديدة؟', 'Ready to play and learn something new?'), style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 14),
          Row(
            children: content.characters.map((c) {
              final id = (c['id'] as String?) ?? 'lulu';
              final art = characterArt[id] ?? characterArt['lulu']!;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: MascotChip(asset: art.$1, emoji: art.$2, name: loc(c['name'] as Map<String, dynamic>?, en, 'صديق', 'Friend')),
                ),
              );
            }).toList(),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: Text(tr(en, 'اختار عمرك', 'Choose your age'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ink))),
        DropdownButton<int>(
          value: age,
          items: [3, 4, 5, 6, 7, 8, 9, 10, 11, 12].map((v) => DropdownMenuItem(value: v, child: Text('$v'))).toList(),
          onChanged: (v) {
            if (v != null) onAge(v);
          },
        ),
      ]),
      Text(ageGroupLabel(en, age), style: const TextStyle(color: Colors.black54, fontSize: 13)),
      const SizedBox(height: 12),
      Text(tr(en, 'مغامراتك النهارده', "Today's adventures"), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ink)),
      const SizedBox(height: 10),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.1,
        children: [
          FeatureCard(
            emoji: '🔤',
            title: loc(lettersLesson?['title'] as Map<String, dynamic>?, en, 'الحروف والكلمات', 'Letters & Words'),
            subtitle: tr(en, 'اتعلم كل يوم', 'Learn every day'),
            color: mint,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LettersScreen(en: en))),
          ),
          FeatureCard(
            emoji: '🧩',
            title: tr(en, 'ألعاب الذكاء', 'Brain Games'),
            subtitle: tr(en, 'فكّر واكتشف', 'Think & discover'),
            color: yellow,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(en: en, onEarnStar: onEarnStar))),
          ),
          FeatureCard(
            emoji: '➕',
            title: tr(en, 'لعبة الأرقام', 'Number Game'),
            subtitle: tr(en, 'عدّ واجمع', 'Count and add'),
            color: yellow,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MathGameScreen(en: en, onEarnStar: onEarnStar))),
          ),
          FeatureCard(
            emoji: '🔬',
            title: loc(scienceLesson?['title'] as Map<String, dynamic>?, en, 'عالم العلوم', 'Science Lab'),
            subtitle: tr(en, 'اكتشافات ممتعة', 'Fun discoveries'),
            color: purple,
            onTap: () => openLesson(
              context,
              en,
              loc(scienceLesson?['title'] as Map<String, dynamic>?, en, 'عالم العلوم', 'Science Lab'),
              '🔬',
              loc(scienceLesson?['body'] as Map<String, dynamic>?, en, 'النبات يحتاج إلى ماء وضوء الشمس والهواء لكي ينمو. 🌱', 'Plants need water, sunlight and air to grow. 🌱'),
              onDone: onEarnStar,
            ),
          ),
          FeatureCard(
            emoji: '🕌',
            title: loc(valueLesson?['title'] as Map<String, dynamic>?, en, 'قيم وقصص إسلامية', 'Islamic Values'),
            subtitle: tr(en, 'أخلاق جميلة', 'Good manners'),
            color: pink,
            onTap: () => openLesson(
              context,
              en,
              tr(en, 'قيمة اليوم: الصدق', 'Value of the day: Honesty'),
              '💚',
              loc(valueLesson?['body'] as Map<String, dynamic>?, en, 'الصدق يعني أن نقول الحقيقة، حتى عندما يكون الأمر صعباً. المسلم يحب الصدق والأمانة.', 'Honesty means telling the truth, even when it is difficult. We practice honesty and trustworthiness.'),
              onDone: onEarnStar,
            ),
          ),
        ],
      ),
      const SizedBox(height: 15),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: Column(children: [
          Row(children: [
            const Text('🏆', style: TextStyle(fontSize: 34)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr(en, 'نجمة اليوم', "Today's star"), style: const TextStyle(fontWeight: FontWeight.w900, color: ink)),
                Text(tr(en, 'كل نشاط جديد يقربك من نجمة!', 'Every activity brings you closer to a star!'), style: const TextStyle(color: Colors.black54, fontSize: 12)),
              ]),
            ),
            Text('⭐  $stars', style: const TextStyle(fontWeight: FontWeight.w900, color: navy)),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: (stars.clamp(0, 10)) / 10, minHeight: 10, backgroundColor: cream, color: yellow),
          ),
          const SizedBox(height: 6),
          Text(tr(en, 'تقدّمك: $stars من 10 نجوم', 'Your progress: $stars of 10 stars'), style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ]),
      ),
    ]);
  }
}

void openLesson(BuildContext context, bool en, String title, String emoji, String body, {VoidCallback? onDone}) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(en: en, title: title, emoji: emoji, body: body, onDone: onDone)));

class MascotChip extends StatelessWidget {
  final String asset, emoji, name;
  const MascotChip({super.key, required this.asset, required this.emoji, required this.name});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
        decoration: BoxDecoration(color: Colors.white.withOpacity(.16), borderRadius: BorderRadius.circular(16)),
        child: Column(children: [
          ClipOval(
            child: Image.asset(
              asset,
              height: 38,
              width: 38,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Text(emoji, style: const TextStyle(fontSize: 28)),
            ),
          ),
          Text(name, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
        ]),
      );
}

class FeatureCard extends StatelessWidget {
  final String emoji, title, subtitle;
  final Color color;
  final VoidCallback onTap;
  const FeatureCard({super.key, required this.emoji, required this.title, required this.subtitle, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
        color: color,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: Colors.white.withOpacity(.45), shape: BoxShape.circle), child: Text(emoji, style: const TextStyle(fontSize: 28))),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w900)),
                Text(subtitle, style: const TextStyle(color: ink, fontSize: 11)),
              ]),
            ]),
          ),
        ),
      );
}

/// Letters lesson from the JSON + the Arabic alphabet with a word each.
class LettersScreen extends StatelessWidget {
  final bool en;
  const LettersScreen({super.key, required this.en});
  static const lettersAr = [
    ('أ', 'أسد 🦁'), ('ب', 'بطة 🦆'), ('ت', 'تفاحة 🍎'), ('ث', 'ثعلب 🦊'), ('ج', 'جمل 🐪'), ('ح', 'حصان 🐴'),
    ('خ', 'خروف 🐑'), ('د', 'دب 🐻'), ('ذ', 'ذئب 🐺'), ('ر', 'رمان'), ('ز', 'زرافة 🦒'), ('س', 'سمكة 🐟'),
  ];
  static const lettersEn = [
    ('A', 'Apple 🍎'), ('B', 'Ball ⚽'), ('C', 'Cat 🐱'), ('D', 'Dog 🐶'), ('E', 'Egg 🥚'), ('F', 'Fish 🐟'),
    ('G', 'Grapes 🍇'), ('H', 'House 🏠'), ('I', 'Ice cream 🍦'), ('J', 'Juice 🧃'), ('K', 'Kite 🪁'), ('L', 'Lion 🦁'),
  ];
  @override
  Widget build(BuildContext context) {
    final items = en ? lettersEn : lettersAr;
    return Directionality(
      textDirection: en ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: cream,
        appBar: AppBar(backgroundColor: cream, title: Text(tr(en, 'الحروف والكلمات', 'Letters & Words'), style: const TextStyle(color: navy, fontWeight: FontWeight.w900)), iconTheme: const IconThemeData(color: navy)),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr(en, 'اضغط على أي حرف لتتعلم كلمة به', 'Tap any letter to learn a word with it'), style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.count(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: items
                    .map((e) => InkWell(
                          onTap: () => openLesson(context, en, '${e.$1} — ${e.$2}', '🔤', tr(en, 'حرف ${e.$1} مثل ${e.$2}. انطق الحرف بصوت واضح، ثم ابحث عن أشياء أخرى تبدأ به.', 'Letter ${e.$1} is for ${e.$2}. Say the sound clearly, then find other words that begin with it.')),
                          child: Container(
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Text(e.$1, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: navy)),
                              Text(e.$2, style: const TextStyle(fontSize: 13, color: ink)),
                            ]),
                          ),
                        ))
                    .toList(),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class ExploreScreen extends StatelessWidget {
  final bool en;
  final ContentData content;
  const ExploreScreen({super.key, required this.en, required this.content});
  @override
  Widget build(BuildContext context) {
    final rows = <(String, String, String, Color, VoidCallback)>[
      (
        '🎨',
        tr(en, 'ركن الإبداع', 'Creative Corner'),
        tr(en, 'ارسم، لوّن، وابتكر', 'Draw, color and create'),
        pink,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => CreativeScreen(en: en))),
      ),
      (
        '➕',
        tr(en, 'الأرقام والحساب', 'Numbers & Math'),
        tr(en, 'عدّ وتعلّم الجمع', 'Count and add'),
        yellow,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MathGameScreen(en: false, onEarnStar: null))),
      ),
      (
        '🌿',
        tr(en, 'الطبيعة من حولنا', 'Nature Around Us'),
        tr(en, 'الحيوانات والنباتات', 'Animals and plants'),
        mint,
        () => openLesson(context, en, tr(en, 'الطبيعة من حولنا', 'Nature Around Us'), '🌿', tr(en, 'الأسد ملك الغابة 🦁، والأرنب يحب الجزر 🥕، والنحلة تصنع العسل 🐝. النبات يحتاج إلى ماء وضوء الشمس والهواء لكي ينمو. 🌱', 'The lion is the king of the jungle 🦁, the rabbit loves carrots 🥕, and the bee makes honey 🐝. Plants need water, sunlight and air to grow. 🌱')),
      ),
      (
        '🛡️',
        tr(en, 'الأمان الشخصي', 'Personal Safety'),
        tr(en, 'قواعد بسيطة تحمينا', 'Simple rules that keep us safe'),
        purple,
        () => openLesson(context, en, tr(en, 'الأمان الشخصي', 'Personal Safety'), '🛡️', tr(en, 'لا نتحدث مع الغرباء، ولا نشارك بياناتنا الشخصية، ونخبر أحد الكبار إذا شعرنا بالخوف. نعبر الشارع من مكان العبور وننظر يميناً ويساراً. 🚸', 'We do not talk to strangers, we never share personal information, and we tell a trusted grown-up if we feel scared. We cross the street at the crossing and look both ways. 🚸')),
      ),
    ];
    // Fix the math row to use the current language.
    final fixedRows = rows.map((r) {
      if (r.$1 == '➕') {
        return (r.$1, r.$2, r.$3, r.$4, () => Navigator.push(context, MaterialPageRoute(builder: (_) => MathGameScreen(en: en))));
      }
      return r;
    }).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(tr(en, 'اكتشف عوالم جديدة 🌍', 'Explore new worlds 🌍'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: navy)),
      const SizedBox(height: 14),
      ...fixedRows.map((r) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              leading: CircleAvatar(backgroundColor: r.$4.withOpacity(.25), child: Text(r.$1, style: const TextStyle(fontSize: 25))),
              title: Text(r.$2, style: const TextStyle(fontWeight: FontWeight.w900, color: ink)),
              subtitle: Text(r.$3),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: r.$5,
            ),
          )),
    ]);
  }
}

/// Simple creative corner: pick a colour, tap a shape to fill it.
class CreativeScreen extends StatefulWidget {
  final bool en;
  const CreativeScreen({super.key, required this.en});
  @override
  State<CreativeScreen> createState() => _CreativeScreenState();
}

class _CreativeScreenState extends State<CreativeScreen> {
  Color selected = pink;
  final List<Color?> filled = List<Color?>.filled(9, null);
  @override
  Widget build(BuildContext context) {
    final en = widget.en;
    const palette = [pink, yellow, mint, purple, navy];
    return Directionality(
      textDirection: en ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: cream,
        appBar: AppBar(backgroundColor: cream, title: Text(tr(en, 'ركن الإبداع', 'Creative Corner'), style: const TextStyle(color: navy, fontWeight: FontWeight.w900)), iconTheme: const IconThemeData(color: navy)),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Text(tr(en, 'اختر لوناً، ثم اضغط على أي شكل لتلوينه 🎨', 'Pick a colour, then tap any shape to colour it 🎨'), style: const TextStyle(fontSize: 17, color: navy, fontWeight: FontWeight.w900), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: palette
                  .map((c) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: InkWell(
                          onTap: () => setState(() => selected = c),
                          child: Container(width: 44, height: 44, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: selected == c ? navy : Colors.transparent, width: 3))),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: List.generate(
                  9,
                  (i) => InkWell(
                    onTap: () => setState(() => filled[i] = selected),
                    child: Container(decoration: BoxDecoration(color: filled[i] ?? Colors.white, borderRadius: BorderRadius.circular(i % 2 == 0 ? 60 : 20), border: Border.all(color: navy.withOpacity(.15)))),
                  ),
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: () => setState(() => filled.fillRange(0, 9, null)),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(tr(en, 'ابدأ من جديد', 'Start again')),
              style: FilledButton.styleFrom(backgroundColor: mint, foregroundColor: ink),
            ),
          ]),
        ),
      ),
    );
  }
}

class StoriesScreen extends StatelessWidget {
  final bool en;
  final ContentData content;
  const StoriesScreen({super.key, required this.en, required this.content});
  @override
  Widget build(BuildContext context) {
    final artById = {'story_lulu': '🦁', 'story_mimi': '🐰', 'story_zuzu': '🦉', 'story_bunduq': '🐻'};
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(tr(en, 'حكايات قبل النوم 📚', 'Story Time 📚'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: navy)),
      const SizedBox(height: 12),
      ...content.stories.map((s) {
        final id = (s['id'] as String?) ?? '';
        final title = loc(s['title'] as Map<String, dynamic>?, en, 'قصة', 'Story');
        final summary = loc(s['summary'] as Map<String, dynamic>?, en, '', '');
        final full = storyTexts[id]?[en ? 'en' : 'ar'] ?? summary;
        return Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: Text(artById[id] ?? '📖', style: const TextStyle(fontSize: 38)),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900, color: ink)),
            subtitle: Text(summary),
            trailing: const Icon(Icons.play_circle_fill_rounded, color: purple, size: 30),
            onTap: () => openLesson(context, en, title, artById[id] ?? '📖', full),
          ),
        );
      }),
    ]);
  }
}

class ParentsScreen extends StatelessWidget {
  final bool en;
  final ContentData content;
  const ParentsScreen({super.key, required this.en, required this.content});
  @override
  Widget build(BuildContext context) {
    final safety = en ? content.safetyEn : content.safetyAr;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(tr(en, 'مساحة الأهل 🔒', 'Parent Zone 🔒'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: navy)),
      const SizedBox(height: 8),
      Text(tr(en, 'إعدادات تساعدك على متابعة تجربة طفلك.', 'Settings to help guide your child’s experience.'), style: const TextStyle(color: Colors.black54)),
      const SizedBox(height: 16),
      parentTile(Icons.timer_rounded, tr(en, 'وقت الشاشة', 'Screen Time'), tr(en, 'استخدم مؤقت الجهاز وحدد وقتاً مناسباً', 'Use your device timer to set a healthy limit')),
      parentTile(Icons.child_care_rounded, tr(en, 'الفئة العمرية', 'Age Group'), tr(en, 'المحتوى يتدرج حسب العمر المختار', 'Content adapts to the selected age')),
      parentTile(Icons.wifi_off_rounded, tr(en, 'الخصوصية', 'Privacy'), tr(en, 'لا توجد دردشة أو مشاركة عامة داخل النسخة', 'No chat or public sharing in this version')),
      parentTile(Icons.security_rounded, tr(en, 'إرشادات الأمان', 'Safety Notes'), tr(en, 'تابع طفلك أثناء الاستخدام ولا تشارك بيانات شخصية', 'Supervise use and never share personal data')),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: yellow.withOpacity(.25), borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr(en, 'قواعد السلامة في التطبيق', 'Safety rules in the app'), style: const TextStyle(fontWeight: FontWeight.w900, color: ink)),
            const SizedBox(height: 8),
            ...safety.map((s) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('• $s', style: const TextStyle(color: ink, height: 1.5)))),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Text(tr(en, 'هذه نسخة أولية تعمل دون حسابات أو إعلانات أو اتصال بخوادم. يجب على ولي الأمر الإشراف على الطفل.', 'This initial version has no accounts, ads or server connection. Parent supervision is recommended.'), style: const TextStyle(color: ink, height: 1.5))),
    ]);
  }
}

Widget parentTile(IconData icon, String title, String subtitle) => Card(
      color: Colors.white,
      elevation: 0,
      child: ListTile(leading: Icon(icon, color: navy), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(subtitle)),
    );

class LessonScreen extends StatelessWidget {
  final bool en;
  final String title, emoji, body;
  final VoidCallback? onDone;
  const LessonScreen({super.key, required this.en, required this.title, required this.emoji, required this.body, this.onDone});
  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: en ? TextDirection.ltr : TextDirection.rtl,
        child: Scaffold(
          backgroundColor: cream,
          appBar: AppBar(backgroundColor: cream, title: Text(title, style: const TextStyle(color: navy, fontWeight: FontWeight.w900)), iconTheme: const IconThemeData(color: navy)),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: navy.withOpacity(.08), blurRadius: 20)]),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(emoji, style: const TextStyle(fontSize: 72)),
                  const SizedBox(height: 18),
                  Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 23, color: navy, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 18),
                  Text(body, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, height: 1.7, color: ink)),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () {
                      onDone?.call();
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.check_circle),
                    label: Text(tr(en, 'رائع، فهمت!', 'Got it!')),
                    style: FilledButton.styleFrom(backgroundColor: mint, foregroundColor: ink),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}

class QuizQuestion {
  final String qAr, qEn;
  final List<String> options;
  final int correct;
  const QuizQuestion({required this.qAr, required this.qEn, required this.options, required this.correct});
}

const List<QuizQuestion> quizQuestions = [
  QuizQuestion(qAr: 'أي صورة تبدأ بحرف أ؟', qEn: 'Which picture starts with A?', options: ['🍎', '🚗', '🐟'], correct: 0),
  QuizQuestion(qAr: 'كم يساوي 2 + 3؟', qEn: 'What is 2 + 3?', options: ['4', '5', '6'], correct: 1),
  QuizQuestion(qAr: 'ماذا يحتاج النبات لينمو؟', qEn: 'What does a plant need to grow?', options: ['ماء وضوء الشمس 💧☀️', 'شوكولاتة 🍫', 'ألعاب 🧸'], correct: 0),
  QuizQuestion(qAr: 'كم عدد التفاحات؟ 🍎🍎🍎', qEn: 'How many apples? 🍎🍎🍎', options: ['2', '3', '4'], correct: 1),
  QuizQuestion(qAr: 'ما الصواب عندما نجد شيئاً ليس لنا؟', qEn: 'What should we do when we find something that is not ours?', options: ['نعيده إلى صاحبه 🤝', 'نخفيه 🙈', 'نكسره 💔'], correct: 0),
  QuizQuestion(qAr: 'كم يساوي 7 - 2؟', qEn: 'What is 7 - 2?', options: ['4', '5', '6'], correct: 1),
];

class QuizScreen extends StatefulWidget {
  final bool en;
  final VoidCallback? onEarnStar;
  const QuizScreen({super.key, required this.en, this.onEarnStar});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int index = 0;
  int score = 0;
  int? selected;
  bool answered = false;
  bool starGiven = false;

  void _answer(int i) {
    if (answered) return;
    final correct = i == quizQuestions[index].correct;
    setState(() {
      selected = i;
      answered = true;
      if (correct) score += 1;
    });
  }

  void _next() {
    if (index + 1 >= quizQuestions.length) {
      if (score >= 4 && !starGiven) {
        starGiven = true;
        widget.onEarnStar?.call();
      }
      return;
    }
    setState(() {
      index += 1;
      selected = null;
      answered = false;
    });
  }

  void _restart() => setState(() {
        index = 0;
        score = 0;
        selected = null;
        answered = false;
        starGiven = false;
      });

  @override
  Widget build(BuildContext context) {
    final en = widget.en;
    final finished = answered && index + 1 >= quizQuestions.length;
    final q = quizQuestions[index];
    return Directionality(
      textDirection: en ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: cream,
        appBar: AppBar(backgroundColor: cream, title: Text(tr(en, 'لعبة الاختيار الذكي', 'Smart Choice Game'), style: const TextStyle(color: navy, fontWeight: FontWeight.w900))),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(tr(en, 'السؤال ${index + 1} من ${quizQuestions.length}', 'Question ${index + 1} of ${quizQuestions.length}'), style: const TextStyle(fontWeight: FontWeight.w900, color: navy)),
              Text('⭐ $score', style: const TextStyle(fontWeight: FontWeight.w900, color: navy, fontSize: 17)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: (index + (answered ? 1 : 0)) / quizQuestions.length, minHeight: 10, backgroundColor: Colors.white, color: mint)),
            const SizedBox(height: 24),
            if (!finished) ...[
              Text(en ? q.qEn : q.qAr, style: const TextStyle(fontSize: 23, color: navy, fontWeight: FontWeight.w900), textAlign: TextAlign.center),
              const SizedBox(height: 28),
              ...List.generate(
                q.options.length,
                (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: selected == i ? (i == q.correct ? mint.withOpacity(.4) : pink.withOpacity(.35)) : Colors.white,
                        side: BorderSide(color: selected == i ? navy : Colors.white, width: 2),
                        padding: const EdgeInsets.all(18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: answered ? null : () => _answer(i),
                      child: Text(q.options[i], style: const TextStyle(fontSize: 30, color: ink)),
                    ),
                  ),
                ),
              ),
              if (answered) ...[
                const SizedBox(height: 8),
                Text(
                  selected == q.correct ? tr(en, 'أحسنت! إجابة صحيحة ⭐', 'Great job! Correct ⭐') : tr(en, 'محاولة جميلة! الإجابة الصحيحة هي: ${q.options[q.correct]}', 'Nice try! The correct answer is: ${q.options[q.correct]}'),
                  style: const TextStyle(fontSize: 18, color: navy, fontWeight: FontWeight.w900),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: _next, style: FilledButton.styleFrom(backgroundColor: navy), child: Text(tr(en, 'السؤال التالي', 'Next question'))),
              ],
            ] else ...[
              const Text('🎉', style: TextStyle(fontSize: 72)),
              const SizedBox(height: 12),
              Text(tr(en, 'انتهت اللعبة!', 'Game over!'), style: const TextStyle(fontSize: 26, color: navy, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(tr(en, 'نتيجتك: $score من ${quizQuestions.length}', 'Your score: $score out of ${quizQuestions.length}'), style: const TextStyle(fontSize: 20, color: ink, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(score >= 4 ? tr(en, 'رائع جداً! حصلت على نجمة ⭐', 'Amazing! You earned a star ⭐') : tr(en, 'محاولة جميلة! جرّب مرة أخرى ⭐', 'Nice try! Play again ⭐'), style: const TextStyle(fontSize: 16, color: navy), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              FilledButton.icon(onPressed: _restart, icon: const Icon(Icons.replay_rounded), label: Text(tr(en, 'العب مرة أخرى', 'Play again')), style: FilledButton.styleFrom(backgroundColor: mint, foregroundColor: ink)),
            ],
          ]),
        ),
      ),
    );
  }
}

/// Simple counting / addition game: 5 rounds, 4 choices, score + replay.
class MathGameScreen extends StatefulWidget {
  final bool en;
  final VoidCallback? onEarnStar;
  const MathGameScreen({super.key, required this.en, this.onEarnStar});
  @override
  State<MathGameScreen> createState() => _MathGameScreenState();
}

class _MathGameScreenState extends State<MathGameScreen> {
  final Random _rnd = Random();
  int round = 0;
  int score = 0;
  int a = 2, b = 3;
  bool add = true;
  List<int> options = [5, 4, 6, 3];
  int? selected;
  bool answered = false;
  bool starGiven = false;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  int get answer => add ? a + b : a - b;

  void _newRound() {
    add = _rnd.nextBool();
    a = _rnd.nextInt(9) + 1;
    b = _rnd.nextInt(9) + 1;
    if (!add && b > a) {
      final t = a;
      a = b;
      b = t;
    }
    final correct = answer;
    final set = <int>{correct};
    while (set.length < 4) {
      set.add(max(0, correct + _rnd.nextInt(5) - 2));
    }
    options = set.toList()..shuffle(_rnd);
    selected = null;
    answered = false;
  }

  void _answer(int v) {
    if (answered) return;
    setState(() {
      selected = v;
      answered = true;
      if (v == answer) score += 1;
    });
  }

  void _next() {
    if (round + 1 >= 5) {
      if (score >= 3 && !starGiven) {
        starGiven = true;
        widget.onEarnStar?.call();
      }
      return;
    }
    setState(() {
      round += 1;
      _newRound();
    });
  }

  void _restart() => setState(() {
        round = 0;
        score = 0;
        starGiven = false;
        _newRound();
      });

  @override
  Widget build(BuildContext context) {
    final en = widget.en;
    final finished = answered && round + 1 >= 5;
    return Directionality(
      textDirection: en ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: cream,
        appBar: AppBar(backgroundColor: cream, title: Text(tr(en, 'لعبة الأرقام', 'Number Game'), style: const TextStyle(color: navy, fontWeight: FontWeight.w900))),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(tr(en, 'الجولة ${round + 1} من 5', 'Round ${round + 1} of 5'), style: const TextStyle(fontWeight: FontWeight.w900, color: navy)),
              Text('⭐ $score', style: const TextStyle(fontWeight: FontWeight.w900, color: navy, fontSize: 17)),
            ]),
            const SizedBox(height: 24),
            if (!finished) ...[
              Text('$a ${add ? '+' : '-'} $b = ?', style: const TextStyle(fontSize: 44, color: navy, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(tr(en, 'اختر الإجابة الصحيحة', 'Choose the correct answer'), style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 24),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: options
                    .map((v) => OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: selected == v ? (v == answer ? mint.withOpacity(.4) : pink.withOpacity(.35)) : Colors.white,
                            side: BorderSide(color: selected == v ? navy : Colors.white, width: 2),
                            padding: const EdgeInsets.all(20),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          onPressed: answered ? null : () => _answer(v),
                          child: Text('$v', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: ink)),
                        ))
                    .toList(),
              ),
              if (answered) ...[
                const SizedBox(height: 16),
                Text(selected == answer ? tr(en, 'أحسنت! ⭐', 'Great! ⭐') : tr(en, 'الإجابة الصحيحة هي $answer', 'The correct answer is $answer'), style: const TextStyle(fontSize: 18, color: navy, fontWeight: FontWeight.w900)),
                const SizedBox(height: 12),
                FilledButton(onPressed: _next, style: FilledButton.styleFrom(backgroundColor: navy), child: Text(tr(en, 'التالي', 'Next'))),
              ],
            ] else ...[
              const Text('🎉', style: TextStyle(fontSize: 72)),
              const SizedBox(height: 12),
              Text(tr(en, 'انتهت اللعبة!', 'Game over!'), style: const TextStyle(fontSize: 26, color: navy, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(tr(en, 'نتيجتك: $score من 5', 'Your score: $score out of 5'), style: const TextStyle(fontSize: 20, color: ink, fontWeight: FontWeight.w900)),
              const SizedBox(height: 20),
              FilledButton.icon(onPressed: _restart, icon: const Icon(Icons.replay_rounded), label: Text(tr(en, 'العب مرة أخرى', 'Play again')), style: FilledButton.styleFrom(backgroundColor: mint, foregroundColor: ink)),
            ],
          ]),
        ),
      ),
    );
  }
}
