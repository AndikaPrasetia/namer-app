import 'package:english_words/english_words.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// fungsi ini hanya memberi tahu Flutter untuk
// menjalankan aplikasi yang ditentukan pada MyApp.
void main() {
  runApp(const MyApp());
}

// Kode pada MyApp menyusun keseluruhan aplikasi.
// Kode ini membuat status seluruh aplikasi,
// memberi nama aplikasi, menentukan tema visual,
// dan mengatur widget "home"—titik awal aplikasi Anda.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Widget adalah elemen tempat Anda membangun setiap aplikasi Flutter.
  @override
  Widget build(BuildContext context) {
    // Status/State dibuat dan disediakan untuk seluruh aplikasi-
    // menggunakan ChangeNotifierProvider. Hal ini memungkinkan widget-
    // mana pun pada aplikasi untuk mendapatkan status.

    // MyAppState disediakan untuk seluruh widget dalam aplikasi
    // menggunakan ChangeNotifierProvider. Hal ini memungkinkan widget mana pun
    // yang berada di dalam subtree ini (yaitu seluruh aplikasi) untuk mengakses status.
    return ChangeNotifierProvider(
      create: (context) => MyAppState(),
      child: MaterialApp(
        title: 'Namer App',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.greenAccent),
        ),
        home: const MyHomePage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// MyAppState menjelaskan data yang diperlukan oleh aplikasi ini-
// agar berjalan dengan baik.

// Class status memperluas/extends ChangeNotifier,
// artinya ini dapat memberi tahu kode lain tentang perubahannya sendiri.
// Misalnya, jika pasangan kata saat ini berubah, beberapa widget
// dalam aplikasi perlu mengetahuinya.
class MyAppState extends ChangeNotifier {
  var current = WordPair.random();

  // 📜 HISTORY: Menyimpan riwayat semua WordPair yang pernah ditampilkan
  // - List kosong yang akan diisi dengan WordPair
  // - insert(0, current) menambah di index 0 (atas) untuk urutan terbaru → terlama
  var history = <WordPair>[];

  // 🔑 HISTORY LIST KEY: GlobalKey untuk mengontrol AnimatedList
  // - Digunakan untuk koordinasi antara data dan animasi di UI
  // - Optional (bisa null) untuk handle kasus where key belum di-assign
  GlobalKey? historyListKey;

  void getNext() {
    // 📥 TAMBAH KE HISTORY: Simpan current word sebelum ganti
    history.insert(0, current);

    // 🎬 ANIMATED LIST: Dapatkan state AnimatedList untuk trigger animasi
    var animatedList = historyListKey?.currentState as AnimatedListState?;
    animatedList?.insertItem(0); // 🎪 Trigger animasi insert item di index 0

    // 🔄 GENERATE WORD BARU
    current = WordPair.random();
    notifyListeners(); // 📢 Trigger UI update
  }

  // 💾 LIST FAVORITES: Menyimpan WordPair yang difavoritkan user
  var favorites = <WordPair>[];

  // ♥️ TOGGLE FAVORITE: Tambah/hapus current word dari favorites
  void toggleFavorite([WordPair? pair]) {
    pair = pair ?? current;
    if (favorites.contains(pair)) {
      favorites.remove(pair); // 🗑️ Remove if already favorited
    } else {
      favorites.add(pair); // ⭐ Add to favorites if not
    }
    notifyListeners(); // 🔄 Trigger UI update
  }

  // 🗑️ REMOVE FAVORITE: Method baru untuk hapus favorite secara manual
  // - Dipanggil dari FavoritesPage saat user hapus item
  // - Parameter WordPair menentukan item mana yang dihapus
  void removeFavorite(WordPair pair) {
    favorites.remove(pair);
    notifyListeners(); // 📢 Trigger update di FavoritesPage
  }
}

class MyHomePage extends StatefulWidget {
  // tanpa constructor ini dart akan memberikan warning:
  //  Constructors for public widgets should have a named 'key' parameter.
  // setelah di berikan constructor tambahkan const ketika memanggilnya:
  // home: const MyHomePage(),
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  var selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // menetapkan layar untuk page, berdasarkan nilai saat ini pada [selectedIndex]
    Widget page;
    switch (selectedIndex) {
      case 0:
        page = const GeneratorPage();
        break;
      case 1:
        page = const FavoritesPage();
        break;
      // jika index bukan 0 dan 1
      default:
        throw UnimplementedError('no widget for $selectedIndex');
    }

    // 🎨 COLOR SCHEME: Akses tema warna aplikasi sekali untuk efisiensi
    final colorScheme = Theme.of(context).colorScheme;

    // 🎯 MAIN AREA: Widget reusable untuk area konten utama
    // - ColoredBox: Container dengan warna background konsisten
    // - AnimatedSwitcher: Animasi transisi halus saat ganti halaman
    // - Duration 200ms: Transisi cepat dan responsive
    var mainArea = ColoredBox(
      color: colorScheme.surfaceVariant, // Warna background dari tema
      child: AnimatedSwitcher(
        duration:
            const Duration(milliseconds: 200), // ⏱ Durasi animasi transisi
        child: page, // 🎯 Halaman aktif (GeneratorPage/FavoritesPage)
      ),
    );

    return Scaffold(
      // 🎯 LAYOUTBUILDER: Widget yang responsive terhadap ukuran parent
      // - Membangun UI berdasarkan constraints (batasan ukuran) yang diberikan parent
      // - constraints berisi maxWidth/maxHeight yang tersedia untuk widget ini
      body: LayoutBuilder(
        // 📏 CONSTRAINTS: Object yang berinfo ukuran maksimal yang tersedia
        // - constraints.maxWidth = lebar maksimal yang bisa digunakan
        // - constraints.maxHeight = tinggi maksimal yang bisa digunakan
        // - Di sini kita gunakan maxWidth untuk menentukan extended NavigationRail
        builder: (context, constraints) {
          // 📱 RESPONSIVE BREAKPOINT:
          // - < 450px: Mobile layout dengan BottomNavigationBar
          // - >= 450px: Desktop/Tablet layout dengan NavigationRail
          if (constraints.maxWidth < 450) {
            // 📱 MOBILE LAYOUT: Bottom navigation bar
            return Column(
              children: [
                Expanded(child: mainArea), // 🎯 Area konten utama
                // SafeArea = Widget yang membuat child-nya aman dari notch/area-
                // yang tidak bisa diakses di perangkat
                SafeArea(
                  child: BottomNavigationBar(
                    // elevation: 0,
                    items: const [
                      // Daftar menu navigasi yang tersedia
                      // Item menu pertama
                      BottomNavigationBarItem(
                        icon: Icon(Icons.home), // 🏠 Icon menu Home
                        label: 'Home',
                      ),
                      // Item menu kedua
                      BottomNavigationBarItem(
                        icon: Icon(Icons.favorite), // ❤️ Icon menu Favorit
                        label: 'Favorites',
                      ),
                    ],
                    currentIndex: selectedIndex,
                    onTap: (value) {
                      setState(() {
                        selectedIndex = value; // 🔄 Update menu aktif
                      });
                    },
                  ),
                )
              ],
            );
          } else {
            // 💻 DESKTOP LAYOUT: Navigation rail sidebar
            return Row(
              children: [
                SafeArea(
                  child: NavigationRail(
                    extended: constraints.maxWidth >=
                        600, // 🔄 Extended mode untuk layar lebar
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Icons.home),
                        label: Text('Home'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.favorite),
                        label: Text('Favorites'),
                      ),
                    ],
                    selectedIndex: selectedIndex,
                    // Saat callback onDestinationSelected dipanggil,
                    // sebagai ganti hanya mencetak nilai baru ke konsol,
                    // Anda menetapkan nilai tersebut ke selectedIndex di dalam-
                    // panggilan setState(). Panggilan ini mirip dengan metode-
                    // notifyListeners() yang digunakan sebelumnya—metode ini-
                    // memastikan bahwa UI selalu diupdate.
                    onDestinationSelected: (value) {
                      setState(() {
                        selectedIndex = value; // 🔄 Update menu aktif
                      });
                    },
                  ),
                ),
                // Expanded = Widget yang mengisi semua ruang kosong di dalam parent
                Expanded(child: mainArea), // 🎯 Area konten utama
              ],
            );
          }
        },
      ),
    );
  }
}

// MyHomePage diekstrak ke dalam widget baru, GeneratorPage.
// Satu-satunya bagian dari widget MyHomePage lama yang tidak
// diekstrak adalah Scaffold.
class GeneratorPage extends StatelessWidget {
  // tanpa constructor ini dart akan memberikan warning:
  //  Constructors for public widgets should have a named 'key' parameter.
  // setelah di berikan constructor tambahkan const ketika memanggilnya:
  // child: const GeneratorPage(),
  const GeneratorPage({super.key});

  @override
  // Setiap widget menentukan metode build() yang dipanggil secara otomatis-
  // setiap kali kondisi widget berubah agar widget selalu dalam kondisi terbaru.
  Widget build(BuildContext context) {
    // MyHomePage melacak perubahan terhadap status aplikasi-
    // saat ini menggunakan metode watch.
    // Jika MyAppState berubah (karena notifyListeners dipanggil),
    // maka MyHomePage akan rebuild untuk menampilkan state yang baru.
    var appState = context.watch<MyAppState>();
    // [pair] ini meng-assign appState, dan mengakses satu-satunya-
    // property dari class tersebut, [current] (yang merupakan WordPair).
    var pair = appState.current;

    IconData icon;
    // icon logic: jika pair ada di List favorite:
    // icon favorite = fill; jika tidak, icon favorite = border
    if (appState.favorites.contains(pair)) {
      icon = Icons.favorite;
    } else {
      icon = Icons.favorite_border;
    }

    return Center(
      child: Column(
        // widget untuk men-center kan turunan-turunannya
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            height: 100, // Fixed height instead of flex: 3 expanded
            child: HistoryListView(),
          ),

          const SizedBox(height: 10), // spacer
          // BigCard adalah extracted widget dari widget Text
          BigCard(pair: pair), // Text diubah ke class BigCard (refactor)

          const SizedBox(height: 10), // spacer

          Row(
            // Row hanya mengambil ruang horizontal yang diperlukan (selebar children-nya).
            mainAxisSize: MainAxisSize.min,
            children: [
              // button dengan icon
              ElevatedButton.icon(
                onPressed: () {
                  // toggle favorite
                  appState.toggleFavorite();
                },
                icon: Icon(icon),
                label: const Text('Like'),
              ),

              const SizedBox(width: 10), // spacer

              // Next button
              ElevatedButton(
                  onPressed: () {
                    appState
                        .getNext(); // alih-alih print, ubah ke getNext agar word-pair berubah
                  },
                  child: const Text('Next')),
            ],
          )
        ],
      ),
    );
  }
}

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var appState = context.watch<MyAppState>();
    // 🔍 LOGIC JIKA FAVORITE MASIH KOSONG
    if (appState.favorites.isEmpty) {
      return const Center(
        child: Text('No favorites yet.'),
      );
    }
    // 📜 LISTVIEW = COLUMN YANG BISA DI-SCROLL
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(30),
          child: Text('You have '
              '${appState.favorites.length} favorites:'),
        ),
        Expanded(
          // Make better use of wide windows with a grid.
          child: GridView(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 400,
              childAspectRatio: 400 / 80,
            ),
            children: [
              for (var pair in appState.favorites)
                ListTile(
                  leading: IconButton(
                    icon: const Icon(Icons.delete_outline,
                        semanticLabel: 'Delete'),
                    color: theme.colorScheme.primary,
                    onPressed: () {
                      appState.removeFavorite(pair);
                    },
                  ),
                  title: Text(
                    pair.asLowerCase,
                    semanticsLabel: pair.asPascalCase,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// Pada menu Refactor, pilih Extract Widget.
// Tetapkan nama, seperti BigCard, lalu klik Enter.
// Tindakan ini secara otomatis membuat class baru, BigCard,
// di akhir file saat ini. Class tersebut akan terlihat seperti berikut:
class BigCard extends StatelessWidget {
  const BigCard({
    super.key,
    required this.pair,
  });

  final WordPair pair;

  @override
  Widget build(BuildContext context) {
    // 🎨 MENGAMBIL TEMA APLIKASI
    final theme = Theme.of(context);

    // ✨ MENGAMBIL STYLE TEXT BESAR DARI TEMA & UBAH WARNA
    // displayMedium = style untuk text besar penting
    // copyWith(color) = salin style tapi ganti warna
    // ! = yakinin Dart kalau style ini tidak null
    // onPrimary = warna yang kontras dengan primary color
    final style = theme.textTheme.displayMedium!
        .copyWith(color: theme.colorScheme.onPrimary);

    // 🃏 CARD DENGAN WARNA PRIMARY THEME
    return Card(
      color: theme.colorScheme.primary, // Background color dari tema
      child: Padding(
        padding: const EdgeInsets.all(20), // Jarak dalam 20px
        child: AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: MergeSemantics(
            child: Wrap(children: [
              Text(pair.first,
                  style: style.copyWith(fontWeight: FontWeight.w200)),
              Text(pair.second,
                  style: style.copyWith(fontWeight: FontWeight.bold))
            ]),
          ),
        ),
      ),
    );
  }
}

class HistoryListView extends StatefulWidget {
  const HistoryListView({Key? key}) : super(key: key);

  @override
  State<HistoryListView> createState() => _HistoryListViewState();
}

class _HistoryListViewState extends State<HistoryListView> {
  /// Needed so that [MyAppState] can tell [AnimatedList] below to animate
  /// new items.
  final _key = GlobalKey();

  /// Used to "fade out" the history items at the top, to suggest continuation.
  static const Gradient _maskingGradient = LinearGradient(
    // This gradient goes from fully transparent to fully opaque black...
    colors: [Colors.transparent, Colors.black],
    // ... from the top (transparent) to half (0.5) of the way to the bottom.
    stops: [0.0, 0.5],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<MyAppState>();
    appState.historyListKey = _key;

    return ShaderMask(
      shaderCallback: (bounds) => _maskingGradient.createShader(bounds),
      // This blend mode takes the opacity of the shader (i.e. our gradient)
      // and applies it to the destination (i.e. our animated list).
      blendMode: BlendMode.dstIn,
      child: AnimatedList(
        key: _key,
        reverse: true,
        padding: const EdgeInsets.only(top: 100),
        initialItemCount: appState.history.length,
        itemBuilder: (context, index, animation) {
          final pair = appState.history[index];
          return SizeTransition(
            sizeFactor: animation,
            child: Center(
              child: TextButton.icon(
                onPressed: () {
                  appState.toggleFavorite(pair);
                },
                icon: appState.favorites.contains(pair)
                    ? const Icon(Icons.favorite, size: 12)
                    : const SizedBox(),
                label: Text(
                  pair.asLowerCase,
                  semanticsLabel: pair.asPascalCase,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
// 🎯 ALUR APLIKASI LENGKAP:

// 1. 🚀 START: main() → runApp(MyApp())
//    - Aplikasi Flutter dimulai

// 2. 🏗️  SETUP: MyApp (StatelessWidget)
//    - Sediakan MyAppState ke seluruh app via ChangeNotifierProvider
//    - Set tema global (Material3, colorScheme greenAccent)
//    - Tentukan MyHomePage sebagai home screen

// 3. 📊 STATE MANAGEMENT: MyAppState (ChangeNotifier)
//    - Kelola data: current WordPair & favorites list
//    - Method: getNext() → ganti kata, toggleFavorite() → toggle favorites
//    - notifyListeners() → trigger UI update ke widget yang watch

// 4. 🏠 HOME SCREEN: MyHomePage (StatefulWidget)
//    - Kelola navigation state (selectedIndex)
//    - LayoutBuilder → responsive design berdasarkan screen size
//    - NavigationRail → sidebar navigation
//    - SetState() → update selectedIndex & trigger rebuild

// 5. 🔄 NAVIGATION FLOW:
//    User tap menu → onDestinationSelected → setState() → rebuild →
//    switch(selectedIndex) → tampilkan page yang sesuai

// 6. 📄 PAGES:
//    - GeneratorPage (index 0): Tampilkan random words + favorit functionality
//    - Placeholder (index 1): Halaman favorites (belum diimplementasi)

// 7. 🎴 GENERATOR PAGE:
//    - Watch MyAppState → auto-update ketika state berubah
//    - Tampilkan BigCard dengan WordPair current
//    - Like button: toggleFavorite() → update icon & favorites list
//    - Next button: getNext() → ganti ke word random baru

// 8. 🃏 BIG CARD WIDGET:
//    - Stateless widget untuk menampilkan WordPair dengan styling
//    - Gunakan Theme data untuk konsistensi visual
//    - Card dengan primary color, text dengan onPrimary color

// 9. 💫 REACTIVE UPDATES:
//    - context.watch() → subscribe ke state changes
//    - notifyListeners() → notify semua subscribers
//    - setState() → rebuild stateful widget
//    - Hot reload → developer bisa lihat changes instantly

// 10. 🎨 UI/UX:
//     - Responsive: NavigationRail extended/compact berdasarkan screen width
//     - Theming: Consistent colors & typography menggunakan ThemeData
//     - Accessibility: semanticsLabel untuk screen readers
//     - Visual Feedback: Icon favorit berubah berdasarkan state

// 🔁 CYCLE: User berinteraksi → State berubah → UI update → Repeat...

// USER ACTION → STATE CHANGE → UI UPDATE
//     ↓           ↓           ↓
// Tap "Next" → getNext() → BigCard update
// Tap "Like" → toggleFavorite() → Icon update + Favorites list
// Tap Menu → setState() → Page switch
