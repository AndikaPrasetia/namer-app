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
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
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

  // Metode getNext() menetapkan ulang current dengan WordPair acak baru.
  // Metode ini juga memanggil notifyListeners()(metode ChangeNotifier)-
  // yang memastikan bahwa semua orang yang melihat MyAppState diberi tahu.
  void getNext() {
    current = WordPair.random();
    // Memberitahu semua pendengar (widget yang watch) bahwa state telah berubah.
    notifyListeners();
  }

  // 💾 LIST FAVORITES: Menyimpan WordPair yang difavoritkan user
  var favorites = <WordPair>[];

  // ♥️ TOGGLE FAVORITE: Tambah/hapus current word dari favorites
  void toggleFavorite() {
    if (favorites.contains(current)) {
      favorites.remove(current); // 🗑️ Remove if already favorited
    } else {
      favorites.add(current); // ⭐ Add to favorites if not
    }
    notifyListeners(); // 🔄 Trigger UI update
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
  // STATE: Variabel ini menyimpan index menu yang aktif
  // Nilainya dapat berubah selama lifecycle widget
  var selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // var baru bertipe Widget
    Widget page;
    // menetapkan layar untuk page, berdasarkan nilai saat ini pada [selectedIndex]
    switch (selectedIndex) {
      case 0:
        page = const GeneratorPage();
        break;
      case 1:
        page = const FavoritesPage();
        break;
      default:
        // jika index bukan 0 dan 1
        throw UnimplementedError('no widget for $selectedIndex');
    }

    // 🎯 LAYOUTBUILDER: Widget yang responsive terhadap ukuran parent
    // - Membangun UI berdasarkan constraints (batasan ukuran) yang diberikan parent
    // - constraints berisi maxWidth/maxHeight yang tersedia untuk widget ini
    return LayoutBuilder(builder: (context, constraints) {
      // 📏 CONSTRAINTS: Object yang berinfo ukuran maksimal yang tersedia
      // - constraints.maxWidth = lebar maksimal yang bisa digunakan
      // - constraints.maxHeight = tinggi maksimal yang bisa digunakan
      // - Di sini kita gunakan maxWidth untuk menentukan extended NavigationRail
      return Scaffold(
        body: Row(
          children: [
            // SafeArea = Widget yang membuat child-nya aman dari notch/area-
            // yang tidak bisa diakses di perangkat
            SafeArea(
              // NavigationRail = Sidebar navigasi vertikal (seperti di aplikasi Gmail)
              child: NavigationRail(
                  // navigasi dibuat responsive ketika lebih dari 600 pixel
                  extended: constraints.maxWidth >= 600,
                  destinations: [
                    // Daftar menu navigasi yang tersedia
                    // Item menu pertama
                    NavigationRailDestination(
                      icon: const Icon(Icons.home), // 🏠 Icon menu Home
                      label: Text('Home',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium), // Teks label menu Home
                    ),
                    // Item menu kedua
                    NavigationRailDestination(
                      icon: const Icon(Icons.favorite), // ❤️ Icon menu Favorit
                      label: Text('Favorites',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium), // Teks label menu Favorit
                    ),
                  ],
                  // PERUBAHAN PENTING: selectedIndex sekarang menggunakan variabel state
                  // bukan nilai hard-coded (0) seperti sebelumnya
                  selectedIndex: selectedIndex,

                  // Saat callback onDestinationSelected dipanggil,
                  // sebagai ganti hanya mencetak nilai baru ke konsol,
                  // Anda menetapkan nilai tersebut ke selectedIndex di dalam-
                  // panggilan setState(). Panggilan ini mirip dengan metode-
                  // notifyListeners() yang digunakan sebelumnya—metode ini-
                  // memastikan bahwa UI selalu diupdate.
                  onDestinationSelected: (value) {
                    // setState() memberitahu framework bahwa state telah berubah
                    // dan widget perlu di-rebuild dengan nilai yang baru
                    setState(() {
                      selectedIndex = value; // Update state dengan index baru
                    });
                  }),

              // Alur logic setelah perubahan:
              // 1. User mengklik menu → onDestinationSelected terpanggil
              // 2. selectedIndex diupdate dengan nilai baru
              // 3. setState() memicu rebuild widget
              // 4. build() method dipanggil kembali
              // 5. NavigationRail menampilkan menu yang baru dipilih
            ),
            // Expanded = Widget yang mengisi semua ruang kosong di dalam parent
            Expanded(
              child: Container(
                // Container = Widget serbaguna untuk dekorasi dan layout
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer, // Warna background mengikuti tema aplikasi
                // CATATAN: GeneratorPage masih const, tapi bisa diubah
                // untuk menampilkan konten berbeda berdasarkan selectedIndex
                child: page, // Menampilkan halaman-halaman
              ),
            ),
          ],
        ),
      );
    });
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
    var appState = context.watch<MyAppState>();
    final theme = Theme.of(context);

    // 🎨 DEFINE STYLES UNTUK BERBAGAI TEXT
    final headerStyle = theme.textTheme.headlineSmall!.copyWith(
      color: theme.colorScheme.onSurface, // Warna sesuai background theme
    );

    final emptyStateStyle = theme.textTheme.titleLarge!.copyWith(
      color: theme.colorScheme.onSurface, // Warna untuk text di card
    );

    final listItemStyle = theme.textTheme.bodyLarge!.copyWith(
      color: theme.colorScheme.onSurface,
    );

    // 🔍 LOGIC JIKA FAVORITE MASIH KOSONG
    if (appState.favorites.isEmpty) {
      return Center(
        child: Card(
          color: theme.colorScheme.surface, // Background card sesuai tema
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'No favorites yet',
              style: emptyStateStyle, // ✅ TERAPKAN STYLE YANG SUDAH DIBUAT
            ),
          ),
        ),
      );
    }

    // 📜 LISTVIEW = COLUMN YANG BISA DI-SCROLL
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'You have ${appState.favorites.length} favorites:', // ✅ PERBAIKI STRING CONCATENATION
            style: headerStyle, // ✅ TERAPKAN STYLE HEADER
          ),
        ),
        for (var pair in appState.favorites)
          // 🎯 MEMBUAT LIST DENGAN FOR-LOOP
          ListTile(
            leading: Icon(
              Icons.favorite,
              color:
                  theme.colorScheme.primary, // ✅ WARNA ICON MENGGUNAKAN THEME
            ),
            title: Text(
              pair.asLowerCase,
              style: listItemStyle, // ✅ TERAPKAN STYLE UNTUK LIST ITEM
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
        child: Text(
          pair.asLowerCase,
          style: style, // Terapkan style yang sudah dibuat
          semanticsLabel: "${pair.first} ${pair.second}",
        ),
      ),
    );
  }
}

// 🎯 ALUR APLIKASI LENGKAP:

// 1. 🚀 START: main() → runApp(MyApp())
//    - Aplikasi Flutter dimulai

// 2. 🏗️  SETUP: MyApp (StatelessWidget)
//    - Sediakan MyAppState ke seluruh app via ChangeNotifierProvider
//    - Set tema global (Material3, colorScheme green)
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
