:- encoding(utf8).
/*  tu_van.pl — TỔNG HỢP KẾT QUẢ TƯ VẤN

    Gom lời giải của tệp luật thành một kết quả để in ra dòng lệnh
    (tu_van/1) hoặc đưa cho giao diện web (giao_dien/cau_noi.pl).
    Tệp này chỉ hỏi tệp luật và sắp xếp câu trả lời, không tự kết luận.
*/

% con_duong(?Ma, ?MauPhuongAn): ba con đường chấm dứt của plan.
con_duong(don_phuong,    don_phuong(_)).
con_duong(sa_thai,       sa_thai(_)).
con_duong(cho_thoi_viec, cho_thoi_viec(_)).

% co_so(+NV, ?PhuongAn): phương án có căn cứ ban đầu (chưa xét điều kiện khác).
% Dùng để liệt kê từng phương án bị loại thay vì chỉ nói "không có".
co_so(NV, don_phuong(CanCu))    :- can_cu_don_phuong(NV, CanCu).
co_so(NV, sa_thai(HanhVi))      :- hanh_vi_sa_thai(NV, HanhVi).
co_so(NV, cho_thoi_viec(CanCu)) :- can_cu_thoi_viec(NV, CanCu).

% luu_y(+PhuongAn, -Cau): lời nhắc về việc hệ thống không kiểm tra được
% (plan mục 10).
luu_y(sa_thai(_), 'Sa thải còn phải họp xử lý kỷ luật đúng trình tự (Điều 122). Hệ thống chỉ nhắc, không kiểm tra thủ tục này.').

loi_nhac_chung('Hệ thống chỉ khuyến nghị và giải thích, phục vụ học tập. Quyết định thuộc về con người và kết quả không thay cho tư vấn của luật sư.').

/* ------------------------------------------------------------------
   Kết quả tư vấn
   ------------------------------------------------------------------ */

% ket_qua_tu_van(+NV, -KetQua)
%   KetQua = danh sách duong(MaConDuong, CacHopLe, CacBiLoai)
%   CacHopLe = [hop_le(PhuongAn, CacNghiaVu, CacLuuY, CacCay)]
%   CacBiLoai = [bi_loai(PhuongAn, CacLyDo, Cay)]
ket_qua_tu_van(NV, KetQua) :-
    findall(duong(Ma, HopLe, BiLoai),
            ( con_duong(Ma, Mau),
              cac_hop_le(NV, Mau, HopLe),
              cac_bi_loai(NV, Mau, HopLe, BiLoai) ),
            KetQua).

cac_hop_le(NV, Mau, HopLe) :-
    findall(Mau, phuong_an(NV, Mau), PA0),
    list_to_set(PA0, PAs),
    maplist(chi_tiet_hop_le(NV), PAs, HopLe).

chi_tiet_hop_le(NV, PA, hop_le(PA, NghiaVu, LuuY, [CayPA|CayNV])) :-
    once(chung_minh(phuong_an(NV, PA), CayPA)),
    cac_nghia_vu(NV, PA, NghiaVu, CayNV),
    findall(L, luu_y(PA, L), LuuY).

% Phương án bị loại: có căn cứ ban đầu nhưng không hợp pháp; nếu con đường
% không có căn cứ nào và cũng không có phương án hợp lệ thì loại cả con đường.
cac_bi_loai(NV, Mau, HopLe, BiLoai) :-
    findall(Mau, ( co_so(NV, Mau), \+ phuong_an(NV, Mau) ), UngVien0),
    list_to_set(UngVien0, UngVien),
    (   UngVien == [], HopLe == []
    ->  chi_tiet_bi_loai(NV, Mau, BL),
        BiLoai = [BL]
    ;   maplist(chi_tiet_bi_loai(NV), UngVien, BiLoai)
    ).

chi_tiet_bi_loai(NV, PA, bi_loai(PA, LyDo, Cay)) :-
    that_bai(phuong_an(NV, PA), Cay),
    ly_do_that_bai(Cay, LyDo).

/* ------------------------------------------------------------------
   Phân loại phương án không hợp pháp thành ba loại, dùng chung cho dòng
   lệnh và trang web:
     bi_loai(Ten, TinhTrang, LyDo, CacCay)  đã nêu sự việc. Nhãn phân biệt
                                          dữ kiện thiếu, hết thời hiệu,
                                          luật chặn và căn cứ chưa đủ.
     khong_ap_dung(Ten)                     chưa nêu sự việc nào của con đường
   CacCay là danh sách hien(...) (xem giai_thich.pl).
   ------------------------------------------------------------------ */

% phan_loai_bi_loai(+bi_loai(PA, LyDo, Cay), -Loai)
% Có căn cứ nhưng bị luật chặn.
phan_loai_bi_loai(bi_loai(PA, LyDo, Cay), bi_loai(Ten, TinhTrang, LyDo, Hien)) :-
    PA =.. [_, DoiSo],
    nonvar(DoiSo), !,
    ten_phuong_an(PA, Ten),
    nhan_bi_loai(Cay, TinhTrang),
    cay_hien_thi(Cay, Hien).
% Con đường không có căn cứ nào: xem người dùng có nêu sự việc nào được một
% luật của con đường này dùng tới không.
phan_loai_bi_loai(bi_loai(PA, _, Cay), Loai) :-
    functor(PA, Duong, _),
    ten_con_duong(Duong, Ten),
    menh_de_can_cu(Cay, MenhDe),
    include(menh_de_lien_quan, MenhDe, LienQuan),
    (   LienQuan == []
    ->  Loai = khong_ap_dung(Ten)
    ;   findall(L, ( member(MD, LienQuan),
                     ly_do_menh_de(MD, '-', L0),
                     them_ma_menh_de(MD, L0, L) ),
                LyDo0),
        list_to_set(LyDo0, LyDo),
        maplist(hien_menh_de_that_bai, LienQuan, HienLong),
        append(HienLong, Hien),
        Loai = bi_loai(Ten, 'Sự việc đã nêu chưa đủ điều kiện làm căn cứ', LyDo, Hien)
    ).

nhan_bi_loai(nut(_, phuong_an(NV, sa_thai(HanhVi)), _, _), Nhan) :-
    \+ con_thoi_hieu(NV, HanhVi), !,
    (   ngay_xay_ra(NV, HanhVi, _)
    ->  Nhan = 'Đã hết thời hiệu xử lý kỷ luật'
    ;   Nhan = 'Thiếu dữ kiện về thời điểm xảy ra hành vi'
    ).
nhan_bi_loai(_, 'Có căn cứ nhưng bị luật chặn').

% menh_de_can_cu(+CayPhuongAnThatBai, -CacMenhDe): các mệnh đề của mục tiêu
% "có căn cứ" (điều kiện đầu tiên của phương án) đã thất bại.
menh_de_can_cu(nut(that_bai, _, muc_tieu, [nut(that_bai, _, _, [CoSo|_])|_]), MenhDe) :-
    CoSo = nut(that_bai, _, muc_tieu, MenhDe), !.
menh_de_can_cu(_, []).

% Một mệnh đề "liên quan" khi nó đã dùng tới một sự việc người dùng nêu, và
% hỏng ở một điều kiện thật chứ không phải vì sự việc đó không thuộc bảng
% của luật này.
menh_de_lien_quan(nut(that_bai, _, _, Con)) :-
    member(N, Con),
    co_su_viec_thoa(N), !,
    member(Hong, Con),
    Hong = nut(that_bai, _, _, _), !,
    Hong \= nut(that_bai, _, muc_tieu, []).

co_su_viec_thoa(nut(thoa, su_viec(_, _), _, _)) :- !.
co_su_viec_thoa(nut(_, _, _, Con)) :-
    member(N, Con),
    co_su_viec_thoa(N), !.

% ma_menh_de(+CayThatBai, -DanhSachMa): mã của các mệnh đề luật đã thất bại.
ma_menh_de(nut(that_bai, _, muc_tieu, Con), Ma) :- !,
    findall(M, ( member(nut(_, _, M, _), Con), la_ma_luat(M) ), Ma0),
    list_to_set(Ma0, Ma).
ma_menh_de(_, []).

% Lý do chưa dẫn mã luật nào thì dẫn mã của mệnh đề chứa nó.
them_ma_menh_de(nut(_, _, MaMD, _), ly_do(Cau, []), ly_do(Cau, [MaMD])) :-
    la_ma_luat(MaMD), !.
them_ma_menh_de(_, LyDo, LyDo).

/* ------------------------------------------------------------------
   Nghĩa vụ kèm theo một phương án hợp lệ
   nghia_vu_ht(Loai, Cau, DanhSachMa)   Loai = bao_truoc | tro_cap | thanh_toan
   ------------------------------------------------------------------ */

cac_nghia_vu(NV, PA, NghiaVu, Cay) :-
    findall(X-C, chung_minh(nghia_vu(NV, PA, X), C), Cap),
    pairs_keys_values(Cap, Xs, Cay0),
    maplist(nghia_vu_hien_thi, Xs, Cay0, NV0),
    bo_sung_bao_truoc(PA, Xs, NV0, NV1),
    bo_sung_tro_cap(NV, PA, Xs, NV1, NghiaVu, CayThem),
    append(Cay0, CayThem, Cay).

nghia_vu_hien_thi(X, Cay, nghia_vu_ht(Loai, Cau, Ma)) :-
    functor(X, Ten, _),
    loai_nghia_vu(Ten, Loai),
    ten_nghia_vu(X, Cau),
    ma_trong_cay(Cay, Ma).

loai_nghia_vu(bao_truoc, bao_truoc).
loai_nghia_vu(tro_cap, tro_cap).
loai_nghia_vu(thanh_toan_trong, thanh_toan).

% Đơn phương mà tệp luật không cho ra thời hạn báo trước (ví dụ hợp đồng
% không phân loại được): nói rõ là chưa xác định, không im lặng.
bo_sung_bao_truoc(don_phuong(_), Xs, NV0, NV1) :-
    \+ memberchk(bao_truoc(_, _), Xs), !,
    NV1 = [nghia_vu_ht(bao_truoc,
                       'Chưa xác định được thời hạn báo trước: không phân loại được hợp đồng theo nhóm A',
                       []) | NV0].
bo_sung_bao_truoc(_, _, NV, NV).

% Không có lời giải trợ cấp: phân biệt "không đủ điều kiện" với "đủ điều kiện
% nhưng thiếu dữ kiện để tính mức".
bo_sung_tro_cap(_, _, Xs, NV, NV, []) :-
    memberchk(tro_cap(_), Xs), !.
bo_sung_tro_cap(NV, PA, _, NV0, NV1, Cay) :-
    dieu_kien_tro_cap(PA, NV, DieuKien, TenTroCap), !,
    (   chung_minh(DieuKien, CayDK)
    ->  ma_trong_cay(CayDK, Ma),
        format(atom(Cau), 'Đủ điều kiện hưởng ~w nhưng chưa tính được mức: thiếu dữ kiện về thời gian đã tham gia bảo hiểm thất nghiệp', [TenTroCap]),
        Cay = [CayDK]
    ;   that_bai(DieuKien, CayDK),
        ly_do_that_bai(CayDK, LyDo),
        findall(M, ( member(ly_do(_, Ms), LyDo), member(M, Ms) ), Ma0),
        ma_menh_de(CayDK, MaMenhDe),
        append(Ma0, MaMenhDe, Ma1),
        list_to_set(Ma1, Ma),
        findall(C, member(ly_do(C, _), LyDo), Caus),
        atomic_list_concat(Caus, '; ', LyDoGop),
        format(atom(Cau), 'Không có ~w. ~w', [TenTroCap, LyDoGop]),
        Cay = [CayDK]
    ),
    append(NV0, [nghia_vu_ht(tro_cap, Cau, Ma)], NV1).
bo_sung_tro_cap(_, _, _, NV, NV, []).

dieu_kien_tro_cap(don_phuong(CC), NV, duoc_tro_cap_thoi_viec(NV, don_phuong(CC)), 'trợ cấp thôi việc').
dieu_kien_tro_cap(cho_thoi_viec(CC), NV, duoc_tro_cap_mat_viec_lam(NV, cho_thoi_viec(CC)), 'trợ cấp mất việc làm').

/* ------------------------------------------------------------------
   In ra dòng lệnh
   ------------------------------------------------------------------ */

% tu_van(+NV): in mọi phương án hợp pháp, nghĩa vụ kèm theo và các phương án
% bị loại cùng lý do.
tu_van(NV) :-
    ket_qua_tu_van(NV, KetQua),
    format('~n=== TƯ VẤN CHẤM DỨT HỢP ĐỒNG LAO ĐỘNG: ~w ===~n', [NV]),
    findall(H, ( member(duong(_, HopLe, _), KetQua), member(H, HopLe) ), TatCaHopLe),
    findall(B, ( member(duong(_, _, BiLoai), KetQua), member(B, BiLoai) ), TatCaBiLoai),
    length(TatCaHopLe, SoHopLe),
    (   SoHopLe =:= 0
    ->  format('~nKhông có phương án chấm dứt nào hợp pháp với dữ kiện hiện có.~n')
    ;   format('~nCó ~d phương án hợp pháp:~n', [SoHopLe]),
        forall(nth1(I, TatCaHopLe, H), in_hop_le(I, H))
    ),
    maplist(phan_loai_bi_loai, TatCaBiLoai, DaPhanLoai),
    findall(B, ( member(B, DaPhanLoai), B = bi_loai(_, _, _, _) ), BiLoaiThat),
    findall(Ten, member(khong_ap_dung(Ten), DaPhanLoai), KhongApDung),
    (   BiLoaiThat == []
    ->  true
    ;   format('~nPhương án bị loại:~n'),
        forall(member(B, BiLoaiThat), in_bi_loai(B))
    ),
    (   KhongApDung == []
    ->  true
    ;   atomic_list_concat(KhongApDung, '; ', TenKhongApDung),
        format('~nKhông áp dụng: ~w.~n  Tình huống chưa nêu sự việc nào thuộc con đường này.~n',
               [TenKhongApDung])
    ),
    in_da_hoi,
    loi_nhac_chung(Nhac),
    format('~nLưu ý: ~w~n', [Nhac]).

in_hop_le(I, hop_le(PA, NghiaVu, LuuY, [CayPA|_])) :-
    ten_phuong_an(PA, Ten),
    ma_can_cu(CayPA, Ma),
    ten_cac_ma(Ma, TenMa),
    format('~n ~d. ~w~w~n', [I, Ten, TenMa]),
    forall(member(nghia_vu_ht(_, Cau, MaNV), NghiaVu),
           ( ten_cac_ma(MaNV, TenMaNV),
             format('      - ~w~w~n', [Cau, TenMaNV]) )),
    forall(member(L, LuuY), format('      ! ~w~n', [L])).

in_bi_loai(bi_loai(Ten, TinhTrang, LyDo, _)) :-
    format('~n - ~w~n      ~w.~n', [Ten, TinhTrang]),
    forall(member(ly_do(Cau, Ma), LyDo),
           ( ten_cac_ma(Ma, TenMa),
             format('      ~w~w~n', [Cau, TenMa]) )).

in_da_hoi :-
    findall(F-TL, da_hoi(F, TL), DaHoi),
    (   DaHoi == []
    ->  true
    ;   format('~nCâu đã hỏi người dùng:~n'),
        forall(member(F-TL, DaHoi),
               ( hoi_duoc(F, CauHoi), ten_tra_loi(TL, TenTL),
                 format('  - ~w -> ~w~n', [CauHoi, TenTL]) ))
    ).

ten_tra_loi(co, 'có').
ten_tra_loi(khong, 'không').

% ma_can_cu(+CayPhuongAn, -DanhSachMa): mã của luật cho căn cứ, tức điều kiện
% đầu tiên trong cây chứng minh của phương án.
ma_can_cu(nut(_, _, _, [nut(_, _, Ma, _)|_]), [Ma]) :-
    la_ma_luat(Ma), !.
ma_can_cu(_, []).
