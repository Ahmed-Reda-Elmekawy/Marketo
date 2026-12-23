/// Egypt's 27 governorates and their main cities, bundled so the address
/// cascade works offline.
class City {
  const City(this.ar, this.en);
  final String ar;
  final String en;
}

class Governorate {
  const Governorate(this.ar, this.en, this.cities);
  final String ar;
  final String en;
  final List<City> cities;
}

const List<Governorate> kEgyptGovernorates = <Governorate>[
  Governorate('القاهرة', 'Cairo', <City>[
    City('القاهرة', 'Cairo'),
    City('مدينة نصر', 'Nasr City'),
    City('مصر الجديدة', 'Heliopolis'),
    City('المعادي', 'Maadi'),
    City('التجمع الخامس', 'Fifth Settlement'),
    City('شبرا', 'Shubra'),
    City('الزيتون', 'Zeitoun'),
    City('حلوان', 'Helwan'),
  ]),
  Governorate('الجيزة', 'Giza', <City>[
    City('الجيزة', 'Giza'),
    City('6 أكتوبر', '6th of October'),
    City('الشيخ زايد', 'Sheikh Zayed'),
    City('الحوامدية', 'Hawamdia'),
    City('البدرشين', 'Badrashin'),
    City('العياط', 'Ayat'),
    City('الصف', 'Saf'),
    City('أطفيح', 'Atfih'),
  ]),
  Governorate('الإسكندرية', 'Alexandria', <City>[
    City('الإسكندرية', 'Alexandria'),
    City('العجمي', 'Agami'),
    City('المنتزه', 'Montaza'),
    City('سيدي جابر', 'Sidi Gaber'),
    City('العامرية', 'Amreya'),
    City('برج العرب', 'Borg El Arab'),
    City('أبو قير', 'Abu Qir'),
  ]),
  Governorate('الدقهلية', 'Dakahlia', <City>[
    City('المنصورة', 'Mansoura'),
    City('طلخا', 'Talkha'),
    City('ميت غمر', 'Mit Ghamr'),
    City('دكرنس', 'Dekernes'),
    City('أجا', 'Aga'),
    City('السنبلاوين', 'Sinbillawin'),
    City('بلقاس', 'Belqas'),
    City('شربين', 'Sherbin'),
    City('منية النصر', 'Minyat El Nasr'),
    City('تمي الأمديد', 'Temi El Amdid'),
    City('المنزلة', 'El Manzala'),
    City('بني عبيد', 'Bani Ebad'),
  ]),
  Governorate('الشرقية', 'Sharqia', <City>[
    City('الزقازيق', 'Zagazig'),
    City('العاشر من رمضان', '10th of Ramadan'),
    City('بلبيس', 'Bilbeis'),
    City('منيا القمح', 'Minya El Qamh'),
    City('أبو حماد', 'Abu Hammad'),
    City('فاقوس', 'Faqous'),
    City('الحسينية', 'Husseiniya'),
  ]),
  Governorate('القليوبية', 'Qalyubia', <City>[
    City('بنها', 'Banha'),
    City('شبرا الخيمة', 'Shubra El Kheima'),
    City('القليوب', 'Qalyub'),
    City('الخانكة', 'Khanka'),
    City('قها', 'Qaha'),
    City('طوخ', 'Toukh'),
  ]),
  Governorate('كفر الشيخ', 'Kafr El Sheikh', <City>[
    City('كفر الشيخ', 'Kafr El Sheikh'),
    City('دسوق', 'Desouk'),
    City('فوه', 'Fuwwah'),
    City('مطوبس', 'Motobas'),
    City('بيلا', 'Bella'),
    City('الحامول', 'Hamoul'),
  ]),
  Governorate('الغربية', 'Gharbia', <City>[
    City('طنطا', 'Tanta'),
    City('المحلة الكبرى', 'El Mahalla El Kubra'),
    City('كفر الزيات', 'Kafr El Zayat'),
    City('زفتى', 'Zefta'),
    City('بسيون', 'Basyoun'),
    City('سمنود', 'Samannoud'),
  ]),
  Governorate('المنوفية', 'Monufia', <City>[
    City('شبين الكوم', 'Shibin El Kom'),
    City('منوف', 'Menouf'),
    City('أشمون', 'Ashmoun'),
    City('قويسنا', 'Quesna'),
    City('الباجور', 'Bagour'),
    City('السادات', 'Sadat City'),
  ]),
  Governorate('البحيرة', 'Beheira', <City>[
    City('دمنهور', 'Damanhur'),
    City('كفر الدوار', 'Kafr El Dawwar'),
    City('رشيد', 'Rosetta'),
    City('إيتاي البارود', 'Itay El Barud'),
    City('أبو حمص', 'Abu Hummus'),
    City('الرحمانية', 'Rahmaniya'),
  ]),
  Governorate('الإسماعيلية', 'Ismailia', <City>[
    City('الإسماعيلية', 'Ismailia'),
    City('فايد', 'Fayed'),
    City('القنطرة شرق', 'Qantara East'),
    City('القنطرة غرب', 'Qantara West'),
    City('التل الكبير', 'Tell El Kebir'),
  ]),
  Governorate('بورسعيد', 'Port Said', <City>[
    City('بورسعيد', 'Port Said'),
    City('بورفؤاد', 'Port Fouad'),
    City('الضواحي', 'Dawahi'),
  ]),
  Governorate('السويس', 'Suez', <City>[
    City('السويس', 'Suez'),
    City('الأربعين', 'Arbaeen'),
    City('عتاقة', 'Ataqah'),
    City('فيصل', 'Faisal'),
  ]),
  Governorate('شمال سيناء', 'North Sinai', <City>[
    City('العريش', 'Arish'),
    City('بئر العبد', 'Bir El Abd'),
    City('الشيخ زويد', 'Sheikh Zuweid'),
    City('رفح', 'Rafah'),
  ]),
  Governorate('جنوب سيناء', 'South Sinai', <City>[
    City('شرم الشيخ', 'Sharm El Sheikh'),
    City('الطور', 'El Tor'),
    City('دهب', 'Dahab'),
    City('نويبع', 'Nuweiba'),
    City('سانت كاترين', 'Saint Catherine'),
  ]),
  Governorate('دمياط', 'Damietta', <City>[
    City('دمياط', 'Damietta'),
    City('دمياط الجديدة', 'New Damietta'),
    City('فارسكور', 'Faraskur'),
    City('كفر سعد', 'Kafr Saad'),
    City('رأس البر', 'Ras El Bar'),
  ]),
  Governorate('الفيوم', 'Fayoum', <City>[
    City('الفيوم', 'Fayoum'),
    City('سنورس', 'Sinnuris'),
    City('إطسا', 'Itsa'),
    City('طامية', 'Tamiya'),
    City('أبشواي', 'Abshway'),
  ]),
  Governorate('بني سويف', 'Beni Suef', <City>[
    City('بني سويف', 'Beni Suef'),
    City('الواسطى', 'Wasta'),
    City('ناصر', 'Naser'),
    City('إهناسيا', 'Ihnasia'),
    City('ببا', 'Biba'),
  ]),
  Governorate('المنيا', 'Minya', <City>[
    City('المنيا', 'Minya'),
    City('ملوي', 'Mallawi'),
    City('بني مزار', 'Bani Mazar'),
    City('مغاغة', 'Maghagha'),
    City('سمالوط', 'Samalut'),
    City('أبو قرقاص', 'Abu Qurqas'),
  ]),
  Governorate('أسيوط', 'Asyut', <City>[
    City('أسيوط', 'Asyut'),
    City('ديروط', 'Dairut'),
    City('منفلوط', 'Manfalut'),
    City('القوصية', 'Qusiya'),
    City('أبنوب', 'Abnoub'),
    City('البداري', 'Badari'),
  ]),
  Governorate('سوهاج', 'Sohag', <City>[
    City('سوهاج', 'Sohag'),
    City('طهطا', 'Tahta'),
    City('جرجا', 'Girga'),
    City('أخميم', 'Akhmim'),
    City('المنشأة', 'Manshaah'),
    City('المراغة', 'Maragha'),
  ]),
  Governorate('قنا', 'Qena', <City>[
    City('قنا', 'Qena'),
    City('نجع حمادي', 'Nag Hammadi'),
    City('قفط', 'Qift'),
    City('دشنا', 'Deshna'),
    City('قوص', 'Qus'),
    City('أبو تشت', 'Abu Tesht'),
  ]),
  Governorate('الأقصر', 'Luxor', <City>[
    City('الأقصر', 'Luxor'),
    City('إسنا', 'Esna'),
    City('أرمنت', 'Armant'),
    City('البياضية', 'Bayadiya'),
    City('القرنة', 'Qurna'),
  ]),
  Governorate('أسوان', 'Aswan', <City>[
    City('أسوان', 'Aswan'),
    City('كوم أمبو', 'Kom Ombo'),
    City('إدفو', 'Edfu'),
    City('دراو', 'Daraw'),
    City('أبو سمبل', 'Abu Simbel'),
  ]),
  Governorate('البحر الأحمر', 'Red Sea', <City>[
    City('الغردقة', 'Hurghada'),
    City('سفاجا', 'Safaga'),
    City('القصير', 'El Quseir'),
    City('مرسى علم', 'Marsa Alam'),
    City('رأس غارب', 'Ras Gharib'),
  ]),
  Governorate('الوادي الجديد', 'New Valley', <City>[
    City('الخارجة', 'Kharga'),
    City('الداخلة', 'Dakhla'),
    City('الفرافرة', 'Farafra'),
    City('باريس', 'Baris'),
  ]),
  Governorate('مطروح', 'Matrouh', <City>[
    City('مرسى مطروح', 'Marsa Matrouh'),
    City('العلمين', 'El Alamein'),
    City('الحمام', 'El Hammam'),
    City('سيوة', 'Siwa'),
    City('السلوم', 'Sallum'),
  ]),
];

Governorate? findGovernorate({String? ar, String? en}) {
  for (final Governorate item in kEgyptGovernorates) {
    if ((ar != null && item.ar == ar) || (en != null && item.en == en)) {
      return item;
    }
  }
  return null;
}

City? findCity(Governorate? governorate, {String? ar, String? en}) {
  if (governorate == null) {
    return null;
  }
  for (final City item in governorate.cities) {
    if ((ar != null && item.ar == ar) || (en != null && item.en == en)) {
      return item;
    }
  }
  return null;
}

/// Default map centre used when the picker opens without a fix: Mansoura.
const double kDefaultMapLat = 31.0409;
const double kDefaultMapLng = 31.3785;
const String kDefaultCityAr = 'المنصورة';
const String kDefaultCityEn = 'Mansoura';
const String kDefaultGovAr = 'الدقهلية';
const String kDefaultGovEn = 'Dakahlia';
