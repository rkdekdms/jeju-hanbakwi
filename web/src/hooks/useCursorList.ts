"use client";
// 관리자 찾기 목록(술 · 체험)의 공통 상태: 찾기 · 다시 불러오기 · "더 보기"(커서). useAdmin · useAdminExperiences 가 씁니다.
// 커서를 쓰는 까닭은 lib/paging.ts 와 docs/api.md "쪽 나누기(커서)".
import { useCallback, useEffect, useRef, useState } from "react";
import type { AdminStatus } from "@/lib/admin";
import { ApiError } from "@/lib/api";
import { appendPage, type CursorPage, PAGE_SIZE, reloadLimit } from "@/lib/paging";

export type FetchPage<T> = (password: string, q: string, status: AdminStatus, cursor: string | null, limit: number) => Promise<CursorPage<T>>;

type Query = { q: string; status: AdminStatus; attempt: number; limit: number };
type List<T> = { items: T[]; total: number; next: string | null };

/** fetchPage · keyOf 는 바뀌지 않는 함수(모듈 맨 위에 둔 것)를 넘깁니다. */
export function useCursorList<T>(
  password: string | null,
  fetchPage: FetchPage<T>,
  keyOf: (item: T) => string,
  handle: (error: unknown) => string,
) {
  const [query, setQuery] = useState<Query>({ q: "", status: "all", attempt: 0, limit: PAGE_SIZE });
  const [list, setList] = useState<List<T> | null>(null);
  const [listError, setListError] = useState<string | null>(null);
  const [moreLoading, setMoreLoading] = useState(false);
  const [moreError, setMoreError] = useState<string | null>(null);
  // "더 보기" 도중에 찾기가 바뀌면 늦게 온 쪽을 버리려고, 지금 목록이 어느 찾기의 것인지 기억합니다.
  const current = useRef(query);

  useEffect(() => {
    current.current = query;
    if (!password) return;
    let alive = true;
    fetchPage(password, query.q, query.status, null, query.limit)
      .then((page) => {
        if (!alive) return;
        setList({ items: page.items, total: page.total, next: page.next_cursor });
        setListError(null);
        setMoreError(null);
      })
      .catch((error) => alive && setListError(handle(error)));
    return () => {
      alive = false;
    };
  }, [password, query, fetchPage, handle]);

  const search = useCallback((q: string, status: AdminStatus) => {
    setList(null);
    setQuery((prev) => ({ q, status, attempt: prev.attempt + 1, limit: PAGE_SIZE }));
  }, []);

  const loaded = list?.items.length ?? 0;
  const reload = useCallback(() => setQuery((prev) => ({ ...prev, attempt: prev.attempt + 1, limit: reloadLimit(loaded) })), [loaded]);

  const loadMore = useCallback(async () => {
    const next = list?.next;
    if (!password || !next || moreLoading) return;
    const asked = current.current;
    setMoreLoading(true);
    setMoreError(null);
    try {
      const page = await fetchPage(password, asked.q, asked.status, next, PAGE_SIZE);
      if (current.current !== asked) return;
      setList((prev) => prev && { items: appendPage(prev.items, page.items, keyOf), total: page.total, next: page.next_cursor });
    } catch (error) {
      if (current.current !== asked) return;
      // 커서가 맞지 않으면(400) 처음부터 다시 찾습니다.
      if (error instanceof ApiError && error.status === 400) search(asked.q, asked.status);
      else setMoreError(handle(error));
    } finally {
      setMoreLoading(false);
    }
  }, [password, list, moreLoading, fetchPage, keyOf, handle, search]);

  return {
    query,
    // 나가면(비밀번호 없음) 앞 사람의 목록을 보이지 않습니다.
    items: password ? (list?.items ?? null) : null,
    total: list?.total ?? 0,
    hasMore: !!list?.next,
    moreLoading,
    moreError,
    listError,
    search,
    reload,
    loadMore,
  };
}
