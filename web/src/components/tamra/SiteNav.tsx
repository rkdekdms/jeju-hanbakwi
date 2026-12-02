"use client";
// 맨 위 메뉴(지도 · 추천 · 경험하기). 지금 주소를 보고 해당 메뉴를 채워 보여 줍니다.
// 주소를 알려면 브라우저에서 돌아야 해서(usePathname) layout 에서 떼어 냈습니다.
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useText } from "@/hooks/useLang";
import { navItem } from "./ui";

export function SiteNav() {
  const pathname = usePathname();
  const t = useText();
  const nav = [
    { href: "/", label: t.mapNav },
    { href: "/pairing", label: t.pairingNav },
    { href: "/visit", label: t.visitTitle },
  ];
  return (
    <nav aria-label={t.navLabel} className="flex flex-wrap gap-2">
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
