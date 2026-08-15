import re

with open('lib/screens/quran_page.dart', 'r', encoding='utf-8') as f:
    content = f.read()

# Add import
if 'package:auto_size_text/auto_size_text.dart' not in content:
    content = content.replace(\"import 'package:quran/quran.dart';\", \"import 'package:quran/quran.dart';\nimport 'package:auto_size_text/auto_size_text.dart';\")

# Replace Expanded to the end of Expanded
start_idx = content.find('Expanded(')
end_idx = content.find('],\\n                    ),', start_idx)

replacement = '''Expanded(
                        child: Directionality(
                          textDirection: m.TextDirection.rtl,
                          child: AutoSizeText.rich(
                            TextSpan(
                              children: getPageData(index).expand((e) {
                                List<InlineSpan> spans = [];
                                for (var i = e["start"]; i <= e["end"]; i++) {
                                  // Header
                                  if (i == 1) {
                                    spans.add(
                                      WidgetSpan(
                                        child: HeaderWidget(
                                          e: e,
                                          jsonData: widget.jsonData,
                                        ),
                                      ),
                                    );
                                    if (index != 187 && index != 1) {
                                      spans.add(WidgetSpan(child: Basmallah(index: 0)));
                                    }
                                    if (index == 187) {
                                      spans.add(WidgetSpan(child: Container(height: 10.h)));
                                    }
                                  }

                                  // Verses
                                  spans.add(
                                    TextSpan(
                                      recognizer: LongPressGestureRecognizer()
                                        ..onLongPress = () { print("longpressed"); }
                                        ..onLongPressDown = (details) { setState(() { selectedSpan = " "; }); }
                                        ..onLongPressUp = () { setState(() { selectedSpan = ""; }); print("finished long press"); }
                                        ..onLongPressCancel = () => setState(() { selectedSpan = ""; }),
                                      text: i == e["start"]
                                          ? "\\u200A"
                                          : getVerseQCF(e["surah"], i).replaceAll(' ', ''),
                                    ),
                                  );
                                }
                                return spans;
                              }).toList(),
                            ),
                            key: richTextKeys[index - 1],
                            textDirection: m.TextDirection.rtl,
                            textAlign: TextAlign.justify,
                            locale: const Locale("ar"),
                            minFontSize: 15,
                            maxFontSize: 60,
                            style: TextStyle(
                              color: m.Colors.black,
                              height: (index == 1 || index == 2) ? 1.6 : 1.4,
                              letterSpacing: 0.w,
                              wordSpacing: 0,
                              fontFamily: "QCF_P",
                              fontSize: index == 1 || index == 2
                                  ? 28.sp.toDouble()
                                  : index == 145 || index == 201
                                      ? index == 532 || index == 533
                                          ? 22.5.sp.toDouble()
                                          : 22.4.sp.toDouble()
                                      : 23.1.sp.toDouble(),
                              backgroundColor: Colors.transparent,
                            ),
                          ),
                        ),
                      )'''

content = content[:start_idx] + replacement + '\\n                      ' + content[end_idx:]

with open('lib/screens/quran_page.dart', 'w', encoding='utf-8') as f:
    f.write(content)
