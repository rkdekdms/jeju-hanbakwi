"use client";
// 경험하기 > 곳 하나의 자세히 보기 본문.
// 위: 큰 사진 · 지역 · 이름 · 소개 · 체험 꼬리표 · 문의 · 예약 · 주소 · 홈페이지/인스타그램 로고.
// 아래: 체험 프로그램마다 시간 · 요금 · 조건, 원문에 있으면 편의 정보. 고른 언어를 따라야 해서 브라우저에서 그립니다.
// 자료는 서버(GET /experiences/{slug})에서 받습니다. 없거나 숨긴 곳(404)은 안내와 목록으로 가는 링크를 보여 줍니다.
import Link from "next/link";
import { useLang } from "@/hooks/useLang";
import { textFor } from "@/lib/lang";
import type { ExperiencePlace } from "@/lib/experiences";
import { useExperience } from "@/hooks/useExperiences";
import { telHref } from "@/lib/sool";
import { ExperiencePhoto } from "./ExperiencePhoto";
import { PlaceLinks } from "./PlaceLinks";
import { nightChip, notice } from "./ui";

const link = "text-amber hover:underline";

export function VisitPlaceDetail({ slug }: { slug: string }) {
  const t = textFor(useLang());
  const { state, reload } = useExperience(slug);
  if (state.status === "ready") return <Detail place={state.data} />;
  return (
    <div className="mx-auto max-w-3xl space-y-6">
      <Link href="/visit" className="text-sm text-ash hover:text-amber">
        {t.visitBack}
      </Link>
      {state.status === "loading" && (
        <p className={notice} role="status">
          {t.visitLoading}
        </p>
      )}
      {state.status === "missing" && (
        <p className={notice} role="alert">
          {t.visitMissing}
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
    </div>
  );
}

function Detail({ place }: { place: ExperiencePlace }) {
  const t = textFor(useLang());
  return (
    <article className="mx-auto max-w-3xl space-y-8">
      <Link href="/visit" className="text-sm text-ash hover:text-amber">
        {t.visitBack}
      </Link>

      <div className="overflow-hidden rounded-soft border border-night-line">
        <ExperiencePhoto photo={place.photo} place={place.name} tall />
      </div>

      <header className="space-y-3">
        <p className="text-sm font-semibold text-amber">{place.area}</p>
        <h1 className="font-title text-4xl font-bold">{place.name}</h1>
        {place.intro && <p className="leading-relaxed text-ivory-muted">{place.intro}</p>}
        <ul className="flex flex-wrap gap-2 pt-1">
          {place.kinds.map((kind) => (
            <li key={kind} className="rounded-pill border border-night-line px-3 py-1 text-sm text-ivory-muted">
              {kind}
            </li>
          ))}
        </ul>
      </header>

      {/* 좁은 화면에서는 로고를 정보 아래로 내려 예약 글이 눌리지 않게 합니다 */}
      <div className="flex flex-col gap-5 border-y border-night-line py-6 sm:flex-row sm:items-start sm:justify-between">
        <dl className="grid flex-1 grid-cols-[5rem_1fr] gap-x-3 gap-y-2 text-sm">
          {place.contact && (
            <>
              <dt className="text-ash">{t.visitContact}</dt>
              <dd>
                <a href={telHref(place.contact)} className={link}>
                  {place.contact}
                </a>
              </dd>
            </>
          )}
          {place.booking && (
            <>
              <dt className="text-ash">{t.visitBooking}</dt>
              <dd>{place.booking}</dd>
            </>
          )}
          {place.address && (
            <>
              <dt className="text-ash">{t.visitAddress}</dt>
              <dd>{place.address}</dd>
            </>
          )}
        </dl>
        <PlaceLinks homepage={place.homepage} instagram={place.instagram} />
      </div>

      <section aria-labelledby="programs-title" className="space-y-4">
        <h2 id="programs-title" className="font-title text-2xl font-bold">
          {t.visitProgramsTitle} <span className="text-base font-normal text-ash">{place.programs.length}</span>
        </h2>
        <ol className="space-y-4">
          {place.programs.map((p) => (
            <li key={p.title} className="space-y-2 rounded-soft bg-night-raised px-5 py-4">
              <h3 className="font-semibold">{p.title}</h3>
              <p className="text-sm leading-relaxed text-ivory-muted">{p.what}</p>
              <dl className="grid grid-cols-[5rem_1fr] gap-x-3 gap-y-1 text-sm">
                <dt className="text-ash">{t.visitDuration}</dt>
                <dd>{p.duration}</dd>
                <dt className="text-ash">{t.visitPrice}</dt>
                <dd>{p.price}</dd>
                {p.booking && (
                  <>
                    <dt className="text-ash">{t.visitBooking}</dt>
                    <dd>{p.booking}</dd>
                  </>
                )}
                {p.contact && (
                  <>
                    <dt className="text-ash">{t.visitContact}</dt>
                    <dd>
                      <a href={telHref(p.contact)} className={link}>
                        {p.contact}
                      </a>
                    </dd>
                  </>
                )}
              </dl>
            </li>
          ))}
        </ol>
      </section>

      {place.amenities && (
        <section aria-labelledby="amenities-title" className="space-y-3">
          <h2 id="amenities-title" className="font-title text-2xl font-bold">
            {t.visitAmenities}
          </h2>
          <dl className="grid grid-cols-[7rem_1fr] gap-x-3 gap-y-2 text-sm">
            <dt className="text-ash">{t.visitFacilities}</dt>
            <dd>{place.amenities.facilities.join(" · ")}</dd>
            <dt className="text-ash">{t.visitKids}</dt>
            <dd>{place.amenities.kids}</dd>
            <dt className="text-ash">{t.visitSameDay}</dt>
            <dd>{place.amenities.sameDay}</dd>
            <dt className="text-ash">{t.visitAccessible}</dt>
            <dd>{place.amenities.accessible}</dd>
            <dt className="text-ash">{t.visitLanguage}</dt>
            <dd>{place.amenities.language}</dd>
          </dl>
        </section>
      )}

      <p className="space-x-2 border-t border-night-line pt-4 text-sm text-ash">
        {place.source && (
          <a href={place.source} target="_blank" rel="noopener noreferrer" className={link}>
            {t.visitSource}
          </a>
        )}
        {place.checked && <span>· {t.visitChecked(place.checked)}</span>}
      </p>
      <p className="text-sm text-ash">{t.visitNotice}</p>
    </article>
  );
}
