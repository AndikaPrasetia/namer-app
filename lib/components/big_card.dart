import 'package:english_words/english_words.dart';
import 'package:flutter/material.dart';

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
