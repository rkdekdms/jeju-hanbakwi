"use client";
// 제주 양조장 지도(Leaflet + OpenStreetMap). 브라우저에서만 동작하므로 SoolExplorer 가 ssr: false 로 불러옵니다.
// 핀 = 양조장 하나(같은 좌표). 핀을 누르면 어두운 말풍선에 양조장 이름 · 술 개수 · 대략 위치 안내, "이 양조장 술만 보기",
// 그리고 네이버 지도 · 카카오맵 길찾기(새 탭, 휴대폰에서는 지도 앱으로 이어짐).
import "leaflet/dist/leaflet.css";
import L from "leaflet";
import { useEffect } from "react";
import { MapContainer, Marker, Popup, TileLayer, ZoomControl, useMap } from "react-leaflet";
import { useText } from "@/hooks/useLang";
import type { BreweryPin } from "@/lib/sool";
import { CallButton } from "./CallButton";
import { CopyAddressButton } from "./CopyAddressButton";
import { DirectionsButtons } from "./DirectionsButtons";

// 지도를 제주도 둘레에 묶어 둡니다. 다른 지역까지 끌려가면 정신없어서입니다.
// 서버 테스트가 양조장 좌표를 위도 33.0~33.7, 경도 126.0~127.0 으로 보장하므로 그보다 조금 넓게 잡았습니다.
// 앱 brewery_map.dart 의 _jejuBounds 와 같은 값이되, 북쪽만 33.95 로 조금 더 엽니다:
// 웹은 핀 위에 말풍선(길찾기 버튼까지)이 떠서, 맨 위쪽 핀을 누르면 지도가 위로 움직여야 말풍선이 잘리지 않습니다.
// (앱은 아래에서 올라오는 창이라 필요 없음)
const JEJU_BOUNDS: L.LatLngBoundsExpression = [
  [32.95, 125.95],
  [33.95, 127.05],
];
// 이보다 더 줄이면 제주도 밖이 너무 많이 보입니다.
const MIN_ZOOM = 9;
// 핀을 누르면 이 정도까지 다가갑니다(동네 길이 보이는 정도). 이미 더 가까우면 그대로 둡니다. 앱과 같은 값.
const FOCUS_ZOOM = 14;
// 말풍선(약 320px)은 핀 위로 뜨므로, 핀을 지도 아래 끝에서 이만큼(px) 위에 놓아 말풍선 자리를 최대한 비웁니다.
const PIN_FROM_BOTTOM = 48;

// Leaflet 기본 핀 그림은 번들러에서 경로가 깨지기 쉬워, CSS 로 그린 핀(globals.css 의 .tamra-pin)을 씁니다.
function pinIcon(selected: boolean, count: number) {
  return L.divIcon({
    className: "", // Leaflet 기본 흰 네모를 없앱니다
    html: `<div class="tamra-pin${selected ? " is-selected" : ""}"><span>${count}</span></div>`,
    iconSize: [30, 30],
    iconAnchor: [15, 30], // 핀 끝이 좌표를 가리키도록
    popupAnchor: [0, -30],
  });
}

// 핀이 바뀌면(갈래를 고르면) 보이는 핀이 모두 들어오도록 지도 범위를 맞춥니다.
function FitBounds({ pins }: { pins: BreweryPin[] }) {
  const map = useMap();
  useEffect(() => {
    if (pins.length > 1) map.fitBounds(pins.map((p) => [p.lat, p.lng] as [number, number]), { padding: [40, 40], maxZoom: 12 });
    else if (pins.length === 1) map.setView([pins[0].lat, pins[0].lng], 12);
  }, [map, pins]);
  return null;
}

// 핀 하나. 누르면 그 자리로 다가가 어디쯤인지 바로 보이게 합니다(useMap 은 MapContainer 안에서만 쓸 수 있어 따로 뺐습니다).
function PinMarker({ pin, selected, onSelect }: { pin: BreweryPin; selected: boolean; onSelect: (pin: BreweryPin) => void }) {
  const map = useMap();
  const t = useText();

  function focus() {
    const zoom = Math.max(map.getZoom(), FOCUS_ZOOM);
    // 핀 위치를 화면 좌표로 바꿔 위로 옮긴 곳을 지도 가운데로 삼습니다 → 핀이 지도 아래쪽에 놓임
    const lift = Math.max(0, map.getSize().y / 2 - PIN_FROM_BOTTOM);
    const point = map.project([pin.lat, pin.lng], zoom).subtract([0, lift]);
    map.setView(map.unproject(point, zoom), zoom);
  }

  return (
    <Marker position={[pin.lat, pin.lng]} icon={pinIcon(selected, pin.sools.length)} title={pin.name} eventHandlers={{ click: focus }}>
      {/* 앱의 아래 창과 같은 차례: 이름 → 술 수 · 위치 → 주소(복사) → 감귤빛 "이 양조장 술만 보기" → 길찾기 두 버튼.
          어두운 말풍선(globals.css .tamra-popup). 너비를 넉넉히 줘 길찾기 두 버튼이 한 줄에 같은 너비로 들어갑니다.
          가운데를 옮기므로 Leaflet 의 자동 밀기(autoPan)는 끕니다(둘이 겹치면 지도가 두 번 움직임). */}
      <Popup className="tamra-popup" minWidth={260} autoPan={false}>
        <div className="space-y-3">
          <div>
            <p className="text-base font-bold text-ivory">{pin.name}</p>
            <p className="text-xs text-ash">{t.mapPinInfo(pin.sools.length, pin.precision === "건물")}</p>
            <p className="mt-1 text-xs text-ash">{pin.address}</p>
            <div className="flex flex-wrap gap-x-4">
              <CopyAddressButton address={pin.address} />
              {pin.phone && <CallButton phone={pin.phone} />}
            </div>
          </div>
          <button type="button" className="tamra-popup-btn" onClick={() => onSelect(pin)}>
            {t.mapOnlyThis}
          </button>
          <DirectionsButtons place={pin} />
        </div>
      </Popup>
    </Marker>
  );
}

type Props = {
  pins: BreweryPin[];
  selectedKey: string | null;
  onSelect: (pin: BreweryPin) => void;
};

export default function BreweryMap({ pins, selectedKey, onSelect }: Props) {
  const t = useText();
  return (
    <MapContainer
      center={[33.38, 126.55]}
      zoom={10}
      minZoom={MIN_ZOOM}
      maxBounds={JEJU_BOUNDS}
      maxBoundsViscosity={1} // 범위 밖으로 끌면 고무줄처럼 늘어나지 않고 바로 멈춥니다
      scrollWheelZoom={false}
      zoomControl={false} // 기본 +/− 버튼은 영어 안내라, 아래에서 고른 언어의 안내로 다시 답니다
      className="z-0 h-full w-full"
    >
      {/* Leaflet 버튼은 처음 만들 때만 안내 글을 읽어서, 언어가 바뀌면 key 로 새로 만듭니다. */}
      <ZoomControl key={t.mapZoomIn} position="topleft" zoomInTitle={t.mapZoomIn} zoomOutTitle={t.mapZoomOut} />
      <TileLayer
        attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
        url="https://tile.openstreetmap.org/{z}/{x}/{y}.png"
      />
      <FitBounds pins={pins} />
      {pins.map((pin) => (
        <PinMarker key={pin.key} pin={pin} selected={pin.key === selectedKey} onSelect={onSelect} />
      ))}
    </MapContainer>
  );
}
