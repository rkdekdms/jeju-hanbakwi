// 경험하기 화면(/visit). 위 메뉴에서만 들어옵니다.
// 제주에서 실제로 운영 중인 술 빚기 · 증류 체험을 공식 안내 그대로 보여 줍니다(lib/experiences.ts, 아직 임시 데이터).
// 요금 · 시간은 바뀔 수 있어 카드마다 원문 링크를, 위에는 확인한 날을 둡니다. 사진은 그 양조장이 빚는 술의 누끼 사진입니다.
import type { Metadata } from "next";
import { ExperiencePhoto } from "@/components/tamra/ExperiencePhoto";
import { sectionHead, sectionTitle } from "@/components/tamra/ui";
import { TAMRA } from "@/lib/brand";
import { EXPERIENCES, EXPERIENCES_CHECKED, placesOf } from "@/lib/experiences";

export const metadata: Metadata = { title: TAMRA.visitTitle };

export default function VisitPage() {
  const places = placesOf(EXPERIENCES);
  return (
    <section aria-labelledby="visit-title" className="space-y-8">
      <div className={sectionHead}>
        <div className="space-y-2">
          <h1 id="visit-title" className={sectionTitle}>
            {TAMRA.visitTitle}
          </h1>
          <p className="text-ash">{TAMRA.visitLead}</p>
        </div>
        <p className="text-sm text-ash">
          {TAMRA.visitCount(EXPERIENCES.length, places.length)} · {TAMRA.visitChecked(EXPERIENCES_CHECKED)}
        </p>
      </div>

      <ul className="grid gap-6 md:grid-cols-2">
        {EXPERIENCES.map((exp) => (
          <li key={exp.title} className="flex flex-col overflow-hidden rounded-soft border border-night-line bg-night-card">
            <ExperiencePhoto photo={exp.photo} place={exp.place} />
            <div className="flex flex-1 flex-col gap-4 p-6">
              <div className="space-y-1">
                <p className="text-sm tracking-widest text-amber">
                  {exp.place} · {exp.area}
                </p>
                <h2 className="font-title text-2xl font-bold">{exp.title}</h2>
              </div>
              <p className="leading-relaxed text-ivory-muted">{exp.what}</p>
              <dl className="grid grid-cols-[5rem_1fr] gap-x-3 gap-y-2 text-sm">
                <dt className="text-ash">시간</dt>
                <dd>{exp.duration}</dd>
                <dt className="text-ash">요금</dt>
                <dd>{exp.price}</dd>
                <dt className="text-ash">예약</dt>
                <dd>{exp.booking}</dd>
                <dt className="text-ash">문의</dt>
                <dd>
                  <a href={`tel:${exp.contact.replace(/[^0-9]/g, "")}`} className="text-amber hover:underline">
                    {exp.contact}
                  </a>
                </dd>
                {exp.address && (
                  <>
                    <dt className="text-ash">주소</dt>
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
                {TAMRA.visitSource}
              </a>
            </div>
          </li>
        ))}
      </ul>

      <p className="text-sm text-ash">{TAMRA.visitNotice}</p>
    </section>
  );
}
