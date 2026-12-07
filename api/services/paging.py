"""커서 기반 페이지 나누기. 목록 · 찾기 결과를 limit 개씩 잘라 주고, 다음 쪽을 부를 next_cursor 를 만듭니다.

왜 쪽 번호(page) 대신 커서: 관리자가 넣거나 숨기면 앞쪽 줄 수가 바뀌어, 쪽 번호로는 같은 줄이 두 번 나오거나 빠집니다.
커서는 "마지막으로 본 줄의 정렬 열쇠(화면 순서 sort_order, id)"라서, 그 뒤의 줄부터 이어 주므로 그런 일이 없습니다.
커서 글은 화면이 뜻을 알 필요가 없도록 base64 로 감쌉니다(받은 그대로 돌려보내기만 하면 됨).
"""

import base64
import binascii
import json
from collections.abc import Callable


class BadCursor(Exception):
    """망가졌거나 다른 목록의 커서. 라우터가 400 으로 바꿉니다."""


def encode_cursor(key: tuple) -> str:
    raw = json.dumps(list(key), ensure_ascii=False, separators=(",", ":")).encode()
    return base64.urlsafe_b64encode(raw).decode().rstrip("=")


def decode_cursor(cursor: str) -> tuple:
    try:
        raw = base64.urlsafe_b64decode(cursor + "=" * (-len(cursor) % 4))
        key = json.loads(raw)
    except (binascii.Error, ValueError, UnicodeDecodeError) as error:
        raise BadCursor() from error
    if not (isinstance(key, list) and len(key) == 2 and isinstance(key[0], int) and isinstance(key[1], str)):
        raise BadCursor()
    return tuple(key)


def sort_key(row: dict, id_field: str) -> tuple[int, str]:
    """정렬 열쇠: 화면 순서, 같으면 id. id 가 겹치지 않으므로 줄마다 하나뿐입니다."""
    return (int(row.get("sort_order") or 0), str(row[id_field]))


def paginate(rows: list[dict], id_field: str, cursor: str | None, limit: int) -> dict:
    """{"items": 이번 쪽, "total": 거른 뒤 전체 수, "next_cursor": 다음 쪽 커서 또는 None(마지막 쪽)}"""
    key: Callable[[dict], tuple] = lambda row: sort_key(row, id_field)  # noqa: E731
    ordered = sorted(rows, key=key)
    if cursor:
        after = decode_cursor(cursor)
        ordered_after = [r for r in ordered if key(r) > after]
    else:
        ordered_after = ordered
    items = ordered_after[:limit]
    has_more = len(ordered_after) > limit
    return {
        "items": items,
        "total": len(rows),
        "next_cursor": encode_cursor(key(items[-1])) if has_more and items else None,
    }
