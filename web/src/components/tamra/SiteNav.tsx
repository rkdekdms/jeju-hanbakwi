"use client";
// 맨 위 메뉴(지도 · 추천 · 경험하기). 지금 주소를 보고 해당 메뉴를 채워 보여 줍니다.
// 주소를 알려면 브라우저에서 돌아야 해서(usePathname) layout 에서 떼어 냈습니다.
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useText } from "@/hooks/useLang";
import { navItem } from "./ui";

// variant: top = 넓은 화면의 머리글 안 알약 메뉴 / bottom = 휴대폰 화면 맨 아래에 붙는 아이콘 탭 바(엄지로 누르기 쉽게).
const ICON_PATHS: Record<string, string> = {
  "/": "M12 21s-7-6.2-7-11.5A7 7 0 0 1 19 9.5C19 14.8 12 21 12 21zM12 12a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z",
  "/pairing": "M4 4h16l-8 9zM12 13v7M8 20h8",
  "/visit": "M3 8a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v2a2 2 0 0 0 0 4v2a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-2a2 2 0 0 0 0-4zM14 6v12",
};

export function SiteNav({ variant = "top" }: { variant?: "top" | "bottom" }) {
  const pathname = usePathname();
  const t = useText();
  const nav = [
    { href: "/", label: t.mapNav },
    { href: "/pairing", label: t.pairingNav },
    { href: "/visit", label: t.visitNav },
  ];
  if (variant === "bottom") {
    return (
      <nav
        aria-label={t.navLabel}
        className="fixed inset-x-0 bottom-0 z-30 grid grid-cols-3 border-t border-night-line bg-night/95 pb-[env(safe-area-inset-bottom)] backdrop-blur sm:hidden"
      >
        {nav.map((item) => {
          const current = item.href === "/" ? pathname === "/" : pathname.startsWith(item.href);
          return (
            <Link
              key={item.href}
              href={item.href}
              aria-current={current ? "page" : undefined}
              className={`flex min-h-16 flex-col items-center justify-center gap-1 text-xs font-semibold transition-colors ${
                current ? "text-amber" : "text-ash hover:text-ivory"
              }`}
            >
              <svg viewBox="0 0 24 24" width="24" height="24" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                <path d={ICON_PATHS[item.href]} />
              </svg>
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
