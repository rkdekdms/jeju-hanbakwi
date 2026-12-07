"use client";
// 추천 화면 맨 위 제목 · 한 줄 설명. 고른 언어를 따라야 해서 page(서버, 탭 제목 담당)에서 떼어 냈습니다.
// action: 제목 줄 오른쪽에 놓을 버튼(룰렛). 방법 타일은 4개로 두어 2×2 가 깨지지 않게 하려고 여기에 둡니다.
import type { ReactNode } from "react";
import { useText } from "@/hooks/useLang";

export function RecommendIntro({ action }: { action?: ReactNode }) {
  const t = useText();
  return (
    <header className="flex items-start justify-between gap-3">
      <div className="min-w-0 space-y-2">
        <h1 className="font-title text-[1.75rem] font-bold leading-tight md:text-5xl">{t.recommendTitle}</h1>
        <p className="text-ivory-muted">{t.recommendLead}</p>
      </div>
      {action}
    </header>
  );
}
