import 'package:flutter/material.dart';

import 'package:quran/quran.dart';

/// Ink for the surah header. The header is drawn on its own decorative banner
/// (assets/images/888-02.png), which is light artwork in both themes, so this
/// ink stays dark in both themes and must not follow the page or the theme.
const Color kMushafPageInk = Color(0xFF1B1C1A);

class HeaderWidget extends StatelessWidget {
  final int surahNumber;

  const HeaderWidget({super.key, required this.surahNumber});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Center(
            child: Image.asset(
              "assets/images/888-02.png",
              width: MediaQuery.of(context).size.width,
              height: 50,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15.7, vertical: 7),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  textAlign: TextAlign.center,
                  "اياتها\n${getVerseCount(surahNumber)}",
                  style: const TextStyle(
                    fontSize: 5,
                    fontFamily: "UthmanicHafs13",
                    color: kMushafPageInk,
                  ),
                ),
                Center(
                  child: RichText(
                    text: TextSpan(
                      text: surahNumber.toString(),

                      // textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: "arsura",
                        fontSize: 22,
                        color: kMushafPageInk,
                      ),
                    ),
                  ),
                ),
                Text(
                  "ترتيبها\n$surahNumber",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 5,
                    fontFamily: "UthmanicHafs13",
                    color: kMushafPageInk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
