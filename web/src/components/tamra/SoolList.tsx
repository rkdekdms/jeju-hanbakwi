"use client";
// 갈래 칩 + 공공데이터 술 카드 목록 + 데이터 · 사진 출처.
// 고른 갈래는 이 화면 안에서만 쓰므로 useState 로 충분합니다. 거르기 계산은 lib/sool.ts 에 있습니다.
import { useState } from "react";
import { TAMRA } from "@/lib/brand";
import { GROUP_PHOTOS, SOOL_GROUPS, SOOL_SOURCE, filterByGroup, type Sool, type SoolGroup } from "@/lib/sool";
import { SoolCard } from "./SoolCard";
import { nightChip } from "./ui";

export function SoolList({ sools }: { sools: Sool[] }) {
  const [group, setGroup] = useState<SoolGroup | null>(null);
  const shown = filterByGroup(sools, group);

  return (
    <div className="space-y-8">
      <div className="flex flex-wrap gap-2" role="group" aria-label="주종으로 거르기">
        <button type="button" className={nightChip(group === null)} aria-pressed={group === null} onClick={() => setGroup(null)}>
          전체 {sools.length}
        </button>
        {SOOL_GROUPS.map((g) => (
          <button key={g} type="button" className={nightChip(group === g)} aria-pressed={group === g} onClick={() => setGroup(g)}>
            {g} {filterByGroup(sools, g).length}
          </button>
        ))}
      </div>

      {shown.length === 0 ? (
        <p className="rounded-soft border border-night-line px-6 py-12 text-center text-ash">{TAMRA.soolEmpty}</p>
      ) : (
        <div className="grid gap-8 sm:grid-cols-2 lg:grid-cols-3">
          {shown.map((sool) => (
            <SoolCard key={sool.id} sool={sool} />
          ))}
        </div>
      )}

      <div className="space-y-2 border-t border-night-line pt-6 text-sm text-ash">
        <p>
          데이터 출처 ·{" "}
          <a href={SOOL_SOURCE.url} target="_blank" rel="noopener noreferrer" className="text-amber hover:underline">
            공공데이터포털 「{SOOL_SOURCE.name}」
          </a>{" "}
          ({SOOL_SOURCE.version}) · {SOOL_SOURCE.license}
        </p>
        <p>{SOOL_SOURCE.picked}</p>
        <p>
          사진 출처 · 위키미디어 공용:{" "}
          {SOOL_GROUPS.map((g, i) => (
            <span key={g}>
              {i > 0 && " · "}
              <a href={GROUP_PHOTOS[g].page} target="_blank" rel="noopener noreferrer" className="hover:text-amber hover:underline">
                {g}({GROUP_PHOTOS[g].credit}, {GROUP_PHOTOS[g].license})
              </a>
            </span>
          ))}
        </p>
      </div>
    </div>
  );
}
