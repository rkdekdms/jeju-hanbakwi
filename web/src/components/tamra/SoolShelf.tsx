"use client";
// 휴대폰용 술 진열장: 3열 작은 카드(누끼 사진 + 이름)를 9개씩 보여 주고, "더 보기"로 늘립니다.
// 카드를 누르면 화면 가운데 창(SoolDetailSheet)에 자세한 카드를 띄웁니다.
// 넓은 화면(sm 이상)에서는 쓰지 않습니다 — SoolExplorer 가 큰 카드 3열을 그대로 보여 줍니다.
import Image from "next/image";
import { useState } from "react";
import { useLang, useText } from "@/hooks/useLang";
import { kindLabel, textFor } from "@/lib/lang";
import { SHELF_STEP, nextShelfCount, type Sool } from "@/lib/sool";
import { FavoriteMark } from "./FavoriteButton";
import { RatingMark } from "./MyRating";
import { SoolDetailSheet } from "./SoolCard";
import { nightChip } from "./ui";

// all: 지도 탭의 술 전부. 카드의 "이 양조장의 다른 술"을 찾는 데 씁니다.
export function SoolShelf({ sools, all }: { sools: Sool[]; all: Sool[] }) {
  const [count, setCount] = useState(SHELF_STEP);
  const [opened, setOpened] = useState<Sool | null>(null);
  const t = useText();
  const visible = sools.slice(0, count);

  return (
    <div className="space-y-6">
      <ul className="grid grid-cols-3 gap-x-2 gap-y-5">
        {visible.map((sool) => (
          <li key={sool.id}>
            <MiniCard sool={sool} onOpen={() => setOpened(sool)} />
          </li>
        ))}
      </ul>
      {count < sools.length && (
        <div className="text-center">
          <button type="button" className={nightChip(false)} onClick={() => setCount((c) => nextShelfCount(c, sools.length))}>
            {t.shelfMore(visible.length, sools.length)}
          </button>
        </div>
      )}
      {opened && <SoolDetailSheet key={opened.id} sool={opened} all={all} onClose={() => setOpened(null)} />}
    </div>
  );
}

function MiniCard({ sool, onOpen }: { sool: Sool; onOpen: () => void }) {
  const [failed, setFailed] = useState(false);
  const product = sool.image_url !== null && !failed;
  const lang = useLang();
  const t = textFor(lang);
  return (
    <button type="button" onClick={onOpen} className="group block w-full space-y-2 text-center">
      <div className={`relative h-36 overflow-hidden rounded-soft ${product ? "tamra-bottle-stage-mini" : "bg-night-raised"}`}>
        {product ? (
          <Image
            src={sool.image_url!}
            alt={t.productAlt(sool.name)}
            fill
            sizes="33vw"
            className="object-contain px-2 pt-3 pb-4"
            onError={() => setFailed(true)}
          />
        ) : (
          <span className="grid h-full place-items-center font-title text-sm text-ash">{kindLabel(sool.kind, lang)}</span>
        )}
        <FavoriteMark soolId={sool.id} />
        <RatingMark soolId={sool.id} />
      </div>
      <p className="line-clamp-2 break-keep text-xs leading-snug group-active:text-amber">{sool.name}</p>
    </button>
  );
}
