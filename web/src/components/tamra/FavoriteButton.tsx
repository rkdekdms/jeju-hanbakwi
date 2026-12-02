"use client";
// 술 카드의 하트 버튼(사진 위에 얹음)과, 진열장 작은 카드에 붙는 하트 표시.
import { Heart } from "lucide-react";
import { useFavorites } from "@/hooks/useFavorites";
import { useText } from "@/hooks/useLang";

export function FavoriteButton({ soolId, soolName }: { soolId: string; soolName: string }) {
  const { has, toggle } = useFavorites();
  const on = has(soolId);
  const t = useText();
  return (
    <button
      type="button"
      aria-pressed={on}
      aria-label={on ? t.favoriteRemove(soolName) : t.favoriteAdd(soolName)}
      title={on ? t.favoriteRemove(soolName) : t.favoriteAdd(soolName)}
      onClick={() => toggle(soolId)}
      className="absolute top-3 right-3 grid size-11 place-items-center rounded-pill bg-night/70 hover:text-amber"
    >
      <Heart className={on ? "size-5 fill-amber text-amber" : "size-5 text-ivory"} aria-hidden />
    </button>
  );
}

/** 누를 수 없는 표시: 즐겨찾기한 술이면 작은 하트. */
export function FavoriteMark({ soolId }: { soolId: string }) {
  const { has } = useFavorites();
  const t = useText();
  if (!has(soolId)) return null;
  return (
    <span className="absolute top-1.5 right-1.5">
      <Heart className="size-4 fill-amber text-amber" aria-label={t.favoriteMark} />
    </span>
  );
}
