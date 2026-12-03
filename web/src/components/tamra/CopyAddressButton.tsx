"use client";
// 주소를 클립보드에 복사하는 작은 버튼. 누르면 2초 동안 "복사했어요"로 바뀝니다(앱 links.dart 의 CopyAddressButton 과 같음).
// 내비 앱에 주소를 붙여 넣는 사람이 많아서 둡니다. 복사가 막힌 브라우저(http 주소 등)에서는 조용히 아무 일도 하지 않습니다.
import { useEffect, useState } from "react";
import { useText } from "@/hooks/useLang";

export function CopyAddressButton({ address }: { address: string }) {
  const t = useText();
  const [copied, setCopied] = useState(false);

  useEffect(() => {
    if (!copied) return;
    const timer = setTimeout(() => setCopied(false), 2000);
    return () => clearTimeout(timer);
  }, [copied]);

  async function copy() {
    try {
      await navigator.clipboard.writeText(address);
      setCopied(true);
    } catch {
      // 복사 권한이 없으면 버튼만 그대로 둡니다
    }
  }

  return (
    <button
      type="button"
      onClick={copy}
      className="inline-flex min-h-9 items-center gap-1.5 text-sm font-semibold text-amber hover:underline"
      aria-live="polite"
    >
      <span aria-hidden="true">{copied ? "✓" : "⧉"}</span>
      {copied ? t.copiedAddress : t.copyAddress}
    </button>
  );
}
