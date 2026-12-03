"use client";
// 브라우저에게 지금 위치를 한 번 묻습니다(버튼을 눌렀을 때만 — 화면을 열자마자 묻지 않게).
// 위치는 이 화면 안에서 거리 계산에만 쓰고 저장하거나 서버로 보내지 않습니다.
import { useCallback, useState } from "react";
import type { Point } from "@/lib/nearby";

export type LocationState =
  | { status: "idle" }
  | { status: "loading" }
  | { status: "ready"; here: Point }
  | { status: "denied" } // 사용자가 위치 권한을 거절함
  | { status: "unavailable" }; // 브라우저가 위치를 지원하지 않거나, 찾지 못했거나, 오래 걸림

export function useMyLocation(): { state: LocationState; locate: () => void; reset: () => void } {
  const [state, setState] = useState<LocationState>({ status: "idle" });

  const locate = useCallback(() => {
    if (typeof navigator === "undefined" || !navigator.geolocation) {
      setState({ status: "unavailable" });
      return;
    }
    setState({ status: "loading" });
    navigator.geolocation.getCurrentPosition(
      (pos) => setState({ status: "ready", here: { lat: pos.coords.latitude, lng: pos.coords.longitude } }),
      (error) => setState({ status: error.code === error.PERMISSION_DENIED ? "denied" : "unavailable" }),
      // 양조장 거리는 대략이면 충분해서 정밀 위치(배터리 · 시간)를 쓰지 않고, 5분 안의 위치는 다시 씁니다.
      { enableHighAccuracy: false, timeout: 15000, maximumAge: 5 * 60 * 1000 },
    );
  }, []);

  const reset = useCallback(() => setState({ status: "idle" }), []);
  return { state, locate, reset };
}
