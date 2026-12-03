"use client";
// 경험하기 화면의 본문. 체험을 운영하는 "곳"마다 카드 하나(같은 곳의 체험은 한데 모음).
// 카드 앞면: 사진 · 지역 · 이름 · 무슨 체험을 하는지(꼬리표) · 문의 · 예약 · 홈페이지/인스타그램 링크.
// "체험 프로그램 N가지 보기"를 펼치면 프로그램마다 시간 · 요금 · 조건과, 원문에 있으면 편의 정보를 보여 줍니다.
// 고른 언어를 따라야 해서 page(서버, 탭 제목 담당)에서 떼어 냈습니다. 데이터는 lib/experiences.ts.
import { useLang } from "@/hooks/useLang";
import { textFor } from "@/lib/lang";
import { EXPERIENCES_CHECKED, experiencesFor, programCount, type ExperiencePlace } from "@/lib/experiences";
import { telHref } from "@/lib/sool";
import { ExperiencePhoto } from "./ExperiencePhoto";
import { sectionHead, sectionTitle } from "./ui";

export function VisitExperiences() {
  const lang = useLang();
  const t = textFor(lang);
  const places = experiencesFor(lang);
  return (
    <section aria-labelledby="visit-title" className="space-y-8">
      <div className={sectionHead}>
        <div className="space-y-2">
          <h1 id="visit-title" className={sectionTitle}>
            {t.visitTitle}
          </h1>
          <p className="text-ash">{t.visitLead}</p>
        </div>
        <p className="text-sm text-ash">
          {t.visitCount(programCount(places), places.length)} · {t.visitChecked(EXPERIENCES_CHECKED)}
        </p>
      </div>

      <ul className="grid gap-6 md:grid-cols-2">
        {places.map((place) => (
          <li key={place.source + place.name} className="flex flex-col overflow-hidden rounded-soft border border-night-line bg-night-card">
            <PlaceCard place={place} />
          </li>
        ))}
      </ul>

      <p className="text-sm text-ash">{t.visitNotice}</p>
    </section>
  );
}

const link = "text-amber hover:underline";

function PlaceCard({ place }: { place: ExperiencePlace }) {
  const lang = useLang();
  const t = textFor(lang);
  return (
    <>
      <ExperiencePhoto photo={place.photo} place={place.name} />
      <div className="flex flex-1 flex-col gap-4 p-6">
        <div className="space-y-1">
          <p className="text-sm font-semibold text-amber">{place.area}</p>
          <h2 className="font-title text-2xl font-bold">{place.name}</h2>
        </div>
        {place.intro && <p className="leading-relaxed text-ivory-muted">{place.intro}</p>}
        {/* 무슨 체험을 하는지 한눈에 */}
        <ul className="flex flex-wrap gap-2" aria-label={t.visitPrograms(place.programs.length)}>
          {place.kinds.map((kind) => (
            <li key={kind} className="rounded-pill border border-night-line px-3 py-1 text-sm text-ivory-muted">
              {kind}
            </li>
          ))}
        </ul>
        <dl className="grid grid-cols-[5rem_1fr] gap-x-3 gap-y-2 text-sm">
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
          <dt className="text-ash">{t.visitBooking}</dt>
          <dd>{place.booking}</dd>
          {place.address && (
            <>
              <dt className="text-ash">{t.visitAddress}</dt>
              <dd>{place.address}</dd>
            </>
          )}
        </dl>

        <details className="group border-t border-night-line pt-4">
          <summary className="flex cursor-pointer list-none items-center justify-between font-semibold hover:text-amber [&::-webkit-details-marker]:hidden">
            {t.visitPrograms(place.programs.length)}
            <span aria-hidden="true" className="text-ash transition-transform group-open:rotate-180">
              ⌄
            </span>
          </summary>
          <ol className="mt-4 space-y-4">
            {place.programs.map((p) => (
              <li key={p.title} className="space-y-2 rounded-soft bg-night-raised px-4 py-3">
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
          {place.amenities && (
            <div className="mt-4 space-y-2">
              <h3 className="text-sm font-semibold text-ash">{t.visitAmenities}</h3>
              <dl className="grid grid-cols-[7rem_1fr] gap-x-3 gap-y-1 text-sm">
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
            </div>
          )}
        </details>

        <div className="mt-auto flex flex-wrap gap-x-5 gap-y-2 border-t border-night-line pt-4 text-sm">
          {place.homepage && (
            <a href={place.homepage} target="_blank" rel="noopener noreferrer" className={link}>
              {t.visitHomepage}
            </a>
          )}
          {place.instagram && (
            <a href={place.instagram} target="_blank" rel="noopener noreferrer" className={link}>
              {t.visitInstagram}
            </a>
          )}
          <a href={place.source} target="_blank" rel="noopener noreferrer" className={link}>
            {t.visitSource}
          </a>
        </div>
      </div>
    </>
  );
}
