"use client";
// 넓은 화면(sm 이상)용 술 목록: 큰 카드 2~3열을 12개씩 보여 주고, "더 보기"로 12개씩 늘립니다.
// 휴대폰은 SoolShelf(3열 진열장)를 씁니다. 갈래 · 양조장이 바뀌면 SoolExplorer 가 key 를 바꿔 처음 12개부터 다시 보여 줍니다.
import { useState } from "react";
import { useText } from "@/hooks/useLang";
import { GRID_STEP, nextShelfCount, type Sool } from "@/lib/sool";
import { SoolCard } from "./SoolCard";
import { nightChip } from "./ui";

// all: 지도 탭의 술 전부. 카드의 "자세히 보기" 창에서 "이 양조장의 다른 술"을 찾는 데 씁니다.
export function SoolGrid({ sools, all }: { sools: Sool[]; all: Sool[] }) {
  const [count, setCount] = useState(GRID_STEP);
  const visible = sools.slice(0, count);
  const t = useText();

  return (
    <div className="space-y-8">
      {/* 한 줄에 최대 3개(사용자 요청: 4개는 카드가 좁아 답답함). 12개씩이라 3개 4줄로 딱 맞습니다. */}
      <div className="grid gap-6 sm:grid-cols-2 md:grid-cols-3">
        {visible.map((sool) => (
          <SoolCard key={sool.id} sool={sool} all={all} />
        ))}
      </div>
      {count < sools.length && (
        <div className="text-center">
          <button type="button" className={nightChip(false)} onClick={() => setCount((c) => nextShelfCount(c, sools.length, GRID_STEP))}>
            {t.shelfMore(visible.length, sools.length)}
          </button>
        </div>
      )}
    </div>
  );
}
