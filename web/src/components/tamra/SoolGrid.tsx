"use client";
// 넓은 화면(sm 이상)용 술 목록: 큰 카드 2~4열을 12개씩 보여 주고, "더 보기"로 12개씩 늘립니다.
// 휴대폰은 SoolShelf(3열 진열장)를 씁니다. 갈래 · 양조장이 바뀌면 SoolExplorer 가 key 를 바꿔 처음 12개부터 다시 보여 줍니다.
import { useState } from "react";
import { useText } from "@/hooks/useLang";
import { GRID_STEP, nextShelfCount, type Sool } from "@/lib/sool";
import { SoolCard } from "./SoolCard";
import { nightChip } from "./ui";

export function SoolGrid({ sools }: { sools: Sool[] }) {
  const [count, setCount] = useState(GRID_STEP);
  const visible = sools.slice(0, count);
  const t = useText();

  return (
    <div className="space-y-8">
      <div className="grid gap-8 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
        {visible.map((sool) => (
          <SoolCard key={sool.id} sool={sool} />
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
