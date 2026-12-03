"use client";
// 첫 화면: 제목 · 숫자 → 갈래 칩 → 양조장 지도 → (고른 양조장 안내) → 술 카드(휴대폰은 3열 진열장 9개씩, 넓은 화면은 큰 카드 12개씩) → 출처.
// 데이터는 서버(GET /sools)에서 hooks/useSools.ts 로 받고, 거르기 · 양조장 묶기는 lib/sool.ts 의 순수 함수가 합니다.
// 불러오는 중 · 오류(서버 꺼짐) · 결과 없음을 모두 따로 보여 줍니다.
import dynamic from "next/dynamic";
import { Fragment, useMemo, useState } from "react";
import { useFavorites } from "@/hooks/useFavorites";
import { useRatings } from "@/hooks/useRatings";
import { useSools } from "@/hooks/useSools";
import { useLang, useText } from "@/hooks/useLang";
import { filterByIds } from "@/lib/favorites";
import { groupLabel } from "@/lib/lang";
import { sortByMyRating } from "@/lib/ratings";
import {
  SOOL_GROUPS,
  breweriesOf,
  filterByBrewery,
  filterByGroup,
  numberParts,
  searchSools,
  wrapAfterUnderscore,
  type BreweryPin,
  type SoolGroup,
  type SoolList,
} from "@/lib/sool";
import { CallButton } from "./CallButton";
import { CopyAddressButton } from "./CopyAddressButton";
import { DirectionsButtons } from "./DirectionsButtons";
import { SoolGrid } from "./SoolGrid";
import { SoolShelf } from "./SoolShelf";
import { nightChip } from "./ui";

// Leaflet 은 window 가 있어야 동작해서, 브라우저에서만 불러옵니다.
const BreweryMap = dynamic(() => import("./BreweryMap"), {
  ssr: false,
  loading: () => <div className="h-full w-full bg-night-raised" />,
});

const notice = "rounded-soft border border-night-line px-6 py-12 text-center text-ash";

export function SoolExplorer() {
  const { state, reload } = useSools();
  const t = useText();

  return (
    <section id="map" aria-labelledby="hero-title" className="scroll-mt-6 space-y-6">
      {/* 지도가 첫 화면에 보이도록 머리말은 짧게 둡니다. */}
      {/* 한글은 글자 사이를 벌리면(자간) 낱자로 흩어져 읽기 어려워서, 작은 머리글도 자간 없이 굵게 씁니다. */}
      {/* 작은 머리글(감귤색 짧은 줄 + 글) → 큰 제목 → 설명. 설명은 한 단계 크게, 줄 간격을 넉넉히 해 두 줄이어도 읽기 쉽게. */}
      <div className="pt-2 sm:pt-0">
        <p className="flex items-center gap-2 text-sm font-semibold text-amber">
          <span aria-hidden="true" className="h-0.5 w-5 shrink-0 bg-amber" />
          {t.eyebrow}
        </p>
        <h1 id="hero-title" className="mt-3 font-title text-[1.75rem] font-bold leading-tight md:text-5xl">
          {t.title}
        </h1>
        <p className="mt-3 max-w-2xl text-base leading-[1.6] text-ivory-muted md:text-lg">{t.lead}</p>
      </div>

      {state.status === "loading" && (
        <p className={notice} role="status">
          {t.soolLoading}
        </p>
      )}

      {state.status === "error" && (
        <div className={`${notice} space-y-4`} role="alert">
          <p>{state.message}</p>
          <button type="button" className={nightChip(false)} onClick={reload}>
            {t.soolRetry}
          </button>
        </div>
      )}

      {state.status === "ready" && <Explorer data={state.data} />}
    </section>
  );
}

function Explorer({ data }: { data: SoolList }) {
  const [group, setGroup] = useState<SoolGroup | null>(null);
  const [onlyFavorites, setOnlyFavorites] = useState(false); // true = 즐겨찾기한 술만(이때 group 은 null)
  const [onlyRated, setOnlyRated] = useState(false); // true = 내 별점을 매긴 술만, 높은 순(이때 group 은 null)
  // 고른 양조장은 열쇠만 기억합니다. 언어를 바꿔 목록을 새로 받으면 핀도 새로 만들어지는데, 그때 새 이름을 따라가게 하려고요.
  const [selectedKey, setSelectedKey] = useState<string | null>(null);
  const [query, setQuery] = useState(""); // 술 이름 · 양조장 검색어(갈래와 함께 걸러짐)
  const favorites = useFavorites();
  const { ratings } = useRatings();
  const lang = useLang();
  const t = useText();

  const sools = data.items;
  const favoriteSools = useMemo(() => filterByIds(sools, favorites.ids), [sools, favorites.ids]);
  const ratedSools = useMemo(() => sortByMyRating(sools, ratings), [sools, ratings]);
  const allPins = useMemo(() => breweriesOf(sools), [sools]);
  const byGroup = useMemo(
    () => (onlyRated ? ratedSools : onlyFavorites ? favoriteSools : filterByGroup(sools, group)),
    [sools, group, onlyFavorites, favoriteSools, onlyRated, ratedSools],
  );
  // 검색어도 지도 핀에 반영해, 찾은 술이 어느 양조장에 있는지 지도에서 바로 보이게 합니다.
  const searched = useMemo(() => searchSools(byGroup, query), [byGroup, query]);
  const pins = useMemo(() => breweriesOf(searched), [searched]);
  const selected: BreweryPin | null = allPins.find((p) => p.key === selectedKey) ?? null;
  const shown = filterByBrewery(searched, selected);
  // 갈래 · 양조장 · 검색어가 바뀌면 목록을 처음 개수부터 다시 보여 주는 열쇠
  const viewKey = `${onlyRated ? "rated" : onlyFavorites ? "favorites" : (group ?? "all")}-${selected?.key ?? "all"}-${query}`;

  function search(text: string) {
    setQuery(text);
    setSelectedKey(null); // 고른 양조장에 찾는 술이 없을 수 있어서 풉니다
  }

  function chooseGroup(g: SoolGroup | null) {
    setGroup(g);
    setOnlyFavorites(false);
    setOnlyRated(false);
    setSelectedKey(null); // 갈래를 바꾸면 고른 양조장은 풉니다(그 갈래에 없을 수 있어서)
  }

  function chooseFavorites() {
    setGroup(null);
    setOnlyFavorites(true);
    setOnlyRated(false);
    setSelectedKey(null);
  }

  function chooseRated() {
    setGroup(null);
    setOnlyFavorites(false);
    setOnlyRated(true);
    setSelectedKey(null);
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center gap-x-6 gap-y-3">
        {/* 숫자 요약 칸: 숫자만 크게 감귤색으로. 옆 갈래 칩(누르는 알약)과 헷갈리지 않게 모서리 덜 둥근 칸, 테두리 없이 바탕색만. */}
        <ul className="flex gap-2">
          {[t.heroBreweries(allPins.length), t.heroSools(sools.length)].map((text) => (
            <li key={text} className="rounded-soft bg-night-card px-4 py-2 text-sm text-ivory">
              {numberParts(text).map((part, i) =>
                part.isNumber ? (
                  <strong key={i} className="font-title text-[1.375rem] font-bold text-amber">
                    {part.text}
                  </strong>
                ) : (
                  <span key={i}>{part.text}</span>
                ),
              )}
            </li>
          ))}
        </ul>
        {/* 검색창: 칩보다 먼저 둬서 "이름을 알면 바로 찾기"가 눈에 띄게 합니다. 넓은 화면에서도 한 줄을 다 차지합니다. */}
        <div className="w-full">
          <div className="relative">
            <span aria-hidden="true" className="pointer-events-none absolute top-1/2 left-4 -translate-y-1/2 text-ash">
              ⌕
            </span>
            <input
              type="search"
              value={query}
              onChange={(e) => search(e.target.value)}
              placeholder={t.searchPlaceholder}
              aria-label={t.searchPlaceholder}
              autoComplete="off"
              className="min-h-12 w-full min-w-0 rounded-pill border border-night-line bg-night-card pr-12 pl-10 text-ivory placeholder:text-ash focus:border-amber focus:outline-none [&::-webkit-search-cancel-button]:hidden"
            />
            {query && (
              <button
                type="button"
                onClick={() => search("")}
                aria-label={t.searchClear}
                className="absolute top-1/2 right-2 grid h-9 w-9 -translate-y-1/2 place-items-center rounded-pill text-ash hover:text-amber"
              >
                ✕
              </button>
            )}
          </div>
          {/* 목록은 지도 아래라 바로 안 보여서, 몇 가지를 찾았는지 검색창 바로 아래에 알려 줍니다. */}
          {query.trim() && shown.length > 0 && (
            <p role="status" className="mt-2 px-4 text-sm text-amber">
              {t.searchFound(shown.length)}
            </p>
          )}
        </div>
        {/* 휴대폰: 칩이 세 줄로 쌓여 지도가 밀려나서, 한 줄로 두고 옆으로 밀어 보게 합니다(화면 끝까지 닿게 좌우 여백을 넘김).
            넓은 화면은 그대로 여러 줄. */}
        <div
          className="-mx-4 flex w-[calc(100%+2rem)] gap-2 overflow-x-auto px-4 [scrollbar-width:none] sm:mx-0 sm:w-auto sm:flex-wrap sm:overflow-visible sm:px-0"
          role="group"
          aria-label={t.filterLabel}
        >
          <button
            type="button"
            className={nightChip(group === null && !onlyFavorites && !onlyRated)}
            aria-pressed={group === null && !onlyFavorites && !onlyRated}
            onClick={() => chooseGroup(null)}
          >
            {t.filterAll(sools.length)}
          </button>
          {SOOL_GROUPS.map((g) => (
            <button key={g} type="button" className={nightChip(group === g)} aria-pressed={group === g} onClick={() => chooseGroup(g)}>
              {groupLabel(g, lang)} {filterByGroup(sools, g).length}
            </button>
          ))}
          <button type="button" className={nightChip(onlyFavorites)} aria-pressed={onlyFavorites} onClick={chooseFavorites}>
            {t.favoriteChip(favoriteSools.length)}
          </button>
          <button type="button" className={nightChip(onlyRated)} aria-pressed={onlyRated} onClick={chooseRated}>
            {t.ratingChip(ratedSools.length)}
          </button>
        </div>
      </div>

      <div className="space-y-2">
        <div className="h-[60vh] min-h-[22rem] overflow-hidden rounded-soft border border-night-line">
          <BreweryMap pins={pins} selectedKey={selected?.key ?? null} onSelect={(pin) => setSelectedKey(pin.key)} />
        </div>
        <p className="text-sm text-ash">{t.mapNote}</p>
      </div>

      {selected && (
        <div className="grid gap-4 rounded-soft border border-amber px-5 py-4 md:grid-cols-[1fr_auto] md:items-end">
          <div className="space-y-3">
            <p>
              <span className="font-title text-xl font-bold">{t.mapSelected(selected.name)}</span>
              <span className="block text-sm text-ash">{selected.address}</span>
            </p>
            <div className="flex flex-wrap gap-x-5">
              <CopyAddressButton address={selected.address} />
              {selected.phone && <CallButton phone={selected.phone} />}
            </div>
            <div className="max-w-sm">
              <DirectionsButtons place={selected} />
            </div>
          </div>
          <button type="button" className={nightChip(false)} onClick={() => setSelectedKey(null)}>
            {t.mapAll}
          </button>
        </div>
      )}

      {onlyFavorites && <p className="text-sm text-ash">{t.favoriteNote}</p>}
      {onlyRated && <p className="text-sm text-ash">{t.ratingNote}</p>}

      {shown.length === 0 ? (
        <p className={notice}>{query.trim() ? t.searchEmpty(query.trim()) : onlyRated ? t.ratingEmpty : onlyFavorites ? t.favoriteEmpty : t.soolEmpty}</p>
      ) : (
        <>
          {/* 휴대폰: 3열 작은 카드 진열장(9개씩). 갈래 · 양조장을 바꾸면 key 가 바뀌어 처음 9개부터 다시 보여 줍니다. */}
          <div className="sm:hidden">
            <SoolShelf key={viewKey} sools={shown} all={sools} />
          </div>
          {/* 넓은 화면: 큰 카드 2~4열(12개씩) */}
          <div className="hidden sm:block">
            <SoolGrid key={viewKey} sools={shown} all={sools} />
          </div>
        </>
      )}

      {/* 자료 출처: 이름표(왼쪽) + 내용(오른쪽) 표. 한 문장으로 이어 쓰던 것은 휴대폰에서 어디까지가 무엇인지 알아보기 어려웠습니다. */}
      <section aria-labelledby="source-title" className="space-y-3 border-t border-night-line pt-6 text-sm">
        <h2 id="source-title" className="font-semibold text-ivory-muted">
          {t.sourceTitle}
        </h2>
        <dl className="grid grid-cols-[5.5rem_1fr] gap-x-3 gap-y-2 text-ash">
          <dt>{t.sourceDataLabel}</dt>
          <dd>
            <a href={data.source.url} target="_blank" rel="noopener noreferrer" className="text-amber hover:underline">
              {/* 긴 이름이 "전통주정 / 보"처럼 글자 중간에서 끊기지 않게 "_" 뒤에 줄바꿈 자리를 둡니다. */}
              {wrapAfterUnderscore(t.sourceLink(data.source.name)).map((piece, i) => (
                <Fragment key={i}>
                  {i > 0 && <wbr />}
                  {piece}
                </Fragment>
              ))}
            </a>
          </dd>
          <dt>{t.sourceVersionLabel}</dt>
          <dd>{data.source.version}</dd>
          <dt>{t.sourceLicenseLabel}</dt>
          <dd>{data.source.license}</dd>
          <dt>{t.sourceMapLabel}</dt>
          <dd>{t.sourceMap}</dd>
          <dt>{t.sourcePhotoLabel}</dt>
          <dd>{t.sourcePhoto}</dd>
        </dl>
      </section>
    </div>
  );
}
