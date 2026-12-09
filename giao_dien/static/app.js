/* Trang web chỉ thu dữ kiện và vẽ lại kết quả Prolog trả về.
   Không có luật nghiệp vụ hay ngưỡng số nào trong tệp này: biểu mẫu, câu hỏi,
   dòng kết luận, bảng so sánh, ba trạng thái (hợp pháp, bị loại, không áp
   dụng), nghĩa vụ và cây suy diễn đều do Prolog sinh ra
   (giao_dien/cau_noi.pl và giao_dien/trinh_bay.pl). */
"use strict";

const $ = (id) => document.getElementById(id);

let traLoiCo = [];     // câu hỏi đã trả lời "có"    -> [{mau}]
let traLoiKhong = [];  // câu hỏi đã trả lời "không" -> [{mau}]
let daHoi = [];        // [{noi_dung, tra_loi}]
let cauHoiHienTai = null;
let tinhHuong = null;  // dữ kiện lấy từ biểu mẫu ở lần bấm "Tư vấn" gần nhất
let dangXem = null;    // hàng hoặc mục đang mở cây suy diễn

// Số tầng của cây mở sẵn khi vừa bấm vào một phương án (chỉ là cách hiển thị).
const TANG_MO_SAN = 2;

function tao(the, lop, chu) {
  const e = document.createElement(the);
  if (lop) e.className = lop;
  if (chu !== undefined && chu !== null) e.textContent = chu;
  return e;
}

/* ---------------- Biểu mẫu ---------------- */

function oSo(nhan) {
  const dong = tao("label");
  dong.append(tao("span", "", nhan));
  const o = tao("input");
  o.type = "number";
  o.min = "0";
  o.step = "1";
  dong.append(o);
  return { dong, o };
}

// Một mục chọn được (ô tròn hoặc ô vuông), có thể kèm ô nhập số.
function veMuc(muc, kieuO, tenNhom) {
  const hang = tao("div", "muc");
  if (muc.mau) hang.dataset.mau = muc.mau;
  if (muc.mau_phu_dinh) hang.dataset.mauPhuDinh = JSON.stringify(muc.mau_phu_dinh);
  const l = tao("label");
  const o = tao("input");
  o.type = kieuO;
  o.name = tenNhom;
  o.className = "chon";
  l.append(o, tao("span", "", muc.nhan));
  hang.append(l);
  if (muc.ghi_chu) hang.append(tao("p", "mo ghi-chu-muc", muc.ghi_chu));
  const them = tao("div", "tham-so");
  (muc.tham_so || []).forEach((nhan) => {
    const { dong, o: oThamSo } = oSo(nhan);
    oThamSo.className = "tham-so-o";
    them.append(dong);
  });
  (muc.phu || []).forEach((phu) => {
    const { dong, o: oPhu } = oSo(phu.nhan);
    oPhu.className = "phu-o";
    oPhu.dataset.mau = phu.mau;
    them.append(dong);
  });
  if (them.children.length) {
    them.hidden = true;
    hang.append(them);
  }
  return hang;
}

function veNhom(nhom, soThuTu) {
  const laBaTrangThai = nhom.kieu === "ba_trang_thai";
  const hop = tao(laBaTrangThai ? "details" : "section", "nhom");
  hop.dataset.kieu = nhom.kieu;
  hop.dataset.tieuDe = nhom.tieu_de;
  hop.append(tao(laBaTrangThai ? "summary" : "h3", "", nhom.tieu_de));
  if (nhom.ghi_chu) hop.append(tao("p", "mo", nhom.ghi_chu));

  if (nhom.kieu === "chon_duong") {
    // Chọn con đường trước, rồi mới hiện sự việc của con đường đó.
    nhom.duong.forEach((duong, i) => {
      const khoi = tao("div", "duong");
      const l = tao("label");
      const o = tao("input");
      o.type = "checkbox";
      o.className = "chon-duong";
      l.append(o, tao("span", "", duong.ten));
      const suViec = tao("div", "su-viec");
      suViec.hidden = true;
      duong.muc.forEach((muc) => suViec.append(veMuc(muc, "checkbox", `duong-${soThuTu}-${i}`)));
      khoi.append(l, suViec);
      hop.append(khoi);
    });
    return hop;
  }

  nhom.muc.forEach((muc, i) => {
    if (nhom.kieu === "nhap_so") {
      const hang = tao("div", "muc-so");
      const { dong, o } = oSo(muc.nhan);
      o.dataset.mau = muc.mau;
      hang.append(dong);
      hop.append(hang);
    } else if (laBaTrangThai) {
      const hang = tao("div", "ba-trang-thai");
      hang.dataset.mau = muc.mau;
      hang.append(tao("p", "", muc.nhan));
      const chon = tao("div", "ba-lua-chon");
      [["chua_ro", "Chưa rõ"], ["co", "Có"], ["khong", "Không"]].forEach(([gt, chu]) => {
        const l = tao("label");
        const r = tao("input");
        r.type = "radio";
        r.name = `bt-${soThuTu}-${i}`;
        r.value = gt;
        r.defaultChecked = gt === "chua_ro";   // để nút "Nhập lại" đưa về "Chưa rõ"
        r.checked = gt === "chua_ro";
        l.append(r, tao("span", "", chu));
        chon.append(l);
      });
      hang.append(chon);
      hop.append(hang);
    } else if (nhom.kieu === "phu_dinh") {
      hop.append(veMuc(muc, "checkbox", `phu-dinh-${soThuTu}`));
    } else {
      hop.append(veMuc(muc, "radio", `nhom-${soThuTu}`));
    }
  });
  return hop;
}

function capNhatBieuMau() {
  document.querySelectorAll(".duong").forEach((khoi) => {
    khoi.querySelector(".su-viec").hidden = !khoi.querySelector(".chon-duong").checked;
  });
  document.querySelectorAll(".muc").forEach((hang) => {
    const them = hang.querySelector(".tham-so");
    if (them) them.hidden = !hang.querySelector(".chon").checked;
  });
}

async function taiBieuMau() {
  try {
    const tl = await fetch("/api/bieu-mau");
    const bieuMau = await tl.json();
    if (bieuMau.trang_thai === "loi") throw new Error(bieuMau.thong_bao);
    const khung = $("cac-nhom");
    khung.replaceChildren(...bieuMau.nhom.map(veNhom));
    khung.addEventListener("change", capNhatBieuMau);
  } catch (loi) {
    baoLoi("Không tải được biểu mẫu từ Prolog. " + loi.message);
  }
}

// Đọc một mục đã chọn thành dữ kiện "có".
function docMuc(hang, co) {
  const giaTri = [...hang.querySelectorAll(".tham-so-o")].map((o) => o.value);
  if (giaTri.some((v) => v === "")) {
    throw new Error(`Còn ô số chưa nhập ở mục “${hang.querySelector("label span").textContent}”.`);
  }
  co.push({ mau: hang.dataset.mau, gia_tri: giaTri });
  hang.querySelectorAll(".phu-o").forEach((o) => {
    if (o.value !== "") co.push({ mau: o.dataset.mau, gia_tri: [o.value] });
  });
}

function docBieuMau() {
  const co = [];
  const khong = [];
  const phuDinhMacDinh = [];
  for (const hop of document.querySelectorAll(".nhom")) {
    const kieu = hop.dataset.kieu;
    if (kieu === "nhap_so") {
      hop.querySelectorAll("input[type=number]").forEach((o) => {
        if (o.value !== "") co.push({ mau: o.dataset.mau, gia_tri: [o.value] });
      });
    } else if (kieu === "ba_trang_thai") {
      hop.querySelectorAll(".ba-trang-thai").forEach((hang) => {
        const chon = hang.querySelector("input:checked").value;
        if (chon === "co") co.push({ mau: hang.dataset.mau });
        if (chon === "khong") khong.push({ mau: hang.dataset.mau });
      });
    } else if (kieu === "phu_dinh") {
      hop.querySelectorAll(".muc").forEach((hang) => {
        if (hang.querySelector(".chon").checked) {
          phuDinhMacDinh.push(...JSON.parse(hang.dataset.mauPhuDinh));
        }
      });
    } else if (kieu === "chon_duong") {
      hop.querySelectorAll(".duong").forEach((khoi) => {
        if (!khoi.querySelector(".chon-duong").checked) return;
        khoi.querySelectorAll(".muc").forEach((hang) => {
          if (hang.querySelector(".chon").checked) docMuc(hang, co);
        });
      });
    } else {
      const daChon = [...hop.querySelectorAll(".muc")].filter((h) => h.querySelector(".chon").checked);
      if (daChon.length === 0) {
        throw new Error(`Chưa chọn mục nào trong nhóm “${hop.dataset.tieuDe}”.`);
      }
      daChon.forEach((hang) => docMuc(hang, co));
    }
  }
  const daTraLoi = new Set([...co, ...khong].map(({ mau }) => mau));
  for (const mau of phuDinhMacDinh) {
    if (!daTraLoi.has(mau)) khong.push({ mau });
  }
  return { ten: $("ten").value, co, khong };
}

/* ---------------- Gọi Prolog ---------------- */

function baoLoi(chu) {
  $("loi").textContent = chu;
  $("loi").hidden = !chu;
}

async function guiTuVan() {
  const goi = {
    ten: tinhHuong.ten,
    co: tinhHuong.co.concat(traLoiCo),
    khong: tinhHuong.khong.concat(traLoiKhong),
  };
  try {
    const tl = await fetch("/api/tu-van", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(goi),
    });
    const kq = await tl.json();
    if (kq.trang_thai === "loi") {
      $("hoi").hidden = true;
      baoLoi(kq.thong_bao);
    } else if (kq.trang_thai === "can_hoi") {
      hienCauHoi(kq.cau_hoi);
    } else {
      hienKetQua(kq);
    }
  } catch (loi) {
    baoLoi("Không gọi được máy chủ. " + loi.message);
  }
}

function hienCauHoi(cauHoi) {
  cauHoiHienTai = cauHoi;
  dongCay();
  $("thu-tu").textContent = `Câu hỏi thứ ${daHoi.length + 1}`;
  $("cau-hoi").textContent = cauHoi.noi_dung;
  $("hoi").hidden = false;
  $("trong").hidden = true;
  $("ket-qua").hidden = true;
  $("tra-loi-co").focus();
}

function traLoi(co) {
  if (!cauHoiHienTai) return;
  (co ? traLoiCo : traLoiKhong).push({ mau: cauHoiHienTai.mau });
  daHoi.push({ noi_dung: cauHoiHienTai.noi_dung, tra_loi: co ? "có" : "không" });
  cauHoiHienTai = null;
  guiTuVan();
}

/* ---------------- Kết quả ---------------- */

// Gắn nội dung và các mã luật vào một phần tử; bấm mã luật để xem điều khoản.
function themNoiDung(noi, noiDung, cacLuat) {
  noi.append(tao("span", "", noiDung));
  const dieuKhoan = [];
  (cacLuat || []).forEach((luat) => {
    const nut = tao("button", "ma-luat", luat.ma);
    nut.type = "button";
    nut.title = luat.nguon;
    const dk = tao("span", "dieu-khoan", `${luat.ma}. ${luat.ten}. Căn cứ: ${luat.nguon}.`);
    dk.hidden = true;
    nut.addEventListener("click", (suKien) => {
      suKien.stopPropagation();
      dk.hidden = !dk.hidden;
    });
    noi.append(nut);
    dieuKhoan.push(dk);
  });
  noi.append(...dieuKhoan);
}

function veDanhSach(danhSach, cacMuc) {
  danhSach.replaceChildren(...cacMuc.map((muc) => {
    const li = tao("li");
    if (typeof muc === "string") li.textContent = muc;
    else themNoiDung(li, muc.noi_dung, muc.luat);
    return li;
  }));
}

function hienKetQua(kq) {
  $("hoi").hidden = true;
  $("trong").hidden = true;
  $("ket-qua").hidden = false;
  dongCay();

  // Dòng kết luận
  const coPhuongAn = kq.bang.hang.length > 0;
  $("ket-luan").textContent = kq.ket_luan;
  $("ket-luan").className = coPhuongAn ? "ket-luan co" : "ket-luan khong-co";

  // Bảng so sánh: mỗi hàng một phương án hợp pháp
  $("khoi-bang").hidden = !coPhuongAn;
  $("dau-bang").replaceChildren(...kq.bang.cot.map((cot) => tao("th", "", cot)));
  $("than-bang").replaceChildren(...kq.bang.hang.map((hang) => {
    const tr = tao("tr");
    const oTen = tao("td");
    const ten = tao("button", "ten-phuong-an", hang.ten);
    ten.type = "button";
    ten.title = hang.ten_day_du;
    const dongTen = tao("div", "dong-ten");
    dongTen.append(ten, tao("span", "nhan-trang-thai", kq.nhan.hop_phap));
    oTen.append(dongTen);
    if (hang.khac.length) {
      const khac = tao("ul");
      veDanhSach(khac, hang.khac);
      oTen.append(khac);
    }
    tr.append(oTen);
    hang.o.forEach((o) => {
      const td = tao("td");
      themNoiDung(td, o.noi_dung, o.luat);
      tr.append(td);
    });
    tr.addEventListener("click", () => moCay(tr, hang.ten_day_du, hang.cay));
    return tr;
  }));

  // Nghĩa vụ giống nhau ở mọi phương án: hiện một lần
  $("chung").hidden = kq.nghia_vu_chung.muc.length === 0;
  $("tieu-de-chung").textContent = kq.nghia_vu_chung.tieu_de;
  veDanhSach($("ds-chung"), kq.nghia_vu_chung.muc);

  $("luu-y").hidden = kq.luu_y.length === 0;
  veDanhSach($("ds-luu-y"), kq.luu_y);

  // Bị loại
  $("bi-loai").hidden = kq.bi_loai.muc.length === 0;
  $("tieu-de-bi-loai").textContent = kq.bi_loai.tieu_de;
  $("ds-bi-loai").replaceChildren(...kq.bi_loai.muc.map((muc) => {
    const khoi = tao("article", "muc-bi-loai");
    khoi.append(tao("h4", "", muc.ten), tao("p", "tinh-trang", muc.tinh_trang));
    const lyDo = tao("ul");
    veDanhSach(lyDo, muc.ly_do);
    khoi.append(lyDo);
    const xem = tao("button", "nut-phu", kq.nhan.xem_cay);
    xem.type = "button";
    xem.addEventListener("click", () => moCay(khoi, muc.ten, muc.cay));
    khoi.append(xem);
    return khoi;
  }));

  // Không áp dụng: một dòng xám
  const khongApDung = $("khong-ap-dung");
  khongApDung.hidden = !kq.khong_ap_dung;
  if (kq.khong_ap_dung) {
    khongApDung.replaceChildren(
      tao("strong", "", kq.khong_ap_dung.tieu_de + ": "),
      tao("span", "", kq.khong_ap_dung.noi_dung)
    );
  }

  // Câu đã hỏi: thu gọn mặc định
  $("da-hoi").hidden = daHoi.length === 0;
  $("da-hoi").open = false;
  $("tieu-de-da-hoi").textContent = `Câu đã hỏi trong lần tư vấn này (${daHoi.length})`;
  veDanhSach($("ds-da-hoi"), daHoi.map((h) => `${h.noi_dung} Trả lời: ${h.tra_loi}.`));

  $("loi-nhac").textContent = kq.loi_nhac;
}

/* ---------------- Cây suy diễn ---------------- */

function veNut(nut, tang) {
  const li = tao("li");
  const hop = tao("span", "nut-cay " + nut.kieu);
  let con = null;
  if (nut.con.length) {
    const moSan = !nut.thu_gon && tang < TANG_MO_SAN;
    const gap = tao("button", "gap", moSan ? "▾" : "▸");
    gap.type = "button";
    gap.setAttribute("aria-label", "Thu gọn hoặc mở rộng");
    gap.addEventListener("click", () => {
      con.hidden = !con.hidden;
      gap.textContent = con.hidden ? "▸" : "▾";
    });
    hop.append(gap);
    con = tao("ul");
    con.hidden = !moSan;
    nut.con.forEach((n) => con.append(veNut(n, tang + 1)));
  }
  hop.append(tao("span", "dau", nut.dau));
  themNoiDung(hop, nut.nhan, nut.luat ? [nut.luat] : []);
  if (nut.tom_tat) hop.append(tao("span", "tom-tat", nut.tom_tat));
  li.append(hop);
  if (con) li.append(con);
  return li;
}

function moCay(phanTu, ten, cay) {
  if (dangXem) dangXem.classList.remove("dang-xem");
  dangXem = phanTu;
  phanTu.classList.add("dang-xem");
  $("ten-cay").textContent = ten;
  const goc = tao("ul", "cay");
  cay.forEach((nut) => goc.append(veNut(nut, 0)));
  $("cay").replaceChildren(goc);
  $("khung-cay").hidden = false;
}

function dongCay() {
  if (dangXem) dangXem.classList.remove("dang-xem");
  dangXem = null;
  $("khung-cay").hidden = true;
}

/* ---------------- Sự kiện ---------------- */

$("bieu-mau").addEventListener("submit", (suKien) => {
  suKien.preventDefault();
  baoLoi("");
  try {
    tinhHuong = docBieuMau();
  } catch (loi) {
    baoLoi(loi.message);
    return;
  }
  traLoiCo = [];
  traLoiKhong = [];
  daHoi = [];
  guiTuVan();
});

$("lam-lai").addEventListener("click", () => {
  $("bieu-mau").reset();
  capNhatBieuMau();
  baoLoi("");
  dongCay();
  $("hoi").hidden = true;
  $("ket-qua").hidden = true;
  $("trong").hidden = false;
});

$("tra-loi-co").addEventListener("click", () => traLoi(true));
$("tra-loi-khong").addEventListener("click", () => traLoi(false));
$("dong-cay").addEventListener("click", dongCay);

taiBieuMau();
