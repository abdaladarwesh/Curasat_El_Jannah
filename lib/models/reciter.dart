/// A reciter available on everyayah.com.
///
/// [folder] is the real folder name under `https://everyayah.com/data/`, taken
/// from everyayah's own list (`data/recitations.js`) and checked against the
/// server. Do not rename these by hand: a wrong folder means silent 404s for
/// every ayah.
class Reciter {
  final String folder;
  final String arabicName;
  final String englishName;

  const Reciter(this.folder, this.arabicName, this.englishName);
}

/// The reciter earlier versions always used, and still the default.
const String kDefaultReciterFolder = 'Yasser_Ad-Dussary_128kbps';

/// The reciters offered in the app, in the order they were requested.
///
/// Bitrates: the standard Hafs murattal recording at 128kbps where everyayah
/// has one, otherwise the closest sensible bitrate that actually serves files.
/// The two Warsh riwayahs keep their warsh/ folders.
const List<Reciter> kReciters = [
  Reciter(
    'Abdul_Basit_Murattal_64kbps',
    'عبد الباسط عبد الصمد',
    'Abdul Basit Abdul Samad',
  ),
  Reciter(
    'Abdullaah_3awwaad_Al-Juhaynee_128kbps',
    'عبد الله عواد الجهني',
    'Abdullaah Awaad Al-Juhaynee',
  ),
  Reciter('Abdullah_Basfar_64kbps', 'عبد الله بصفر', 'Abdullah Basfar'),
  Reciter('Abdullah_Matroud_128kbps', 'عبد الله مطرود', 'Abdullah Matroud'),
  Reciter(
    'Abdurrahmaan_As-Sudais_64kbps',
    'عبد الرحمن السديس',
    'Abdurrahmaan As-Sudais',
  ),
  Reciter(
    'Abu_Bakr_Ash-Shaatree_128kbps',
    'أبو بكر الشاطري',
    'Abu Bakr Ash-Shaatree',
  ),
  Reciter('Ahmed_Neana_128kbps', 'أحمد نعينع', 'Ahmed Neana'),
  Reciter(
    'ahmed_ibn_ali_al_ajamy_128kbps',
    'أحمد بن علي العجمي',
    'Ahmed Ibn Ali Al-Ajamy',
  ),
  Reciter('Akram_AlAlaqimy_128kbps', 'أكرم العلاقمي', 'Akram AlAlaqimy'),
  Reciter('Alafasy_128kbps', 'مشاري العفاسي', 'Alafasy'),
  Reciter(
    'Ali_Hajjaj_AlSuesy_128kbps',
    'علي حجاج السويسي',
    'Ali Hajjaj AlSuesy',
  ),
  Reciter('Ali_Jaber_64kbps', 'علي جابر', 'Ali Jaber'),
  Reciter('Ayman_Sowaid_64kbps', 'أيمن سويد', 'Ayman Sowaid'),
  Reciter('Fares_Abbad_64kbps', 'فارس عباد', 'Fares Abbad'),
  Reciter('Ghamadi_40kbps', 'سعد الغامدي', 'Ghamadi'),
  Reciter('Hani_Rifai_64kbps', 'هاني الرفاعي', 'Hani Rifai'),
  Reciter('Hudhaify_128kbps', 'علي الحذيفي', 'Hudhaify'),
  Reciter('Husary_128kbps', 'محمود خليل الحصري', 'Al Husary'),
  Reciter('Ibrahim_Akhdar_32kbps', 'إبراهيم الأخضر', 'Ibrahim Akhdar'),
  Reciter('Karim_Mansoori_40kbps', 'كريم منصوري', 'Karim Mansoori'),
  Reciter(
    'Khaalid_Abdullaah_al-Qahtaanee_192kbps',
    'خالد عبد الله القحطاني',
    'Khaalid Abdullaah Al-Qahtaanee',
  ),
  Reciter('MaherAlMuaiqly128kbps', 'ماهر المعيقلي', 'Maher AlMuaiqly'),
  Reciter(
    'Minshawy_Murattal_128kbps',
    'محمد صديق المنشاوي',
    'Al Minshawy',
  ),
  Reciter(
    'Mohammad_al_Tablaway_128kbps',
    'محمد الطبلاوي',
    'Mohammad Al Tablaway',
  ),
  Reciter(
    'Muhammad_AbdulKareem_128kbps',
    'محمد عبد الكريم',
    'Muhammad AbdulKareem',
  ),
  Reciter('Muhammad_Ayyoub_128kbps', 'محمد أيوب', 'Muhammad Ayyoub'),
  Reciter('Muhammad_Jibreel_128kbps', 'محمد جبريل', 'Muhammad Jibreel'),
  Reciter('Muhsin_Al_Qasim_192kbps', 'محسن القاسم', 'Muhsin Al Qasim'),
  Reciter('Mustafa_Ismail_48kbps', 'مصطفى إسماعيل', 'Mustafa Ismail'),
  Reciter('Nasser_Alqatami_128kbps', 'ناصر القطامي', 'Nasser Alqatami'),
  Reciter('Parhizgar_48kbps', 'شهريار برهيزكار', 'Parhizgar'),
  Reciter('Sahl_Yassin_128kbps', 'سهل ياسين', 'Sahl Yassin'),
  Reciter(
    'Salaah_AbdulRahman_Bukhatir_128kbps',
    'صلاح عبد الرحمن بوخاطر',
    'Salaah AbdulRahman Bukhatir',
  ),
  Reciter('Salah_Al_Budair_128kbps', 'صلاح البدير', 'Salah Al Budair'),
  Reciter('Saood_ash-Shuraym_128kbps', 'سعود الشريم', 'Saood Ash-Shuraym'),
  Reciter('Yaser_Salamah_128kbps', 'ياسر سلامة', 'Yaser Salamah'),
  Reciter('Yasser_Ad-Dussary_128kbps', 'ياسر الدوسري', 'Yasser Ad-Dussary'),
  Reciter('aziz_alili_128kbps', 'عزيز عليلي', 'Aziz Alili'),
  Reciter('khalefa_al_tunaiji_64kbps', 'خليفة الطنيجي', 'Khalefa Al Tunaiji'),
  Reciter(
    'mahmoud_ali_al_banna_32kbps',
    'محمود علي البنا',
    'Mahmoud Ali Al Banna',
  ),
  Reciter(
    'warsh/warsh_ibrahim_aldosary_128kbps',
    'إبراهيم الدوسري (ورش)',
    'Ibrahim Al Dosary (Warsh)',
  ),
  Reciter(
    'warsh/warsh_yassin_al_jazaery_64kbps',
    'ياسين الجزائري (ورش)',
    'Yassin Al Jazaery (Warsh)',
  ),
];

/// The reciter for a stored folder name, or the default when the saved value
/// is missing or no longer offered.
Reciter reciterForFolder(String? folder) {
  for (final reciter in kReciters) {
    if (reciter.folder == folder) return reciter;
  }
  return kReciters.firstWhere((r) => r.folder == kDefaultReciterFolder);
}
