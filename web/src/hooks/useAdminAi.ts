"use client";
// 관리자 AI 명령: 말 보내기(plan) → 확인 → 반영(apply)의 상태를 들고 있습니다. 화면(AdminAi)은 fetch 를 모릅니다.
import { useCallback, useState } from "react";
import { applicable, type AiPlan, type AiResult } from "@/lib/adminAi";
import { adminAiApply, adminAiPlan } from "@/lib/api";

export function useAdminAi(password: string | null, handle: (error: unknown) => string) {
  const [busy, setBusy] = useState(false);
  const [plan, setPlan] = useState<AiPlan | null>(null);
  const [results, setResults] = useState<AiResult[] | null>(null);
  const [error, setError] = useState<string | null>(null);

  const ask = useCallback(
    async (message: string) => {
      if (!password || !message.trim()) return;
      setBusy(true);
      setError(null);
      setResults(null);
      try {
        setPlan(await adminAiPlan(password, message.trim()));
      } catch (e) {
        setPlan(null);
        setError(handle(e));
      } finally {
        setBusy(false);
      }
    },
    [password, handle],
  );

  const apply = useCallback(async () => {
    if (!password || !plan) return;
    setBusy(true);
    setError(null);
    try {
      const done = await adminAiApply(password, applicable(plan.actions));
      setResults(done.results);
      setPlan(null);
    } catch (e) {
      setError(handle(e));
    } finally {
      setBusy(false);
    }
  }, [password, plan, handle]);

  const discard = useCallback(() => setPlan(null), []);
  return { busy, plan, results, error, ask, apply, discard };
}
