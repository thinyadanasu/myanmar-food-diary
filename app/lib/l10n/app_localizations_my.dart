// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Burmese (`my`).
class AppLocalizationsMy extends AppLocalizations {
  AppLocalizationsMy([String locale = 'my']) : super(locale);

  @override
  String get appTitle => 'မြန်မာ အစားအစာ မှတ်တမ်း';

  @override
  String get tagline => 'အိမ်ချက်ဟင်း မှတ်တမ်း';

  @override
  String get navHome => 'ပင်မ';

  @override
  String get navRecipes => 'ချက်ပြုတ်နည်း';

  @override
  String get navFavourites => 'အကြိုက်ဆုံး';

  @override
  String get navSettings => 'ဆက်တင်';

  @override
  String get searchHint => 'ချက်ပြုတ်နည်း ရှာရန်';

  @override
  String get featuredLabel => 'အထူးရွေးချယ်ချက်';

  @override
  String get categoriesTitle => 'အမျိုးအစားများ';

  @override
  String get popularTitle => 'ရေပန်းစားသော ချက်ပြုတ်နည်းများ';

  @override
  String get seeAll => 'အားလုံးကြည့်';

  @override
  String minutesShort(int count) {
    return '$count မိနစ်';
  }

  @override
  String get addFavourite => 'ချက်ပြုတ်နည်း သိမ်းရန်';

  @override
  String get removeFavourite => 'အကြိုက်ဆုံးမှ ဖယ်ရှားရန်';

  @override
  String get favouritesEmpty =>
      'သင်နှစ်သက်သော ချက်ပြုတ်နည်းများ ဤနေရာတွင် ပေါ်လာမည်။';

  @override
  String get settingsPlaceholder => 'ဆက်တင်များ မကြာမီ ရောက်ရှိမည်။';

  @override
  String get language => 'ဘာသာစကား';

  @override
  String get languageEnglishShort => 'EN';

  @override
  String get languageMyanmar => 'မြန်မာ';

  @override
  String get loadError => 'ချက်ပြုတ်နည်းများ ဖွင့်မရပါ။';

  @override
  String get retry => 'ထပ်ကြိုးစားပါ';

  @override
  String get allCategories => 'အားလုံး';

  @override
  String get noResults => 'ချက်ပြုတ်နည်း မတွေ့ပါ။';

  @override
  String get recipeNotFound => 'ဤချက်ပြုတ်နည်းကို ရှာမတွေ့ပါ။';

  @override
  String get back => 'နောက်သို့';

  @override
  String get prepTime => 'ပြင်ဆင်ချိန်';

  @override
  String get cookTime => 'ချက်ချိန်';

  @override
  String get servingsLabel => 'လူဦးရေ';

  @override
  String get difficultyLabel => 'ခက်ခဲမှု';

  @override
  String get difficultyEasy => 'လွယ်ကူ';

  @override
  String get difficultyMedium => 'အလယ်အလတ်';

  @override
  String get difficultyHard => 'ခက်ခဲ';

  @override
  String get ingredientsTitle => 'ပါဝင်ပစ္စည်းများ';

  @override
  String get instructionsTitle => 'ချက်ပြုတ်နည်း အဆင့်များ';

  @override
  String get tipsTitle => 'ချက်ပြုတ်ရေး အကြံပြုချက်များ';

  @override
  String get noIngredients => 'ပါဝင်ပစ္စည်းများကို မထည့်ရသေးပါ။';

  @override
  String get noSteps => 'ချက်ပြုတ်နည်း အဆင့်များကို မထည့်ရသေးပါ။';

  @override
  String servingsCount(int count) {
    return '$count ပွဲ';
  }

  @override
  String get decreaseServings => 'လူဦးရေ လျှော့ရန်';

  @override
  String get increaseServings => 'လူဦးရေ တိုးရန်';

  @override
  String get regionLabel => 'ဒေသ';

  @override
  String get caloriesLabel => 'ကယ်လိုရီ';

  @override
  String get perServing => 'တစ်ပွဲစာ';

  @override
  String kcalValue(int count) {
    return '$count kcal';
  }

  @override
  String get nutritionEstimateNote =>
      'ကယ်လိုရီတန်ဖိုးများသည် USDA အစားအစာဖွဲ့စည်းမှုဒေတာအပေါ် အခြေခံသော ခန့်မှန်းတန်ဖိုးများ ဖြစ်သည်။';
}
