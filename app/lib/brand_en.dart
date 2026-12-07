// 영어 문구(외국인 방문객용). 뼈대(멤버 목록)는 brand.dart 의 Strings 입니다.
// 한국어와 같은 사실만 옮기고, 술을 권하는 말 없이 재료 · 사람 · 과정을 설명합니다.
import 'app_lang.dart';
import 'brand.dart';
import 'models/sool.dart';

/// 1 이면 단수, 아니면 복수 낱말을 붙입니다(영어만 필요).
String _count(int n, String one, String many) => '$n ${n == 1 ? one : many}';

class EnStrings extends Strings {
  const EnStrings();

  // 거르기 값(한국어) → 칩 · 카드에 보여 줄 영어 이름
  static const _groups = {'탁주': 'Takju', '약주': 'Yakju', '증류주': 'Distilled', '과실주': 'Fruit wine', '리큐르': 'Liqueur'};
  static const _kindSuffix = {'(고도)': ' (higher ABV)', '(저도)': ' (lower ABV)'};
  static const _cities = {'제주시': 'Jeju City', '서귀포시': 'Seogwipo City'};
  static const _foods = [
    FoodExample('삼겹살', 'Pork belly'),
    FoodExample('광어회', 'Flatfish sashimi'),
    FoodExample('갈치조림', 'Braised cutlassfish'),
    FoodExample('치킨', 'Fried chicken'),
    FoodExample('치즈', 'Cheese'),
    FoodExample('파스타', 'Pasta'),
  ];

  /// 서버가 돌려준 음식 이름(예시 칩이면 한국어)을 영어 이름으로. 예시가 아니면 그대로.
  String _food(String food) {
    for (final f in _foods) {
      if (f.value == food) return f.label;
    }
    return food;
  }

  @override
  AppLang get lang => AppLang.en;
  @override
  String get name => '탐라아라길';
  @override
  String get learningNotice => 'Sample screen for learning · not a real sale or reservation';

  // 지도(첫 탭)
  @override
  String get eyebrow => 'Built on public data';
  @override
  String get title => 'Jeju Brewery Map';
  @override
  String get lead => 'Find the breweries that make traditional liquor in Jeju, and what they make, on the map.';
  @override
  String heroBreweries(int count) => _count(count, 'brewery', 'breweries');
  @override
  String heroSools(int count) => _count(count, 'traditional liquor', 'traditional liquors');
  @override
  String get mapNav => 'Map';
  @override
  String get mapNote =>
      'Pins are approximate spots found from brewery addresses with OpenStreetMap. Please check with the brewery before visiting.';
  @override
  String get mapAll => 'Show all';
  @override
  String mapSelected(String name) => 'Showing liquors from $name';
  @override
  String get mapOnlyThis => "Show only this brewery's liquors";
  @override
  String get soolSameBrewery => 'More from this brewery';
  @override
  String get searchClear => 'Clear search';
  @override
  String searchEmpty(String query) => 'No liquor matches “$query”. Try part of the name.';
  @override
  String searchFound(int count) => 'Found ${_count(count, 'liquor', 'liquors')} · list below the map';
  @override
  String get searchPlaceholder => 'Search by liquor or brewery';
  @override
  String get copiedAddress => 'Copied';
  @override
  String get copyAddress => 'Copy address';
  @override
  String callPhone(String phone) => 'Call $phone';
  @override
  String get directionsLabel => 'Directions';
  @override
  String get directionsNaver => 'Naver Map';
  @override
  String get directionsKakao => 'Kakao Map';
  @override
  String get directionsNaverA11y => 'Directions in Naver Map';
  @override
  String get directionsKakaoA11y => 'Directions in Kakao Map';
  @override
  String get mapZoomIn => 'Zoom in';
  @override
  String get mapZoomOut => 'Zoom out';
  @override
  String allChip(int count) => 'All $count';
  @override
  String groupName(String group) => _groups[group] ?? group;
  @override
  String kindName(String kind) {
    for (final g in _groups.keys) {
      if (!kind.startsWith(g)) continue;
      final rest = kind.substring(g.length);
      return '${_groups[g]}${_kindSuffix[rest] ?? rest}';
    }
    return kind;
  }

  @override
  String cityName(String city) => _cities[city] ?? city;
  @override
  String pinSummary(int count, bool exact) =>
      '${_count(count, 'liquor', 'liquors')} · ${exact ? 'address location' : 'approximate location'}';
  @override
  String pinLabel(String name, int count) => '$name, ${_count(count, 'liquor', 'liquors')}';
  @override
  String get sourceTitle => 'Sources';
  @override
  String get sourceDataLabel => 'Liquor data';
  @override
  String sourceLink(String name) => 'Public Data Portal 「$name」';
  @override
  String get sourceVersionLabel => 'Version';
  @override
  String get sourceLicenseLabel => 'Terms';
  @override
  String get sourceMapLabel => 'Map';
  @override
  String get sourceMap => '© OpenStreetMap contributors © CARTO';
  @override
  String get sourcePhotoLabel => 'Photos';
  @override
  String get sourcePhoto => 'thesool.com (link on each card) · for learning';
  @override
  String get productPhotoCredit => 'Photo · thesool.com';
  @override
  String officialPhotoCredit(String credit) => 'Photo · $credit';
  @override
  String placePhotoCredit(String credit, String license) => 'Photo · $credit · $license';
  @override
  String productPhotoLabel(String name) => 'Product photo of $name';

  // 추천 탭
  @override
  String get pairingNav => 'Recommend';
  @override
  String get recommendTitle => 'Jeju Liquor Finder';
  @override
  String get recommendByFood => 'By dish';
  @override
  String get recommendByTaste => 'By taste';
  @override
  String get recommendByGift => 'Gift ideas';
  @override
  String get recommendByCocktail => 'Home cocktails';
  @override
  String get recommendHintFood => 'Match a dish';
  @override
  String get recommendHintTaste => 'Match your taste';
  @override
  String get recommendHintGift => 'For someone special';
  @override
  String get recommendHintCocktail => 'Make at home';
  String get recommendByRoulette => 'Pick one for me';
  String get recommendHintRoulette => "Can't decide?";
  String get rouletteBadge => "Today's pick";
  String get rouletteLead =>
      "Can't decide? Let us pick one Jeju liquor for you.";
  String get rouletteSpin => 'Draw one';
  String get rouletteAgain => 'Draw again';
  String get rouletteSpinning => 'Picking…';
  String get rouletteLoading => 'Loading the liquor list.';
  String get rouletteEmpty => 'No liquor to pick yet.';
  @override
  String get giftTitle => 'Gift ideas';
  @override
  String get giftLead => "Tell us who it's for, your budget and their taste, and we'll pick 3 Jeju liquors that make a good gift.";
  @override
  String get giftWho => "Who is it for? * (e.g. my parents, my boss)";
  @override
  String get giftBudget => 'Budget (e.g. about 50,000 won)';
  @override
  String get giftTaste => 'Taste or wishes (e.g. mild, sweet)';
  @override
  String get giftButton => 'Get gift ideas';
  @override
  List<GiftExample> get giftExamples => const [
    GiftExample('부모님 환갑', '5만 원대', '순한 걸로', "Parents' 60th birthday"),
    GiftExample('직장 상사', '3만 원대', '깔끔한 걸로', 'My boss'),
    GiftExample('친구 집들이', '', '달콤한 걸로', 'Housewarming'),
    GiftExample('아버지', '', '독한 걸로', 'Dad, something strong'),
  ];
  @override
  String get giftIdle => "Enter who it's for, or tap an example below.";
  @override
  String get giftLoading => 'Looking for a gift… AI picks take a few seconds.';
  @override
  String get giftEmpty => "We couldn't find a good gift match. Try changing your wishes.";
  @override
  String giftResult(int total) => '$total liquors that make a good gift';
  @override
  String get giftNote => 'A simple pick based on awards and strength. AI picks appear while you have free uses left.';
  @override
  String get giftNoteAi => 'AI pick = chosen by AI from the descriptions of 40 liquors (the explanation is AI-written and may be wrong). Prices are not in our data, so budget only sets the mood.';
  // 서버가 준 이유 글은 한국어뿐이라 영어 화면에서는 누가 골랐는지만 보여 줍니다.
  @override
  String giftPick(SoolPick pick) => pick.byAi ? 'AI pick' : 'Awards and strength';
  @override
  String get recommendLead => 'Find a Jeju liquor that fits.';
  @override
  String get pairingTitle => 'Jeju liquor for your dish';
  @override
  String get pairingLead =>
      'Enter a dish and we pick the 3 Jeju liquors that go best with it. '
      'The descriptions are in Korean, so the examples below or Korean food names work best.';
  @override
  String get pairingPlaceholder => 'e.g. 삼겹살, 치킨';
  @override
  String get pairingButton => 'Search';
  @override
  List<FoodExample> get pairingExamples => _foods;
  @override
  String get pairingIdle => 'Enter a dish or tap an example below.';
  @override
  String get pairingLoading => 'Looking for a match… AI picks can take a few seconds.';
  @override
  String pairingEmpty(String food) => "No liquor description mentions '${_food(food)}'. Try another dish.";
  @override
  String pairingResult(String food, int total) => "${_count(total, 'liquor', 'liquors')} for '${_food(food)}'";
  @override
  String get pairingNote =>
      'Picked from liquors whose description mentions this dish or a similar kind of food (seafood, pork …).';
  @override
  String get pairingNoteAi =>
      'AI pick = chosen by AI after reading the descriptions of all 40 liquors (it may be wrong). '
      'The rest mention this dish or a similar kind of food in their description.';
  @override
  String aiFreeLeft(int left, int total) => '$left free AI ${left == 1 ? 'pick' : 'picks'} left ($total per device)';
  @override
  String get aiOwnKey => 'AI picks made with your API key.';
  @override
  String get aiUsed => "You've used your free AI picks. These are simple picks made without AI.";
  @override
  String get aiLimited => 'Free AI picks from this network (same IP) are used up for today. These are simple picks.';
  @override
  String get aiKeyError => "Your API key didn't work. Please check it. These are simple picks.";
  @override
  String get aiKeyTitle => 'Keep using AI picks with your own Gemini API key';
  @override
  String get aiKeyHelp => 'You can create a free key in Google AI Studio.';
  @override
  String get aiKeyHelpLink => 'Create a key (aistudio.google.com)';
  @override
  String get aiKeyLabel => 'Gemini API key';
  @override
  String get aiKeyPlaceholder => 'Key starting with AIza…';
  @override
  String get aiKeySave => 'Save';
  @override
  String get aiKeyBadShape => "That doesn't look like a key. Paste the whole key (20+ letters and numbers).";
  @override
  String aiKeySaved(String masked) => 'Saved key: $masked';
  @override
  String get aiKeyClear => 'Remove key';
  @override
  String get aiKeyPrivacy =>
      "Your key stays on this device. It goes to Google through our server only when you search, and our server doesn't keep it.";
  @override
  String pairingPick(SoolPick pick) => pick.byAi ? 'AI pick' : 'Mentioned in its description';

  @override
  String get tasteTitle => 'Jeju liquor for your taste';
  @override
  String get tasteLead =>
      'Answer three questions and we pick the 3 liquors that fit your taste best.';
  @override
  String get cocktailTitle => 'Home cocktails with Jeju liquor';
  @override
  String get cocktailLead => 'Simple mixes: one Jeju liquor from our list plus everyday ingredients.';
  @override
  String get cocktailNote =>
      'Not official brewery recipes: learning mixes that put Jeju liquor into well-known cocktail styles. Numbers are pouring ratios.';
  @override
  String get cocktailBase => 'Base';
  @override
  String get cocktailTip => 'Tip';
  @override
  String get notesTitle => 'My cocktail notes';
  @override
  String get notesLead => 'Write down mixes you\'ve tried. Saved only on this device and never shown to anyone else.';
  @override
  String get notesBadge => 'My own mix · ratios not checked';
  @override
  String get notesEmpty => 'No notes yet. Start from a home cocktail above and write your own ratios.';
  @override
  String get notesAdd => 'Write a note';
  @override
  String get notesSool => 'Base liquor';
  @override
  String get notesSoolPick => 'Pick a liquor';
  @override
  String get notesName => 'Name';
  @override
  String get notesIngredients => 'Ingredients and ratios (one per line)';
  @override
  String get notesIngredientsHint => 'e.g. Gosori 1\nTonic water 3\nA slice of lemon';
  @override
  String get notesMemo => 'Memo (optional)';
  @override
  String get notesRating => 'My rating';
  @override
  String get notesFromRecipe => 'Start from this liquor\'s home cocktail';
  @override
  String get notesSave => 'Save';
  @override
  String get notesCancel => 'Cancel';
  @override
  String get notesEdit => 'Edit';
  @override
  String get notesDelete => 'Delete';
  @override
  String get notesDeleteConfirm => 'Delete this note? This can\'t be undone.';
  @override
  String get notesErrSool => 'Pick a base liquor.';
  @override
  String get notesErrName => 'Write a name.';
  @override
  String get notesErrIngredients => 'Write the ingredients and ratios.';
  @override
  String get notesErrFull => 'You can keep up to 50 notes. Delete ones you don\'t use.';
  @override
  List<TasteQuestion> get tasteQuestions => const [
    TasteQuestion('strength', 'Which strength do you prefer?', [
      TasteOption('light', 'Light', 'under 13%'),
      TasteOption('medium', 'Medium', '13–25%'),
      TasteOption('strong', 'Strong', '25% and up'),
    ]),
    TasteQuestion('taste', 'Which flavor do you like?', [
      TasteOption('sweet', 'Sweet', 'sugar · honey'),
      TasteOption('sour', 'Tangy', 'acidity · fresh'),
      TasteOption('bitter', 'Bold', 'rich · deep'),
      TasteOption('clean', 'Clean', 'smooth finish'),
    ]),
    TasteQuestion('scent', 'Which ingredient or aroma appeals to you?', [
      TasteOption('citrus', 'Citrus · fruit', ''),
      TasteOption('grain', 'Grain · nuruk', 'millet · rice · buckwheat'),
      TasteOption('herb', 'Flower · herb', 'camellia · herbs · coffee'),
      TasteOption('any', 'No preference', ''),
    ]),
  ];
  @override
  String get tasteButton => 'Get picks';
  @override
  String get tasteReset => 'Start over';
  @override
  String get tasteNeedAll => 'Answer all three to get picks.';
  @override
  String get tasteLoading => 'Picking liquors for your taste…';
  @override
  String get tasteEmpty => 'No liquor matched your answers. Try different answers.';
  @override
  String tasteResult(int total) => '${_count(total, 'Jeju liquor', 'Jeju liquors')} for your taste';
  @override
  String get tasteNote => 'Scored by ABV range, flavor words in the description and ingredients; the top 3 are shown.';
  @override
  String tastePick(List<String> reasons) => 'Matches your answers';

  // 경험하기 탭
  @override
  String get visitTitle => 'Experiences';
  @override
  String get visitLead => 'Brewing and distilling programs currently running in Jeju';
  @override
  String visitCount(int items, int places) =>
      '${_count(items, 'program', 'programs')} · ${_count(places, 'place', 'places')}';
  @override
  String visitChecked(String date) => 'official info checked $date';
  @override
  String get visitLoading => 'Loading experiences…';
  @override
  String get visitEmpty => 'No experiences to show right now.';
  @override
  String get visitSource => 'See official info →';
  @override
  String get visitNotice =>
      'Prices, hours and availability may change. Before you go, check each place’s official info or call to confirm and book. '
      'Brewery locations are on the map in the first tab.';
  @override
  String get visitDuration => 'Time';
  @override
  String get visitPrice => 'Price';
  @override
  String get visitBooking => 'Booking';
  @override
  String get visitContact => 'Contact';
  @override
  String get visitAddress => 'Address';
  @override
  String visitPrograms(int count) => 'See $count ${count == 1 ? 'program' : 'programs'}';
  @override
  String get visitHomepage => 'Website';
  @override
  String get visitInstagram => 'Instagram';
  @override
  String get visitAmenities => 'Facilities & access';
  @override
  String get visitFacilities => 'Facilities';
  @override
  String get visitKids => 'Kids';
  @override
  String get visitSameDay => 'Same-day booking';
  @override
  String get visitAccessible => 'Accessibility';
  @override
  String get visitLanguage => 'Languages';
  @override
  String get visitProgramsTitle => 'Programs';

  // 술 카드
  @override
  String get soolNoIntro => 'The source data has no description.';
  @override
  String get soolAwards => 'Awards';
  @override
  String awardsCount(int count) => _count(count, 'award', 'awards');
  @override
  String get soolMore => 'More details';
  @override
  String get detailIntro => 'About';
  @override
  String get detailFeature => 'Features · food pairing';
  @override
  String get detailAddress => 'Brewery address';
  @override
  String get detailHomepage => 'Website';
  @override
  String shelfMore(int shown, int total) => 'Show more ($shown / $total)';
  @override
  String get sheetClose => 'Close';
  @override
  String get soolEmpty => 'No liquors in this group yet.';
  @override
  String get soolLoading => 'Loading Jeju liquors…';
  @override
  String get chatOpen => 'Ask about sool';
  @override
  String get chatTitle => 'Jeju Sool Guide';
  @override
  String get chatReset => 'New chat';
  @override
  String get chatGreeting =>
      "Hi! Ask me anything about Jeju sool — a drink's name, the food you're having, or the flavors you like.";
  @override
  List<String> get chatExamples => const ['What is Gosorisul?', 'What goes with grilled black pork?', 'Recommend a sweet, light drink'];
  @override
  String get chatPlaceholder => 'Ask about Jeju sool';
  @override
  String get chatSend => 'Send';
  @override
  String get chatLoading => 'Writing an answer…';
  @override
  String chatFreeLeft(int left, int total) => '$left free AI ${left == 1 ? 'answer' : 'answers'} left today ($total a day)';
  @override
  String get chatNotice => 'For ages 19 and over. Never drink before driving.';
  @override
  String get soolRetry => 'Try again';

  // 서버 오류 문구는 한국어로만 오므로, 영어에서는 같은 뜻의 일반 안내로 바꿉니다.
  @override
  String errorMessage(String serverMessage) => 'Could not load data from the server. Please try again in a moment.';
  @override
  String cannotOpen(String url) => 'Could not open: $url';

  // 즐겨찾기
  @override
  String favoriteChip(int count) => '♥ Favorites $count';
  @override
  String favoriteAdd(String name) => 'Add $name to favorites';
  @override
  String favoriteRemove(String name) => 'Remove $name from favorites';
  @override
  String get favoriteMark => 'Favorite';
  @override
  String get favoriteEmpty => 'No favorites yet. Tap ♡ on a liquor card to collect it here.';
  @override
  String get favoriteNote => 'Favorites are saved only on this device.';
  @override
  String get ratingMine => 'My rating';
  @override
  String ratingLabel(String name) => 'My rating for $name';
  @override
  String ratingStar(int n) => n == 1 ? '1 star' : '$n stars';
  @override
  String ratingMark(int n) => 'My rating $n';
  @override
  String ratingChip(int count) => '★ My top rated $count';
  @override
  String get ratingEmpty => 'No ratings yet. Tap the stars on a liquor card to collect them here, highest first.';
  @override
  String get ratingNote =>
      'Your ratings are a private record kept only on this device. Tap the same star again to clear it.';

  // 나이 확인(한국 법 기준 만 19세)
  @override
  String get ageQuestion => 'Are you 19 or older?';
  @override
  String get ageBody => 'This app is about alcoholic drinks. It is only for people aged 19 or older.';
  @override
  String get ageYes => 'Yes, I am 19 or older';
  @override
  String get ageNo => 'No';
  @override
  String get ageDeclinedTitle => 'Only for ages 19 and older';
  @override
  String get ageDeclinedBody => 'This app introduces Korean traditional liquor, so people under 19 cannot enter.';
  @override
  String get ageRetry => 'I tapped by mistake — answer again';

  // 바닥글(한국어와 같은 사실만)
  @override
  String get footerCompany => 'Tamra Aragil Brewery';
  @override
  String get footerAbout => 'The name joins Tamra, the old name of Jeju, and arak, a traditional distilled soju.';
  @override
  String get footerTrade =>
      "Alongside traditional liquor, it promotes and distributes Jeju's farm produce and local specialties.";
  @override
  String get footerCeo => 'CEO Jang Mi-hyeon';
  @override
  String get footerPlace => 'Gujwa-eup, Jeju-si, Jeju';
  @override
  String get footerCopyright => '© 2026 Tamra Aragil';
  @override
  String get aboutOpen => 'About Tamra Aragil';
  @override
  String get drinkWarning =>
      'Warning: Excessive drinking can cause stroke, memory loss or dementia. '
      'Drunk driving can endanger your life and the lives of others. '
      'Drinking during pregnancy increases the risk of birth defects.';
}
