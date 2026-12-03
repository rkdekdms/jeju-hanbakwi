"use client";
// 휴대폰용 술 진열장: 3열 작은 카드(누끼 사진 + 이름)를 9개씩 보여 주고, "더 보기"로 늘립니다.
// 카드를 누르면 아래에서 올라오는 창에 자세한 카드(SoolCard)를 띄웁니다.
// 넓은 화면(sm 이상)에서는 쓰지 않습니다 — SoolExplorer 가 큰 카드 3열을 그대로 보여 줍니다.
import Image from "next/image";
import { useEffect, useState } from "react";
import { useLang, useText } from "@/hooks/useLang";
import { kindLabel, textFor } from "@/lib/lang";
import { SHELF_STEP, nextShelfCount, sameBreweryOthers, type Sool } from "@/lib/sool";
import { FavoriteMark } from "./FavoriteButton";
import { SoolCard } from "./SoolCard";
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
      {/* key: 다른 술로 바꾸면 창을 새로 만들어 맨 위부터 보이게 합니다. */}
      {opened && <SoolSheet key={opened.id} sool={opened} all={all} onOpen={setOpened} onClose={() => setOpened(null)} />}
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
      <div className={`relative h-36 overflow-hidden rounded-soft ${product ? "tamra-bottle-stage" : "bg-night-raised"}`}>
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
      </div>
      <p className="line-clamp-2 break-keep text-xs leading-snug group-active:text-amber">{sool.name}</p>
    </button>
  );
}

/** 아래에서 올라오는 창. 바깥(어두운 막)을 누르거나 Esc 를 누르면 닫힙니다. 넓은 화면에서는 너무 퍼지지 않게 가운데 2xl 폭.
 *  카드의 "이 양조장의 다른 술"을 누르면 [onOpen] 으로 창 안의 술을 바꿉니다(큰 카드 목록 SoolGrid 도 함께 씀). */
export function SoolSheet({ sool, all, onOpen, onClose }: { sool: Sool; all: Sool[]; onOpen: (sool: Sool) => void; onClose: () => void }) {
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
    <div className="fixed inset-0 z-50 flex items-end bg-night/80" onClick={onClose}>
      <div
        role="dialog"
        aria-modal="true"
        aria-label={sool.name}
        className="mx-auto max-h-[88vh] w-full max-w-2xl space-y-3 overflow-y-auto rounded-t-card bg-night p-4"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex justify-end">
          <button type="button" className={nightChip(false)} onClick={onClose}>
            {t.sheetClose}
          </button>
        </div>
        <SoolCard sool={sool} others={sameBreweryOthers(all, sool)} onOpenOther={onOpen} />
      </div>
    </div>
  );
}
