import 'dart:math' as math;

import 'package:myanmar_calendar_dart/myanmar_calendar_dart.dart';

import 'package:myanmar_daily_app/domain/models/myanmar_nakshatra.dart';

/// Pure offline astronomical & classical Myanmar Nakshatra engine.
/// Computes BOTH:
/// 1. Traditional Myanmar 3-Class Nakhat (`မြန်မာသက္ကရာဇ် ÷ 3` -> နတ် / လူ / ဘီလူး)
/// 2. True Astronomical 27 Lunar Mansions (`၂၇ နက္ခတ်` — အဿဝဏီ..ရေဝတီ), Pada (1–4),
///    Sidereal Rashi (`၁၂ ရာသီ`), and 9-fold Tara Bala (`တားရာဘလ`).
class MyanmarNakshatraEngine {
  const MyanmarNakshatraEngine();

  static const List<String> _rashisMm = [
    'မိဿရာသီ (Aries)',
    'ပြိဿရာသီ (Taurus)',
    'မေထုန်ရာသီ (Gemini)',
    'ကရကဋ်ရာသီ (Cancer)',
    'သိဟ်ရာသီ (Leo)',
    'ကန်ရာသီ (Virgo)',
    'တူရာသီ (Libra)',
    'ဗြိစ္ဆာရာသီ (Scorpio)',
    'ဓနုရာသီ (Sagittarius)',
    'မကာရရာသီ (Capricorn)',
    'ကုမ်ရာသီ (Aquarius)',
    'မိန်ရာသီ (Pisces)',
  ];

  static const List<LunarNakshatra27> nakshatras27 = [
    LunarNakshatra27(
      number: 1,
      nameMm: 'အဿဝဏီနက္ခတ်',
      sanskritName: 'Ashwini',
      rulingPlanetMm: 'ကိတ်ဂြိုဟ်',
      ganaMm: 'ဒေဝ (နတ်)',
      symbolMm: 'မြင်းဦးခေါင်း',
      traitMm: 'သွက်လက်ဖျတ်လတ်ပြီး အသစ်အဆန်း စတင်ရဲသော စိတ်ဓာတ်ရှိသည်။ အကူအညီပေးလိုစိတ်နှင့် ဉာဏ်ထက်မြက်မှုရှိသည်။',
      careerHintMm: 'ဆေးပညာ၊ သယ်ယူပို့ဆောင်ရေး၊ နည်းပညာနှင့် ကိုယ်ပိုင်စီးပွားရေး စတင်ခြင်း',
      cautionMm: 'စိတ်လောကြီး၍ အလျင်စလို ဆုံးဖြတ်မိခြင်းကို ထိန်းသိမ်းပါ။',
    ),
    LunarNakshatra27(
      number: 2,
      nameMm: 'ဘရဏီနက္ခတ်',
      sanskritName: 'Bharani',
      rulingPlanetMm: 'သောကြာဂြိုဟ်',
      ganaMm: 'မနုဿ (လူ)',
      symbolMm: 'ဖိုခနောက်သုံးလုံး',
      traitMm: 'တာဝန်ယူစိတ်မြင့်မားပြီး ဇွဲသတ္တိကောင်းသည်။ မိမိချစ်ခင်သူများကို အစွမ်းကုန် ကာကွယ်စောင့်ရှောက်တတ်သည်။',
      careerHintMm: 'စီမံခန့်ခွဲမှု၊ ဖက်ရှင်/အနုပညာ၊ ဘဏ္ဍာရေးနှင့် ဝန်ဆောင်မှုလုပ်ငန်း',
      cautionMm: 'ခေါင်းမာခြင်းနှင့် စိတ်ခံစားချက် ပြင်းထန်လွန်းခြင်းကို ဖြေလျှော့ပါ။',
    ),
    LunarNakshatra27(
      number: 3,
      nameMm: 'ကြတ္တိကာနက္ခတ်',
      sanskritName: 'Krittika',
      rulingPlanetMm: 'တနင်္ဂနွေဂြိုဟ်',
      ganaMm: 'ရက္ခသ (ဘီလူး)',
      symbolMm: 'မီးတောက် / သင်ဓုန်းဓား',
      traitMm: 'ထက်မြက်ပြတ်သားပြီး အမှန်တရားကို ချစ်မြတ်နိုးသည်။ ခေါင်းဆောင်နိုင်စွမ်းနှင့် ဂုဏ်သိက္ခာ မြင့်မားသည်။',
      careerHintMm: 'အုပ်ချုပ်ရေး၊ အစားအသောက်လုပ်ငန်း၊ စက်မှု/အင်ဂျင်နီယာနှင့် ဦးဆောင်ကဏ္ဍ',
      cautionMm: 'စကားပြော ပြတ်သားလွန်း၍ တစ်ဖက်သား စိတ်မကောင်းဖြစ်မသွားအောင် နူးညံ့စွာပြောပါ။',
    ),
    LunarNakshatra27(
      number: 4,
      nameMm: 'ရောဟဏီနက္ခတ်',
      sanskritName: 'Rohini',
      rulingPlanetMm: 'တနင်္လာဂြိုဟ်',
      ganaMm: 'မနုဿ (လူ)',
      symbolMm: 'လှည်းယာဉ် / ငါးကြင်း',
      traitMm: 'ဆွဲဆောင်မှုကောင်းပြီး စည်းစိမ်ဥစ္စာ ဖန်တီးနိုင်စွမ်း မြင့်မားသည်။ အနုပညာအမြင်ကောင်းပြီး အေးချမ်းသာယာမှုကို နှစ်သက်သည်။',
      careerHintMm: 'ကုန်သွယ်ရေး၊ အလှအပ/ဒီဇိုင်း၊ စားသောက်ကုန်နှင့် အိမ်ခြံမြေ/စိုက်ပျိုးရေး',
      cautionMm: 'ပိုင်ဆိုင်လိုစိတ်များခြင်းနှင့် သံသယစိတ်ဝင်လွယ်ခြင်းကို လျှော့ချပါ။',
    ),
    LunarNakshatra27(
      number: 5,
      nameMm: 'မိဂသီနက္ခတ်',
      sanskritName: 'Mrigashira',
      rulingPlanetMm: 'အင်္ဂါဂြိုဟ်',
      ganaMm: 'ဒေဝ (နတ်)',
      symbolMm: 'သမင်ဦးခေါင်း',
      traitMm: 'စူးစမ်းလေ့လာလိုစိတ် ပြင်းပြပြီး ဉာဏ်ပညာထက်မြက်သည်။ စကားပြောချိုသာကာ ခရီးသွားလာခြင်းနှင့် အသစ်သင်ယူခြင်းကို နှစ်သက်သည်။',
      careerHintMm: 'သုတေသန၊ ခရီးသွား/မီဒီယာ၊ စာပေ၊ အရောင်းအဝယ်နှင့် နည်းပညာ',
      cautionMm: 'စိတ်နှစ်ခွဖြစ်လွယ်ခြင်းကို ထိန်းပြီး တစ်ခုချင်းပြီးအောင် အာရုံစိုက်ပါ။',
    ),
    LunarNakshatra27(
      number: 6,
      nameMm: 'အဒြနက္ခတ်',
      sanskritName: 'Ardra',
      rulingPlanetMm: 'ရာဟုဂြိုဟ်',
      ganaMm: 'မနုဿ (လူ)',
      symbolMm: 'စိန်ပွင့် / မျက်ရည်စက်',
      traitMm: 'နက်နဲစွာ တွေးခေါ်တတ်ပြီး အခက်အခဲများကို ကျော်ဖြတ်၍ ပြန်လည်ထူထောင်နိုင်စွမ်း အားကောင်းသည်။',
      careerHintMm: 'နည်းပညာ/IT၊ သိပ္ပံ/ဆေးပညာ၊ ခွဲခြမ်းစိတ်ဖြာရေးနှင့် အတိုင်ပင်ခံလုပ်ငန်း',
      cautionMm: 'စိတ်အတက်အကျမြန်ခြင်းကို တရားထိုင်ခြင်း/မေတ္တာပို့ခြင်းဖြင့် ထိန်းညှိပါ။',
    ),
    LunarNakshatra27(
      number: 7,
      nameMm: 'ပုဏ္ဏဖုသျှုနက္ခတ်',
      sanskritName: 'Punarvasu',
      rulingPlanetMm: 'ကြာသပတေးဂြိုဟ်',
      ganaMm: 'ဒေဝ (နတ်)',
      symbolMm: 'လေးနှင့်မြား',
      traitMm: 'အကောင်းမြင်စိတ်ရှိပြီး ခွင့်လွှတ်သည်းခံတတ်သည်။ ဘဝတွင် အခက်အခဲကြုံတိုင်း အကောင်းဘက်သို့ ပြန်လည်ဦးမော့လာတတ်သော ကံပါရှိသည်။',
      careerHintMm: 'ပညာရေး၊ အိမ်ခြံမြေ၊ ဟိုတယ်/ဝန်ဆောင်မှုနှင့် ဘာသာရေး/လူမှုကူညီရေး',
      cautionMm: 'အားနာလွန်း၍ မိမိအတွက် အချိန်နှင့်ငွေ မထိခိုက်အောင် စည်းစနစ်ထားပါ။',
    ),
    LunarNakshatra27(
      number: 8,
      nameMm: 'ဖုသျှနက္ခတ်',
      sanskritName: 'Pushya',
      rulingPlanetMm: 'စနေဂြိုဟ်',
      ganaMm: 'ဒေဝ (နတ်)',
      symbolMm: 'ကြာပန်း / နွားနို့အိုး',
      traitMm: 'နက္ခတ်အားလုံးအနက် မင်္ဂလာအရှိဆုံးတစ်ခုဖြစ်ပြီး ကြင်နာသနားတတ်ကာ မိသားစုနှင့် ပတ်ဝန်းကျင်ကို ထောက်ပံ့ကူညီနိုင်သူ ဖြစ်သည်။',
      careerHintMm: 'ဘဏ္ဍာရေး၊ အစားအသောက်၊ ပညာရေး၊ အုပ်ချုပ်ရေးနှင့် မိသားစုစီးပွားရေး',
      cautionMm: 'သူတစ်ပါးအတွက် ပူပန်လွန်း၍ ကိုယ်တိုင်အနားယူချိန် မမေ့လျော့ပါနှင့်။',
    ),
    LunarNakshatra27(
      number: 9,
      nameMm: 'အသလိဿနက္ခတ်',
      sanskritName: 'Ashlesha',
      rulingPlanetMm: 'ဗုဒ္ဓဟူးဂြိုဟ်',
      ganaMm: 'ရက္ခသ (ဘီလူး)',
      symbolMm: 'ခွေနေသောနဂါး',
      traitMm: 'ထိုးထွင်းသိမြင်နိုင်စွမ်းနှင့် ဉာဏ်ပညာ အလွန်ထက်မြက်သည်။ လူ့စိတ်သဘောကို အကဲခတ်တတ်ပြီး ဗျူဟာကျကျ စီမံနိုင်သည်။',
      careerHintMm: 'စီးပွားရေးဗျူဟာ၊ ဆေးဝါး/ဓာတု၊ ဥပဒေ၊ ငွေကြေးရင်းနှီးမြှုပ်နှံမှု',
      cautionMm: 'မလိုအပ်ဘဲ သံသယများခြင်းကို လျှော့ပြီး ပွင့်လင်းစွာ ဆက်ဆံပါ။',
    ),
    LunarNakshatra27(
      number: 10,
      nameMm: 'မာဃနက္ခတ်',
      sanskritName: 'Magha',
      rulingPlanetMm: 'ကိတ်ဂြိုဟ်',
      ganaMm: 'ရက္ခသ (ဘီလူး)',
      symbolMm: 'ရာဇပလ္လင်',
      traitMm: 'မိဘဘိုးဘွားဂုဏ်ကို ထိန်းသိမ်းတတ်ပြီး ဩဇာအာဏာနှင့် ဂုဏ်သိက္ခာရှိသည်။ ရက်ရောစွာ ကူညီပေးကမ်းတတ်သည်။',
      careerHintMm: 'ခေါင်းဆောင်စီမံခန့်ခွဲမှု၊ အစိုးရ/အဖွဲ့အစည်း၊ ယဉ်ကျေးမှုနှင့် ကိုယ်ပိုင်လုပ်ငန်းကြီး',
      cautionMm: 'မာနတရားကို နှိမ့်ချ၍ အောက်လက်ငယ်သားများ၏ အမြင်ကို နားထောင်ပါ။',
    ),
    LunarNakshatra27(
      number: 11,
      nameMm: 'ပြုဗ္ဗာဘရဂုဏ္ဏီနက္ခတ်',
      sanskritName: 'Purva Phalguni',
      rulingPlanetMm: 'သောကြာဂြိုဟ်',
      ganaMm: 'မနုဿ (လူ)',
      symbolMm: 'အပန်းဖြေပုခက်',
      traitMm: 'နွေးထွေးဖော်ရွေပြီး အနုပညာ၊ အလှအပနှင့် ပျော်ရွှင်ချမ်းမြေ့မှုကို ဖန်တီးနိုင်သူဖြစ်သည်။ လူမှုဆက်ဆံရေး အထူးကောင်းမွန်သည်။',
      careerHintMm: 'ဖျော်ဖြေရေး/မီဒီယာ၊ ဖက်ရှင်၊ ဧည့်ဝတ်ကျေပွန်ရေးနှင့် အရောင်းမြှင့်တင်ရေး',
      cautionMm: 'အပျော်အပါးနှင့် ငွေအသုံးအဖြုန်းကို ချင့်ချိန်ထိန်းသိမ်းပါ။',
    ),
    LunarNakshatra27(
      number: 12,
      nameMm: 'ဥတ္တရာဘရဂုဏ္ဏီနက္ခတ်',
      sanskritName: 'Uttara Phalguni',
      rulingPlanetMm: 'တနင်္ဂနွေဂြိုဟ်',
      ganaMm: 'မနုဿ (လူ)',
      symbolMm: 'ကုတင်ခြေထောက်',
      traitMm: 'ကတိသစ္စာတည်ကြည်ပြီး စည်းစနစ်ကျနစွာ လုပ်ကိုင်တတ်သည်။ မိတ်ဆွေကောင်းများနှင့် ခိုင်မာသော မိတ်ဖက်ဆက်ဆံရေး တည်ဆောက်နိုင်သည်။',
      careerHintMm: 'စီမံခန့်ခွဲမှု၊ လူ့စွမ်းအားအရင်းအမြစ်၊ လူမှုရေးအဖွဲ့အစည်းနှင့် ကုန်သွယ်ရေး',
      cautionMm: 'တာဝန်များလွန်း၍ စိတ်ပင်ပန်းမခံဘဲ မျှဝေတာဝန်ယူတတ်အောင် လေ့ကျင့်ပါ။',
    ),
    LunarNakshatra27(
      number: 13,
      nameMm: 'ဟဿဒနက္ခတ်',
      sanskritName: 'Hasta',
      rulingPlanetMm: 'တနင်္လာဂြိုဟ်',
      ganaMm: 'ဒေဝ (နတ်)',
      symbolMm: 'လက်ဝါးဖြန့်',
      traitMm: 'လက်မှုပညာနှင့် အတတ်ပညာ ကျွမ်းကျင်ပြီး ဟာသဉာဏ်ရွှင်ကာ လက်တွေ့အကောင်အထည်ဖော်နိုင်စွမ်း အလွန်ကောင်းမွန်သည်။',
      careerHintMm: 'လက်မှု/ဒီဇိုင်း၊ ဆေးဘက်ဆိုင်ရာ၊ စာရင်းအင်း၊ အရောင်းအဝယ်နှင့် နည်းပညာ',
      cautionMm: 'အသေးစိတ်အပေါ် စိုးရိမ်လွန်းခြင်းကို လျှော့ပြီး ယုံကြည်မှုထားပါ။',
    ),
    LunarNakshatra27(
      number: 14,
      nameMm: 'စိတြနက္ခတ်',
      sanskritName: 'Chitra',
      rulingPlanetMm: 'အင်္ဂါဂြိုဟ်',
      ganaMm: 'ရက္ခသ (ဘီလူး)',
      symbolMm: 'တောက်ပသော ပုလဲ/ကျောက်မျက်',
      traitMm: 'တီထွင်ဖန်တီးနိုင်စွမ်းနှင့် အမြင်လှပမှု အားကောင်းသည်။ ကိုယ်ပိုင်စတိုင်ရှိပြီး ထင်ပေါ်ကျော်ကြားနိုင်သော အရည်အချင်းရှိသည်။',
      careerHintMm: 'ဗိသုကာ/ဒီဇိုင်း၊ ကျောက်မျက်/ရွှေထည်၊ မီဒီယာနှင့် တီထွင်ဆန်းသစ်ရေး',
      cautionMm: 'ပြီးပြည့်စုံလွန်းချင်စိတ်ကြောင့် ကိုယ့်ကိုယ်ကိုယ် ဖိအားမပေးပါနှင့်။',
    ),
    LunarNakshatra27(
      number: 15,
      nameMm: 'သွာတိနက္ခတ်',
      sanskritName: 'Swati',
      rulingPlanetMm: 'ရာဟုဂြိုဟ်',
      ganaMm: 'ဒေဝ (နတ်)',
      symbolMm: 'လေထဲယိမ်းနေသော အညွန့်',
      traitMm: 'လွတ်လပ်မှုကို နှစ်သက်ပြီး အခြေအနေအမျိုးမျိုးနှင့် လိုက်လျောညီထွေ နေတတ်သည်။ ကုန်သွယ်ရေးနှင့် ညှိနှိုင်းဆွေးနွေးမှုတွင် ထူးချွန်သည်။',
      careerHintMm: 'ကုန်သွယ်ရေး/Import-Export၊ ဥပဒေ/ညှိနှိုင်းရေး၊ ခရီးသွားနှင့် ကိုယ်ပိုင်လုပ်ငန်း',
      cautionMm: 'ဆုံးဖြတ်ချက်ချရာတွင် တုံ့ဆိုင်းမနေဘဲ ခိုင်မာစွာ ရပ်တည်ပါ။',
    ),
    LunarNakshatra27(
      number: 16,
      nameMm: 'ဝိသာခါနက္ခတ်',
      sanskritName: 'Vishakha',
      rulingPlanetMm: 'ကြာသပတေးဂြိုဟ်',
      ganaMm: 'ရက္ခသ (ဘီလူး)',
      symbolMm: 'မင်္ဂလာမုခ်ဦး',
      traitMm: 'ရည်မှန်းချက်ကြီးမားပြီး အောင်မြင်မှုရသည်အထိ မဆုတ်မနစ် ကြိုးစားတတ်သည်။ စကားပြောစွမ်းရည်ကောင်းပြီး လူအများကို စည်းရုံးနိုင်သည်။',
      careerHintMm: 'စီးပွားရေးခေါင်းဆောင်မှု၊ ပညာရေး၊ ဟောပြောရေး/မားကတ်တင်းနှင့် စီမံကိန်းလုပ်ငန်း',
      cautionMm: 'ပြိုင်ဆိုင်လိုစိတ်နှင့် မနာလိုစိတ်မဝင်ဘဲ ကိုယ့်လမ်းကို အာရုံစိုက်ပါ။',
    ),
    LunarNakshatra27(
      number: 17,
      nameMm: 'အနုရာဓနက္ခတ်',
      sanskritName: 'Anuradha',
      rulingPlanetMm: 'စနေဂြိုဟ်',
      ganaMm: 'ဒေဝ (နတ်)',
      symbolMm: 'ကြာပန်းပွင့်',
      traitMm: 'သစ္စာစောင့်သိပြီး မိတ်ဆွေကောင်းများစွာ ပိုင်ဆိုင်တတ်သည်။ အခက်အခဲကြားမှ ငြိမ်းချမ်းစွာ တိုးတက်အောင်မြင်နိုင်စွမ်းရှိသည်။',
      careerHintMm: 'နိုင်ငံတကာဆက်ဆံရေး၊ အဖွဲ့အစည်းစီမံခန့်ခွဲမှု၊ ဘဏ္ဍာရေးနှင့် ခရီးဝေးလုပ်ငန်း',
      cautionMm: 'စိတ်ခံစားချက်ကို အထဲမှာပဲ မျိုသိပ်မထားဘဲ ယုံကြည်ရသူနှင့် မျှဝေပါ။',
    ),
    LunarNakshatra27(
      number: 18,
      nameMm: 'ဇေဋ္ဌနက္ခတ်',
      sanskritName: 'Jyeshtha',
      rulingPlanetMm: 'ဗုဒ္ဓဟူးဂြိုဟ်',
      ganaMm: 'ရက္ခသ (ဘီလူး)',
      symbolMm: 'ထီးဖြူ / အဆောင်လက်ဖွဲ့',
      traitMm: 'မိသားစုနှင့် အဖွဲ့အစည်းတွင် အကြီးအကဲတာဝန် ယူတတ်ပြီး ရဲရင့်ထက်မြက်သည်။ ဉာဏ်ရည်မြင့်မားကာ ပြဿနာဖြေရှင်းရာတွင် ကျွမ်းကျင်သည်။',
      careerHintMm: 'စီမံအုပ်ချုပ်ရေး၊ လုံခြုံရေး/ဥပဒေ၊ နည်းပညာနှင့် အတိုင်ပင်ခံကဏ္ဍ',
      cautionMm: 'အရာရာကို တစ်ဦးတည်းတာဝန်ယူ ဖိစီးမခံဘဲ မိတ်ဆွေများနှင့် မျှဝေပါ။',
    ),
    LunarNakshatra27(
      number: 19,
      nameMm: 'မူလနက္ခတ်',
      sanskritName: 'Mula',
      rulingPlanetMm: 'ကိတ်ဂြိုဟ်',
      ganaMm: 'ရက္ခသ (ဘီလူး)',
      symbolMm: 'သစ်မြစ်စည်း',
      traitMm: 'အရာရာ၏ အရင်းအမြစ်ကို နက်နက်နဲနဲ ရှာဖွေလိုစိတ်ရှိပြီး အမှန်တရားကို မြတ်နိုးသည်။ ဘဝအတွေ့အကြုံမှ ဉာဏ်ပညာကြီးမားလာတတ်သည်။',
      careerHintMm: 'သုတေသန၊ ဆေးပညာ/တိုင်းရင်းဆေး၊ ဥပဒေ၊ ဘာသာရေးနှင့် ပညာရေး',
      cautionMm: 'စိတ်မရှည်ခြင်းနှင့် စကားတိုက်ရိုက်ပြင်းထန်မှုကို ညင်သာအောင် ထိန်းပါ။',
    ),
    LunarNakshatra27(
      number: 20,
      nameMm: 'ပြုဗ္ဗာသဠ်နက္ခတ်',
      sanskritName: 'Purva Ashadha',
      rulingPlanetMm: 'သောကြာဂြိုဟ်',
      ganaMm: 'မနုဿ (လူ)',
      symbolMm: 'ဆင်စွယ် / ယပ်တောင်',
      traitMm: 'ယုံကြည်ချက်ခိုင်မာပြီး မဆုတ်မနစ်သော စိတ်ဓာတ်ရှိသည်။ စကားပြောဆွဲဆောင်မှုကောင်းကာ အများ၏အားကိုးမှု ရရှိတတ်သည်။',
      careerHintMm: 'သင်ကြားရေး၊ မီဒီယာ/အနုပညာ၊ ခရီးသွား/ရေကြောင်းနှင့် ကုန်သွယ်ရေး',
      cautionMm: 'ကိုယ့်အမြင်ကိုသာ မှန်သည်ဟု မယူဆဘဲ အခြားသူအကြံဉာဏ်ကို လက်ခံပါ။',
    ),
    LunarNakshatra27(
      number: 21,
      nameMm: 'ဥတ္တရာသဠ်နက္ခတ်',
      sanskritName: 'Uttara Ashadha',
      rulingPlanetMm: 'တနင်္ဂနွေဂြိုဟ်',
      ganaMm: 'မနုဿ (လူ)',
      symbolMm: 'ဆင်စွယ် / ပလ္လင်',
      traitMm: 'တည်ကြည်ဖြောင့်မတ်ပြီး ရေရှည်အောင်မြင်မှုကို စိတ်ရှည်စွာ တည်ဆောက်နိုင်သည်။ သီလသမာဓိနှင့် တာဝန်ကျေပွန်မှု မြင့်မားသည်။',
      careerHintMm: 'အုပ်ချုပ်ရေး၊ ဥပဒေ၊ စီမံကိန်းကြီးများနှင့် ရေရှည်စီးပွားရေးလုပ်ငန်း',
      cautionMm: 'အလုပ်ကြိုးစားလွန်း၍ မိသားစုနှင့် အပန်းဖြေချိန် မမေ့လျော့ပါနှင့်။',
    ),
    LunarNakshatra27(
      number: 22,
      nameMm: 'သရဝဏ်နက္ခတ်',
      sanskritName: 'Shravana',
      rulingPlanetMm: 'တနင်္လာဂြိုဟ်',
      ganaMm: 'ဒေဝ (နတ်)',
      symbolMm: 'နား / ခြေလှမ်းသုံးလှမ်း',
      traitMm: 'နားထောင်နိုင်စွမ်းနှင့် သင်ယူမှတ်ဉာဏ် အလွန်ကောင်းမွန်သည်။ ဗဟုသုတကြွယ်ဝပြီး လူအများနှင့် သင့်မြတ်စွာ ဆက်ဆံနိုင်သည်။',
      careerHintMm: 'ပညာရေး၊ မီဒီယာ/ဆက်သွယ်ရေး၊ အတိုင်ပင်ခံ၊ ဂီတနှင့် ဝန်ဆောင်မှုလုပ်ငန်း',
      cautionMm: 'သူတစ်ပါးဝေဖန်စကားကို စိတ်ထဲအကြာကြီး သိမ်းမထားပါနှင့်။',
    ),
    LunarNakshatra27(
      number: 23,
      nameMm: 'ဓနသိဒ္ဓနက္ခတ်',
      sanskritName: 'Dhanishta',
      rulingPlanetMm: 'အင်္ဂါဂြိုဟ်',
      ganaMm: 'ရက္ခသ (ဘီလူး)',
      symbolMm: 'စည်တော် / ပလွေ',
      traitMm: 'ပစ္စည်းဥစ္စာ ရှာဖွေစုဆောင်းနိုင်စွမ်းကောင်းပြီး တက်ကြွသွက်လက်သည်။ ဂီတ/အနုပညာ အမြင်ရှိကာ အဖွဲ့အစည်းလုပ်ငန်းတွင် ထူးချွန်သည်။',
      careerHintMm: 'အိမ်ခြံမြေ၊ ငွေကြေးစီမံခန့်ခွဲမှု၊ ဂီတ/မီဒီယာနှင့် အားကစား/နည်းပညာ',
      cautionMm: 'စိတ်မြန်ခြင်းနှင့် အိမ်တွင်းရေးတွင် အလျှော့ပေးညှိနှိုင်းရန် သတိပြုပါ။',
    ),
    LunarNakshatra27(
      number: 24,
      nameMm: 'သတ္တဘိသျှနက္ခတ်',
      sanskritName: 'Shatabhisha',
      rulingPlanetMm: 'ရာဟုဂြိုဟ်',
      ganaMm: 'ရက္ခသ (ဘီလူး)',
      symbolMm: 'ကြယ်တစ်ရာ / စက်ဝိုင်း',
      traitMm: 'လွတ်လပ်သောအတွေးအခေါ်ရှိပြီး နက်နဲသောပညာရပ်များကို စိတ်ဝင်စားသည်။ ပြဿနာကြီးများကို တိတ်တဆိတ် ဖြေရှင်းနိုင်စွမ်းရှိသည်။',
      careerHintMm: 'ဆေးပညာ/ကုသရေး၊ IT/နည်းပညာ၊ သိပ္ပံသုတေသနနှင့် နက္ခတ်/အတိုင်ပင်ခံ',
      cautionMm: 'တစ်ဦးတည်း အထီးကျန်နေတတ်ခြင်းကို လျှော့ပြီး မိတ်ဆွေကောင်းများနှင့် ပေါင်းသင်းပါ။',
    ),
    LunarNakshatra27(
      number: 25,
      nameMm: 'ပြုဗ္ဗာပုရပိုက်နက္ခတ်',
      sanskritName: 'Purva Bhadrapada',
      rulingPlanetMm: 'ကြာသပတေးဂြိုဟ်',
      ganaMm: 'မနုဿ (လူ)',
      symbolMm: 'ဓားနှစ်လက် / ကုတင်ရှေ့ခြေ',
      traitMm: 'အမြင်ကျယ်ပြီး စိတ်ဓာတ်ပြင်းပြကာ အများအကျိုးအတွက် ဆောင်ရွက်လိုစိတ်ရှိသည်။ ဉာဏ်ပညာနှင့် ဘာသာရေးစိတ်ဓာတ် နက်ရှိုင်းသည်။',
      careerHintMm: 'ပညာရေး၊ စာပေ၊ ဘဏ္ဍာရေးစီမံမှု၊ နည်းပညာနှင့် လူမှုရေးလုပ်ငန်း',
      cautionMm: 'အစွန်းရောက်တွေးတောခြင်းနှင့် စိတ်ပူပန်လွန်းခြင်းကို ထိန်းညှိပါ။',
    ),
    LunarNakshatra27(
      number: 26,
      nameMm: 'ဥတ္တရာပုရပိုက်နက္ခတ်',
      sanskritName: 'Uttara Bhadrapada',
      rulingPlanetMm: 'စနေဂြိုဟ်',
      ganaMm: 'မနုဿ (လူ)',
      symbolMm: 'ရေနဂါး / ကုတင်နောက်ခြေ',
      traitMm: 'တည်ငြိမ်အေးဆေးပြီး သည်းခံနိုင်စွမ်းနှင့် ဉာဏ်အမြော်အမြင် ကြီးမားသည်။ ဘဝနောက်ပိုင်းတွင် ပိုမိုချမ်းသာအေးချမ်းတတ်သော ဇာတာရှိသည်။',
      careerHintMm: 'အတိုင်ပင်ခံ၊ ဘဏ္ဍာရေး၊ ပညာရေး၊ ဘာသာရေးနှင့် ရေရှည်ရင်းနှီးမြှုပ်နှံမှု',
      cautionMm: 'အလုပ်စတင်ရာတွင် အချိန်ဆွဲမနေဘဲ ပုံမှန်အရှိန်ထိန်း ဆောင်ရွက်ပါ။',
    ),
    LunarNakshatra27(
      number: 27,
      nameMm: 'ရေဝတီနက္ခတ်',
      sanskritName: 'Revati',
      rulingPlanetMm: 'ဗုဒ္ဓဟူးဂြိုဟ်',
      ganaMm: 'ဒေဝ (နတ်)',
      symbolMm: 'ငါးနှစ်ကောင် / စည်တော်',
      traitMm: 'ကြင်နာသနားစိတ် ကြီးမားပြီး အနုပညာဉာဏ်နှင့် စိတ်ကူးဉာဏ် ကွန့်မြူးသည်။ ခရီးသွားလာခြင်းနှင့် နိုင်ငံရပ်ခြားကံ အကျိုးပေးတတ်သည်။',
      careerHintMm: 'အနုပညာ/ဒီဇိုင်း၊ ခရီးသွား/နိုင်ငံတကာလုပ်ငန်း၊ စာပေနှင့် ဝန်ဆောင်မှုကဏ္ဍ',
      cautionMm: 'သူတစ်ပါးကို အလွန်အကျွံ ယုံကြည်၍ ငွေအချေးအငှား မမှားအောင် သတိပြုပါ။',
    ),
  ];

  /// Computes Julian Day at local Myanmar midday (`12:00 MMT` = `05:30 UTC`) for [date].
  static double _julianDayAtMmtNoon(DateTime date) {
    var y = date.year;
    var m = date.month;
    final d = date.day + (5.5 / 24.0); // 12:00 MMT in UTC day fraction
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = y ~/ 100;
    final b = 2 - a + (a ~/ 4);
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        d +
        b -
        1524.5;
  }

  static double _normDeg(double deg) {
    final m = deg % 360.0;
    return m < 0 ? m + 360.0 : m;
  }

  /// Computes Sidereal (Lahiri / Chitra Paksha) Moon ecliptic longitude in degrees `[0, 360)`
  /// using Jean Meeus simplified Lunar Ephemeris (accurate to ~0.15° — ideal for 13.33° mansions).
  double siderealMoonLongitudeDeg(DateTime date) {
    final jd = _julianDayAtMmtNoon(date);
    final t = (jd - 2451545.0) / 36525.0; // Julian centuries from J2000.0
    final t2 = t * t;

    // Mean longitude of Moon (L'), Mean elongation (D), Sun's mean anomaly (M),
    // Moon's mean anomaly (M'), Moon's argument of latitude (F) in degrees.
    final lp = _normDeg(218.3164477 + 481267.88123421 * t - 0.0015786 * t2);
    final d = _normDeg(297.8501921 + 445267.1114034 * t - 0.0018819 * t2);
    final m = _normDeg(357.5291092 + 35999.0502909 * t - 0.0001536 * t2);
    final mp = _normDeg(134.9633964 + 477198.8675055 * t + 0.0087414 * t2);
    final f = _normDeg(93.2720950 + 483202.0175233 * t - 0.0036539 * t2);

    double sinD(double deg) => math.sin(deg * math.pi / 180.0);

    // Major periodic terms for Moon's tropical longitude (degrees)
    final corr = 6.288774 * sinD(mp) +
        1.274027 * sinD(2 * d - mp) +
        0.658314 * sinD(2 * d) +
        0.213618 * sinD(2 * mp) -
        0.185116 * sinD(m) -
        0.114332 * sinD(2 * f) +
        0.058793 * sinD(2 * d - 2 * mp) +
        0.057066 * sinD(2 * d - m - mp) +
        0.053322 * sinD(2 * d + mp) +
        0.045758 * sinD(2 * d - m) -
        0.040923 * sinD(m - mp) -
        0.034720 * sinD(d) -
        0.030383 * sinD(m + mp) +
        0.015327 * sinD(2 * d - 2 * f) -
        0.012528 * sinD(mp + 2 * f) +
        0.010980 * sinD(mp - 2 * f);

    final tropicalLon = _normDeg(lp + corr);

    // Lahiri (Chitra Paksha) Ayanamsha: 23°51'11" (23.8531°) at J2000 + precession 50.288"/yr
    final yearsFromJ2000 = (jd - 2451545.0) / 365.25;
    final ayanamsha = 23.8531 + (0.0139689 * yearsFromJ2000);

    return _normDeg(tropicalLon - ayanamsha);
  }

  /// Returns the astronomical Lunar Nakshatra (`1..27`) for any calendar date.
  LunarNakshatra27 lunarNakshatraForDate(DateTime date) {
    final lon = siderealMoonLongitudeDeg(date);
    final idx = (lon / (360.0 / 27.0)).floor().clamp(0, 26);
    return nakshatras27[idx];
  }

  /// Returns `(LunarNakshatra27, pada 1..4, rashiMm, siderealDeg)` for [date].
  (LunarNakshatra27, int, String, double) inspectMoonPosition(DateTime date) {
    final lon = siderealMoonLongitudeDeg(date);
    const span = 360.0 / 27.0; // 13°20'
    final idx = (lon / span).floor().clamp(0, 26);
    final offsetInMansion = lon - (idx * span);
    final pada = (offsetInMansion / (span / 4.0)).floor().clamp(0, 3) + 1;
    final rashiIdx = (lon / 30.0).floor().clamp(0, 11);
    return (nakshatras27[idx], pada, _rashisMm[rashiIdx], lon);
  }

  /// Calculates the complete Birth Nakshatra Profile (`နတ်/လူ/ဘီလူး` + `၂၇ နက္ခတ်` + `ပါဒ်` + `ရာသီ` + Today's Tara Bala).
  MyanmarNakshatraProfile calculateBirthProfile({
    required DateTime birthDate,
    int? myanmarBirthYear,
    DateTime? referenceDate,
  }) {
    final ref = referenceDate ?? DateTime.now();
    final mmYear = myanmarBirthYear ??
        MyanmarCalendar.getCompleteDateFor(
          birthDate.year,
          birthDate.month,
          birthDate.day,
          language: Language.myanmar,
        ).myanmar.year;

    final birthNakhat = MyanmarBirthNakhat.fromMyanmarYear(mmYear);
    final rem = mmYear % 3;
    final remText = rem == 0 ? '၀ (၃)' : _toMmDigits(rem);
    final proof =
        'မြန်မာမွေးသက္ကရာဇ် ${_toMmDigits(mmYear)} ÷ ၃ = $remText ကြွင်း → ${birthNakhat.titleMm}';

    final (birthLunar, pada, rashiMm, moonDeg) = inspectMoonPosition(birthDate);
    final todayLunar = lunarNakshatraForDate(ref);
    final taraBala = TaraBalaState.fromDistance(
      birthLunar.zeroIndex,
      todayLunar.zeroIndex,
    );

    return MyanmarNakshatraProfile(
      myanmarBirthYear: mmYear,
      birthNakhat: birthNakhat,
      formulaProofMm: proof,
      lunarNakshatra: birthLunar,
      pada: pada,
      rashiMm: rashiMm,
      siderealMoonDeg: double.parse(moonDeg.toStringAsFixed(1)),
      todayTransitNakshatra: todayLunar,
      todayTaraBala: taraBala,
    );
  }

  static String _toMmDigits(int n) {
    const d = ['၀', '၁', '၂', '၃', '၄', '၅', '၆', '၇', '၈', '၉'];
    return n
        .toString()
        .split('')
        .map((c) {
          final parsed = int.tryParse(c);
          return parsed == null ? c : d[parsed];
        })
        .join();
  }
}
