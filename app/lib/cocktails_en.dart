// 홈 칵테일의 영어 데이터. cocktails.dart 와 같은 순서 · 같은 바탕 술 · 같은 비율 숫자입니다(test/cocktails_test.dart 가 확인).

import 'cocktails.dart';

const cocktailsEn = [
  Cocktail(
    name: 'Gosori Tonic',
    style: 'Gin & Tonic',
    soolId: 'jeju-030',
    soolName: 'Gosori-sul · Jeju Saemju',
    ingredients: ['Gosori-sul 1', 'Tonic water 3', 'Ice', 'Lemon slice'],
    method: 'Pour Gosori-sul over ice, top slowly with tonic water and add the lemon.',
    tip: 'Twist a tangerine peel instead of lemon for a Jeju aroma.',
  ),
  Cocktail(
    name: 'Tangerine Highball',
    style: 'Highball',
    soolId: 'jeju-007',
    soolName: 'Jeju Gamgyulju · Citrus',
    ingredients: ['Jeju Gamgyulju 1', 'Soda water 4', 'Ice', 'Tangerine slice'],
    method: 'Pour the tangerine spirit over ice, fill with soda water and stir once, gently.',
    tip: 'It is 50% ABV, so be generous with soda. Ginger ale works too.',
  ),
  Cocktail(
    name: 'Hondi Spritz',
    style: 'Spritz',
    soolId: 'jeju-008',
    soolName: 'Hondiju · Citrus',
    ingredients: ['Hondiju 2', 'Soda water 1', 'Ice', 'Tangerine wedge'],
    method: 'Fill a wine glass with ice, pour Hondiju then soda water and float the tangerine.',
    tip: 'Chill the wine and glass first so the bubbles last longer.',
  ),
  Cocktail(
    name: 'Gwigam Sunrise',
    style: 'Tequila Sunrise',
    soolId: 'jeju-002',
    soolName: 'Gwigam · Citrus',
    ingredients: ['Gwigam 1', 'Tangerine juice 2', 'Grenadine 0.5', 'Ice'],
    method: 'Pour Gwigam then tangerine juice over ice. Add the syrup last so it sinks into a sunset.',
    tip: 'Do not stir, or the two colors will mix.',
  ),
  Cocktail(
    name: 'Monsoon Coffee Milk',
    style: 'Kahlua Milk',
    soolId: 'jeju-012',
    soolName: 'Jeju Monsoon Coffee Liqueur · Jeju Coffee Arboretum',
    ingredients: ['Monsoon coffee liqueur 1', 'Milk 3', 'Ice'],
    method: 'Pour the coffee liqueur over ice and add milk slowly to make two layers.',
    tip: 'Mix in a little cream instead of some milk for a richer drink.',
  ),
  Cocktail(
    name: 'Yeonha Makgeolli Latte',
    style: 'Makgeolli Latte',
    soolId: 'jeju-009',
    soolName: 'Yeonha · Isibo Brewery',
    ingredients: ['Yeonha 1', 'Milk 1', 'Honey 1 tsp', 'Ice'],
    method: 'Gently mix the makgeolli, then pour it into a glass with milk and honey and stir.',
    tip: 'The sediment settles, so turn the bottle upside down once before pouring.',
  ),
];
