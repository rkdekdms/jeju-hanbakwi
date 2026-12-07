"use client";
// 맨 위 메뉴(지도 · 추천 · 경험하기). 지금 주소를 보고 해당 메뉴를 채워 보여 줍니다.
// 주소를 알려면 브라우저에서 돌아야 해서(usePathname) layout 에서 떼어 냈습니다.
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useText } from "@/hooks/useLang";
import { navItem } from "./ui";

// variant: top = 넓은 화면의 머리글 안 알약 메뉴 / tabs = 휴대폰의 머리글 아래 가로 꽉 찬 탭(세 칸 같은 너비, 밑줄로 현재 화면 표시).
export function SiteNav({ variant = "top" }: { variant?: "top" | "tabs" }) {
  const pathname = usePathname();
  const t = useText();
  const nav = [
    { href: "/", label: t.mapNav },
    { href: "/pairing", label: t.pairingNav },
    { href: "/visit", label: t.visitNav },
  ];
  if (variant === "tabs") {
    return (
      <nav aria-label={t.navLabel} className="grid grid-cols-3 border-b border-night-line">
        {nav.map((item) => {
          const current = item.href === "/" ? pathname === "/" : pathname.startsWith(item.href);
          return (
            <Link
              key={item.href}
              href={item.href}
              aria-current={current ? "page" : undefined}
              className={`flex min-h-12 items-center justify-center border-b-2 font-semibold transition-colors ${
                current ? "border-amber text-amber" : "border-transparent text-ivory-muted hover:text-ivory"
              }`}
            >
              {item.label}
            </Link>
          );
        })}
      </nav>
    );
  }
  return (
    <nav aria-label={t.navLabel} className="hidden gap-2 sm:flex">
      {nav.map((item) => {
        const current = item.href === "/" ? pathname === "/" : pathname.startsWith(item.href);
        return (
          <Link key={item.href} href={item.href} aria-current={current ? "page" : undefined} className={navItem(current)}>
            {item.label}
          </Link>
        );
      })}
    </nav>
  );
}
