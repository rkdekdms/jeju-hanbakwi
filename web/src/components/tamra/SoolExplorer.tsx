"use client";
// 첫 화면: 제목 · 숫자 → 갈래 칩 → 양조장 지도 → (고른 양조장 안내) → 술 카드(휴대폰은 3열 진열장 9개씩, 넓은 화면은 큰 카드 6개씩) → 출처.
// 데이터는 서버(GET /sools)에서 hooks/useSools.ts 로 받고, 거르기 · 양조장 묶기는 lib/sool.ts 의 순수 함수가 합니다.
// 불러오는 중 · 오류(서버 꺼짐) · 결과 없음을 모두 따로 보여 줍니다.
import dynamic from "next/dynamic";
import { useMemo, useState } from "react";
import { useFavorites } from "@/hooks/useFavorites";
import { useSools } from "@/hooks/useSools";
import { TAMRA } from "@/lib/brand";
import { filterByIds } from "@/lib/favorites";
import {
  SOOL_GROUPS,
  breweriesOf,
  filterByBrewery,
  filterByGroup,
  type BreweryPin,
  type SoolGroup,
  type SoolList,
} from "@/lib/sool";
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

  return (
    <section id="map" aria-labelledby="hero-title" className="scroll-mt-6 space-y-6">
      {/* 지도가 첫 화면에 보이도록 머리말은 짧게 둡니다. */}
      <div className="space-y-2">
        <p className="text-sm tracking-[0.2em] text-amber">{TAMRA.eyebrow}</p>
        <h1 id="hero-title" className="font-serif text-3xl font-normal leading-tight md:text-5xl">
          {TAMRA.title}
        </h1>
        <p className="text-ivory-muted">{TAMRA.lead}</p>
      </div>

      {state.status === "loading" && (
        <p className={notice} role="status">
          {TAMRA.soolLoading}
        </p>
      )}

      {state.status === "error" && (
        <div className={`${notice} space-y-4`} role="alert">
          <p>{state.message}</p>
          <button type="button" className={nightChip(false)} onClick={reload}>
            {TAMRA.soolRetry}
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
  const [selected, setSelected] = useState<BreweryPin | null>(null);
  const favorites = useFavorites();

  const sools = data.items;
  const favoriteSools = useMemo(() => filterByIds(sools, favorites.ids), [sools, favorites.ids]);
  const allPins = useMemo(() => breweriesOf(sools), [sools]);
  const byGroup = useMemo(
    () => (onlyFavorites ? favoriteSools : filterByGroup(sools, group)),
    [sools, group, onlyFavorites, favoriteSools],
  );
  const pins = useMemo(() => breweriesOf(byGroup), [byGroup]);
  const shown = filterByBrewery(byGroup, selected);
  // 갈래 · 양조장이 바뀌면 목록을 처음 개수부터 다시 보여 주는 열쇠
  const viewKey = `${onlyFavorites ? "favorites" : (group ?? "all")}-${selected?.key ?? "all"}`;

  function chooseGroup(g: SoolGroup | null) {
    setGroup(g);
    setOnlyFavorites(false);
    setSelected(null); // 갈래를 바꾸면 고른 양조장은 풉니다(그 갈래에 없을 수 있어서)
  }

  function chooseFavorites() {
    setGroup(null);
    setOnlyFavorites(true);
    setSelected(null);
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center gap-x-6 gap-y-3">
        <p className="font-serif text-xl text-amber">{TAMRA.heroCount(allPins.length, sools.length)}</p>
        <div className="flex flex-wrap gap-2" role="group" aria-label="주종으로 거르기">
          <button
            type="button"
            className={nightChip(group === null && !onlyFavorites)}
            aria-pressed={group === null && !onlyFavorites}
            onClick={() => chooseGroup(null)}
          >
            전체 {sools.length}
          </button>
          {SOOL_GROUPS.map((g) => (
            <button key={g} type="button" className={nightChip(group === g)} aria-pressed={group === g} onClick={() => chooseGroup(g)}>
              {g} {filterByGroup(sools, g).length}
            </button>
          ))}
          <button type="button" className={nightChip(onlyFavorites)} aria-pressed={onlyFavorites} onClick={chooseFavorites}>
            {TAMRA.favoriteChip(favoriteSools.length)}
          </button>
        </div>
      </div>

      <div className="space-y-2">
        <div className="h-[60vh] min-h-[22rem] overflow-hidden rounded-soft border border-night-line">
          <BreweryMap pins={pins} selectedKey={selected?.key ?? null} onSelect={setSelected} />
        </div>
        <p className="text-sm text-ash">{TAMRA.mapNote}</p>
      </div>

      {selected && (
        <div className="flex flex-wrap items-center justify-between gap-3 rounded-soft border border-amber px-5 py-4">
          <p>
            <span className="font-serif text-xl">{TAMRA.mapSelected(selected.name)}</span>
            <span className="block text-sm text-ash">{selected.address}</span>
          </p>
          <button type="button" className={nightChip(false)} onClick={() => setSelected(null)}>
            {TAMRA.mapAll}
          </button>
        </div>
      )}

      {onlyFavorites && <p className="text-sm text-ash">{TAMRA.favoriteNote}</p>}

      {shown.length === 0 ? (
        <p className={notice}>{onlyFavorites ? TAMRA.favoriteEmpty : TAMRA.soolEmpty}</p>
      ) : (
        <>
          {/* 휴대폰: 3열 작은 카드 진열장(9개씩). 갈래 · 양조장을 바꾸면 key 가 바뀌어 처음 9개부터 다시 보여 줍니다. */}
          <div className="sm:hidden">
            <SoolShelf key={viewKey} sools={shown} />
          </div>
          {/* 넓은 화면: 큰 카드 2~3열(6개씩) */}
          <div className="hidden sm:block">
            <SoolGrid key={viewKey} sools={shown} />
          </div>
        </>
      )}

      <div className="space-y-2 border-t border-night-line pt-6 text-sm text-ash">
        <p>
          데이터 출처 ·{" "}
          <a href={data.source.url} target="_blank" rel="noopener noreferrer" className="text-amber hover:underline">
            공공데이터포털 「{data.source.name}」
          </a>{" "}
          ({data.source.version}) · {data.source.license}
        </p>
        <p>지도 · © OpenStreetMap 기여자. 상품 사진 · 더술닷컴(각 카드의 출처 링크), 학습용으로만 씀.</p>
      </div>
    </div>
  );
}
