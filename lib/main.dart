// ═══════════════════════════════════════════════════════════════════
//  📚  LitStack — Premium Reading App
//  Визуалды үлгі: screenshots негізінде (оригинал дизайн)
//  Firebase: Auth (email/password) + Firestore (real-time)
// ═══════════════════════════════════════════════════════════════════
//
//  SETUP (орнату):
//  1. pubspec.yaml-ге қос:
//       firebase_core: ^3.1.0
//       firebase_auth: ^5.1.0
//       cloud_firestore: ^5.1.0
//
//  2. console.firebase.google.com → жаңа проект → Android қос
//     Пакет аты: com.example.litstack
//     google-services.json → android/app/ ішіне қой
//
//  3. android/build.gradle (project level) → dependencies ішіне:
//       classpath 'com.google.gms:google-services:4.4.2'
//     android/app/build.gradle соңына:
//       apply plugin: 'com.google.gms.google-services'
//
//  4. Firebase Console → Authentication → Email/Password → Enable
//
//  5. Firestore → Create database (test mode) → Rules:
//     rules_version = '2';
//     service cloud.firestore {
//       match /databases/{database}/documents {
//         match /users/{userId}/{document=**} {
//           allow read, write: if request.auth != null
//                              && request.auth.uid == userId;
//         }
//       }
//     }
//
//  DEMO (2 телефон):
//  — 2 телефонда бір аккаунтқа кір
//  — Кітап оқы → прогресс нақты уақытта синхрондалады
//  — Закладка қос/жой → дереу екінші телефонда көрінеді
// ═══════════════════════════════════════════════════════════════════

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ───────────────────────────────────────────────────────────────────
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const LitStackApp());
}

// ═══════════════════════════════════════════════════════════════════
//  COLORS — screenshot-тан алынған палитра
// ═══════════════════════════════════════════════════════════════════
class C {
  static const bg = Color(0xFFFFFFFF);
  static const bgSoft = Color(0xFFF7F7F8);
  static const bgCard = Color(0xFFF2F2F7);
  static const border = Color(0xFFE5E5EA);
  static const txt = Color(0xFF000000);
  static const txt2 = Color(0xFF3C3C43);
  static const gray = Color(0xFF8E8E93);
  static const grayL = Color(0xFFAEAEB2);
  static const grayXL = Color(0xFFD1D1D6);
  static const red = Color(0xFFFF3B30);
  static const green = Color(0xFF34C759);
  static const blue = Color(0xFF007AFF);
  static const orange = Color(0xFFFF9500);
  // gradient nav button
  static const gPink1 = Color(0xFFFF6FA8);
  static const gPink2 = Color(0xFFBF5AF2);
  // gradient subscribe button
  static const gSub1 = Color(0xFFFF4B6E);
  static const gSub2 = Color(0xFF6B2FFF);
  // peach banner
  static const peach = Color(0xFFFFF1E6);
}

// ═══════════════════════════════════════════════════════════════════
//  TYPOGRAPHY
// ═══════════════════════════════════════════════════════════════════
const kFont = null; // uses system font matching screenshots

// ═══════════════════════════════════════════════════════════════════
//  BOOK MODEL
// ═══════════════════════════════════════════════════════════════════
class Book {
  final String id, title, author, genre, description;
  final String coverImageUrl;
  final double rating;
  final int pages, readers, quotes, impressions;
  final Color bg1, bg2; // gradient cover colors
  final String emoji;
  final bool isFree, isNew, isAudio;
  final double price;
  final List<String> tags, aliases;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    required this.description,
    this.coverImageUrl = '',
    required this.rating,
    required this.pages,
    required this.readers,
    required this.quotes,
    required this.impressions,
    required this.bg1,
    required this.bg2,
    required this.emoji,
    this.isFree = false,
    this.isNew = false,
    this.isAudio = false,
    this.price = 0,
    this.tags = const [],
    this.aliases = const [],
  });
}

class BookCover extends StatelessWidget {
  final Book book;
  final double width;
  final double height;
  final bool square;

  const BookCover({
    super.key,
    required this.book,
    this.width = 120,
    this.height = 160,
    this.square = false,
  });

  @override
  Widget build(BuildContext context) => _BookCoverWidget(
    book: book,
    width: width,
    height: height,
    square: square,
  );
}

class BookCard extends StatelessWidget {
  final Book book;

  const BookCard({super.key, required this.book});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: C.border),
    ),
    child: Row(
      children: [
        BookCover(book: book, width: 72, height: 96),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book.title.replaceAll('\n', ' '),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: C.txt,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                book.author,
                style: const TextStyle(fontSize: 13, color: C.gray),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
//  BOOK DATA (15 кітап — оригинал атаулар)
// ═══════════════════════════════════════════════════════════════════
final List<Book> kBooks = [
  const Book(
    id: '1',
    title: 'Алиса в Стране\nчудес',
    author: 'Льюис Кэрролл',
    genre: 'Классика',
    description:
        'Маленькая девочка Алиса попадает в удивительный мир, где всё возможно и ничего невозможного нет. Философская сказка, ставшая классикой мировой литературы.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9781503222687-L.jpg',
    rating: 4.9,
    pages: 120,
    readers: 72800,
    quotes: 8000,
    impressions: 2000,
    bg1: Color(0xFFFF6B9D),
    bg2: Color(0xFF8B1A4A),
    emoji: '🐇',
    isFree: true,
    isAudio: true,
    tags: ['Классика', 'Сказка', 'Детям'],
    aliases: ['Alice in Wonderland', 'Alice Adventures in Wonderland'],
  ),
  const Book(
    id: '2',
    title: 'Мастер\nи Маргарита',
    author: 'Михаил Булгаков',
    genre: 'Классика',
    description:
        'Когда дьявол пришёл в Москву. Роман о любви, творчестве и вечной борьбе добра со злом на фоне советской Москвы.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9780679760801-L.jpg',
    rating: 4.9,
    pages: 480,
    readers: 52000,
    quotes: 12000,
    impressions: 5000,
    bg1: Color(0xFF2D1B69),
    bg2: Color(0xFF11074F),
    emoji: '🌙',
    isFree: true,
    isAudio: true,
    tags: ['Классика', 'Мистика'],
    aliases: ['The Master and Margarita'],
  ),
  const Book(
    id: '3',
    title: '1984',
    author: 'Джордж Оруэлл',
    genre: 'Антиутопия',
    description:
        'Большой Брат следит за тобой. Тоталитарное общество будущего, где правда становится ложью, а война — миром.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9780451524935-L.jpg',
    rating: 4.9,
    pages: 368,
    readers: 38760,
    quotes: 6500,
    impressions: 3200,
    bg1: Color(0xFF1C1C1C),
    bg2: Color(0xFF2D2D2D),
    emoji: '👁️',
    isFree: true,
    tags: ['Антиутопия', 'Классика'],
    aliases: ['Nineteen Eighty-Four', '1984 George Orwell'],
  ),
  const Book(
    id: '4',
    title: 'Маленький принц',
    author: 'Антуан де Сент-Экзюпери',
    genre: 'Классика',
    description:
        'Философская сказка о самом важном: дружбе, любви и ответственности. Книга, которую взрослые должны перечитывать.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9780156012195-L.jpg',
    rating: 4.9,
    pages: 112,
    readers: 65000,
    quotes: 9500,
    impressions: 4100,
    bg1: Color(0xFF0D1F3C),
    bg2: Color(0xFF1A3A6B),
    emoji: '⭐',
    isFree: true,
    isAudio: true,
    tags: ['Классика', 'Детям'],
    aliases: ['The Little Prince'],
  ),
  const Book(
    id: '5',
    title: 'Дюна',
    author: 'Фрэнк Герберт',
    genre: 'Фантастика',
    description:
        'Эпическая сага о пустынной планете Арракис, где рождается легенда. Экология, политика, религия — всё переплетено в этом шедевре.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9780441172719-L.jpg',
    rating: 4.9,
    pages: 896,
    readers: 31204,
    quotes: 4200,
    impressions: 1800,
    bg1: Color(0xFF5C3010),
    bg2: Color(0xFF8B4513),
    emoji: '🏜️',
    isNew: true,
    isAudio: true,
    price: 399,
    tags: ['Фантастика', 'Эпик'],
    aliases: ['Dune', 'Frank Herbert Dune'],
  ),
  const Book(
    id: '6',
    title: 'К себе нежно',
    author: 'Ольга Примаченко',
    genre: 'Психология',
    description:
        'Книга о том, как ценить и беречь себя. О самопринятии, внутреннем критике и пути к себе.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9785001463191-L.jpg',
    rating: 4.9,
    pages: 240,
    readers: 41000,
    quotes: 3100,
    impressions: 5200,
    bg1: Color(0xFFFFB6C1),
    bg2: Color(0xFFFF8FA3),
    emoji: '💗',
    price: 279,
    isNew: true,
    tags: ['Психология', 'Саморазвитие'],
    aliases: ['Self-care', 'Be gentle with yourself'],
  ),
  const Book(
    id: '7',
    title: 'Атомные привычки',
    author: 'Джеймс Клир',
    genre: 'Саморазвитие',
    description:
        'Небольшие изменения — выдающиеся результаты. Научно доказанная система формирования хороших привычек.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9780735211292-L.jpg',
    rating: 4.8,
    pages: 320,
    readers: 42100,
    quotes: 5800,
    impressions: 4700,
    bg1: Color(0xFF1B3A1B),
    bg2: Color(0xFF2D5A2D),
    emoji: '⚡',
    price: 499,
    isNew: true,
    isAudio: true,
    tags: ['Саморазвитие', 'Психология'],
    aliases: ['Atomic Habits', 'James Clear'],
  ),
  const Book(
    id: '8',
    title: '48 законов власти',
    author: 'Роберт Грин',
    genre: 'Саморазвитие',
    description:
        '48 законов, проверенных историей. Как обрести власть, сохранить её и защититься от манипуляций.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9780140280197-L.jpg',
    rating: 4.6,
    pages: 496,
    readers: 32100,
    quotes: 4900,
    impressions: 2800,
    bg1: Color(0xFFF5F0E8),
    bg2: Color(0xFFD4C5A9),
    emoji: '♟️',
    price: 499,
    tags: ['Саморазвитие', 'Бизнес'],
    aliases: ['The 48 Laws of Power', 'Robert Greene'],
  ),
  const Book(
    id: '9',
    title: 'Ведьмин Капучино\nи тайна наследства',
    author: 'Елена Михалёва',
    genre: 'Фэнтези',
    description:
        'Кофейня, говорящий кот и тайна старинного особняка. Захватывающий роман о магии, наследстве и неожиданных открытиях.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9785042024788-L.jpg',
    rating: 4.7,
    pages: 320,
    readers: 8420,
    quotes: 1200,
    impressions: 980,
    bg1: Color(0xFFE8C5A0),
    bg2: Color(0xFFC4956A),
    emoji: '🧙',
    isNew: true,
    price: 349,
    tags: ['Фэнтези', 'Романтика'],
    aliases: ['Witch cappuccino', 'Witch cafe'],
  ),
  const Book(
    id: '10',
    title: 'Прачечная,\nстирающая печали',
    author: 'Ким Чжи Юн',
    genre: 'Романтика',
    description:
        'Волшебная прачечная принимает не одежду, а печали. Трогательная история об исцелении, горе и надежде.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9785041953652-L.jpg',
    rating: 4.6,
    pages: 192,
    readers: 12000,
    quotes: 2100,
    impressions: 1500,
    bg1: Color(0xFF3A5A8A),
    bg2: Color(0xFF1E3A5F),
    emoji: '🧺',
    isAudio: true,
    price: 259,
    tags: ['Романтика', 'Проза'],
    aliases: ['Laundry washing away sadness', 'Korean healing novel'],
  ),
  const Book(
    id: '11',
    title: 'Займись ничем',
    author: 'Джозеф Джебелли',
    genre: 'Саморазвитие',
    description:
        'Нейробиолог о том, почему ничегонеделание — это суперсила. Научный взгляд на продуктивность и отдых.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9781472145468-L.jpg',
    rating: 4.5,
    pages: 304,
    readers: 7600,
    quotes: 890,
    impressions: 720,
    bg1: Color(0xFF4A7C59),
    bg2: Color(0xFF2D5A3D),
    emoji: '🌿',
    isAudio: true,
    price: 399,
    tags: ['Саморазвитие', 'Нон-фикшн'],
    aliases: ['In Pursuit of Memory', 'Joseph Jebelli', 'Do nothing'],
  ),
  const Book(
    id: '12',
    title: 'Человек государев',
    author: 'Александр Горбов',
    genre: 'Историческая',
    description:
        'Эпоха Петра Великого. Молодой переводчик оказывается в центре политических интриг Российской империи.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9785041989330-L.jpg',
    rating: 4.7,
    pages: 512,
    readers: 9100,
    quotes: 1400,
    impressions: 890,
    bg1: Color(0xFF1A2C1A),
    bg2: Color(0xFF0D1A0D),
    emoji: '⚔️',
    isAudio: true,
    price: 449,
    tags: ['Историческая', 'Приключения'],
    aliases: ['Historical fiction', 'Peter the Great'],
  ),
  const Book(
    id: '13',
    title: 'Война миров',
    author: 'Герберт Уэллс',
    genre: 'Классика',
    description:
        'Марсиане нападают на Землю. Классика научной фантастики, которая поражает воображение даже спустя столетие.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9780141441030-L.jpg',
    rating: 4.8,
    pages: 280,
    readers: 15200,
    quotes: 2800,
    impressions: 1900,
    bg1: Color(0xFF1A2740),
    bg2: Color(0xFF0D1520),
    emoji: '🚀',
    isFree: true,
    isNew: true,
    tags: ['Классика', 'Фантастика'],
    aliases: ['The War of the Worlds', 'H G Wells'],
  ),
  const Book(
    id: '14',
    title: 'Последнее дело\nмайора Чистова',
    author: 'Евгений Водолазкин',
    genre: 'Детективы',
    description:
        'Детектив Чистов готовится к пенсии, но одно нераскрытое дело не даёт покоя. Психологический триллер.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9785171732226-L.jpg',
    rating: 4.7,
    pages: 336,
    readers: 5400,
    quotes: 780,
    impressions: 540,
    bg1: Color(0xFF2A2A2A),
    bg2: Color(0xFF1A1A1A),
    emoji: '🔎',
    isNew: true,
    price: 369,
    tags: ['Детективы', 'Триллеры и хорроры'],
    aliases: ['Detective', 'Major Chistov'],
  ),
  const Book(
    id: '15',
    title: 'Дочери колыбели',
    author: 'Александра Яковлева',
    genre: 'Романтика',
    description:
        'История о любви, потерях и возрождении через несколько поколений одной семьи.',
    coverImageUrl: 'https://covers.openlibrary.org/b/isbn/9785042014697-L.jpg',
    rating: 4.4,
    pages: 288,
    readers: 4200,
    quotes: 620,
    impressions: 480,
    bg1: Color(0xFF2C1A3A),
    bg2: Color(0xFF1A0D24),
    emoji: '🌸',
    isNew: true,
    price: 329,
    tags: ['Романтика', 'Проза'],
    aliases: ['Family saga', 'Romance'],
  ),
];

// ═══════════════════════════════════════════════════════════════════
//  BOOK TEXTS (оқу экраны үшін)
// ═══════════════════════════════════════════════════════════════════
const Map<String, String> kTexts = {
  '1':
      '''Алиса сидела со старшей сестрой на берегу реки и маялась от скуки: делать было нечего, а книга, которую читала сестра, наводила на неё тоску. «Что толку в книге, — думала Алиса, — если в ней нет ни картинок, ни разговоров?»

Она уже начала задрёмывать — жара клонила её в сон, — как вдруг мимо пробежал белый кролик с розовыми глазами.

— Ах, боже мой, боже мой! Я опаздываю!

Алиса вскочила на ноги. В голове у неё пронеслось: кролик, который говорит и у которого есть карманные часы, — это необыкновенно! Она бросилась за ним через поле и увидела, как он нырнул в нору под изгородью.

Не раздумывая ни секунды, Алиса прыгнула следом. Нора уходила прямо в землю, а потом вдруг круто обрывалась вниз. Алиса успела лишь заметить, что нора устроена совсем как колодец.

Она летела вниз, а стены колодца были уставлены шкафами и полками, кое-где виднелись картины и карты. Мимо проплыла банка с надписью «Апельсиновый мармелад». Алиса схватила её — к сожалению, она оказалась пустой.

«Ну и ну! — подумала Алиса. — После этого падения меня уже не испугаешь, если я скачусь с лестницы».

Наконец она мягко опустилась в кучу хвороста и сухих листьев. Ушибов не было никаких. Прямо перед ней был длинный коридор — в конце его мелькал белый кролик. Алиса побежала следом и успела услышать:

— Ах, мои уши и усы! Как поздно!

Кролик исчез за поворотом. Алиса оказалась в длинном зале с рядами дверей. Все двери были заперты. Маленький золотой ключ лежал на стеклянном столике — но ни одна дверь не подходила к нему. Только маленькая дверца высотой в сорок сантиметров открылась, и за ней оказался прекрасный сад.

«Как бы мне попасть туда?» — вздыхала Алиса.

На столике появилась бутылочка с надписью «ВЫПЕЙ МЕНЯ». Алиса выпила — и начала уменьшаться. Теперь она могла пройти в маленькую дверцу. Но ключ остался на столе.

Так начались удивительные приключения Алисы в Стране чудес, где всё было не так, как в обычном мире, и где самые странные существа жили по самым странным правилам.''',
  '2':
      '''Однажды весной, в час небывало жаркого заката, в Москве, на Патриарших прудах, появились два гражданина. Первый из них — приблизительно сорокалетний, одетый в серенькую летнюю пару, — был маленького роста, упитан, лыс, свою приличную шляпу пирожком нёс в руке, а на хорошо выбритом лице его помещались сверхъестественных размеров очки в чёрной роговой оправе.

Второй — плечистый, рыжеватый, вихрастый молодой человек в заломленной на затылок клетчатой кепке — был в ковбойке, жёваных белых брюках и в чёрных тапочках.

Первый был не кто иной, как Михаил Александрович Берлиоз, редактор толстого художественного журнала. Молодой спутник его — поэт Иван Николаевич Понырев, пишущий под псевдонимом Бездомный.

— Дайте нарзану, — попросил Берлиоз.
— Нарзану нету, — ответила женщина в будочке.
— Пиво есть? — осведомился Бездомный.
— Пиво привезут к вечеру, — ответила женщина.

Тут приключилась странность. Берлиоз внезапно побледнел. Воздух сгустился перед ним, и соткался из этого воздуха прозрачный гражданин престранного вида.

На скамейке сидел неизвестный в дорогом сером костюме. Он учтиво снял берет. Физиономия его была кривая, правый угол рта оттянут книзу, на правом глазу — чёрный квадратный пластырь.

— Вы не москвич? — спросил Берлиоз.

— Нет, я не москвич, — подтвердил неизвестный. — Позвольте мне сесть?

Так началось самое странное знакомство в истории Москвы.''',
};

String getBookText(String id) =>
    kTexts[id] ??
    kBooks
            .firstWhere((b) => b.id == id, orElse: () => kBooks.first)
            .description *
        20;

// ═══════════════════════════════════════════════════════════════════
//  HELPERS
// ═══════════════════════════════════════════════════════════════════
String fmtNum(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(n >= 10000 ? 0 : 1)}K';
  return '$n';
}

PageRoute slide(Widget page) => PageRouteBuilder(
  pageBuilder: (context, animation, secondaryAnimation) => page,
  transitionsBuilder: (context, animation, secondaryAnimation, child) =>
      SlideTransition(
        position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: child,
      ),
  transitionDuration: const Duration(milliseconds: 280),
);

void snack(BuildContext ctx, String msg) =>
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor: C.txt,
      ),
    );

// ═══════════════════════════════════════════════════════════════════
//  FIREBASE AUTH SERVICE
// ═══════════════════════════════════════════════════════════════════
class AuthSvc {
  static final _auth = FirebaseAuth.instance;
  static User? get user => _auth.currentUser;
  static Stream<User?> get stream => _auth.authStateChanges();

  static Future<String?> signIn(String email, String pass) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: pass,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return _msg(e.code);
    } catch (_) {
      return 'Ошибка соединения';
    }
  }

  static Future<String?> register(
    String name,
    String email,
    String pass,
  ) async {
    try {
      final c = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: pass,
      );
      await c.user?.updateDisplayName(name);
      await DB.createUser(name, email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _msg(e.code);
    } on FirebaseException catch (e) {
      return _firebaseMsg(e);
    } catch (e) {
      return 'Ошибка соединения: $e';
    }
  }

  static Future<void> signOut() => _auth.signOut();

  static String _msg(String code) => switch (code) {
    'user-not-found' => 'Пользователь не найден',
    'wrong-password' => 'Неверный пароль',
    'invalid-credential' => 'Неверный email или пароль',
    'email-already-in-use' => 'Email уже используется',
    'weak-password' => 'Пароль минимум 6 символов',
    'invalid-email' => 'Неверный формат email',
    'too-many-requests' => 'Слишком много попыток',
    'network-request-failed' => 'Нет интернета или Firebase недоступен',
    'operation-not-allowed' => 'В Firebase включите Email/Password вход',
    _ => 'Ошибка авторизации ($code)',
  };

  static String _firebaseMsg(FirebaseException e) => switch (e.code) {
    'permission-denied' =>
      'Нет доступа к Firestore. Обновите rules для users/{uid}',
    'unavailable' => 'Firestore сейчас недоступен. Проверьте интернет',
    'not-found' => 'Firestore база не найдена. Создайте database в Firebase',
    _ => 'Ошибка Firebase ${e.plugin}/${e.code}: ${e.message ?? ''}',
  };
}

// ═══════════════════════════════════════════════════════════════════
//  FIRESTORE SERVICE — CRUD + real-time streams
// ═══════════════════════════════════════════════════════════════════
class DB {
  static final _db = FirebaseFirestore.instance;
  static String get uid => AuthSvc.user!.uid;

  static DocumentReference get _uDoc => _db.collection('users').doc(uid);
  static CollectionReference get _bmk => _uDoc.collection('bookmarks');
  static CollectionReference get _prog => _uDoc.collection('progress');
  static CollectionReference get _searches => _uDoc.collection('searches');
  static CollectionReference get _comments => _db.collection('comments');

  // ── CREATE ───────────────────────────────────────────────────────
  static Future<void> createUser(String name, String email) => _uDoc.set({
    'name': name,
    'email': email,
    'minToday': 0,
    'createdAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));

  static Future<void> addBookmark(String id) =>
      _bmk.doc(id).set({'bookId': id, 'ts': FieldValue.serverTimestamp()});

  // ── READ (streams — real-time sync) ──────────────────────────────
  static Stream<DocumentSnapshot> userStream() => _uDoc.snapshots();
  static Stream<QuerySnapshot> bookmarksStream() => _bmk.snapshots();
  static Stream<QuerySnapshot> searchesStream() =>
      _searches.orderBy('ts', descending: true).limit(12).snapshots();
  static Stream<DocumentSnapshot> bookmarkStream(String id) =>
      _bmk.doc(id).snapshots();
  static Stream<QuerySnapshot> progressStream() => _prog.snapshots();
  static Stream<DocumentSnapshot> bookProgStream(String id) =>
      _prog.doc(id).snapshots();
  static Stream<QuerySnapshot> commentsStream(String bookId) =>
      _comments.where('bookId', isEqualTo: bookId).snapshots();

  // ── UPDATE ───────────────────────────────────────────────────────
  static Future<void> updateProgress(String id, int pct) => _prog.doc(id).set({
    'bookId': id,
    'percent': pct,
    'ts': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));

  static Future<void> updateStats(int min) =>
      _uDoc.set({'minToday': min}, SetOptions(merge: true));

  static Future<void> saveSearch(String query) async {
    final clean = query.trim();
    if (clean.length < 2 || AuthSvc.user == null) return;
    await _searches.doc(clean.toLowerCase()).set({
      'query': clean,
      'queryLower': clean.toLowerCase(),
      'ts': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> addComment({
    required String bookId,
    required String text,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final user = AuthSvc.user;
    if (user == null) throw FirebaseException(plugin: 'auth', code: 'no-user');
    await _comments.add({
      'bookId': bookId,
      'commentText': clean,
      'userId': user.uid,
      'userName': user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : user.email?.split('@').first ?? 'Пользователь',
      'userEmail': user.email ?? '',
      'ts': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> updateName(String name) async {
    await _uDoc.update({'name': name});
    await AuthSvc.user?.updateDisplayName(name);
  }

  // ── DELETE ───────────────────────────────────────────────────────
  static Future<void> removeBookmark(String id) => _bmk.doc(id).delete();
}

// ═══════════════════════════════════════════════════════════════════
//  APP ROOT
// ═══════════════════════════════════════════════════════════════════
class LitStackApp extends StatelessWidget {
  const LitStackApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'LitStack',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: C.bg,
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
      appBarTheme: const AppBarTheme(
        backgroundColor: C.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: C.txt,
      ),
      dividerColor: C.border,
    ),
    home: const _AuthGate(),
  );
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: AuthSvc.stream,
    builder: (_, snap) {
      if (snap.connectionState == ConnectionState.waiting) {
        return const _SplashScreen();
      }
      return snap.hasData ? const MainShell() : const OnboardingScreen();
    },
  );
}

// ═══════════════════════════════════════════════════════════════════
//  SPLASH
// ═══════════════════════════════════════════════════════════════════
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();
  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: C.bg,
    body: Center(
      child: CircularProgressIndicator(color: C.txt, strokeWidth: 2),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
//  ONBOARDING — скриншот: book mosaic + "Войти" button
// ═══════════════════════════════════════════════════════════════════
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: C.bg,
    body: Stack(
      children: [
        // ── Book mosaic background ──────────────────────────────
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.58,
          child: _BookMosaicGrid(),
        ),
        // ── Gradient fade ───────────────────────────────────────
        Positioned(
          top: MediaQuery.of(context).size.height * 0.32,
          left: 0,
          right: 0,
          height: MediaQuery.of(context).size.height * 0.26,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [C.bg.withValues(alpha: 0), C.bg],
              ),
            ),
          ),
        ),
        // ── Bottom content ──────────────────────────────────────
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Книги, аудиокниги,\nкомиксы и подкасты',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: C.txt,
                    height: 1.2,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Читайте и слушайте книги любых жанров\nна любых устройствах — можно даже\nбез интернета',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: C.gray, height: 1.4),
                ),
                const SizedBox(height: 32),
                // Войти button — dark pill
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: () =>
                        Navigator.push(context, slide(const LoginScreen())),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 17),
                      decoration: BoxDecoration(
                        color: C.txt,
                        borderRadius: BorderRadius.circular(32),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Войти',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () =>
                      Navigator.push(context, slide(const RegisterScreen())),
                  child: const Text(
                    'Создать аккаунт',
                    style: TextStyle(
                      fontSize: 15,
                      color: C.gray,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Нажимая «Войти», я принимаю условия пользовательского\nсоглашения и политику конфиденциальности',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: C.grayL, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _BookMosaicGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const cols = 3;
    const totalRows = 4;
    final items = List.generate(
      cols * totalRows,
      (i) => kBooks[i % kBooks.length],
    );

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        childAspectRatio: 1 / 1.45,
        crossAxisSpacing: 3,
        mainAxisSpacing: 3,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _MosaicCover(book: items[i]),
    );
  }
}

class _MosaicCover extends StatelessWidget {
  final Book book;
  const _MosaicCover({required this.book});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [book.bg1, book.bg2],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(book.emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              book.title.replaceAll('\n', ' '),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
//  LOGIN — скриншот: email/phone tabs, rounded input, dark button
// ═══════════════════════════════════════════════════════════════════
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false, _showPass = false, _emailTab = true;
  String? _err;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_email.text.trim().isEmpty || _pass.text.isEmpty) {
      setState(() => _err = 'Заполните все поля');
      return;
    }
    setState(() {
      _loading = true;
      _err = null;
    });
    final e = await AuthSvc.signIn(_email.text, _pass.text);
    if (mounted) {
      setState(() {
        _loading = false;
        _err = e;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: C.bg,
    appBar: AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, size: 20, color: C.txt),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'LitStack',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: C.txt,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: C.txt,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'ID',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
      centerTitle: true,
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          const Text(
            'Войдите с ID',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: C.txt,
            ),
          ),
          const SizedBox(height: 24),

          // Email / Phone toggle
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: C.bgCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _Tab(
                  'Почта',
                  _emailTab,
                  () => setState(() => _emailTab = true),
                ),
                _Tab(
                  'Телефон',
                  !_emailTab,
                  () => setState(() => _emailTab = false),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Input field
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: C.border),
              borderRadius: BorderRadius.circular(14),
            ),
            child: TextField(
              controller: _email,
              keyboardType: _emailTab
                  ? TextInputType.emailAddress
                  : TextInputType.phone,
              style: const TextStyle(fontSize: 16, color: C.txt),
              decoration: InputDecoration(
                hintText: _emailTab ? 'Логин или email' : 'Номер телефона',
                hintStyle: const TextStyle(color: C.gray, fontSize: 16),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Password field
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: C.border),
              borderRadius: BorderRadius.circular(14),
            ),
            child: TextField(
              controller: _pass,
              obscureText: !_showPass,
              style: const TextStyle(fontSize: 16, color: C.txt),
              onSubmitted: (_) => _login(),
              decoration: InputDecoration(
                hintText: 'Пароль',
                hintStyle: const TextStyle(color: C.gray, fontSize: 16),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _showPass
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: C.gray,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _showPass = !_showPass),
                ),
              ),
            ),
          ),

          if (_err != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: C.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: C.red, size: 17),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _err!,
                      style: const TextStyle(color: C.red, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),

          // Далее button
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: _loading ? null : _login,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 17),
                decoration: BoxDecoration(
                  color: C.txt,
                  borderRadius: BorderRadius.circular(32),
                ),
                alignment: Alignment.center,
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        'Далее',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Создать ID button
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, slide(const RegisterScreen()));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 17),
                decoration: BoxDecoration(
                  border: Border.all(color: C.border),
                  borderRadius: BorderRadius.circular(32),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Создать ID',
                  style: TextStyle(
                    color: C.txt,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    ),
  );
}

class _Tab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _Tab(this.label, this.active, this.onTap);
  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: active ? C.txt : C.gray,
          ),
        ),
      ),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
//  REGISTER
// ═══════════════════════════════════════════════════════════════════
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegState();
}

class _RegState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  bool _loading = false, _showPass = false;
  String? _err;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _pass2.dispose();
    super.dispose();
  }

  Future<void> _reg() async {
    if ([_name, _email, _pass, _pass2].any((c) => c.text.trim().isEmpty)) {
      setState(() => _err = 'Заполните все поля');
      return;
    }
    if (_pass.text != _pass2.text) {
      setState(() => _err = 'Пароли не совпадают');
      return;
    }
    if (_pass.text.length < 6) {
      setState(() => _err = 'Пароль минимум 6 символов');
      return;
    }
    setState(() {
      _loading = true;
      _err = null;
    });
    final e = await AuthSvc.register(
      _name.text.trim(),
      _email.text,
      _pass.text,
    );
    if (mounted) {
      setState(() {
        _loading = false;
        _err = e;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: C.bg,
    appBar: AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Создать аккаунт',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
      centerTitle: true,
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 12),
          _inp(_name, 'Ваше имя', Icons.person_outline),
          const SizedBox(height: 12),
          _inp(
            _email,
            'Email',
            Icons.email_outlined,
            type: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          _inp(
            _pass,
            'Пароль (мин. 6 символов)',
            Icons.lock_outlined,
            obscure: !_showPass,
            suffix: IconButton(
              icon: Icon(
                _showPass
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: C.gray,
                size: 20,
              ),
              onPressed: () => setState(() => _showPass = !_showPass),
            ),
          ),
          const SizedBox(height: 12),
          _inp(_pass2, 'Подтвердите пароль', Icons.lock_outline, obscure: true),
          if (_err != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: C.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: C.red, size: 17),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _err!,
                      style: const TextStyle(color: C.red, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: _loading ? null : _reg,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 17),
                decoration: BoxDecoration(
                  color: C.txt,
                  borderRadius: BorderRadius.circular(32),
                ),
                alignment: Alignment.center,
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        'Зарегистрироваться',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    ),
  );

  Widget _inp(
    TextEditingController c,
    String hint,
    IconData icon, {
    TextInputType type = TextInputType.text,
    bool obscure = false,
    Widget? suffix,
  }) => Container(
    decoration: BoxDecoration(
      border: Border.all(color: C.border),
      borderRadius: BorderRadius.circular(14),
    ),
    child: TextField(
      controller: c,
      obscureText: obscure,
      keyboardType: type,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: C.gray),
        prefixIcon: Icon(icon, color: C.gray, size: 20),
        suffixIcon: suffix,
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
//  MAIN SHELL — bottom navigation
// ═══════════════════════════════════════════════════════════════════
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: _tab == 2
        ? const SubscribeScreen()
        : IndexedStack(
            index: _tab > 2 ? _tab - 1 : _tab,
            children: const [
              MyBooksScreen(),
              FeedScreen(),
              SearchScreen(),
              ProfileScreen(),
            ],
          ),
    bottomNavigationBar: _BottomNav(
      current: _tab,
      onTap: (i) => setState(() => _tab = i),
    ),
  );
}

// ── Bottom Navigation — screenshot clone ──────────────────────────
class _BottomNav extends StatelessWidget {
  final int current;
  final void Function(int) onTap;
  const _BottomNav({required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: C.bg,
      border: Border(top: BorderSide(color: C.border, width: 0.5)),
    ),
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            // My Books
            _NavItem(
              icon: current == 0 ? Icons.menu_book : Icons.menu_book_outlined,
              active: current == 0,
              onTap: () => onTap(0),
            ),
            // Feed (cat/open book icon)
            _NavItem(
              icon: current == 1
                  ? Icons.auto_stories
                  : Icons.auto_stories_outlined,
              active: current == 1,
              onTap: () => onTap(1),
            ),
            // Center sparkle — gradient circle
            Expanded(
              child: GestureDetector(
                onTap: () => onTap(2),
                behavior: HitTestBehavior.opaque,
                child: Center(
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6FA8), Color(0xFFBF5AF2)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFBF5AF2).withValues(alpha: 0.4),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
            // Search
            _NavItem(
              icon: Icons.search,
              active: current == 3,
              onTap: () => onTap(3),
            ),
            // Profile — graduation cap avatar
            Expanded(
              child: GestureDetector(
                onTap: () => onTap(4),
                behavior: HitTestBehavior.opaque,
                child: Center(
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3C0),
                      shape: BoxShape.circle,
                      border: current == 4
                          ? Border.all(color: C.txt, width: 2)
                          : null,
                    ),
                    child: Icon(
                      Icons.school,
                      size: 17,
                      color: current == 4 ? C.txt : C.gray,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _NavItem({
    required this.icon,
    required this.active,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Icon(
          icon,
          size: 27,
          color: active ? C.txt : const Color(0xFFAEAEB2),
        ),
      ),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
//  MY BOOKS SCREEN — Firestore real-time
// ═══════════════════════════════════════════════════════════════════
class MyBooksScreen extends StatelessWidget {
  const MyBooksScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: C.bg,
    body: SafeArea(
      child: Column(
        children: [
          // ── AppBar ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 16, 0),
            child: Row(
              children: [
                const Text(
                  'Мои книги',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: C.txt,
                    letterSpacing: -0.5,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(
                    Icons.notifications_none_outlined,
                    size: 28,
                    color: C.txt,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    slide(const _NotificationsScreen()),
                  ),
                ),
              ],
            ),
          ),
          // ── Content ────────────────────────────────────────────
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: DB.progressStream(),
              builder: (ctx, pSnap) {
                final progMap = <String, int>{};
                if (pSnap.hasData) {
                  for (final d in pSnap.data!.docs) {
                    final m = d.data() as Map<String, dynamic>;
                    progMap[m['bookId'] as String] = (m['percent'] as num)
                        .toInt();
                  }
                }
                final reading = kBooks
                    .where(
                      (b) =>
                          (progMap[b.id] ?? 0) > 0 &&
                          (progMap[b.id] ?? 0) < 100,
                    )
                    .toList();
                final finished = kBooks
                    .where((b) => progMap[b.id] == 100)
                    .toList();

                return StreamBuilder<DocumentSnapshot>(
                  stream: DB.userStream(),
                  builder: (_, uSnap) {
                    final ud = uSnap.data?.data() as Map<String, dynamic>?;
                    final minToday = (ud?['minToday'] as num?)?.toInt() ?? 0;

                    return ListView(
                      children: [
                        // Stats card
                        _StatsCard(minToday: minToday),
                        const SizedBox(height: 12),

                        // Reading in progress
                        if (reading.isNotEmpty) ...[
                          _SectionHeader(
                            title: 'Сейчас читаю',
                            count: reading.length,
                          ),
                          ...reading.map(
                            (b) => _ReadingTile(
                              book: b,
                              pct: progMap[b.id] ?? 0,
                              onTap: () => Navigator.push(
                                ctx,
                                slide(BookDetailScreen(book: b)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],

                        // Empty state
                        if (reading.isEmpty && finished.isEmpty)
                          _EmptyLibraryCard(onTap: () {}),

                        // Finished
                        if (finished.isNotEmpty) ...[
                          _SectionHeader(
                            title: 'Прочитанные',
                            count: finished.length,
                          ),
                          ...finished.map(
                            (b) => _ReadingTile(
                              book: b,
                              pct: 100,
                              onTap: () => Navigator.push(
                                ctx,
                                slide(BookDetailScreen(book: b)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],

                        const Divider(height: 1, color: C.border),
                        // Цитаты / Заметки / Впечатления
                        _QuickStatsRow(),

                        const Divider(height: 1, color: C.border),
                        const SizedBox(height: 8),

                        // Menu
                        _MenuRow(
                          Icons.book_outlined,
                          'Все',
                          kBooks.length,
                          onTap: () => Navigator.push(
                            ctx,
                            slide(const AllBooksScreen()),
                          ),
                        ),
                        const _RowDivider(),
                        _MenuRow(
                          Icons.flag_outlined,
                          'Законченные',
                          finished.length,
                          onTap: () => Navigator.push(
                            ctx,
                            slide(
                              FilteredBooksScreen(
                                title: 'Законченные',
                                books: finished,
                              ),
                            ),
                          ),
                        ),
                        const _RowDivider(),
                        _MenuRow(Icons.shelves, 'Мои полки', 0, onTap: () {}),
                        const _RowDivider(),
                        _MenuRow(
                          Icons.library_add_check_outlined,
                          'Слежу за полками',
                          0,
                          onTap: () {},
                        ),
                        const _RowDivider(),
                        _MenuRow(
                          Icons.person_outline,
                          'Подписки на авторов',
                          0,
                          onTap: () {},
                        ),

                        const SizedBox(height: 32),
                        // Upload EPUB
                        GestureDetector(
                          onTap: () => snack(ctx, 'Загрузка пока недоступна'),
                          child: const Column(
                            children: [
                              Icon(
                                Icons.cloud_upload_outlined,
                                size: 32,
                                color: C.gray,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Загрузить книгу в формате',
                                style: TextStyle(fontSize: 14, color: C.gray),
                              ),
                              Text(
                                'EPUB или FB2',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: C.txt,
                                ),
                              ),
                              SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _StatsCard extends StatelessWidget {
  final int minToday;
  const _StatsCard({required this.minToday});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: C.border),
    ),
    child: Column(
      children: [
        Row(
          children: [
            _StatCol('$minToday мин', 'сегодня'),
            const SizedBox(width: 24),
            _StatCol('0 дней', 'в мае'),
            const SizedBox(width: 24),
            _StatCol('0 дней', 'подряд'),
            const Spacer(),
            const Icon(Icons.chevron_right, color: C.gray, size: 20),
          ],
        ),
        const SizedBox(height: 14),
        const Divider(height: 1, color: C.border),
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF9C27B0), Color(0xFFBF5AF2)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.view_in_ar_outlined,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Первая награда',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  Text(
                    'Почитайте 10 минут',
                    style: TextStyle(color: C.gray, fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'Прочитаю в 2026',
                  style: TextStyle(color: C.gray, fontSize: 11),
                ),
                const SizedBox(height: 5),
                SizedBox(
                  width: 100,
                  height: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (minToday / 10).clamp(0.0, 1.0),
                      backgroundColor: C.bgCard,
                      valueColor: const AlwaysStoppedAnimation(C.txt),
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                const Icon(Icons.info_outline, size: 14, color: C.grayL),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}

class _StatCol extends StatelessWidget {
  final String v, l;
  const _StatCol(this.v, this.l);
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(l, style: const TextStyle(fontSize: 10, color: C.gray)),
      Text(
        v,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: C.txt,
        ),
      ),
    ],
  );
}

class _EmptyLibraryCard extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyLibraryCard({required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 12),
    padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: C.border),
    ),
    child: Column(
      children: [
        // book with star illustration
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF8A65), Color(0xFFFF5252)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.menu_book, color: Colors.white, size: 48),
              Positioned(
                bottom: 12,
                right: 10,
                child: Icon(Icons.star, color: Colors.yellow, size: 22),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Перейти в Библиотеку',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'А здесь будет всё, что вам\nзахочется почитать',
          textAlign: TextAlign.center,
          style: TextStyle(color: C.gray, fontSize: 14, height: 1.4),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              color: C.txt,
              borderRadius: BorderRadius.circular(28),
            ),
            alignment: Alignment.center,
            child: const Text(
              'Найти интересные книги',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _ReadingTile extends StatelessWidget {
  final Book book;
  final int pct;
  final VoidCallback onTap;
  const _ReadingTile({
    required this.book,
    required this.pct,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.border),
      ),
      child: Row(
        children: [
          _BookCoverWidget(book: book, width: 52, height: 72),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title.replaceAll('\n', ' '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  book.author,
                  style: const TextStyle(color: C.gray, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$pct%',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '${100 - pct}% осталось',
                      style: const TextStyle(color: C.gray, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct / 100,
                    minHeight: 4,
                    backgroundColor: C.bgCard,
                    valueColor: const AlwaysStoppedAnimation(C.txt),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  const _SectionHeader({required this.title, required this.count});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: Row(
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const Spacer(),
        Text('$count', style: const TextStyle(color: C.gray, fontSize: 14)),
        const Icon(Icons.chevron_right, color: C.gray, size: 18),
      ],
    ),
  );
}

class _QuickStatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    children: [
      _QStat(Icons.auto_awesome_outlined, 'Цитаты', 0),
      Container(width: 0.5, height: 68, color: C.border),
      _QStat(Icons.edit_note_outlined, 'Заметки', 0),
      Container(width: 0.5, height: 68, color: C.border),
      _QStat(Icons.sentiment_satisfied_outlined, 'Впечатления', 0),
    ],
  );
}

class _QStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final int n;
  const _QStat(this.icon, this.label, this.n);
  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        children: [
          Icon(icon, size: 26, color: C.txt),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: C.txt,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text('$n', style: const TextStyle(fontSize: 13, color: C.gray)),
        ],
      ),
    ),
  );
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;
  const _MenuRow(this.icon, this.label, this.count, {required this.onTap});
  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    dense: true,
    leading: Icon(icon, size: 22, color: C.txt),
    title: Text(label, style: const TextStyle(fontSize: 15, color: C.txt)),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$count', style: const TextStyle(color: C.gray, fontSize: 14)),
        const SizedBox(width: 4),
        const Icon(Icons.chevron_right, color: C.gray, size: 18),
      ],
    ),
  );
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(left: 56),
    child: Divider(height: 1, color: C.border),
  );
}

// ═══════════════════════════════════════════════════════════════════
//  ALL BOOKS / FILTERED
// ═══════════════════════════════════════════════════════════════════
class AllBooksScreen extends StatelessWidget {
  const AllBooksScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'Все книги',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    body: ListView.builder(
      itemCount: kBooks.length,
      itemBuilder: (ctx, i) => _BookListRow(
        book: kBooks[i],
        onTap: () =>
            Navigator.push(ctx, slide(BookDetailScreen(book: kBooks[i]))),
      ),
    ),
  );
}

class FilteredBooksScreen extends StatelessWidget {
  final String title;
  final List<Book> books;
  const FilteredBooksScreen({
    super.key,
    required this.title,
    required this.books,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    ),
    body: books.isEmpty
        ? const Center(
            child: Text('Нет книг', style: TextStyle(color: C.gray)),
          )
        : ListView.builder(
            itemCount: books.length,
            itemBuilder: (ctx, i) => _BookListRow(
              book: books[i],
              onTap: () =>
                  Navigator.push(ctx, slide(BookDetailScreen(book: books[i]))),
            ),
          ),
  );
}

// ═══════════════════════════════════════════════════════════════════
//  FEED SCREEN — Главное / Аудио / Детям
// ═══════════════════════════════════════════════════════════════════
class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});
  @override
  State<FeedScreen> createState() => _FeedState();
}

class _FeedState extends State<FeedScreen> with SingleTickerProviderStateMixin {
  late TabController _tc;
  @override
  void initState() {
    super.initState();
    _tc = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final popular = List<Book>.from(kBooks)
      ..sort((a, b) => b.readers.compareTo(a.readers));
    final newBooks = kBooks.where((b) => b.isNew).toList();
    final audio = kBooks.where((b) => b.isAudio).toList();
    final audioNew = kBooks.where((b) => b.isAudio && b.isNew).toList();

    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: AnimatedBuilder(
                  animation: _tc,
                  builder: (context, child) => Row(
                    children: [
                      _FeedTab('Главное', 0, _tc),
                      const SizedBox(width: 20),
                      _FeedTab('Аудио', 1, _tc),
                      const SizedBox(width: 20),
                      _FeedTab('Детям', 2, _tc),
                    ],
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
          ],
          body: TabBarView(
            controller: _tc,
            children: [
              _MainTab(
                popular: popular,
                newBooks: newBooks,
                audioNew: audioNew,
              ),
              _AudioTab(audio: audio),
              _KidsTab(),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedTab extends StatelessWidget {
  final String text;
  final int idx;
  final TabController tc;
  const _FeedTab(this.text, this.idx, this.tc);
  @override
  Widget build(BuildContext context) {
    final active = tc.index == idx;
    return GestureDetector(
      onTap: () => tc.animateTo(idx),
      child: Text(
        text,
        style: TextStyle(
          fontSize: active ? 28 : 22,
          fontWeight: active ? FontWeight.w800 : FontWeight.w500,
          color: active ? C.txt : C.gray,
          letterSpacing: -0.5,
          height: 1.1,
        ),
      ),
    );
  }
}

// ── Filter chips row ───────────────────────────────────────────────
class _FilterChips extends StatelessWidget {
  final List<String> labels;
  const _FilterChips(this.labels);
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 42,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      children: [
        Container(
          width: 38,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: C.border),
          ),
          child: const Icon(Icons.grid_view_rounded, size: 16, color: C.txt),
        ),
        const SizedBox(width: 8),
        ...labels.map(
          (l) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: C.border),
              ),
              child: Text(
                l,
                style: const TextStyle(fontSize: 14, color: C.txt),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

// ── Section header ─────────────────────────────────────────────────
class _SH extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const _SH({required this.title, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: C.txt,
              letterSpacing: -0.3,
            ),
          ),
        ),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action!,
              style: const TextStyle(fontSize: 15, color: C.gray),
            ),
          ),
      ],
    ),
  );
}

// ── Hero Carousel ──────────────────────────────────────────────────
class _HeroCarousel extends StatelessWidget {
  final List<Book> books;
  final String btnLabel;
  final bool audioToggle;
  const _HeroCarousel({
    required this.books,
    required this.btnLabel,
    this.audioToggle = false,
  });

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFF0F5), Color(0xFFFCFCFC)],
            ),
          ),
          child: SizedBox(
            height: 280,
            child: PageView.builder(
              controller: PageController(viewportFraction: 0.68),
              itemCount: books.length,
              itemBuilder: (ctx, i) {
                final b = books[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 16,
                  ),
                  child: GestureDetector(
                    onTap: () =>
                        Navigator.push(ctx, slide(BookDetailScreen(book: b))),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        _BookCoverWidget(book: b, width: 180, height: 248),
                        if (audioToggle && i == 0)
                          Positioned(
                            bottom: 52,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _OffToggle(),
                                  SizedBox(width: 6),
                                  Text(
                                    'OFF',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: C.gray,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: GestureDetector(
            onTap: () => snack(context, btnLabel),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: C.txt,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    btnLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OffToggle extends StatelessWidget {
  const _OffToggle();
  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 22,
    decoration: BoxDecoration(
      color: const Color(0xFFE5E5EA),
      borderRadius: BorderRadius.circular(11),
    ),
    padding: const EdgeInsets.all(2),
    alignment: Alignment.centerLeft,
    child: Container(
      width: 18,
      height: 18,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    ),
  );
}

// ── Horizontal covers row ─────────────────────────────────────────
class _HorzCovers extends StatelessWidget {
  final List<Book> books;
  final double h;
  final bool square;
  const _HorzCovers(this.books, {this.h = 165, this.square = false});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: h,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: books.length,
      separatorBuilder: (context, index) => const SizedBox(width: 10),
      itemBuilder: (ctx, i) {
        final b = books[i];
        final w = square ? h : h * 0.66;
        return GestureDetector(
          onTap: () => Navigator.push(ctx, slide(BookDetailScreen(book: b))),
          child: _BookCoverWidget(book: b, width: w, height: h, square: square),
        );
      },
    ),
  );
}

class _MainTab extends StatelessWidget {
  final List<Book> popular, newBooks, audioNew;
  const _MainTab({
    required this.popular,
    required this.newBooks,
    required this.audioNew,
  });
  @override
  Widget build(BuildContext context) => ListView(
    children: [
      const _FilterChips(['Проза', 'Классика', 'Саморазвитие', 'Психология']),
      const SizedBox(height: 4),
      _HeroCarousel(
        books: popular.take(5).toList(),
        btnLabel: 'Добавить книгу',
      ),
      const SizedBox(height: 20),
      _SH(
        title: 'Вам может понравиться',
        action: 'Все',
        onAction: () => Navigator.push(
          context,
          slide(FilteredBooksScreen(title: 'Популярные', books: popular)),
        ),
      ),
      const SizedBox(height: 12),
      _HorzCovers(popular.take(6).toList()),
      const SizedBox(height: 24),
      _SH(
        title: 'Новинки',
        action: 'Все',
        onAction: () => Navigator.push(
          context,
          slide(FilteredBooksScreen(title: 'Новинки', books: newBooks)),
        ),
      ),
      const SizedBox(height: 12),
      _HorzCovers(newBooks),
      const SizedBox(height: 24),
      _SH(title: 'Новинки: аудио', action: 'Все', onAction: () {}),
      const SizedBox(height: 12),
      _HorzCovers(audioNew, h: 165, square: false),
      const SizedBox(height: 32),
    ],
  );
}

class _AudioTab extends StatelessWidget {
  final List<Book> audio;
  const _AudioTab({required this.audio});
  @override
  Widget build(BuildContext context) => ListView(
    children: [
      const _FilterChips(['Проза', 'Саморазвитие', 'Классика']),
      const SizedBox(height: 4),
      _HeroCarousel(
        books: audio.take(5).toList(),
        btnLabel: 'Добавить аудиокнигу',
        audioToggle: true,
      ),
      const SizedBox(height: 20),
      _SH(
        title: 'Суперхиты',
        action: 'Все',
        onAction: () => Navigator.push(
          context,
          slide(FilteredBooksScreen(title: 'Аудиокниги', books: audio)),
        ),
      ),
      const SizedBox(height: 12),
      _HorzCovers(audio.take(4).toList(), h: 220, square: true),
      const SizedBox(height: 32),
    ],
  );
}

class _KidsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final kids = kBooks.take(6).toList();
    return ListView(
      children: [
        const _FilterChips(['13-16 лет', 'Малышам', '4-6 лет', 'Аудио']),
        const SizedBox(height: 4),
        _HeroCarousel(books: kids, btnLabel: 'Добавить книгу'),
        const SizedBox(height: 20),
        _SH(title: 'Вам может понравиться', action: 'Все', onAction: () {}),
        const SizedBox(height: 12),
        _HorzCovers(kids),
        const SizedBox(height: 32),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
//  SEARCH SCREEN — скриншоттарға сәйкес
// ═══════════════════════════════════════════════════════════════════
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchState();
}

class _SearchState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  Timer? _saveTimer;
  List<Book> _results = [];
  bool _hasQ = false, _focused = false;
  String _filterType = 'Все'; // Все / Книги / Авторы / Серии / Полки

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _search(String q) {
    final ql = q.toLowerCase().trim();
    _saveTimer?.cancel();
    if (ql.length >= 2) {
      _saveTimer = Timer(const Duration(milliseconds: 650), () {
        DB.saveSearch(q);
      });
    }
    setState(() {
      _hasQ = q.trim().isNotEmpty;
      _results = ql.isEmpty
          ? []
          : kBooks
                .where(
                  (b) => _bookSearchText(b).contains(ql),
                )
                .toList();
    });
  }

  String _bookSearchText(Book b) => [
    b.title,
    b.author,
    b.genre,
    ...b.tags,
    ...b.aliases,
  ].join(' ').replaceAll('\n', ' ').toLowerCase();

  void _applySearchQuery(String query) {
    _ctrl.text = query;
    _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
    _focus.requestFocus();
    _search(query);
    DB.saveSearch(query);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: C.bg,
    body: SafeArea(
      child: Column(
        children: [
          // ── Search bar ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 38,
                    decoration: BoxDecoration(
                      color: C.bgCard,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: _ctrl,
                      focusNode: _focus,
                      onChanged: _search,
                      style: const TextStyle(fontSize: 16),
                      decoration: InputDecoration(
                        hintText: 'Книги, авторы, жанры',
                        hintStyle: const TextStyle(color: C.gray, fontSize: 15),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: C.gray,
                          size: 19,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 9),
                        suffixIcon: _ctrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.cancel,
                                  size: 17,
                                  color: C.gray,
                                ),
                                onPressed: () {
                                  _ctrl.clear();
                                  _search('');
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
                if (_focused || _hasQ) ...[
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      _ctrl.clear();
                      _search('');
                      _focus.unfocus();
                    },
                    child: const Text(
                      'Отменить',
                      style: TextStyle(fontSize: 16, color: C.txt),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // ── Filter pills (when results) ───────────────────────
          if (_hasQ && _results.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: ['Все', 'Книги', 'Серии', 'Авторы', 'Полки']
                    .map(
                      (f) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _filterType = f),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: _filterType == f ? C.txt : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _filterType == f ? C.txt : C.border,
                              ),
                            ),
                            child: Text(
                              f,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: _filterType == f ? Colors.white : C.txt,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],

          // ── Body ───────────────────────────────────────────────
          Expanded(
            child: _focused && !_hasQ
                ? _SearchFocusedState(onQueryTap: _applySearchQuery)
                : !_hasQ
                ? _SearchHomeState(onQueryTap: _applySearchQuery)
                : _results.isEmpty
                ? _SearchEmpty()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                        child: Text(
                          'Найдено: ${_results.length}',
                          style: const TextStyle(color: C.gray, fontSize: 13),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _results.length,
                          itemBuilder: (ctx, i) => _SearchResultRow(
                            book: _results[i],
                            onAdd: () => snack(
                              ctx,
                              'Добавлено: ${_results[i].title.replaceAll('\n', ' ')}',
                            ),
                            onTap: () => Navigator.push(
                              ctx,
                              slide(BookDetailScreen(book: _results[i])),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    ),
  );
}

class _SearchFocusedState extends StatelessWidget {
  final ValueChanged<String> onQueryTap;
  const _SearchFocusedState({required this.onQueryTap});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 46, 16, 24),
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF8C65), Color(0xFFFF4B6E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.manage_search,
                color: Colors.white,
                size: 48,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Попробуйте поискать книгу\nили автора',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: C.txt,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'История поиска синхронизируется через Firestore',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: C.gray, height: 1.35),
            ),
          ],
        ),
      ),
      const SizedBox(height: 30),
      _SearchHistory(onQueryTap: onQueryTap),
    ],
  );
}

class _SearchHistory extends StatelessWidget {
  final ValueChanged<String> onQueryTap;
  const _SearchHistory({required this.onQueryTap});

  @override
  Widget build(BuildContext context) {
    if (AuthSvc.user == null) return const SizedBox.shrink();
    return StreamBuilder<QuerySnapshot>(
      stream: DB.searchesStream(),
      builder: (context, snap) {
        final docs = snap.data?.docs ?? const <QueryDocumentSnapshot>[];
        final queries = docs
            .map((d) => (d.data() as Map<String, dynamic>)['query'] as String?)
            .whereType<String>()
            .where((q) => q.trim().isNotEmpty)
            .toList();
        if (queries.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'История поиска',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: queries
                  .map(
                    (q) => GestureDetector(
                      onTap: () => onQueryTap(q),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: C.bgCard,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: C.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.history,
                              size: 16,
                              color: C.gray,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                q,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: C.txt,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        );
      },
    );
  }
}

class _SearchEmpty extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.search_off, size: 60, color: C.border),
        SizedBox(height: 14),
        Text(
          'Ничего не найдено',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 6),
        Text(
          'Попробуйте другой запрос',
          style: TextStyle(color: C.gray, fontSize: 14),
        ),
      ],
    ),
  );
}

class _SearchHomeState extends StatelessWidget {
  final ValueChanged<String> onQueryTap;
  const _SearchHomeState({required this.onQueryTap});
  static const kTrending = [
    'Евгений Водолазкин. Последнее дело майора Чистова',
    'Бесплатные книги',
    'Только в LitStack',
    'Дюна. Фрэнк Герберт',
    'Атомные привычки',
  ];
  static const kCats = [
    'Саморазвитие',
    'Бесплатно',
    'Психология',
    'Классика',
    'Проза',
    'Здоровье',
    'Фантастика',
    'Романтика',
    'Бизнес',
    'Нон-фикшн',
    'Детективы',
    'Биографии и мемуары',
    'Триллеры и хорроры',
    'Фэнтези',
    'История',
    'Young Adult',
    'Книги на казахском языке',
  ];

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    children: [
      const SizedBox(height: 16),
      const Text(
        'Сейчас популярно',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: C.txt,
        ),
      ),
      const SizedBox(height: 12),
      ...kTrending.map(
        (t) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: GestureDetector(
            onTap: () => onQueryTap(t),
            child: Text(
              t,
              style: const TextStyle(fontSize: 15, color: C.txt, height: 1.5),
            ),
          ),
        ),
      ),
      _SearchHistory(onQueryTap: onQueryTap),
      const SizedBox(height: 24),
      const SizedBox(height: 24),
      const Text(
        'Категории',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: C.txt,
        ),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: kCats
            .map(
              (c) => GestureDetector(
                onTap: () {
                  final filtered = kBooks
                      .where((b) => b.genre == c || b.tags.contains(c))
                      .toList();
                  Navigator.push(
                    context,
                    slide(
                      FilteredBooksScreen(
                        title: c,
                        books: filtered.isEmpty ? kBooks : filtered,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: C.border),
                  ),
                  child: Text(
                    c,
                    style: const TextStyle(fontSize: 14, color: C.txt),
                  ),
                ),
              ),
            )
            .toList(),
      ),
      const SizedBox(height: 24),
      const Text(
        'Вам может понравиться',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 12),
      SizedBox(height: 165, child: _HorzCovers(kBooks.take(5).toList())),
      const SizedBox(height: 24),
      const Text(
        'Вам может понравиться: аудио',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 165,
        child: _HorzCovers(kBooks.where((b) => b.isAudio).take(4).toList()),
      ),
      const SizedBox(height: 32),
    ],
  );
}

// ── Search result row — скриншот: image + title + author + + button ─
class _SearchResultRow extends StatelessWidget {
  final Book book;
  final VoidCallback onTap, onAdd;
  const _SearchResultRow({
    required this.book,
    required this.onTap,
    required this.onAdd,
  });
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Row(
        children: [
          _BookCoverWidget(book: book, width: 56, height: 78),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title.replaceAll('\n', ' '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: C.txt,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  book.author,
                  style: const TextStyle(color: C.gray, fontSize: 13),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: C.bgCard,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Книга',
                        style: TextStyle(fontSize: 11, color: C.gray),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.people_outline, size: 13, color: C.gray),
                    const SizedBox(width: 3),
                    Text(
                      fmtNum(book.readers),
                      style: const TextStyle(fontSize: 12, color: C.gray),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: C.bgCard,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.add, size: 22, color: C.txt),
            ),
          ),
        ],
      ),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
//  PROFILE SCREEN — Firestore streams
// ═══════════════════════════════════════════════════════════════════
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: C.bg,
    body: StreamBuilder<DocumentSnapshot>(
      stream: DB.userStream(),
      builder: (_, snap) {
        final ud = snap.data?.data() as Map<String, dynamic>?;
        final name =
            ud?['name'] as String? ??
            AuthSvc.user?.displayName ??
            'Пользователь';
        final email = ud?['email'] as String? ?? AuthSvc.user?.email ?? '';

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: C.bg,
              pinned: false,
              floating: true,
              elevation: 0,
              scrolledUnderElevation: 0,
              toolbarHeight: 56,
              title: const Text(
                'Профиль',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: C.txt,
                  letterSpacing: -0.5,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: C.txt, size: 22),
                  onPressed: () => _editProfile(context, name),
                ),
              ],
            ),

            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Avatar + name ──────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFF3C0),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text('🎓', style: TextStyle(fontSize: 28)),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '@${email.split('@').first}',
                              style: const TextStyle(
                                color: C.gray,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ── Детский режим ──────────────────────────────
                  _ProfileSection(label: 'Детский режим'),
                  _ProfileGroup(
                    children: [
                      _ProfileTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFE0B2),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text('🐻', style: TextStyle(fontSize: 22)),
                          ),
                        ),
                        title: 'Включить',
                        subtitle: 'Книги 16+',
                        showEdit: true,
                        onTap: () {},
                      ),
                      _ProfileBanner(
                        emoji: '🦊',
                        title: 'Создайте детский аккаунт',
                        subtitle:
                            'Аккаунт в сервисах с защитой от взрослых тем',
                        onTap: () => _showKidsInfo(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── Настройки ─────────────────────────────────
                  _ProfileSection(label: 'Настройки'),
                  _ProfileGroup(
                    children: [
                      _ProfileRowItem('Подписчики', count: 0, onTap: () {}),
                      _ProfileRowItem('Подписки', count: 0, onTap: () {}),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _ProfileGroup(
                    children: [
                      _ProfileRowItem(
                        'Настройки чтения',
                        onTap: () => _readingSettings(context),
                      ),
                      _ProfileRowItem(
                        'Чтение без интернета',
                        onTap: () => snack(context, 'Доступно в Premium'),
                      ),
                      _ProfileRowItem(
                        'Прослушивание без интернета',
                        onTap: () => snack(context, 'Доступно в Premium'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _ProfileGroup(
                    children: [
                      _ProfileRowItem(
                        'Конфиденциальность',
                        onTap: () => snack(context, 'Открываем...'),
                      ),
                      _ProfileRowItem(
                        'Настройки уведомлений',
                        onTap: () => Navigator.push(
                          context,
                          slide(const _NotificationsScreen()),
                        ),
                      ),
                      _ProfileRowItem(
                        'Выбор иконки',
                        onTap: () => snack(context, 'Выбор иконки'),
                      ),
                      _ProfileRowItem(
                        'Выбор темы',
                        onTap: () => snack(context, 'Светлая тема активна'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _ProfileGroup(
                    children: [
                      _ProfileRowItem('Условия использования', onTap: () {}),
                      _ProfileRowItem(
                        'Политика конфиденциальности',
                        onTap: () {},
                      ),
                      _ProfileRowItem('Правила рекомендаций', onTap: () {}),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _ProfileGroup(
                    children: [
                      _ProfileRowItem(
                        'Активировать промокод',
                        onTap: () => _promoDialog(context),
                      ),
                      _ProfileRowItem('Частые вопросы', onTap: () {}),
                      _ProfileRowItem(
                        'Чат с поддержкой',
                        onTap: () {},
                        badge: true,
                      ),
                      _ProfileRowItem(
                        'Удалить аккаунт',
                        onTap: () => _deleteDialog(context),
                      ),
                      _ProfileRowItem(
                        'Выйти',
                        red: true,
                        onTap: () => _logoutDialog(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Center(
                    child: Text(
                      'LitStack 1.0.0 (Firebase)',
                      style: TextStyle(color: C.grayL, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );

  void _editProfile(BuildContext ctx, String cur) {
    final c = TextEditingController(text: cur);
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Редактировать профиль'),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(
            labelText: 'Имя',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () async {
              if (c.text.trim().isNotEmpty) {
                try {
                  await DB.updateName(c.text.trim());
                } catch (_) {}
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _readingSettings(BuildContext ctx) => showModalBottomSheet(
    context: ctx,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Настройки чтения',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 16),
          ListTile(
            leading: Icon(Icons.text_fields),
            title: Text('Шрифт'),
            trailing: Text('По умолчанию', style: TextStyle(color: C.gray)),
          ),
          ListTile(
            leading: Icon(Icons.brightness_6),
            title: Text('Яркость'),
            trailing: Text('Авто', style: TextStyle(color: C.gray)),
          ),
          SizedBox(height: 16),
        ],
      ),
    ),
  );

  void _promoDialog(BuildContext ctx) {
    final c = TextEditingController();
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Промокод'),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(
            hintText: 'Введите промокод',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              snack(
                ctx,
                c.text.isEmpty ? 'Введите промокод' : 'Промокод не найден',
              );
            },
            child: const Text('Применить'),
          ),
        ],
      ),
    );
  }

  void _deleteDialog(BuildContext ctx) => showDialog(
    context: ctx,
    builder: (_) => AlertDialog(
      title: const Text('Удалить аккаунт?'),
      content: const Text('Все данные будут удалены безвозвратно.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Отмена'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Удалить', style: TextStyle(color: C.red)),
        ),
      ],
    ),
  );

  void _logoutDialog(BuildContext ctx) => showDialog(
    context: ctx,
    builder: (_) => AlertDialog(
      title: const Text('Выйти?'),
      content: const Text('Вы уверены, что хотите выйти?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Нет'),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(ctx);
            await AuthSvc.signOut();
          },
          child: const Text('Выйти', style: TextStyle(color: C.red)),
        ),
      ],
    ),
  );

  void _showKidsInfo(BuildContext ctx) => showModalBottomSheet(
    context: ctx,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: C.bgCard,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 18, color: C.txt),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE0B2),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('🐻', style: TextStyle(fontSize: 72)),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Что такое детский аккаунт?',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: C.txt,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            'Отдельный аккаунт для ребёнка в сервисах.\nЗащищает от нежелательных взрослых тем',
            style: TextStyle(fontSize: 15, color: C.gray, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: () => Navigator.pop(ctx),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: C.txt,
                  borderRadius: BorderRadius.circular(32),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Узнать подробнее',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

// ── Profile components ─────────────────────────────────────────────
class _ProfileSection extends StatelessWidget {
  final String label;
  const _ProfileSection({required this.label});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: C.txt,
        letterSpacing: -0.3,
      ),
    ),
  );
}

class _ProfileGroup extends StatelessWidget {
  final List<Widget> children;
  const _ProfileGroup({required this.children});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: C.bgCard,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: List.generate(
        children.length * 2 - 1,
        (i) => i.isOdd
            ? const Padding(
                padding: EdgeInsets.only(left: 16),
                child: Divider(height: 1, color: Color(0xFFD1D1D6)),
              )
            : children[i ~/ 2],
      ),
    ),
  );
}

class _ProfileTile extends StatelessWidget {
  final Widget? leading;
  final String title;
  final String? subtitle;
  final bool showEdit;
  final VoidCallback onTap;
  const _ProfileTile({
    this.leading,
    required this.title,
    this.subtitle,
    this.showEdit = false,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    dense: false,
    leading: leading,
    title: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
    ),
    subtitle: subtitle != null
        ? Text(subtitle!, style: const TextStyle(color: C.gray))
        : null,
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showEdit) const Icon(Icons.edit_outlined, size: 18, color: C.gray),
        const SizedBox(width: 4),
        const Icon(Icons.chevron_right, size: 20, color: C.gray),
      ],
    ),
  );
}

class _ProfileBanner extends StatelessWidget {
  final String emoji, title, subtitle;
  final VoidCallback onTap;
  const _ProfileBanner({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: C.peach,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: C.txt2,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.close, size: 18, color: C.gray),
        ],
      ),
    ),
  );
}

class _ProfileRowItem extends StatelessWidget {
  final String title;
  final int? count;
  final bool red;
  final bool badge;
  final VoidCallback onTap;
  const _ProfileRowItem(
    this.title, {
    this.count,
    this.red = false,
    this.badge = false,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    dense: true,
    title: Text(
      title,
      style: TextStyle(fontSize: 16, color: red ? C.red : C.txt),
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (count != null)
          Text('$count', style: const TextStyle(color: C.gray, fontSize: 14)),
        if (badge)
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(right: 4),
            decoration: const BoxDecoration(
              color: C.red,
              shape: BoxShape.circle,
            ),
          ),
        if (!red) const Icon(Icons.chevron_right, size: 18, color: C.gray),
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
//  SUBSCRIBE SCREEN (center nav button)
// ═══════════════════════════════════════════════════════════════════
class SubscribeScreen extends StatelessWidget {
  const SubscribeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: C.bg,
    body: SafeArea(
      child: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 40),
              const _CoverMarquee(),
              const Spacer(),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Text(
                      'Читайте и слушайте книги\nпо подписке Плюс',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: C.txt,
                        height: 1.2,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 14),
                    Text(
                      'С мультиподпиской вам доступны большая библиотека, '
                      'удобная читалка и рекомендации.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: C.gray,
                        height: 1.45,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Подробнее о Плюсе',
                      style: TextStyle(
                        fontSize: 15,
                        color: C.gray,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: GestureDetector(
                  onTap: () => snack(context, 'Переходим к оформлению...'),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 17),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [C.gSub1, C.gSub2],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(32),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      '2 000 KZT в месяц',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Close
          Positioned(
            top: 10,
            right: 14,
            child: GestureDetector(
              onTap: () {},
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFE5E5EA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 20, color: C.txt),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _CoverMarquee extends StatefulWidget {
  const _CoverMarquee();
  @override
  State<_CoverMarquee> createState() => _CoverMarqueeState();
}

class _CoverMarqueeState extends State<_CoverMarquee>
    with SingleTickerProviderStateMixin {
  late AnimationController _ac;
  static const _w = 68.0, _h = 102.0, _gap = 6.0;
  late double _loop;

  @override
  void initState() {
    super.initState();
    _loop = kBooks.length * (_w + _gap);
    _ac = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (_loop * 26).round()),
    )..repeat();
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  Widget _row(List<Book> books, {double left = 0}) => Padding(
    padding: EdgeInsets.only(left: left),
    child: Row(
      children: books
          .map(
            (b) => Padding(
              padding: const EdgeInsets.only(right: _gap),
              child: _BookCoverWidget(book: b, width: _w, height: _h),
            ),
          )
          .toList(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s1 = [...kBooks, ...kBooks];
    final s2 = [...kBooks.skip(kBooks.length ~/ 2), ...kBooks, ...kBooks];
    return SizedBox(
      height: 224,
      width: double.infinity,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _ac,
          builder: (context, child) => Transform.translate(
            offset: Offset(-_ac.value * _loop, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _row(s1),
                const SizedBox(height: 8),
                _row(s2, left: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
//  BOOK DETAIL — скриншот: Текст/Аудио tabs, centered cover,
//                stats row, Читать|Слушать button, sections
// ═══════════════════════════════════════════════════════════════════
class BookDetailScreen extends StatefulWidget {
  final Book book;
  const BookDetailScreen({super.key, required this.book});
  @override
  State<BookDetailScreen> createState() => _BookDetailState();
}

class _BookDetailState extends State<BookDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tc;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _tc = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.book;
    return StreamBuilder<DocumentSnapshot>(
      stream: DB.bookProgStream(b.id),
      builder: (_, pSnap) {
        final pd = pSnap.data?.data() as Map<String, dynamic>?;
        final pct = (pd?['percent'] as num?)?.toInt() ?? 0;

        return StreamBuilder<DocumentSnapshot>(
          stream: DB.bookmarkStream(b.id),
          builder: (_, bSnap) {
            final saved = bSnap.data?.exists ?? false;

            return Scaffold(
              backgroundColor: C.bg,
              body: CustomScrollView(
                slivers: [
                  // ── AppBar ───────────────────────────────────
                  SliverAppBar(
                    pinned: true,
                    backgroundColor: C.bg,
                    leading: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _CircleBtn(
                        icon: Icons.arrow_back_ios_rounded,
                        size: 18,
                        onTap: () => Navigator.pop(context),
                      ),
                    ),
                    title: Text(
                      b.title.replaceAll('\n', ' '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, color: C.txt),
                    ),
                    actions: [
                      _CircleBtn(
                        icon: Icons.download_outlined,
                        onTap: () => snack(context, 'Скачивание...'),
                      ),
                      const SizedBox(width: 4),
                      _CircleBtn(
                        icon: Icons.ios_share_outlined,
                        onTap: () => snack(context, 'Поделиться'),
                      ),
                      const SizedBox(width: 4),
                      _CircleBtn(
                        icon: Icons.more_horiz,
                        onTap: () => _moreSheet(context, b, saved),
                      ),
                      const SizedBox(width: 8),
                    ],
                    bottom: TabBar(
                      controller: _tc,
                      labelColor: C.txt,
                      unselectedLabelColor: C.gray,
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                      indicatorColor: C.txt,
                      indicatorWeight: 2,
                      tabs: const [
                        Tab(text: 'Текст'),
                        Tab(text: 'Аудио'),
                      ],
                    ),
                  ),

                  // ── Content ───────────────────────────────────
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        // Cover area with pink gradient bg
                        Container(
                          color: b.bg1.withValues(alpha: 0.12),
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: _BookCoverWidget(
                              book: b,
                              width: 180,
                              height: 250,
                            ),
                          ),
                        ),

                        // Title + author
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
                          child: Text(
                            b.title.replaceAll('\n', ' '),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: C.txt,
                              height: 1.2,
                            ),
                          ),
                        ),
                        Text(
                          b.author,
                          style: const TextStyle(fontSize: 15, color: C.gray),
                        ),

                        const SizedBox(height: 16),

                        // Stats row: Страниц / Читают / Цитат / Впечатлений / Полок
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Row(
                            children: [
                              _StatChip('${b.pages}', 'Страниц'),
                              const SizedBox(width: 20),
                              _StatChip(fmtNum(b.readers), 'Читают'),
                              const SizedBox(width: 20),
                              _StatChip(fmtNum(b.quotes), 'Цитат'),
                              const SizedBox(width: 20),
                              _StatChip(fmtNum(b.impressions), 'Впечатлений'),
                              const SizedBox(width: 20),
                              _StatChip(
                                '${(b.readers / 5000).round()}',
                                'Полок',
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // CTA button
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _buildCTA(context, b, pct),
                        ),

                        const SizedBox(height: 20),

                        // Progress (if reading)
                        if (pct > 0 && pct < 100) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '$pct% прочитано',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      '${100 - pct}% осталось',
                                      style: const TextStyle(
                                        color: C.gray,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: pct / 100,
                                    minHeight: 6,
                                    backgroundColor: C.bgCard,
                                    valueColor: const AlwaysStoppedAnimation(
                                      C.txt,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (pct == 100) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: C.green.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: C.green,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Книга прочитана',
                                    style: TextStyle(
                                      color: C.green,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Description
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: GestureDetector(
                            onTap: () => setState(() => _expanded = !_expanded),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  b.description,
                                  maxLines: _expanded ? null : 3,
                                  overflow: _expanded
                                      ? null
                                      : TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: C.txt2,
                                    height: 1.6,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _expanded ? 'Скрыть' : 'Читать далее',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: C.blue,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),
                        const Divider(
                          height: 1,
                          color: C.border,
                          indent: 20,
                          endIndent: 20,
                        ),
                        const SizedBox(height: 20),

                        // Цитаты section
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _SH(
                            title: 'Цитаты',
                            action: 'Все',
                            onAction: () {},
                          ),
                        ),
                        const SizedBox(height: 12),
                        _QuoteCard(book: b),
                        _QuoteCard(book: b, idx: 1),

                        const SizedBox(height: 20),

                        // С этой книгой читают
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _SH(
                            title: 'С этой книгой читают',
                            action: 'Все',
                            onAction: () {},
                          ),
                        ),
                        const SizedBox(height: 12),
                        _HorzCovers(
                          kBooks.where((x) => x.id != b.id).take(4).toList(),
                        ),

                        const SizedBox(height: 20),

                        // Впечатления section
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _SH(
                            title: 'Впечатления',
                            action: 'Все',
                            onAction: () {},
                          ),
                        ),
                        const SizedBox(height: 8),
                        _ImpressionsBar(book: b),
                        const SizedBox(height: 12),
                        _RateCard(),
                        const SizedBox(height: 20),
                        _BookCommentsSection(book: b),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCTA(BuildContext ctx, Book b, int pct) {
    if (pct > 0 && pct < 100) {
      return _SplitBtn(
        left: 'Продолжить чтение',
        right: b.isAudio ? 'Слушать' : null,
        onLeft: () =>
            Navigator.push(ctx, slide(ReaderScreen(book: b, initPct: pct))),
        onRight: b.isAudio ? () => snack(ctx, 'Открываем аудиоплеер...') : null,
      );
    }
    if (pct == 100) {
      return _SplitBtn(
        left: 'Читать снова',
        right: b.isAudio ? 'Слушать' : null,
        onLeft: () =>
            Navigator.push(ctx, slide(ReaderScreen(book: b, initPct: 0))),
        onRight: b.isAudio ? () => snack(ctx, 'Открываем аудиоплеер...') : null,
      );
    }
    if (b.isFree) {
      return _SplitBtn(
        left: 'Читать',
        right: b.isAudio ? 'Слушать' : null,
        onLeft: () => Navigator.push(ctx, slide(ReaderScreen(book: b))),
        onRight: b.isAudio ? () => snack(ctx, 'Открываем аудиоплеер...') : null,
      );
    }
    // Paid book — show trial + subscribe
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: C.border),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Бесплатный отрывок',
                style: TextStyle(fontSize: 15, color: C.txt),
              ),
              GestureDetector(
                onTap: () => Navigator.push(ctx, slide(ReaderScreen(book: b))),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: C.txt,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Читать',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => snack(ctx, 'Открываем подписку...'),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [C.gSub1, C.gSub2],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(32),
            ),
            child: const Column(
              children: [
                Text(
                  'Читать и слушать книги',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'Стоимость 2 000 KZT в месяц',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _moreSheet(BuildContext ctx, Book b, bool saved) => showModalBottomSheet(
    context: ctx,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: C.grayXL,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: Icon(
              saved ? Icons.bookmark : Icons.bookmark_border,
              color: C.txt,
            ),
            title: Text(saved ? 'Удалить из закладок' : 'Добавить в закладки'),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(ctx);
              Navigator.pop(ctx);
              try {
                if (saved) {
                  await DB.removeBookmark(b.id);
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Удалено из закладок'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                } else {
                  await DB.addBookmark(b.id);
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Добавлено в закладки ✓'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              } catch (_) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Ошибка. Проверьте интернет'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.share_outlined, color: C.txt),
            title: const Text('Поделиться'),
            onTap: () {
              Navigator.pop(ctx);
              snack(ctx, 'Поделиться');
            },
          ),
          ListTile(
            leading: const Icon(Icons.report_outlined, color: C.gray),
            title: const Text('Пожаловаться'),
            onTap: () => Navigator.pop(ctx),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

class _SplitBtn extends StatelessWidget {
  final String left;
  final String? right;
  final VoidCallback onLeft;
  final VoidCallback? onRight;
  const _SplitBtn({
    required this.left,
    this.right,
    required this.onLeft,
    this.onRight,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: C.txt,
      borderRadius: BorderRadius.circular(32),
    ),
    child: right != null
        ? Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    alignment: Alignment.center,
                    child: Text(
                      left,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
              Container(width: 0.5, height: 40, color: Colors.white24),
              const SizedBox(width: 4),
              const Icon(Icons.sync, color: Colors.white38, size: 18),
              const SizedBox(width: 4),
              Container(width: 0.5, height: 40, color: Colors.white24),
              Expanded(
                child: GestureDetector(
                  onTap: onRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    alignment: Alignment.center,
                    child: Text(
                      right!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          )
        : GestureDetector(
            onTap: onLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              alignment: Alignment.center,
              child: Text(
                left,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
  );
}

class _StatChip extends StatelessWidget {
  final String val, label;
  const _StatChip(this.val, this.label);
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        val,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      Text(label, style: const TextStyle(fontSize: 11, color: C.gray)),
    ],
  );
}

class _QuoteCard extends StatelessWidget {
  final Book book;
  final int idx;
  const _QuoteCard({required this.book, this.idx = 0});
  static const _quotes = [
    'Страх — убийца разума. Страх — это маленькая смерть, влекущая за собой полное уничтожение.',
    'Мы все здесь сумасшедшие. Я сумасшедший, да и ты сама тоже.',
  ];
  static const _users = ['Айзар М.', 'Екатерина Б.'];
  static const _times = ['9 г', '10 г'];
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: C.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: C.bgCard,
              child: const Icon(Icons.person, size: 16, color: C.gray),
            ),
            const SizedBox(width: 8),
            Text(
              _users[idx],
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(width: 6),
            Text(
              _times[idx],
              style: const TextStyle(color: C.gray, fontSize: 12),
            ),
            const Spacer(),
            const Icon(Icons.more_horiz, color: C.gray, size: 18),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          width: 3,
          height: 0,
          decoration: const BoxDecoration(color: Color(0xFFFFB300)),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Text(
            _quotes[idx % _quotes.length],
            style: const TextStyle(fontSize: 14, color: C.txt, height: 1.6),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Icon(Icons.favorite_border, size: 16, color: C.gray),
            const SizedBox(width: 4),
            Text(
              '${80 + idx * 17}',
              style: const TextStyle(color: C.gray, fontSize: 13),
            ),
            const SizedBox(width: 16),
            const Icon(Icons.chat_bubble_outline, size: 16, color: C.gray),
            const Spacer(),
            const Icon(Icons.ios_share_outlined, size: 16, color: C.gray),
          ],
        ),
      ],
    ),
  );
}

class _ImpressionsBar extends StatelessWidget {
  final Book book;
  const _ImpressionsBar({required this.book});
  @override
  Widget build(BuildContext context) {
    final total = book.impressions;
    final parts = [0.55, 0.25, 0.20];
    final colors = [
      const Color(0xFFFFB300),
      const Color(0xFFFF9F40),
      const Color(0xFF9C59FF),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Row(
              children: List.generate(
                3,
                (i) => Expanded(
                  flex: (parts[i] * 100).round(),
                  child: Container(height: 8, color: colors[i]),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _ImpChip('👍', (total * 0.55).round(), 'Советую'),
              const SizedBox(width: 16),
              _ImpChip('🐼', (total * 0.25).round(), 'Мило'),
              const SizedBox(width: 16),
              _ImpChip('😄', (total * 0.20).round(), 'Весело'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImpChip extends StatelessWidget {
  final String emoji;
  final int count;
  final String label;
  const _ImpChip(this.emoji, this.count, this.label);
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        '$emoji ${fmtNum(count)}',
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      Text(label, style: const TextStyle(fontSize: 11, color: C.gray)),
    ],
  );
}

class _RateCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: C.border),
    ),
    child: Column(
      children: [
        const Text(
          'Уже читали? Как вам?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: C.bgCard,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: const Text('👍', style: TextStyle(fontSize: 28)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: C.bgCard,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: const Text('👎', style: TextStyle(fontSize: 28)),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _BookCommentsSection extends StatefulWidget {
  final Book book;
  const _BookCommentsSection({required this.book});

  @override
  State<_BookCommentsSection> createState() => _BookCommentsSectionState();
}

class _BookCommentsSectionState extends State<_BookCommentsSection> {
  final _ctrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await DB.addComment(bookId: widget.book.id, text: text);
      _ctrl.clear();
      if (mounted) FocusScope.of(context).unfocus();
    } on FirebaseException catch (e) {
      if (mounted) {
        snack(context, AuthSvc._firebaseMsg(e));
      }
    } catch (e) {
      if (mounted) snack(context, 'Комментарий сақталмады: $e');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: C.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    hintText: 'Комментарий жазыңыз',
                    hintStyle: TextStyle(color: C.gray, fontSize: 14),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _sending ? null : _send,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: C.txt,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _sending
                      ? const Padding(
                          padding: EdgeInsets.all(10),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded,
                          color: Colors.white, size: 19),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: DB.commentsStream(widget.book.id),
          builder: (context, snap) {
            final docs = [...(snap.data?.docs ?? const <QueryDocumentSnapshot>[])];
            docs.sort((a, b) {
              final ad = a.data() as Map<String, dynamic>;
              final bd = b.data() as Map<String, dynamic>;
              final at = ad['ts'] as Timestamp?;
              final bt = bd['ts'] as Timestamp?;
              return (bt?.millisecondsSinceEpoch ?? 0)
                  .compareTo(at?.millisecondsSinceEpoch ?? 0);
            });
            if (docs.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: C.bgCard,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Әзірге комментарий жоқ',
                  style: TextStyle(color: C.gray, fontSize: 14),
                ),
              );
            }
            return Column(
              children: docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return _ReviewCard(
                  name: data['userName'] as String? ?? 'Пользователь',
                  time: _commentTime(data['ts'] as Timestamp?),
                  tags: const ['Firestore sync'],
                  text: data['commentText'] as String? ?? '',
                );
              }).toList(),
            );
          },
        ),
      ],
    ),
  );

  String _commentTime(Timestamp? ts) {
    if (ts == null) return 'қазір';
    final diff = DateTime.now().difference(ts.toDate());
    if (diff.inMinutes < 1) return 'қазір';
    if (diff.inHours < 1) return '${diff.inMinutes} м';
    if (diff.inDays < 1) return '${diff.inHours} ч';
    return '${diff.inDays} д';
  }
}

class _ReviewCard extends StatelessWidget {
  final String name, time, text;
  final List<String> tags;
  const _ReviewCard({
    required this.name,
    required this.time,
    required this.tags,
    required this.text,
  });
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: C.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: C.bgCard,
              child: const Icon(Icons.person, size: 16, color: C.gray),
            ),
            const SizedBox(width: 8),
            Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(width: 6),
            Text(time, style: const TextStyle(color: C.gray, fontSize: 12)),
            const Spacer(),
            const Icon(Icons.more_horiz, color: C.gray, size: 18),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: tags
              .map(
                (t) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: C.bgCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    t,
                    style: const TextStyle(fontSize: 13, color: C.txt),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 10),
        Text(
          text,
          style: const TextStyle(fontSize: 14, color: C.txt, height: 1.5),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Icon(Icons.favorite_border, size: 16, color: C.gray),
            const SizedBox(width: 4),
            const Text('4', style: TextStyle(color: C.gray, fontSize: 13)),
            const SizedBox(width: 16),
            const Icon(Icons.chat_bubble_outline, size: 16, color: C.gray),
            const Spacer(),
            const Icon(Icons.ios_share_outlined, size: 16, color: C.gray),
          ],
        ),
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
//  READER — scroll tracks progress → Firestore UPDATE (real-time)
// ═══════════════════════════════════════════════════════════════════
class ReaderScreen extends StatefulWidget {
  final Book book;
  final int initPct;
  const ReaderScreen({super.key, required this.book, this.initPct = 0});
  @override
  State<ReaderScreen> createState() => _ReaderState();
}

class _ReaderState extends State<ReaderScreen> {
  bool _showUI = true;
  double _fontSize = 16;
  bool _dark = false;
  late int _pct;
  int _lastSaved = -1;
  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();
    _pct = widget.initPct > 0 ? widget.initPct : 1;
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }

  String get _text => (kTexts[widget.book.id] ?? widget.book.description) * 6;

  void _scheduleSave(int pct) {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 2), () async {
      if (pct == _lastSaved) return;
      _lastSaved = pct;
      try {
        await DB.updateProgress(widget.book.id, pct); // ← Firestore UPDATE
        await DB.updateStats(pct ~/ 10 + 1); // ← Firestore UPDATE
      } catch (e) {
        debugPrint('Save error: $e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bg = _dark ? const Color(0xFF1A1A1A) : Colors.white;
    final tc = _dark ? const Color(0xFFDDDDDD) : const Color(0xFF1A1A1A);
    final b = widget.book;

    return Scaffold(
      backgroundColor: bg,
      body: GestureDetector(
        onTap: () => setState(() => _showUI = !_showUI),
        child: Stack(
          children: [
            // ── Scrollable text ─────────────────────────────────
            NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n is ScrollUpdateNotification &&
                    n.metrics.maxScrollExtent > 0) {
                  final np =
                      ((n.metrics.pixels / n.metrics.maxScrollExtent) * 98 + 1)
                          .round()
                          .clamp(1, 99);
                  if (np != _pct) {
                    setState(() => _pct = np);
                    _scheduleSave(np);
                  }
                }
                return false;
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 80, 24, 100),
                child: Text(
                  _text,
                  style: TextStyle(
                    fontSize: _fontSize,
                    color: tc,
                    height: 1.75,
                  ),
                ),
              ),
            ),

            // ── Top bar ─────────────────────────────────────────
            AnimatedOpacity(
              opacity: _showUI ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: IgnorePointer(
                ignoring: !_showUI,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [bg, bg.withValues(alpha: 0)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: SafeArea(
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.arrow_back_ios_rounded,
                            color: tc,
                            size: 20,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Text(
                            b.title.replaceAll('\n', ' '),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: tc,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            _dark
                                ? Icons.wb_sunny_outlined
                                : Icons.brightness_2_outlined,
                            color: tc,
                            size: 20,
                          ),
                          onPressed: () => setState(() => _dark = !_dark),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.text_fields_rounded,
                            color: tc,
                            size: 20,
                          ),
                          onPressed: () => _settingsSheet(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── Bottom progress ──────────────────────────────────
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: AnimatedOpacity(
                opacity: _showUI ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: IgnorePointer(
                  ignoring: !_showUI,
                  child: Container(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      12,
                      20,
                      MediaQuery.of(context).padding.bottom + 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [bg.withValues(alpha: 0), bg],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          '$_pct%',
                          style: TextStyle(
                            color: tc.withValues(alpha: 0.5),
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: _pct / 100,
                              minHeight: 3,
                              backgroundColor: tc.withValues(alpha: 0.12),
                              valueColor: AlwaysStoppedAnimation(tc),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'стр ${(b.pages * _pct / 100).round()}/${b.pages}',
                          style: TextStyle(
                            color: tc.withValues(alpha: 0.5),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _settingsSheet(BuildContext ctx) => showModalBottomSheet(
    context: ctx,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => StatefulBuilder(
      builder: (_, ss) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: C.grayXL,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Настройки чтения',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Размер текста', style: TextStyle(fontSize: 15)),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.remove_circle_outline,
                        color: C.txt,
                      ),
                      onPressed: () {
                        if (_fontSize > 12) {
                          setState(() => _fontSize--);
                          ss(() {});
                        }
                      },
                    ),
                    Text(
                      '${_fontSize.toInt()}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, color: C.txt),
                      onPressed: () {
                        if (_fontSize < 28) {
                          setState(() => _fontSize++);
                          ss(() {});
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Тёмная тема', style: TextStyle(fontSize: 15)),
                CupertinoSwitch(_dark, (v) {
                  setState(() => _dark = v);
                  ss(() {});
                }),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: C.bgCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Пример текста ${_fontSize.toInt()}',
                style: TextStyle(fontSize: _fontSize, color: C.txt),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}

// ── Simple Cupertino-style switch ──────────────────────────────────
class CupertinoSwitch extends StatelessWidget {
  final bool value;
  final void Function(bool) onChanged;
  const CupertinoSwitch(this.value, this.onChanged, {super.key});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => onChanged(!value),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 51,
      height: 31,
      decoration: BoxDecoration(
        color: value ? C.txt : C.grayXL,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(2),
      alignment: value ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        width: 27,
        height: 27,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
      ),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
//  NOTIFICATIONS SCREEN — скриншот: empty bell state
// ═══════════════════════════════════════════════════════════════════
class _NotificationsScreen extends StatelessWidget {
  const _NotificationsScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: C.bg,
    appBar: AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, size: 20, color: C.txt),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Настройки уведомлений',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: C.txt,
        ),
      ),
      centerTitle: true,
    ),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Bell illustration
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFB347), Color(0xFFFF6B9D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: Colors.white,
              size: 52,
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Узнавайте первыми о\nсамом интересном',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: C.txt,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Здесь будут уведомления о новинках\nв сериях книг, а ещё новости\nот ваших подписчиков',
              textAlign: TextAlign.center,
              style: TextStyle(color: C.gray, fontSize: 15, height: 1.45),
            ),
          ),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: C.txt,
                  borderRadius: BorderRadius.circular(32),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Включить уведомления',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
//  SHARED WIDGETS
// ═══════════════════════════════════════════════════════════════════

// ── Book Cover Widget ──────────────────────────────────────────────
class _BookCoverWidget extends StatelessWidget {
  final Book book;
  final double width, height;
  final bool square;
  const _BookCoverWidget({
    required this.book,
    required this.width,
    required this.height,
    this.square = false,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = square ? width * 0.09 : width * 0.11;
    final hasImage = book.coverImageUrl.trim().isNotEmpty;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [book.bg1, book.bg2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: book.bg1.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasImage)
            Positioned.fill(
              child: Image.network(
                book.coverImageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _CoverFallbackContent(
                  book: book,
                  width: width,
                  height: height,
                  square: square,
                  fontSize: fontSize,
                ),
              ),
            ),
          // Author text at top
          if (!hasImage && !square)
            Positioned(
              top: height * 0.07,
              left: 0,
              right: 0,
              child: Text(
                book.author.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: width * 0.07,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          // Center: emoji + title
          if (!hasImage)
            _CoverFallbackContent(
              book: book,
              width: width,
              height: height,
              square: square,
              fontSize: fontSize,
            ),
          // FREE badge
          if (book.isFree)
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'FREE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          // NEW badge
          if (book.isNew && !book.isFree)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: C.gPink1.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'NEW',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          // Audio badge
          if (book.isAudio)
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.headphones,
                  color: Colors.white,
                  size: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CoverFallbackContent extends StatelessWidget {
  final Book book;
  final double width, height, fontSize;
  final bool square;

  const _CoverFallbackContent({
    required this.book,
    required this.width,
    required this.height,
    required this.square,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: width * 0.06),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (square) Text(book.emoji, style: TextStyle(fontSize: width * 0.30)),
          if (!square) ...[
            SizedBox(height: height * 0.04),
            Text(book.emoji, style: TextStyle(fontSize: width * 0.22)),
          ],
          const SizedBox(height: 6),
          Text(
            book.title,
            textAlign: TextAlign.center,
            maxLines: square ? 3 : 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
        ],
      ),
    ),
  );
}

// ── Book list row ──────────────────────────────────────────────────
class _BookListRow extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;
  const _BookListRow({required this.book, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.border),
      ),
      child: Row(
        children: [
          _BookCoverWidget(book: book, width: 50, height: 70),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title.replaceAll('\n', ' '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: C.txt,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  book.author,
                  style: const TextStyle(fontSize: 12, color: C.gray),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 13,
                      color: Color(0xFFFFB300),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${book.rating}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: C.bgCard,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        book.genre,
                        style: const TextStyle(fontSize: 10, color: C.gray),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              book.isFree
                  ? const Text(
                      'Бесплатно',
                      style: TextStyle(
                        color: C.green,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : Text(
                      '${book.price.toInt()} ₸',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
              if (book.isAudio) ...[
                const SizedBox(height: 4),
                const Icon(Icons.headphones_rounded, size: 14, color: C.gray),
              ],
            ],
          ),
        ],
      ),
    ),
  );
}

// ── Circle button for app bar ──────────────────────────────────────
class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;
  const _CircleBtn({required this.icon, this.size = 20, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(color: C.bgCard, shape: BoxShape.circle),
      child: Icon(icon, size: size, color: C.txt),
    ),
  );
}
