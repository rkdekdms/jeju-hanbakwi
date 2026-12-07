"use client";
// 추천 화면 맨 위 제목 · 한 줄 설명. 고른 언어를 따라야 해서 page(서버, 탭 제목 담당)에서 떼어 냈습니다.
import { useText } from "@/hooks/useLang";

export function RecommendIntro() {
  const t = useText();
  return (
    <header className="space-y-2">
      <h1 className="font-title text-[1.75rem] font-bold leading-tight md:text-5xl">{t.recommendTitle}</h1>
      <p className="text-ivory-muted">{t.recommendLead}</p>
    </header>
  );
}
