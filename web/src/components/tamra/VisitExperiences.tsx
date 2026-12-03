"use client";
// 경험하기 화면의 본문(체험 카드 목록). 고른 언어를 따라야 해서 page(서버, 탭 제목 담당)에서 떼어 냈습니다.
// 영어 화면은 lib/experiences.ts 의 영어판을 씁니다(요금 · 전화 · 주소 · 링크 같은 사실은 한국어판과 같음).
import { useLang } from "@/hooks/useLang";
import { textFor } from "@/lib/lang";
import { EXPERIENCES_CHECKED, experiencesFor, placesOf } from "@/lib/experiences";
import { CocktailRecipes } from "./CocktailRecipes";
import { ExperiencePhoto } from "./ExperiencePhoto";
import { sectionHead, sectionTitle } from "./ui";

export function VisitExperiences() {
  const lang = useLang();
  const t = textFor(lang);
  const experiences = experiencesFor(lang);
  const places = placesOf(experiences);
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
          {t.visitCount(experiences.length, places.length)} · {t.visitChecked(EXPERIENCES_CHECKED)}
        </p>
      </div>

      <ul className="grid gap-6 md:grid-cols-2">
        {experiences.map((exp) => (
          <li key={exp.source + exp.photo.src} className="flex flex-col overflow-hidden rounded-soft border border-night-line bg-night-card">
            <ExperiencePhoto photo={exp.photo} place={exp.place} />
            <div className="flex flex-1 flex-col gap-4 p-6">
              <div className="space-y-1">
                <p className="text-sm font-semibold text-amber">
                  {exp.place} · {exp.area}
                </p>
                <h2 className="font-title text-2xl font-bold">{exp.title}</h2>
              </div>
              <p className="leading-relaxed text-ivory-muted">{exp.what}</p>
              <dl className="grid grid-cols-[5rem_1fr] gap-x-3 gap-y-2 text-sm">
                <dt className="text-ash">{t.visitDuration}</dt>
                <dd>{exp.duration}</dd>
                <dt className="text-ash">{t.visitPrice}</dt>
                <dd>{exp.price}</dd>
                <dt className="text-ash">{t.visitBooking}</dt>
                <dd>{exp.booking}</dd>
                <dt className="text-ash">{t.visitContact}</dt>
                <dd>
                  <a href={`tel:${exp.contact.replace(/[^0-9]/g, "")}`} className="text-amber hover:underline">
                    {exp.contact}
                  </a>
                </dd>
                {exp.address && (
                  <>
                    <dt className="text-ash">{t.visitAddress}</dt>
                    <dd>{exp.address}</dd>
                  </>
                )}
              </dl>
              <a
                href={exp.source}
                target="_blank"
                rel="noopener noreferrer"
                className="mt-auto border-t border-night-line pt-4 text-sm text-amber hover:underline"
              >
                {t.visitSource}
              </a>
            </div>
          </li>
        ))}
      </ul>

      <p className="text-sm text-ash">{t.visitNotice}</p>

      <CocktailRecipes />
    </section>
  );
}
