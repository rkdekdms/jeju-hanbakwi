"use client";
// 관리자 모드 > 경험하기 체험: 찾기 결과 · 저장 · 숨기기를 들고 서버(/admin/experiences…)에 묻습니다.
// 비밀번호와 "비밀번호가 틀리면 나가기"는 useAdmin 이 맡고, 여기에는 넘겨받습니다. 화면(AdminExperiences)은 fetch 를 모릅니다.
import { useCallback, useEffect, useState } from "react";
import type { AdminExperience, ExperienceInput } from "@/lib/adminExperiences";
import type { AdminStatus } from "@/lib/admin";
import { adminListExperiences, adminSaveExperience, adminSetExperienceHidden } from "@/lib/api";

export function useAdminExperiences(password: string | null, handle: (error: unknown) => string) {
  const [query, setQuery] = useState<{ q: string; status: AdminStatus; attempt: number }>({ q: "", status: "all", attempt: 0 });
  const [items, setItems] = useState<AdminExperience[] | null>(null);
  const [listError, setListError] = useState<string | null>(null);

  useEffect(() => {
    if (!password) return;
    let alive = true;
    adminListExperiences(password, query.q, query.status)
      .then((data) => {
        if (!alive) return;
        setItems(data.items);
        setListError(null);
      })
      .catch((error) => alive && setListError(handle(error)));
    return () => {
      alive = false;
    };
  }, [password, query, handle]);

  const search = useCallback((q: string, status: AdminStatus) => {
    setItems(null);
    setQuery((prev) => ({ q, status, attempt: prev.attempt + 1 }));
  }, []);
  const reload = useCallback(() => setQuery((prev) => ({ ...prev, attempt: prev.attempt + 1 })), []);

  /** 성공하면 목록을 다시 불러오고 null, 실패하면 오류 글. */
  const run = useCallback(
    async (action: (password: string) => Promise<unknown>): Promise<string | null> => {
      if (!password) return null;
      try {
        await action(password);
        reload();
        return null;
      } catch (error) {
        return handle(error);
      }
    },
    [password, reload, handle],
  );

  /** 넣기(slug 없음) · 고치기 */
  const save = useCallback((input: ExperienceInput, slug: string | null) => run((pw) => adminSaveExperience(pw, input, slug)), [run]);
  const setHidden = useCallback((slug: string, hidden: boolean) => run((pw) => adminSetExperienceHidden(pw, slug, hidden)), [run]);

  return { query, items, listError, search, reload, save, setHidden };
}
