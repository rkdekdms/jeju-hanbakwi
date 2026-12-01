"use client";
// 제주 양조장 지도(Leaflet + OpenStreetMap). 브라우저에서만 동작하므로 SoolExplorer 가 ssr: false 로 불러옵니다.
// 핀 = 양조장 하나(같은 좌표). 핀을 누르면 말풍선에 양조장 이름 · 술 개수 · 대략 위치 안내, 그리고 "이 양조장 술만 보기".
import "leaflet/dist/leaflet.css";
import L from "leaflet";
import { useEffect } from "react";
import { MapContainer, Marker, Popup, TileLayer, useMap } from "react-leaflet";
import type { BreweryPin } from "@/lib/sool";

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

type Props = {
  pins: BreweryPin[];
  selectedKey: string | null;
  onSelect: (pin: BreweryPin) => void;
};

export default function BreweryMap({ pins, selectedKey, onSelect }: Props) {
  return (
    <MapContainer center={[33.38, 126.55]} zoom={10} scrollWheelZoom={false} className="z-0 h-full w-full">
      <TileLayer
        attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
        url="https://tile.openstreetmap.org/{z}/{x}/{y}.png"
      />
      <FitBounds pins={pins} />
      {pins.map((pin) => (
        <Marker key={pin.key} position={[pin.lat, pin.lng]} icon={pinIcon(pin.key === selectedKey, pin.sools.length)} title={pin.name}>
          <Popup>
            <strong>{pin.name}</strong>
            <br />술 {pin.sools.length}가지 · {pin.precision === "건물" ? "주소 위치" : "대략 위치"}
            <br />
            <button type="button" className="tamra-popup-btn" onClick={() => onSelect(pin)}>
              이 양조장 술만 보기
            </button>
          </Popup>
        </Marker>
      ))}
    </MapContainer>
  );
}
