"use client";
// 경험하기 화면의 본문. 체험을 운영하는 "곳"마다 카드 하나(같은 곳의 체험은 한데 모음).
// 목록 카드는 간단히: 사진 · 지역 · 이름 · 한 줄 소개 · 무슨 체험을 하는지(꼬리표).
// 카드를 누르면 자세히 보기(/visit/slug, VisitPlaceDetail)에서 프로그램 · 편의 정보 · 홈페이지/인스타그램을 봅니다.
// 고른 언어를 따라야 해서 page(서버, 탭 제목 담당)에서 떼어 냈습니다. 자료는 서버(GET /experiences)에서 useExperiences 로 받습니다.
import { useLang } from "@/hooks/useLang";
import { textFor } from "@/lib/lang";
import { programCount, type ExperienceList, type ExperiencePlace } from "@/lib/experiences";
import { useExperiences } from "@/hooks/useExperiences";
import Link from "next/link";
import { ExperiencePhoto } from "./ExperiencePhoto";
import { nightChip, notice, sectionHead } from "./ui";

export function VisitExperiences() {
  const lang = useLang();
  const t = textFor(lang);
  const { state, reload } = useExperiences();
  return (
    <section aria-labelledby="visit-title" className="space-y-8">
      <div className={sectionHead}>
        <div className="space-y-2">
          <h1 id="visit-title" className="font-title text-[1.75rem] font-bold leading-tight md:text-5xl">
            {t.visitTitle}
          </h1>
          <p className="text-ash">{t.visitLead}</p>
        </div>
        {state.status === "ready" && <Summary data={state.data} />}
      </div>

      {state.status === "loading" && (
        <p className={notice} role="status">
          {t.visitLoading}
        </p>
      )}
      {(state.status === "error" || state.status === "missing") && (
        <div className={`${notice} space-y-4`} role="alert">
          <p>{state.status === "error" ? state.message : t.visitEmpty}</p>
          <button type="button" className={nightChip(false)} onClick={reload}>
            {t.soolRetry}
          </button>
        </div>
      )}
      {state.status === "ready" && state.data.items.length === 0 && <p className={notice}>{t.visitEmpty}</p>}
      {state.status === "ready" && (
        <ul className="grid gap-6 md:grid-cols-2">
          {state.data.items.map((place) => (
            <li key={place.slug}>
              <PlaceCard place={place} />
            </li>
          ))}
        </ul>
      )}

      <p className="text-sm text-ash">{t.visitNotice}</p>
    </section>
  );
}

function Summary({ data }: { data: ExperienceList }) {
  const t = textFor(useLang());
  return (
    <p className="text-sm text-ash">
      {t.visitCount(programCount(data.items), data.items.length)}
      {data.checked && <> · {t.visitChecked(data.checked)}</>}
    </p>
  );
}

function PlaceCard({ place }: { place: ExperiencePlace }) {
  const t = textFor(useLang());
  // 카드 전체가 자세히 보기로 가는 링크입니다. 사진 위 출처 링크와 겹치지 않게 출처는 자세히 보기에서만 누를 수 있게 합니다.
  return (
    <Link
      href={`/visit/${place.slug}`}
      className="group flex h-full flex-col overflow-hidden rounded-soft border border-night-line bg-night-card transition-colors hover:border-amber"
    >
      <ExperiencePhoto photo={place.photo} place={place.name} creditLink={false} />
      <div className="flex flex-1 flex-col gap-3 p-6">
        <div className="space-y-1">
          <p className="text-sm font-semibold text-amber">{place.area}</p>
          <h2 className="font-title text-2xl font-bold group-hover:text-amber">{place.name}</h2>
        </div>
        {place.intro && <p className="line-clamp-2 leading-relaxed text-ivory-muted">{place.intro}</p>}
        <ul className="flex flex-wrap gap-2">
          {place.kinds.map((kind) => (
            <li key={kind} className="rounded-pill border border-night-line px-3 py-1 text-sm text-ivory-muted">
              {kind}
            </li>
          ))}
        </ul>
        <p className="mt-auto pt-2 text-sm font-semibold text-amber">{t.visitPrograms(place.programs.length)} →</p>
      </div>
    </Link>
  );
}
