# -*- coding: utf-8 -*-
"""Lớp Python mỏng giữa trang web và SWI-Prolog.

Việc duy nhất của tệp này: nhận tình huống từ trang web, viết thành dữ kiện
Prolog, gọi SWI-Prolog, trả nguyên văn JSON mà Prolog in ra.
Không có luật nghiệp vụ hay ngưỡng số nào ở đây: mọi luật nằm trong
prolog/luat.pl.

Chạy:  python giao_dien/app.py   rồi mở http://127.0.0.1:5000
"""
import os
import re
import shutil
import subprocess
from pathlib import Path

from flask import Flask, Response, jsonify, request, send_from_directory

THU_MUC = Path(__file__).resolve().parent
CAU_NOI = THU_MUC / "cau_noi.pl"
TINH = THU_MUC / "static"

app = Flask(__name__, static_folder=None)


def tim_swipl():
    """Tìm swipl: biến môi trường SWIPL, rồi PATH, rồi chỗ cài mặc định."""
    ung_vien = [
        os.environ.get("SWIPL"),
        shutil.which("swipl"),
        r"C:\Program Files\swipl\bin\swipl.exe",
    ]
    for duong_dan in ung_vien:
        if duong_dan and Path(duong_dan).exists():
            return duong_dan
    raise RuntimeError(
        "Không tìm thấy SWI-Prolog. Cài SWI-Prolog hoặc đặt biến môi trường "
        "SWIPL trỏ tới swipl.exe."
    )


def goi_prolog(muc_tieu, dau_vao=""):
    """Chạy một mục tiêu trong cau_noi.pl, trả về chuỗi JSON Prolog in ra."""
    ket_qua = subprocess.run(
        [tim_swipl(), "-g", muc_tieu, "-t", "halt", str(CAU_NOI)],
        input=dau_vao.encode("utf-8"),
        capture_output=True,
        timeout=30,
    )
    dau_ra = ket_qua.stdout.decode("utf-8", errors="replace").strip()
    if not dau_ra:
        loi = ket_qua.stderr.decode("utf-8", errors="replace").strip()
        raise RuntimeError(loi or "SWI-Prolog không trả về gì.")
    return dau_ra


# --- Chuyển tình huống thành dữ kiện Prolog -------------------------------

MAU_HOP_LE = re.compile(r"^[a-z][a-z0-9_]*\([a-z0-9_(), {}]*\)$")
TEN_HOP_LE = re.compile(r"^[^\W\d_][\w ]{0,39}$")
SO_HOP_LE = re.compile(r"-?[0-9]+(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?")


def viet_du_kien(mau, gia_tri, ten):
    """Điền tên nhân viên và các số vào một mẫu dữ kiện do Prolog cung cấp."""
    if not isinstance(mau, str) or not MAU_HOP_LE.match(mau):
        raise ValueError("Mẫu dữ kiện không hợp lệ.")
    dong = mau
    for vi_tri, so in enumerate(gia_tri or []):
        # JSON có thể gửi một số nguyên dưới dạng 2.0. Không cắt phần lẻ.
        chuoi_so = str(int(so) if isinstance(so, float) and so.is_integer() else so).strip()
        if not SO_HOP_LE.fullmatch(chuoi_so):
            raise ValueError("Giá trị ô số không hợp lệ.")
        dong = dong.replace("{%d}" % vi_tri, chuoi_so)
    dong = dong.replace("{nv}", "'%s'" % ten)
    if "{" in dong or "}" in dong:
        raise ValueError("Còn ô số chưa nhập.")
    return dong


def viet_tinh_huong(du_lieu):
    ten = " ".join(str(du_lieu.get("ten") or "nhân viên").split())
    if not TEN_HOP_LE.match(ten):
        raise ValueError("Tên nhân viên chỉ gồm chữ, số và dấu cách, tối đa 40 ký tự.")
    cac_dong = []
    for muc in du_lieu.get("co", []):
        cac_dong.append(viet_du_kien(muc.get("mau"), muc.get("gia_tri"), ten) + ".")
    for muc in du_lieu.get("khong", []):
        cac_dong.append("khong(%s)." % viet_du_kien(muc.get("mau"), muc.get("gia_tri"), ten))
    return "\n".join(cac_dong) + "\n"


# --- Đường dẫn ------------------------------------------------------------

@app.get("/")
def trang_chinh():
    return send_from_directory(TINH, "index.html")


@app.get("/static/<path:ten_tep>")
def tep_tinh(ten_tep):
    return send_from_directory(TINH, ten_tep)


@app.get("/api/bieu-mau")
def bieu_mau():
    try:
        return Response(goi_prolog("xuat_bieu_mau"), mimetype="application/json")
    except Exception as loi:  # noqa: BLE001
        return jsonify(trang_thai="loi", thong_bao=str(loi)), 500


@app.post("/api/tu-van")
def tu_van():
    try:
        du_kien = viet_tinh_huong(request.get_json(force=True) or {})
    except (ValueError, TypeError) as loi:
        return jsonify(trang_thai="loi", thong_bao=str(loi)), 400
    try:
        return Response(goi_prolog("tu_van_tu_dau_vao", du_kien), mimetype="application/json")
    except Exception as loi:  # noqa: BLE001
        return jsonify(trang_thai="loi", thong_bao=str(loi)), 500


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=int(os.environ.get("PORT") or "5000"), debug=False)
