"use client";
// 관리자 모드: 비밀번호(이 탭에만 저장) · 술 찾기 결과 · 저장 · 숨기기를 들고 서버(/admin/…)에 묻습니다.
// 화면(AdminSools)은 이 훅만 쓰고 fetch 는 모릅니다.
import { useCallback, useEffect, useState, useSyncExternalStore } from "react";
import { ADMIN_PASSWORD_KEY, type AdminSool, type AdminStatus, type SoolInput } from "@/lib/admin";
import { adminCheck, adminListSools, adminSaveSool, adminSetHidden, ApiError, errorMessage } from "@/lib/api";

function readPassword(): string | null {
  try {
    return window.sessionStorage.getItem(ADMIN_PASSWORD_KEY);
  } catch {
    return null;
  }
}

// 저장소 하나를 구독합니다(useAiKey 와 같은 방식). 새로 고침해도 이 탭에서는 다시 묻지 않습니다.
const listeners = new Set<() => void>();
function subscribe(listener: () => void) {
  listeners.add(listener);
  return () => listeners.delete(listener);
}

function writePassword(value: string | null) {
  try {
    if (value) window.sessionStorage.setItem(ADMIN_PASSWORD_KEY, value);
    else window.sessionStorage.removeItem(ADMIN_PASSWORD_KEY);
  } catch {
    // 저장하지 못하면 들어가지 못합니다(사생활 보호 모드 등) — 아래 login 이 알립니다
  }
  listeners.forEach((l) => l());
}

export function useAdmin() {
  const password = useSyncExternalStore(subscribe, readPassword, () => null);
  const [checking, setChecking] = useState(false);
  const [loginError, setLoginError] = useState<string | null>(null);
  const [query, setQuery] = useState<{ q: string; status: AdminStatus; attempt: number }>({ q: "", status: "all", attempt: 0 });
  const [items, setItems] = useState<AdminSool[] | null>(null);
  const [listError, setListError] = useState<string | null>(null);

  /** 비밀번호가 틀렸다는 답(401)이 오면 나가게 합니다(다른 곳에서 비밀번호가 바뀐 경우 등). */
  const handle = useCallback((error: unknown) => {
    if (error instanceof ApiError && error.status === 401) {
      writePassword(null);
    }
    return errorMessage(error);
  }, []);

  const login = useCallback(async (input: string) => {
    const value = input.trim();
    if (!value) return;
    setChecking(true);
    setLoginError(null);
    try {
      await adminCheck(value);
      writePassword(value);
      if (readPassword() !== value) setLoginError("이 브라우저에 비밀번호를 저장할 수 없어요(사생활 보호 모드?).");
    } catch (error) {
      setLoginError(errorMessage(error));
    } finally {
      setChecking(false);
    }
  }, []);

  const logout = useCallback(() => {
    writePassword(null);
    setItems(null);
  }, []);

  useEffect(() => {
    if (!password) return;
    let alive = true;
    adminListSools(password, query.q, query.status)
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

  /** 넣기(id 없음) · 고치기. 성공하면 목록을 다시 불러오고 null, 실패하면 오류 글. */
  const save = useCallback(
    async (input: SoolInput, id: string | null): Promise<string | null> => {
      if (!password) return null;
      try {
        await adminSaveSool(password, input, id);
        reload();
        return null;
      } catch (error) {
        return handle(error);
      }
    },
    [password, reload, handle],
  );

  const setHidden = useCallback(
    async (id: string, hidden: boolean): Promise<string | null> => {
      if (!password) return null;
      try {
        await adminSetHidden(password, id, hidden);
        reload();
        return null;
      } catch (error) {
        return handle(error);
      }
    },
    [password, reload, handle],
  );

  // password · handle 은 체험 관리(useAdminExperiences)도 같이 씁니다.
  return { password, handle, loggedIn: !!password, checking, loginError, login, logout, query, items, listError, search, reload, save, setHidden };
}
