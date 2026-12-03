"use client";
// 넓은 화면(sm 이상)용 술 목록: 큰 카드 2~4열(노트북부터 4열)을 12개씩 보여 주고, "더 보기"로 12개씩 늘립니다.
// 휴대폰은 SoolShelf(3열 진열장)를 씁니다. 갈래 · 양조장이 바뀌면 SoolExplorer 가 key 를 바꿔 처음 12개부터 다시 보여 줍니다.
import { useState } from "react";
import { useText } from "@/hooks/useLang";
import { GRID_STEP, nextShelfCount, sameBreweryOthers, type Sool } from "@/lib/sool";
import { SoolCard } from "./SoolCard";
import { SoolSheet } from "./SoolShelf";
import { nightChip } from "./ui";

// all: 지도 탭의 술 전부. "이 양조장의 다른 술"을 누르면 그 술을 창(SoolSheet)으로 띄웁니다.
export function SoolGrid({ sools, all }: { sools: Sool[]; all: Sool[] }) {
  const [count, setCount] = useState(GRID_STEP);
  const [opened, setOpened] = useState<Sool | null>(null);
  const visible = sools.slice(0, count);
  const t = useText();

  return (
    <div className="space-y-8">
      {/* 노트북(1024px 이상)부터 한 줄에 4개. 12개씩이라 4개 3줄로 딱 맞습니다. */}
      <div className="grid gap-6 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4">
        {visible.map((sool) => (
          <SoolCard key={sool.id} sool={sool} others={sameBreweryOthers(all, sool)} onOpenOther={setOpened} />
        ))}
      </div>
      {count < sools.length && (
        <div className="text-center">
          <button type="button" className={nightChip(false)} onClick={() => setCount((c) => nextShelfCount(c, sools.length, GRID_STEP))}>
            {t.shelfMore(visible.length, sools.length)}
          </button>
        </div>
      )}
      {/* key: 다른 술로 바꾸면 창을 새로 만들어 맨 위부터 보이게 합니다. */}
      {opened && <SoolSheet key={opened.id} sool={opened} all={all} onOpen={setOpened} onClose={() => setOpened(null)} />}
    </div>
  );
}
