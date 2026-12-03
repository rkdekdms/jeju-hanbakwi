"use client";
// 공공데이터 술 카드 한 장: 상품 사진 → 주종 · 이름 · 도수 → 양조장 → 소개(세 줄) → 자세히 보기.
// "자세히 보기"는 카드 안에서 펼치지 않고 화면 가운데 창(SoolDetailSheet)으로 띄웁니다(사용자 요청: 새 창 느낌).
// 창 안의 카드는 detailed 모양(소개 · 특징 · 주소 · 수상 · 홈페이지 · 같은 양조장의 다른 술)입니다.
// 상품 사진(더술닷컴)은 배경을 지운 투명 PNG(api/tools/cut_product_backgrounds.py)라 카드 위에 병만 놓입니다.
// 저작권 때문에 git 에 없고 각자 PC 에만 있습니다. 파일이 없어 못 불러오면 갈래 이름(글자 칸)을 보여 줍니다.
// (예전의 갈래 사진(위키미디어)은 출처 표기를 화면에서 빼면서 더 쓰지 않습니다.)
import Image from "next/image";
import { useEffect, useState } from "react";
import { useLang, useText } from "@/hooks/useLang";
import { cityLabel, kindLabel, textFor } from "@/lib/lang";
import { formatSpec, sameBreweryOthers, type Sool } from "@/lib/sool";
import { FavoriteButton } from "./FavoriteButton";
import { MyRating } from "./MyRating";
import { nightChip } from "./ui";

const SIZES = "(min-width: 1024px) 33vw, (min-width: 640px) 50vw, 100vw";

// note: 추천 화면에서 "왜 이 술인지"(서버가 준 이유)를 카드 위쪽에 보여 줄 때 씁니다.
// all: 지도 탭의 술 전부. 창에서 "이 양조장의 다른 술"을 찾는 데 씁니다(추천 화면처럼 없으면 그 칸을 그리지 않음).
// detailed · onOpenOther: 창 안에서 쓰는 모양. 다른 술 이름을 누르면 onOpenOther 로 창 안의 술을 바꿉니다.
type Props = { sool: Sool; note?: string; all?: Sool[]; detailed?: boolean; onOpenOther?: (sool: Sool) => void };

export function SoolCard({ sool, note, all = [], detailed = false, onOpenOther }: Props) {
  const [productFailed, setProductFailed] = useState(false);
  const [sheetOpen, setSheetOpen] = useState(false); // 자세히 보기 창을 띄웠는지
  const others = sameBreweryOthers(all, sool);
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
        <MyRating soolId={sool.id} soolName={sool.name} />
        {/* 창 안에서는 아래 "소개"에 같은 글이 전부 나오므로, 세 줄 요약은 목록 카드에서만 보여 줍니다. */}
        {!detailed && <p className="line-clamp-3 leading-relaxed text-ivory-muted">{sool.intro || sool.feature || t.soolNoIntro}</p>}

        {sool.awards.length > 0 && (
          <p className="text-sm text-amber">
            {t.soolAwardCount(sool.awards.length)}
          </p>
        )}

        {!detailed && (
          <div className="mt-auto border-t border-night-line pt-4 text-sm">
            <button type="button" className="min-h-11 text-ivory hover:text-amber" onClick={() => setSheetOpen(true)}>
              {t.soolMore}
            </button>
          </div>
        )}
        {detailed && (
          <div className="border-t border-night-line pt-4 text-sm text-ivory-muted">
            <dl className="space-y-3">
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
            {/* 같은 양조장의 다른 술은 창 안에서만 보여 줍니다(사용자 요청: 목록 카드는 짧게). */}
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
          </div>
        )}
      </div>
      <FavoriteButton soolId={sool.id} soolName={sool.name} />
      {sheetOpen && <SoolDetailSheet sool={sool} all={all} onClose={() => setSheetOpen(false)} />}
    </article>
  );
}

/** 화면 가운데 창에 자세한 술 카드 한 장. 바깥(어두운 막)을 누르거나 Esc · 닫기로 닫힙니다.
 *  카드의 "이 양조장의 다른 술"을 누르면 창 안의 술을 바꿉니다(휴대폰 진열장 SoolShelf 도 함께 씀). */
export function SoolDetailSheet({ sool, all, onClose }: { sool: Sool; all: Sool[]; onClose: () => void }) {
  const [current, setCurrent] = useState(sool);
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && onClose();
    document.addEventListener("keydown", onKey);
    const before = document.body.style.overflow;
    document.body.style.overflow = "hidden"; // 창이 열린 동안 뒤 화면이 같이 스크롤되지 않게
    return () => {
      document.removeEventListener("keydown", onKey);
      document.body.style.overflow = before;
    };
  }, [onClose]);
  const t = useText();

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-night/80 p-4" onClick={onClose}>
      {/* key: 다른 술로 바꾸면 창을 새로 만들어 맨 위부터 보이게 합니다. */}
      <div
        key={current.id}
        role="dialog"
        aria-modal="true"
        aria-label={current.name}
        className="max-h-[88vh] w-full max-w-xl space-y-3 overflow-y-auto rounded-card bg-night p-4"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex justify-end">
          <button type="button" className={nightChip(false)} onClick={onClose}>
            {t.sheetClose}
          </button>
        </div>
        <SoolCard sool={current} all={all} detailed onOpenOther={setCurrent} />
      </div>
    </div>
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
