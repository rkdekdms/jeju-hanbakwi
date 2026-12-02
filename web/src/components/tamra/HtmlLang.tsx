"use client";
// <html lang> 을 고른 언어에 맞춥니다. 화면 읽기 프로그램이 영어 글을 영어 발음으로 읽게 하려고 둡니다.
// layout 은 서버에서 그려 언어를 모르므로, 브라우저에서 이 작은 컴포넌트가 바꿉니다. 그리는 것은 없습니다.
import { useEffect } from "react";
import { useLang } from "@/hooks/useLang";

export function HtmlLang() {
  const lang = useLang();
  useEffect(() => {
    document.documentElement.lang = lang;
  }, [lang]);
  return null;
}
