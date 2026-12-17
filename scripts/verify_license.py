#!/usr/bin/env python3
"""
HACKMO PaperPure OS — Zero-Dependency Offline Ed25519 Activation Verifier
Pure Python 3 RFC 8032 Ed25519 implementation (works on macOS, Linux, Windows with ZERO pip/OpenSSL deps).

License format:
    HACKMO-PP1.<base64url(payload)>.<base64url(sig64)>
Payload format:
    PP1|<DEVICE_ID>|<TIER>|<ISSUED_YYYYMMDD>|<EXP_YYYYMMDD_OR_PERM>|<NOTE_ID>
"""

import base64
import datetime
import hashlib
import json
import sys

# Embedded official HACKMO PaperPure OS Ed25519 public key (32 bytes, hex)
PUBLIC_KEY_HEX = "4c35f43789f122f52036c89aabcf378d8db0999fe34b6e1043d0e03a28ea5a82"

# --- Pure-Python RFC 8032 Ed25519 Verification ---
_Q = 2**255 - 19
_L = 2**252 + 27742317777372353535851937790883648493
_D = (-121665 * pow(121666, _Q - 2, _Q)) % _Q
_I = pow(2, (_Q - 1) // 4, _Q)


def _xrecover(y: int) -> int:
    xx = (y * y - 1) * pow(_D * y * y + 1, _Q - 2, _Q) % _Q
    x = pow(xx, (_Q + 3) // 8, _Q)
    if (x * x - xx) % _Q != 0:
        x = (x * _I) % _Q
    if (x * x - xx) % _Q != 0:
        raise ValueError("Invalid Ed25519 point")
    if x & 1:
        x = _Q - x
    return x


_BY = (4 * pow(5, _Q - 2, _Q)) % _Q
_BX = _xrecover(_BY)
_B = (_BX % _Q, _BY % _Q, 1, (_BX * _BY) % _Q)


def _point_add(p1, p2):
    x1, y1, z1, t1 = p1
    x2, y2, z2, t2 = p2
    a = ((y1 - x1) * (y2 - x2)) % _Q
    b = ((y1 + x1) * (y2 + x2)) % _Q
    c = (t1 * 2 * _D * t2) % _Q
    d = (z1 * 2 * z2) % _Q
    e = (b - a) % _Q
    f = (d - c) % _Q
    g = (d + c) % _Q
    h = (b + a) % _Q
    return (e * f % _Q, g * h % _Q, f * g % _Q, e * h % _Q)


def _point_mul(s: int, p):
    q = (0, 1, 1, 0)
    while s > 0:
        if s & 1:
            q = _point_add(q, p)
        p = _point_add(p, p)
        s >>= 1
    return q


def _decode_point(b: bytes):
    if len(b) != 32:
        raise ValueError("Invalid point length")
    y = int.from_bytes(b, "little")
    sign = y >> 255
    y &= (1 << 255) - 1
    if y >= _Q:
        raise ValueError("Point y out of range")
    x = _xrecover(y)
    if (x & 1) != sign:
        x = _Q - x
    return (x, y, 1, (x * y) % _Q)


def _point_eq(p1, p2) -> bool:
    x1, y1, z1, _ = p1
    x2, y2, z2, _ = p2
    return (x1 * z2 - x2 * z1) % _Q == 0 and (y1 * z2 - y2 * z1) % _Q == 0


def ed25519_verify(pub_bytes: bytes, msg: bytes, sig: bytes) -> bool:
    if len(pub_bytes) != 32 or len(sig) != 64:
        return False
    try:
        r_bytes = sig[:32]
        s = int.from_bytes(sig[32:], "little")
        if s >= _L:
            return False
        a_pt = _decode_point(pub_bytes)
        r_pt = _decode_point(r_bytes)
        h = int.from_bytes(hashlib.sha512(r_bytes + pub_bytes + msg).digest(), "little") % _L
        lhs = _point_mul(s, _B)
        rhs = _point_add(r_pt, _point_mul(h, a_pt))
        return _point_eq(lhs, rhs)
    except Exception:
        return False


def b64url_decode(s: str) -> bytes:
    pad = "=" * ((4 - len(s) % 4) % 4)
    return base64.urlsafe_b64decode(s + pad)


def compute_device_id(soc_serial: str, emmc_cid: str) -> str:
    raw = f"RM12A-HW-V1:{soc_serial.strip().lower()}:{emmc_cid.strip().lower()}"
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest().upper()
    return f"RM12A-{digest[0:4]}-{digest[4:8]}-{digest[8:12]}"


def verify_license_token(token: str, expected_device_id: str = "", check_expiry: bool = True) -> dict:
    token = token.strip()
    parts = token.split(".")
    if len(parts) != 3 or parts[0] != "HACKMO-PP1":
        return {"valid": False, "code": "BAD_FORMAT", "message": "激活码格式无效（应以 HACKMO-PP1. 开头）"}
    try:
        payload_bytes = b64url_decode(parts[1])
        sig_bytes = b64url_decode(parts[2])
        payload_str = payload_bytes.decode("utf-8")
    except Exception:
        return {"valid": False, "code": "BAD_ENCODING", "message": "激活码编码损坏"}

    pub_bytes = bytes.fromhex(PUBLIC_KEY_HEX)
    if not ed25519_verify(pub_bytes, payload_bytes, sig_bytes):
        return {"valid": False, "code": "INVALID_SIGNATURE", "message": "激活码数字签名校验失败（伪造或已篡改）"}

    fields = payload_str.split("|")
    if len(fields) != 6 or fields[0] != "PP1":
        return {"valid": False, "code": "BAD_PAYLOAD", "message": "激活码载荷结构非法"}

    _, dev_id, tier, issued, exp, note_id = fields
    if expected_device_id and dev_id.upper() != expected_device_id.strip().upper():
        return {
            "valid": False,
            "code": "DEVICE_MISMATCH",
            "message": f"激活码绑定设备为 {dev_id}，与当前平板 {expected_device_id} 不匹配",
            "license_device_id": dev_id,
        }

    if check_expiry and exp != "PERM":
        try:
            exp_dt = datetime.datetime.strptime(exp, "%Y%m%d").date()
            today = datetime.date.today()
            if today > exp_dt:
                return {
                    "valid": False,
                    "code": "EXPIRED",
                    "message": f"内测授权已于 {exp_dt.isoformat()} 到期，请联系作者续期或升级正式版",
                    "device_id": dev_id,
                    "tier": tier,
                    "expires": exp,
                }
        except ValueError:
            return {"valid": False, "code": "BAD_EXPIRY", "message": "授权到期字段格式错误"}

    return {
        "valid": True,
        "code": "OK",
        "device_id": dev_id,
        "tier": tier,
        "issued": issued,
        "expires": exp,
        "note_id": note_id,
        "message": f"离线 Ed25519 授权验证通过（设备 {dev_id} · 版本 {tier} · 有效期 {exp}）",
    }


def main() -> int:
    if len(sys.argv) < 2:
        print("Usage: verify_license.py <LICENSE_KEY_OR_FILE> [EXPECTED_DEVICE_ID] [--json]", file=sys.stderr)
        return 2
    arg = sys.argv[1]
    expected_dev = ""
    as_json = "--json" in sys.argv[2:]
    for a in sys.argv[2:]:
        if not a.startswith("--") and not expected_dev:
            expected_dev = a

    if not arg.startswith("HACKMO-PP1."):
        try:
            with open(arg, "r", encoding="utf-8") as f:
                arg = f.read().strip()
        except OSError:
            pass

    res = verify_license_token(arg, expected_dev)
    if as_json:
        print(json.dumps(res, ensure_ascii=False, indent=2))
    else:
        print(f"[{'PASS' if res['valid'] else 'FAIL'}] {res['code']}: {res['message']}")
    return 0 if res["valid"] else 1


if __name__ == "__main__":
    sys.exit(main())
