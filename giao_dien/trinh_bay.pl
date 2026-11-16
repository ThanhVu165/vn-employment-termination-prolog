:- encoding(utf8).
/*  trinh_bay.pl — SẮP XẾP KẾT QUẢ CHO TRANG WEB

    Nhận kết quả của ket_qua_tu_van/2 (prolog/tu_van.pl) và các cây của
    giai_thich.pl, xếp lại thành đúng những gì trang web vẽ:
      - một dòng kết luận;
      - bảng so sánh các phương án hợp pháp (căn cứ, báo trước, trợ cấp);
      - nghĩa vụ giống nhau ở mọi phương án, hiện một lần;
      - phương án bị loại kèm lý do;
      - con đường không áp dụng (người dùng chưa nêu sự việc nào của nó);
      - cây suy diễn, trong đó nhánh phủ định đã thỏa được tóm tắt một dòng.

    Tệp này không có luật nghiệp vụ và không sửa kết luận nào: mọi kết luận
    đến từ prolog/luat.pl. Mọi câu chữ trang web hiện đều sinh ở đây hoặc ở
    prolog/dien_giai.pl, để JavaScript không phải tự đặt câu.
*/

% ket_qua_web(+NV, -JSON)
ket_qua_web(NV, json([ trang_thai = xong,
                       ket_luan = KetLuan,
                       bang = json([cot = Cot, hang = Hang]),
                       nghia_vu_chung = json([tieu_de = 'Nghĩa vụ chung cho mọi phương án hợp pháp',
                                              muc = ChungJSON]),
                       luu_y = LuuY,
                       bi_loai = json([tieu_de = 'Bị loại', muc = BiLoai]),
                       khong_ap_dung = KhongApDung,
                       nhan = json([ hop_phap = 'Hợp pháp',
                                     xem_cay = 'Xem cây suy diễn',
                                     ly_do = 'Lý do' ]),
                       loi_nhac = Nhac ])) :-
    ket_qua_tu_van(NV, KetQua),
    % Phương án hợp pháp
    findall(PA-Cay,
            ( member(duong(_, HopLe, _), KetQua),
              member(hop_le(PA, _, _, Cay), HopLe) ),
            CacHopLe),
    maplist(chi_tiet_hang(NV), CacHopLe, ChiTiet),
    nghia_vu_chung(ChiTiet, Chung),
    maplist(o_json, Chung, ChungJSON),
    maplist(hang_json(Chung), ChiTiet, Hang),
    cot_bang(Cot),
    findall(L, ( member(PA-_, CacHopLe), luu_y(PA, L) ), LuuY0),
    list_to_set(LuuY0, LuuY),
    % Bị loại và không áp dụng
    findall(Loai, ( member(duong(_, _, BL), KetQua),
                    member(B, BL),
                    phan_loai_bi_loai(B, Loai) ),
            DaPhanLoai),
    findall(J, ( member(B, DaPhanLoai), B = bi_loai(_, _, _, _), bi_loai_json(B, J) ),
            BiLoai),
    findall(Ten, member(khong_ap_dung(Ten), DaPhanLoai), TenKhongApDung),
    khong_ap_dung_json(TenKhongApDung, KhongApDung),
    length(Hang, SoHopPhap),
    cau_ket_luan(SoHopPhap, NV, KetLuan),
    loi_nhac_chung(Nhac).

cot_bang(['Phương án', 'Căn cứ', 'Báo trước', 'Trợ cấp']).

cau_ket_luan(0, NV, Cau) :- !,
    format(atom(Cau), 'Không có phương án hợp pháp nào cho ~w', [NV]).
cau_ket_luan(So, NV, Cau) :-
    format(atom(Cau), '~d phương án hợp pháp cho ~w', [So, NV]).

/* ------------------------------------------------------------------
   Một hàng của bảng so sánh
   o(Cau, DanhSachMa): một ô hoặc một nghĩa vụ, kèm mã luật làm căn cứ
   ------------------------------------------------------------------ */

% chi_tiet_hang(+NV, +PA-Cay, -hang(Ten, [OCanCu, OBaoTruoc, OTroCap], Khac, Cay))
chi_tiet_hang(NV, PA-Cay, hang(Ten, [OCanCu, OBaoTruoc, OTroCap], Khac, CayTatCa)) :-
    Cay = [CayPA|_],
    ten_hang(PA, Ten),
    o_can_cu(PA, CayPA, OCanCu),
    o_bao_truoc(NV, PA, OBaoTruoc),
    % Cây của điều kiện trợ cấp đã có sẵn trong Cay (do tu_van.pl gom).
    o_tro_cap(NV, PA, OTroCap, _),
    findall(o(Cau, Ma),
            ( chung_minh(nghia_vu(NV, PA, X), C),
              X \= bao_truoc(_, _), X \= tro_cap(_),
              ten_nghia_vu(X, Cau),
              ma_trong_cay(C, Ma) ),
            Khac),
    CayTatCa = Cay.

% Tên hàng: tên ngắn cho cột "Phương án" (để không xuống dòng) và tên đầy đủ
% cho tiêu đề cây suy diễn.
ten_hang(PA, ten(Ngan, DayDu)) :-
    functor(PA, Duong, _),
    ten_ngan_con_duong(Duong, Ngan),
    ten_phuong_an(PA, DayDu).

ten_ngan_con_duong(don_phuong, 'Đơn phương').
ten_ngan_con_duong(sa_thai, 'Sa thải').
ten_ngan_con_duong(cho_thoi_viec, 'Cho thôi việc').

% Ô "Căn cứ": đúng sự việc hoặc hành vi cụ thể của phương án này (lấy từ dữ
% kiện đã dùng trong cây chứng minh), kèm mã luật và điều khoản. Không in tên
% ngắn của cả nhóm luật.
o_can_cu(PA, CayPA, o(Cau, Ma)) :-
    ma_can_cu(CayPA, Ma),
    can_cu_cu_the(PA, CayPA, CuThe),
    (   Ma = [M]
    ->  nguon(M, Nguon),
        format(atom(Cau), '~w (~w)', [CuThe, Nguon])
    ;   Cau = CuThe
    ).

% Sự việc đầu tiên được dùng để chứng minh căn cứ.
can_cu_cu_the(_, nut(_, _, _, [CayCanCu|_]), CuThe) :-
    su_viec_dau_tien(CayCanCu, SuViec), !,
    ten_su_viec_cu_the(SuViec, CuThe).
can_cu_cu_the(PA, _, CuThe) :-
    ten_phuong_an(PA, CuThe).

su_viec_dau_tien(nut(thoa, su_viec(_, SuViec), _, _), SuViec) :- !.
su_viec_dau_tien(nut(thoa, _, _, Con), SuViec) :-
    member(N, Con),
    su_viec_dau_tien(N, SuViec), !.

% Hành vi kỷ luật là một tên đơn: viết hoa chữ đầu ("Tiết lộ bí mật kinh
% doanh"); sự việc khác dùng câu của ten_su_viec/2.
ten_su_viec_cu_the(SuViec, CuThe) :-
    atom(SuViec),
    hanh_vi_ky_luat(SuViec),
    ten(SuViec, Ten), !,
    viet_hoa_chu_dau(Ten, CuThe).
ten_su_viec_cu_the(SuViec, CuThe) :-
    ten_su_viec(SuViec, CuThe).

hanh_vi_ky_luat(HanhVi) :- hanh_vi_khoan_1(HanhVi).
hanh_vi_ky_luat(HanhVi) :- hanh_vi_khoan_2(HanhVi).
hanh_vi_ky_luat(quay_roi_tinh_duc).

viet_hoa_chu_dau(Chu, Hoa) :-
    sub_atom(Chu, 0, 1, Sau, Dau),
    sub_atom(Chu, 1, Sau, 0, Duoi),
    upcase_atom(Dau, DauHoa),
    atom_concat(DauHoa, Duoi, Hoa).

o_bao_truoc(NV, PA, o(Cau, Ma)) :-
    findall(X-C, ( X = bao_truoc(_, _), chung_minh(nghia_vu(NV, PA, X), C) ), Cap),
    (   Cap = [X-C|_]
    ->  ten_nghia_vu(X, Cau),
        ma_trong_cay(C, Ma)
    ;   Cau = 'Không có thời hạn báo trước',
        Ma = []
    ).

% Trợ cấp: có mức; hoặc đủ điều kiện nhưng thiếu dữ kiện để tính; hoặc không
% đủ điều kiện (kèm điều kiện đầu tiên thất bại).
o_tro_cap(NV, PA, o(Cau, Ma), []) :-
    chung_minh(nghia_vu(NV, PA, tro_cap(TC)), C), !,
    ten_tro_cap(TC, Cau),
    ma_trong_cay(C, Ma).
o_tro_cap(NV, PA, o(Cau, Ma), [CayDK]) :-
    dieu_kien_tro_cap(PA, NV, DieuKien, TenTroCap), !,
    (   chung_minh(DieuKien, CayDK)
    ->  ma_trong_cay(CayDK, Ma),
        format(atom(Cau), 'Đủ điều kiện hưởng ~w nhưng chưa tính được mức, vì chưa nhập số tháng đã tham gia bảo hiểm thất nghiệp', [TenTroCap])
    ;   that_bai(DieuKien, CayDK),
        ly_do_that_bai(CayDK, LyDo),
        findall(M, ( member(ly_do(_, Ms), LyDo), member(M, Ms) ), Ma0),
        ma_menh_de(CayDK, MaMenhDe),
        append(Ma0, MaMenhDe, Ma1),
        list_to_set(Ma1, Ma),
        findall(C, member(ly_do(C, _), LyDo), Caus),
        atomic_list_concat(Caus, '; ', Gop),
        format(atom(Cau), 'Không có ~w. ~w', [TenTroCap, Gop])
    ).
o_tro_cap(_, _, o('Bảng luật không đặt trợ cấp cho phương án này', []), []).

% Nghĩa vụ có mặt ở mọi phương án hợp pháp.
nghia_vu_chung([], []).
nghia_vu_chung([hang(_, _, Khac, _)|ConLai], Chung) :-
    include(co_o_moi_hang(ConLai), Khac, Chung).

co_o_moi_hang(CacHang, O) :-
    forall(member(hang(_, _, Khac, _), CacHang), memberchk(O, Khac)).

hang_json(Chung, hang(ten(Ngan, DayDu), CacO, Khac, Cay),
          json([ten = Ngan, ten_day_du = DayDu, o = OJSON, khac = KhacJSON, cay = CayJSON])) :-
    maplist(o_json, CacO, OJSON),
    subtract(Khac, Chung, Rieng),
    maplist(o_json, Rieng, KhacJSON),
    cac_cay_web(Cay, CayJSON).

o_json(o(Cau, Ma), json([noi_dung = Cau, luat = Luat])) :-
    maplist(ma_json, Ma, Luat).

ma_json(Ma, json([ma = MaHoa, ten = Ten, nguon = Nguon])) :-
    upcase_atom(Ma, MaHoa),
    tieu_de(Ma, Ten),
    nguon(Ma, Nguon).

/* ------------------------------------------------------------------
   Bị loại và không áp dụng
   Việc phân loại do phan_loai_bi_loai/2 trong prolog/tu_van.pl làm, dùng
   chung với bản dòng lệnh; ở đây chỉ đổi sang JSON.
   ------------------------------------------------------------------ */

bi_loai_json(bi_loai(Ten, TinhTrang, LyDo, Hien),
             json([ ten = Ten, tinh_trang = TinhTrang,
                    ly_do = LyDoJSON, cay = CayJSON ])) :-
    maplist(ly_do_json, LyDo, LyDoJSON),
    maplist(hien_web(khong), Hien, CayJSON).

khong_ap_dung_json([], @(null)) :- !.
khong_ap_dung_json(CacTen, json([tieu_de = 'Không áp dụng', noi_dung = Cau])) :-
    atomic_list_concat(CacTen, '; ', Noi),
    format(atom(Cau), '~w. Tình huống chưa nêu sự việc nào thuộc con đường này.', [Noi]).

ly_do_json(ly_do(Cau, Ma), json([noi_dung = Cau, luat = Luat])) :-
    maplist(ma_json, Ma, Luat).

/* ------------------------------------------------------------------
   Cây suy diễn cho trang web
   Mỗi nút: nhan, kieu (thoa | that_bai | xam), dau, luat, tom_tat, thu_gon, con
   ------------------------------------------------------------------ */

cac_cay_web(Cay, JSON) :-
    maplist(cay_hien_thi, Cay, HienLong),
    append(HienLong, Hien),
    maplist(hien_web(khong), Hien, JSON).

% hien_web(+TrongNhanhXam, +Hien, -JSON)
% Nhánh phủ định đã thỏa: nút "thỏa" mà mọi con đều thất bại. Tóm tắt thành
% một dòng; các trường hợp đã kiểm tra hiện màu xám khi bung ra.
% Chỉ một trường hợp và nó là một dữ kiện đơn: viết thành một dòng, không cần
% tóm tắt hay bung ra.
hien_web(khong, hien(thoa, Cau0, Ma, [hien(that_bai, CauCon, _, [])]), JSON) :- !,
    (   sub_atom(Cau0, 0, _, _, 'Không có điều sau: ')
    ->  format(atom(Cau), 'Không phải trường hợp: ~w', [CauCon])
    ;   Cau = Cau0
    ),
    nut_json(Cau, thoa, '✓', Ma, @(null), @(false), [], JSON).
hien_web(khong, hien(thoa, Cau, Ma, Con), JSON) :-
    Con \== [],
    forall(member(hien(TT, _, _, _), Con), TT == that_bai), !,
    cac_truong_hop(Con, TruongHop),
    length(TruongHop, So),
    format(atom(TomTat), 'Đã kiểm tra ~d trường hợp, không trường hợp nào áp dụng', [So]),
    maplist(hien_web(co), TruongHop, ConJSON),
    nut_json(Cau, thoa, '✓', Ma, TomTat, @(true), ConJSON, JSON).
hien_web(khong, hien(TT, Cau, Ma, Con), JSON) :-
    (   TT == thoa -> Dau = '✓' ; Dau = '✗' ),
    maplist(hien_web(khong), Con, ConJSON),
    nut_json(Cau, TT, Dau, Ma, @(null), @(false), ConJSON, JSON).
hien_web(co, hien(TT, Cau, Ma, Con), JSON) :-
    (   TT == thoa -> Dau = '✓' ; Dau = '–' ),
    maplist(hien_web(co), Con, ConJSON),
    nut_json(Cau, xam, Dau, Ma, @(null), @(false), ConJSON, JSON).

% Bỏ dòng gom ở giữa (ví dụ "Thuộc trường hợp bị cấm") để đếm đúng số trường hợp.
cac_truong_hop([hien(that_bai, _, _, Con)], Con) :-
    Con \== [], !.
cac_truong_hop(Con, Con).

nut_json(Cau, Kieu, Dau, Ma, TomTat, ThuGon, Con,
         json([ nhan = Cau, kieu = Kieu, dau = Dau, luat = Luat,
                tom_tat = TomTat, thu_gon = ThuGon, con = Con ])) :-
    (   la_ma_luat(Ma) -> ma_json(Ma, Luat) ; Luat = @(null) ).
