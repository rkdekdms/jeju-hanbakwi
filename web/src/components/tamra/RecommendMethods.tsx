"use client";
// 추천 화면의 "찾는 방법" 칩: 음식으로 · 취향으로 · 선물 고르기 중 고른 하나만 아래에 보입니다(한꺼번에 쌓으면 길고 어수선해서).
// 처음에는 음식으로. 방법을 더하면 METHODS 에 한 줄만 더합니다.
import { useState } from "react";
import { useText } from "@/hooks/useLang";
import { GiftPicker } from "./GiftPicker";
import { PairingSearch } from "./PairingSearch";
import { TasteQuiz } from "./TasteQuiz";
import { nightChip } from "./ui";

type Method = "food" | "taste" | "gift";

export function RecommendMethods() {
  const t = useText();
  const [method, setMethod] = useState<Method>("food");
  const methods: { key: Method; label: string }[] = [
    { key: "food", label: t.recommendByFood },
    { key: "taste", label: t.recommendByTaste },
    { key: "gift", label: t.recommendByGift },
  ];
  return (
    <div className="space-y-10">
      <div role="tablist" className="flex gap-2">
        {methods.map((m) => (
          <button key={m.key} type="button" role="tab" aria-selected={method === m.key} className={nightChip(method === m.key)} onClick={() => setMethod(m.key)}>
            {m.label}
          </button>
        ))}
      </div>
      {method === "food" ? <PairingSearch /> : method === "taste" ? <TasteQuiz /> : <GiftPicker />}
    </div>
  );
}
