// 관리자 화면(/admin). 맨 아래 정보칸의 "관리자" 글자로 들어옵니다. 비밀번호가 맞아야 쓸 수 있습니다.
// 화면 조립만 하고, 비밀번호 · 불러오기 · 저장은 AdminSools(→ hooks/useAdmin → lib/api.ts)가 맡습니다.
import type { Metadata } from "next";
import { AdminSools } from "@/components/tamra/AdminSools";
import { ADMIN } from "@/lib/brand";

// 검색 엔진에 관리자 쪽이 나오지 않게 합니다.
export const metadata: Metadata = { title: ADMIN.title, robots: { index: false, follow: false } };

export default function AdminPage() {
  return <AdminSools />;
}
