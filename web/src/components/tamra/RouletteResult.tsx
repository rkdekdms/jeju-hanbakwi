"use client";
// 룰렛이 뽑은 술을 보여 주는 "오늘의 한 병" 카드. 목록용 SoolCard 와 달리 한 병만 크게 돋보이게 합니다:
// 왼쪽에 병 사진(빛이 비치는 무대), 오른쪽에 이름 · 갈래/도수 · 양조장 · 소개 세 줄 · 자세히 보기.
// 자세히 보기와 하트는 목록 카드와 같은 것(SoolDetailSheet · FavoriteButton)을 씁니다.
import Image from "next/image";
import { useState } from "react";
import { useLang, useText } from "@/hooks/useLang";
import { cityLabel, kindLabel, textFor } from "@/lib/lang";
import { formatSpec, type Sool } from "@/lib/sool";
import { FavoriteButton } from "./FavoriteButton";
import { SoolDetailSheet } from "./SoolCard";

export function RouletteResult({ sool, all }: { sool: Sool; all: Sool[] }) {
  const t = useText();
  const lang = useLang();
  const tt = textFor(lang);
  const [photoFailed, setPhotoFailed] = useState(false);
  const [open, setOpen] = useState(false);
  const spec = formatSpec(sool.abv, sool.volume_ml, tt.abv);
  const chips = [kindLabel(sool.kind, lang), spec, sool.awards.length > 0 ? tt.soolAwardCount(sool.awards.length) : ""].filter(Boolean);

  return (
    <article className="relative overflow-hidden rounded-soft border border-amber bg-night-card shadow-[0_0_40px_rgba(217,138,78,0.25)]">
      <p className="absolute left-0 top-0 z-10 rounded-br-soft bg-amber px-3 py-1 text-xs font-bold text-night">{t.rouletteBadge}</p>
      <div className="grid md:grid-cols-[15rem_1fr]">
        {sool.image_url && !photoFailed ? (
          <div className="tamra-bottle-stage relative h-56 md:h-full md:min-h-64">
            <Image
              src={sool.image_url}
              alt={tt.productAlt(sool.name)}
              fill
              sizes="(min-width: 768px) 240px, 100vw"
              className="object-contain px-4 pb-4 pt-9"
              onError={() => setPhotoFailed(true)}
            />
          </div>
        ) : (
          <div className="grid h-40 place-items-center bg-night-raised font-title text-2xl text-ash md:h-full">{kindLabel(sool.kind, lang)}</div>
        )}
        <div className="flex flex-col gap-3 p-6">
          <ul className="flex flex-wrap gap-2 pr-12">
            {chips.map((c) => (
              <li key={c} className="rounded-pill border border-night-line px-3 py-1 text-xs text-ivory-muted">
                {c}
              </li>
            ))}
          </ul>
          <h3 className="font-title text-3xl font-bold text-amber">{sool.name}</h3>
          <p className="text-sm text-ivory-muted">
            {sool.brewery} · {cityLabel(sool.address, lang)}
          </p>
          <p className="line-clamp-3 leading-relaxed text-ivory-muted">{sool.intro || sool.feature || tt.soolNoIntro}</p>
          <div className="mt-auto pt-2">
            <button type="button" onClick={() => setOpen(true)} className="min-h-11 rounded-pill border border-amber px-5 text-sm font-semibold text-amber hover:bg-amber/15">
              {tt.soolMore}
            </button>
          </div>
        </div>
      </div>
      <FavoriteButton soolId={sool.id} soolName={sool.name} />
      {open && <SoolDetailSheet sool={sool} all={all} onClose={() => setOpen(false)} />}
    </article>
  );
}
