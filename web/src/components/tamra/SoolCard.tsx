"use client";
// 공공데이터 술 카드 한 장: 상품 사진 → 주종 · 이름 · 도수 → 양조장 → 소개(세 줄) → 자세히(펼치기).
// 상품 사진(더술닷컴)은 배경을 지운 투명 PNG(api/tools/cut_product_backgrounds.py)라 카드 위에 병만 놓입니다.
// 저작권 때문에 git 에 없고 각자 PC 에만 있습니다. 파일이 없어 못 불러오면 갈래 이름(글자 칸)을 보여 줍니다.
// (예전의 갈래 사진(위키미디어)은 출처 표기를 화면에서 빼면서 더 쓰지 않습니다.)
import Image from "next/image";
import { useState } from "react";
import { useLang } from "@/hooks/useLang";
import { cityLabel, kindLabel, textFor } from "@/lib/lang";
import { formatSpec, type Sool } from "@/lib/sool";
import { FavoriteButton } from "./FavoriteButton";
import { nightChip } from "./ui";

const SIZES = "(min-width: 1024px) 33vw, (min-width: 640px) 50vw, 100vw";

// note: 추천 화면에서 "왜 이 술인지"(서버가 준 이유)를 카드 위쪽에 보여 줄 때 씁니다.
// others · onOpenOther: 같은 양조장의 다른 술(지도 탭). 이름을 누르면 그 술 카드를 엽니다. 없으면 그 칸을 그리지 않습니다.
type Props = { sool: Sool; note?: string; others?: Sool[]; onOpenOther?: (sool: Sool) => void };

export function SoolCard({ sool, note, others = [], onOpenOther }: Props) {
  const [productFailed, setProductFailed] = useState(false);
  const [open, setOpen] = useState(false); // 자세히 보기를 펼쳤는지
  const showProduct = sool.image_url !== null && !productFailed;
  const lang = useLang();
  const t = textFor(lang);
  const spec = formatSpec(sool.abv, sool.volume_ml, t.abv);

  return (
    <article className="relative flex flex-col overflow-hidden rounded-soft border border-night-line bg-night-card">
      {showProduct ? (
        <div className="tamra-bottle-stage relative h-64">
          <Image
            src={sool.image_url!}
            alt={t.productAlt(sool.name)}
            fill
            sizes={SIZES}
            className="object-contain px-4 pt-5 pb-10"
            onError={() => setProductFailed(true)}
          />
          {sool.image_source_url && (
            <a
              href={sool.image_source_url}
              target="_blank"
              rel="noopener noreferrer"
              className="absolute bottom-3 left-3 rounded-pill bg-night/80 px-3 py-1 text-xs text-ivory-muted hover:text-amber"
            >
              {t.productPhotoCredit}
            </a>
          )}
        </div>
      ) : (
        <div className="grid h-64 place-items-center bg-night-raised font-title text-2xl text-ash">{kindLabel(sool.kind, lang)}</div>
      )}

      <div className="flex flex-1 flex-col gap-3 p-6">
        {note && <p className="self-start rounded-soft border border-amber px-3 py-1.5 text-xs leading-relaxed text-amber">{note}</p>}
        <p className="text-sm font-semibold text-amber">
          {kindLabel(sool.kind, lang)}
          {spec && <span className="text-ash"> · {spec}</span>}
        </p>
        <h3 className="font-title text-2xl font-semibold">{sool.name}</h3>
        <p className="text-sm text-ivory-muted">
          {sool.brewery} · {cityLabel(sool.address, lang)}
        </p>
        {/* 펼치면 아래 "소개"에 같은 글이 전부 나오므로, 세 줄 요약은 접혀 있을 때만 보여 줍니다. */}
        {!open && <p className="line-clamp-3 leading-relaxed text-ivory-muted">{sool.intro || sool.feature || t.soolNoIntro}</p>}

        {sool.awards.length > 0 && (
          <p className="text-sm text-amber">
            {t.soolAwardCount(sool.awards.length)}
          </p>
        )}

        <details
          className="mt-auto border-t border-night-line pt-4 text-sm text-ivory-muted"
          onToggle={(e) => setOpen(e.currentTarget.open)}
        >
          <summary className="min-h-11 cursor-pointer content-center text-ivory hover:text-amber">{t.soolMore}</summary>
          <dl className="mt-3 space-y-3">
            {sool.intro && <Row label={t.soolIntro} value={sool.intro} />}
            {sool.feature && <Row label={t.soolFeature} value={sool.feature} />}
            <Row label={t.soolAddress} value={sool.address} />
            {sool.awards.length > 0 && <Row label={t.soolAwards} value={sool.awards.join(" / ")} />}
            {sool.homepage && (
              <div>
                <dt className="text-ash">{t.soolHomepage}</dt>
                <dd>
                  <a href={sool.homepage} target="_blank" rel="noopener noreferrer" className="break-all text-amber hover:underline">
                    {sool.homepage}
                  </a>
                </dd>
              </div>
            )}
          </dl>
          {/* 같은 양조장의 다른 술은 "자세히 보기"를 펼쳤을 때만 보여 줍니다(사용자 요청: 접힌 카드는 짧게). */}
          {others.length > 0 && onOpenOther && (
            <div className="mt-4 space-y-2">
              <p className="text-xs text-ash">{t.soolSameBrewery}</p>
              <div className="flex flex-wrap gap-2">
                {others.map((other) => (
                  <button key={other.id} type="button" className={`${nightChip(false)} !min-h-9 !px-3 !text-xs`} onClick={() => onOpenOther(other)}>
                    {other.name}
                  </button>
                ))}
              </div>
            </div>
          )}
        </details>
      </div>
      <FavoriteButton soolId={sool.id} soolName={sool.name} />
    </article>
  );
}

function Row({ label, value }: { label: string; value: string }) {
  return (
    <div>
      <dt className="text-ash">{label}</dt>
      <dd className="leading-relaxed">{value}</dd>
    </div>
  );
}
