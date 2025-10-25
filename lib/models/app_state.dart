import 'package:english_words/english_words.dart';
import 'package:flutter/material.dart';

// MyAppState menjelaskan data yang diperlukan oleh aplikasi ini-
// agar berjalan dengan baik.

// Class status memperluas/extends ChangeNotifier,
// artinya ini dapat memberi tahu kode lain tentang perubahannya sendiri.
// Misalnya, jika pasangan kata saat ini berubah, beberapa widget
// dalam aplikasi perlu mengetahuinya。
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