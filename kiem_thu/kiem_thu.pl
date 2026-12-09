:- encoding(utf8).
/*  kiem_thu.pl — BẢY KỊCH BẢN Ở MỤC 6 CỦA PLAN (plunit)

    Chạy từ thư mục gốc của đồ án:
        swipl -g run_tests -t halt kiem_thu/kiem_thu.pl
    hoặc bấm đúp chay_kiem_thu.bat.

    Mọi kịch bản chạy ở chế độ tra_loi_san: nếu hệ thống cần hỏi một câu mà
    bài kiểm thử không khai báo câu trả lời thì bài kiểm thử lỗi. Nhờ vậy
    kịch bản 1–5 và 7 chứng minh là không phải hỏi gì thêm, còn kịch bản 6
    chứng minh là hệ thống hỏi đúng những câu còn thiếu.
*/

:- use_module(library(plunit)).
:- ensure_loaded('../prolog/he_thong').

nap(KichBan) :-
    nap_kich_ban(KichBan),
    dat_che_do_hoi(tra_loi_san).

cac_phuong_an(NV, PAs) :-
    findall(PA, phuong_an(NV, PA), PAs).

% ma_ly_do(+Goal, -DanhSachMa): mã luật mà vi_sao_khong nêu cho Goal.
ma_ly_do(Goal, DanhSachMa) :-
    \+ chung_minh(Goal, _),
    that_bai(Goal, Cay),
    ly_do_that_bai(Cay, LyDo),
    findall(Ma, ( member(ly_do(_, Ms), LyDo), member(Ma, Ms) ), Ma0),
    sort(Ma0, DanhSachMa).

% ma_chung_minh(+Goal, -DanhSachMa): mã luật trong cây chứng minh của Goal.
ma_chung_minh(Goal, DanhSachMa) :-
    once(chung_minh(Goal, Cay)),
    ma_trong_cay(Cay, Ma0),
    sort(Ma0, DanhSachMa).

in_ra_chuoi(Goal, Chuoi) :-
    with_output_to(string(Chuoi), Goal).

chua(Chuoi, Doan) :-
    once(sub_string(Chuoi, _, _, _, Doan)).

/* ================================================================== */
:- begin_tests(kich_ban_1_an, [setup(nap(kb1_an))]).
% An bỏ việc 6 ngày làm việc liên tục, không lý do.
% Mong đợi: hai phương án: đơn phương theo B6 (không báo trước, không trợ cấp
% thôi việc) hoặc sa thải theo E4. Chứng minh: quay lui sinh nhiều phương án.

test(hai_phuong_an_theo_thu_tu_quay_lui) :-
    cac_phuong_an(an, PAs),
    PAs == [don_phuong(b6), sa_thai(bo_viec_cong_don)].

test(b6_khong_phai_bao_truoc) :-
    findall(TH, bao_truoc(an, b6, TH), THs),
    THs == [khong_can].

test(b6_khong_co_tro_cap_thoi_viec) :-
    \+ duoc_tro_cap_thoi_viec(an, don_phuong(b6)),
    \+ tro_cap(an, don_phuong(b6), _).

test(sa_thai_dung_luat_e4) :-
    ma_chung_minh(phuong_an(an, sa_thai(bo_viec_cong_don)), Ma),
    memberchk(e4, Ma),
    memberchk(e8, Ma).

test(sa_thai_khong_co_tro_cap) :-
    findall(TC, tro_cap(an, sa_thai(bo_viec_cong_don), TC), TCs),
    TCs == [khong_co].

test(khong_phai_hoi_them) :-
    cac_phuong_an(an, _),
    \+ da_hoi(_, _).

:- end_tests(kich_ban_1_an).

/* ================================================================== */
:- begin_tests(kich_ban_2_chi, [setup(nap(kb2_chi))]).
% Chi thường xuyên không hoàn thành công việc, đang mang thai.
% Mong đợi: có căn cứ B1 nhưng bị C3 chặn, không phương án nào hợp pháp.
% Chứng minh: ngoại lệ và giải thích vì sao bị loại.

test(co_can_cu_b1) :-
    findall(CC, can_cu_don_phuong(chi, CC), CCs),
    CCs == [b1].

test(bi_c3_chan) :-
    ma_chung_minh(bi_cam_don_phuong(chi, b1), Ma),
    Ma == [c3].

test(khong_phuong_an_nao_hop_phap) :-
    cac_phuong_an(chi, PAs),
    PAs == [].

test(vi_sao_khong_neu_c3) :-
    ma_ly_do(phuong_an(chi, don_phuong(b1)), Ma),
    Ma == [c3].

test(vi_sao_khong_in_dieu_khoan) :-
    in_ra_chuoi(vi_sao_khong(phuong_an(chi, don_phuong(b1))), Chuoi),
    chua(Chuoi, "Điều 37 khoản 3"),
    chua(Chuoi, "mang thai").

:- end_tests(kich_ban_2_chi).

/* ================================================================== */
:- begin_tests(kich_ban_3_binh, [setup(nap(kb3_binh))]).
% Bình điều trị liên tục 7 tháng, hợp đồng 24 tháng.
% Mong đợi: được chấm dứt theo B2, báo trước 3 ngày làm việc. Đổi sang hợp
% đồng không xác định thời hạn thì không được, vì ngưỡng thành 12 tháng.
% Chứng minh: ngoại lệ của ngoại lệ, và thử thay đổi giả định.

test(duoc_cham_dut_theo_b2) :-
    cac_phuong_an(binh, PAs),
    PAs == [don_phuong(b2)].

test(bao_truoc_3_ngay_lam_viec) :-
    findall(TH, bao_truoc(binh, b2, TH), THs),
    THs == [ngay_lam_viec(3)].

test(nguong_cua_hop_dong_24_thang_la_6) :-
    findall(Loai, loai_hop_dong(binh, Loai), Loais),
    Loais == [a2],
    findall(Nguong, nguong_dieu_tri(binh, a2, Nguong), Nguongs),
    Nguongs == [tu(6)].

test(c1_nhuong_cho_b2) :-
    % đang điều trị, nhưng C1 không chặn căn cứ B2 …
    once(tinh_trang(binh, dang_dieu_tri)),
    \+ bi_cam_don_phuong(binh, b2),
    % … trong khi vẫn chặn mọi căn cứ khác
    once(bi_cam_don_phuong(binh, b1)).

test(giai_thich_in_cay) :-
    in_ra_chuoi(giai_thich(phuong_an(binh, don_phuong(b2))), Chuoi),
    chua(Chuoi, "Điều 36 khoản 1 điểm b"),
    chua(Chuoi, "Điều 37 khoản 1").

test(doi_sang_khong_xac_dinh_thi_khong_duoc,
     [cleanup(nap(kb3_binh))]) :-
    thay_du_kien(hop_dong(binh, _), hop_dong(binh, khong_xac_dinh)),
    cac_phuong_an(binh, PAs),
    PAs == [],
    findall(Nguong, nguong_dieu_tri(binh, a1, Nguong), Nguongs),
    Nguongs == [tu(12)],
    ma_ly_do(phuong_an(binh, don_phuong(b2)), Ma),
    Ma == [b2].

:- end_tests(kich_ban_3_binh).

/* ================================================================== */
:- begin_tests(kich_ban_4_dung, [setup(nap(kb4_dung))]).
% Dũng không hoàn thành công việc, hợp đồng không xác định thời hạn, làm 5
% năm, công ty có quy chế đánh giá.
% Mong đợi: hợp pháp theo B1, báo trước 45 ngày, có trợ cấp thôi việc.
% Chứng minh: suy diễn 4 tầng: A1, B1, C4, rồi D1 và G1.

test(hop_phap_theo_b1) :-
    cac_phuong_an(dung, PAs),
    PAs == [don_phuong(b1)].

test(bao_truoc_45_ngay) :-
    findall(TH, bao_truoc(dung, b1, TH), THs),
    THs == [ngay(45)].

test(co_tro_cap_thoi_viec_khac_0) :-
    findall(TC, tro_cap(dung, don_phuong(b1), TC), TCs),
    TCs = [thoi_viec(Muc)],
    Muc =:= 1.          % (60 - 36) tháng = 2 năm, mỗi năm nửa tháng lương

test(thanh_toan_trong_14_ngay_lam_viec) :-
    findall(NV, nghia_vu(dung, don_phuong(b1), NV), NVs),
    memberchk(thanh_toan_trong(ngay_lam_viec(14)), NVs).

test(suy_dien_4_tang_a1_b1_c4_d1_g1) :-
    ma_chung_minh(phuong_an(dung, don_phuong(b1)), MaPA),
    subset([b1, c4], MaPA),
    ma_chung_minh(nghia_vu(dung, don_phuong(b1), bao_truoc(_, _)), MaBT),
    subset([a1, d1], MaBT),
    ma_chung_minh(nghia_vu(dung, don_phuong(b1), tro_cap(_)), MaTC),
    subset([g1, g2], MaTC).

:- end_tests(kich_ban_4_dung).

/* ================================================================== */
:- begin_tests(kich_ban_5_em, [setup(nap(kb5_em))]).
% Em đánh bạc tại nơi làm việc cách đây 8 tháng.
% Mong đợi: sa thải thất bại vì hết thời hiệu 6 tháng.
% Chứng minh: mục tiêu thất bại và lệnh vi_sao_khong.

test(co_hanh_vi_e1) :-
    ma_chung_minh(hanh_vi_sa_thai(em, danh_bac), Ma),
    Ma == [e1].

test(thoi_hieu_la_6_thang) :-
    findall(Han, thoi_hieu(danh_bac, Han), Hans),
    Hans == [6].

test(sa_thai_that_bai) :-
    \+ phuong_an(em, sa_thai(danh_bac)),
    cac_phuong_an(em, PAs),
    PAs == [].

test(vi_sao_khong_neu_e7) :-
    ma_ly_do(phuong_an(em, sa_thai(danh_bac)), Ma),
    Ma == [e7].

test(vi_sao_khong_in_thoi_hieu) :-
    in_ra_chuoi(vi_sao_khong(phuong_an(em, sa_thai(danh_bac))), Chuoi),
    chua(Chuoi, "Điều 123"),
    chua(Chuoi, "8 tháng"),
    chua(Chuoi, "6 tháng").

:- end_tests(kich_ban_5_em).

/* ================================================================== */
:- begin_tests(kich_ban_6_hoi_lai).
% Giống kịch bản 4 nhưng chưa nhập dữ kiện về quy chế đánh giá và tình trạng
% thai sản.
% Mong đợi: hệ thống hỏi lại từng câu rồi mới kết luận.
% Chứng minh: dữ kiện hỏi được, không kết luận khi thiếu căn cứ.

khai_bao_tra_loi(CacTraLoi) :-
    forall(member(F-TL, CacTraLoi), assertz(user:tra_loi_san(F, TL))).

test(thieu_du_kien_thi_khong_ket_luan,
     [ setup(nap(kb6_dung_thieu)),
       throws(can_hoi(doanh_nghiep_co(quy_che_danh_gia), _)) ]) :-
    % không khai báo câu trả lời nào: hệ thống phải dừng lại để hỏi,
    % không được tự coi là "không có quy chế"
    cac_phuong_an(dung, _).

test(hoi_tung_cau_roi_ket_luan_nhu_kich_ban_4,
     [ setup(nap(kb6_dung_thieu)) ]) :-
    khai_bao_tra_loi([ doanh_nghiep_co(quy_che_danh_gia)          - co,
                       tinh_trang(dung, mang_thai)                 - khong,
                       tinh_trang(dung, nghi_thai_san)             - khong,
                       tinh_trang(dung, nuoi_con_duoi_12_thang)    - khong ]),
    cac_phuong_an(dung, PAs),
    PAs == [don_phuong(b1)],
    % đã hỏi đúng bốn câu còn thiếu, theo đúng thứ tự luật cần đến
    findall(F-TL, da_hoi(F, TL), DaHoi),
    DaHoi == [ doanh_nghiep_co(quy_che_danh_gia)       - co,
               tinh_trang(dung, mang_thai)              - khong,
               tinh_trang(dung, nghi_thai_san)          - khong,
               tinh_trang(dung, nuoi_con_duoi_12_thang) - khong ],
    % kết luận giống kịch bản 4
    findall(TH, bao_truoc(dung, b1, TH), THs),
    THs == [ngay(45)],
    findall(TC, tro_cap(dung, don_phuong(b1), TC), [thoi_viec(Muc)]),
    Muc =:= 1,
    % không hỏi lại câu đã hỏi
    findall(F, da_hoi(F, _), DaHoiSau),
    length(DaHoiSau, 4).

test(tra_loi_dang_mang_thai_thi_bi_chan,
     [ setup(nap(kb6_dung_thieu)) ]) :-
    khai_bao_tra_loi([ doanh_nghiep_co(quy_che_danh_gia) - co,
                       tinh_trang(dung, mang_thai)        - co ]),
    cac_phuong_an(dung, PAs),
    PAs == [],
    ma_ly_do(phuong_an(dung, don_phuong(b1)), Ma),
    Ma == [c3].

test(giai_thich_ghi_ro_cau_da_hoi,
     [ setup(nap(kb6_dung_thieu)) ]) :-
    khai_bao_tra_loi([ doanh_nghiep_co(quy_che_danh_gia)          - co,
                       tinh_trang(dung, mang_thai)                 - khong,
                       tinh_trang(dung, nghi_thai_san)             - khong,
                       tinh_trang(dung, nuoi_con_duoi_12_thang)    - khong ]),
    in_ra_chuoi(giai_thich(phuong_an(dung, don_phuong(b1))), Chuoi),
    chua(Chuoi, "đã hỏi: có"),
    chua(Chuoi, "đã hỏi: không").

test(che_do_tuong_tac_hoi_qua_ban_phim,
     [ setup(nap(kb6_dung_thieu)), cleanup(dat_che_do_hoi(tra_loi_san)) ]) :-
    dat_che_do_hoi(tuong_tac),
    open_string("c\nk\nk\nk\n", Vao),
    current_input(VaoCu),
    stream_property(VaoGoc, alias(user_input)),
    setup_call_cleanup(
        set_stream(Vao, alias(user_input)),
        with_output_to(string(_), cac_phuong_an(dung, PAs)),
        ( set_stream(VaoGoc, alias(user_input)), set_input(VaoCu), close(Vao) )),
    PAs == [don_phuong(b1)],
    aggregate_all(count, da_hoi(_, _), 4).

:- end_tests(kich_ban_6_hoi_lai).

/* ================================================================== */
:- begin_tests(kich_ban_7_giang, [setup(nap(kb7_giang))]).
% Công ty đổi công nghệ, cho Giang (làm 18 tháng) thôi việc.
% Mong đợi: hợp pháp nếu có phương án sử dụng lao động; trợ cấp mất việc làm
% tối thiểu hai tháng lương. Chứng minh: con đường thứ ba và mức sàn.

test(hop_phap_khi_co_phuong_an_su_dung_lao_dong) :-
    cac_phuong_an(giang, PAs),
    PAs == [cho_thoi_viec(f1)].

test(tro_cap_mat_viec_lam_muc_san_hai_thang_luong) :-
    findall(TC, tro_cap(giang, cho_thoi_viec(f1), TC), TCs),
    TCs = [mat_viec_lam(Muc)],
    Muc =:= 2.

test(bao_truoc_30_ngay_cho_ubnd_tinh_va_nguoi_lao_dong) :-
    findall(TH-Cho, nghia_vu(giang, cho_thoi_viec(f1), bao_truoc(TH, Cho)), L),
    L == [ngay(30)-[uy_ban_nhan_dan_cap_tinh, nguoi_lao_dong]].

test(dung_cac_luat_nhom_f_va_g) :-
    ma_chung_minh(phuong_an(giang, cho_thoi_viec(f1)), MaPA),
    subset([f1, f3], MaPA),
    ma_chung_minh(nghia_vu(giang, cho_thoi_viec(f1), tro_cap(_)), MaTC),
    memberchk(g3, MaTC).

test(khong_co_phuong_an_su_dung_lao_dong_thi_khong_hop_phap,
     [cleanup(nap(kb7_giang))]) :-
    xoa_du_kien(doanh_nghiep_co(phuong_an_su_dung_lao_dong)),
    them_du_kien(khong(doanh_nghiep_co(phuong_an_su_dung_lao_dong))),
    cac_phuong_an(giang, PAs),
    PAs == [],
    ma_ly_do(phuong_an(giang, cho_thoi_viec(f1)), Ma),
    Ma == [f3].

:- end_tests(kich_ban_7_giang).

/* ================================================================== */
:- begin_tests(quyet_dinh_da_chot).
% Bài kiểm thử cho năm điểm đã chốt trong CAU_HOI.md (câu 1, 3, 6, 14, 16).

dat_du_kien(DanhSach) :-
    xoa_tat_ca_du_kien,
    dat_che_do_hoi(tra_loi_san),
    forall(member(F, DanhSach), them_du_kien(F)).

% --- Câu 6: thời hiệu 12 tháng ---
test(cau_6_thoi_hieu_12_thang_cho_sau_hanh_vi) :-
    forall(member(HV, [ trom_cap, tham_o, tiet_lo_bi_mat_kinh_doanh,
                        tiet_lo_bi_mat_cong_nghe, gay_thiet_hai_nghiem_trong,
                        de_doa_gay_thiet_hai_dac_biet_nghiem_trong ]),
           ( findall(Han, thoi_hieu(HV, Han), Hans), Hans == [12] )).

test(cau_6_cac_hanh_vi_khac_6_thang) :-
    forall(member(HV, [ danh_bac, co_y_gay_thuong_tich, su_dung_ma_tuy,
                        xam_pham_quyen_so_huu_tri_tue, quay_roi_tinh_duc,
                        tai_pham, bo_viec_cong_don ]),
           ( findall(Han, thoi_hieu(HV, Han), Hans), Hans == [6] )).

test(cau_6_tiet_lo_bi_mat_cong_nghe_sau_8_thang_van_sa_thai_duoc) :-
    dat_du_kien([ hop_dong(nv, khong_xac_dinh),
                  su_viec(nv, tiet_lo_bi_mat_cong_nghe),
                  ngay_xay_ra(nv, tiet_lo_bi_mat_cong_nghe, 8),
                  khong(tinh_trang(nv, _)) ]),
    cac_phuong_an(nv, PAs),
    PAs == [sa_thai(tiet_lo_bi_mat_cong_nghe)].

% --- Câu 16: làm tròn thời gian tính trợ cấp ---
nam_tinh(ThangLamViec, ThangBaoHiem, Nam) :-
    dat_du_kien([ tham_nien(nv, ThangLamViec), thoi_gian_bhtn(nv, ThangBaoHiem) ]),
    findall(N, nam_tinh_tro_cap(nv, N), [Nam]).

test(cau_16_khong_co_thang_le)            :- nam_tinh(60, 36, Nam), Nam =:= 2.
test(cau_16_le_1_thang_tinh_nua_nam)      :- nam_tinh(61, 36, Nam), Nam =:= 2.5.
test(cau_16_le_6_thang_tinh_nua_nam)      :- nam_tinh(66, 36, Nam), Nam =:= 2.5.
test(cau_16_le_7_thang_tinh_mot_nam)      :- nam_tinh(67, 36, Nam), Nam =:= 3.
test(cau_16_le_11_thang_tinh_mot_nam)     :- nam_tinh(71, 36, Nam), Nam =:= 3.
test(cau_16_duoi_mot_nam_van_lam_tron)    :- nam_tinh(18, 14, Nam), Nam =:= 0.5.
test(cau_16_dong_bao_hiem_du_thi_bang_0)  :- nam_tinh(18, 18, Nam), Nam =:= 0.
test(cau_16_bao_hiem_nhieu_hon_thi_bao_loi,
     [throws(error(loi_nhap_lieu(bhtn_vuot_tham_nien(20, 18)), _))]) :-
    nam_tinh(18, 20, _).

test(cau_16_muc_tro_cap_thoi_viec_dung_so_nam_da_lam_tron) :-
    % 61 - 36 = 25 tháng = 2 năm lẻ 1 tháng -> 2,5 năm -> 1,25 tháng lương
    dat_du_kien([ tham_nien(nv, 61), thoi_gian_bhtn(nv, 36) ]),
    findall(M, muc_tro_cap_thoi_viec(nv, M), [Muc]),
    Muc =:= 1.25.

% --- Câu 14: tổ chức đại diện người lao động tại cơ sở ---
du_kien_thoi_viec([ hop_dong(nv, khong_xac_dinh),
                    tham_nien(nv, 18), thoi_gian_bhtn(nv, 18),
                    su_viec(nv, thay_doi(cong_nghe)),
                    doanh_nghiep_co(phuong_an_su_dung_lao_dong),
                    khong(tinh_trang(nv, _)) ]).

test(cau_14_khong_co_to_chuc_dai_dien_thi_chi_can_phuong_an) :-
    du_kien_thoi_viec(DK),
    dat_du_kien([ khong(doanh_nghiep_co(to_chuc_dai_dien_nguoi_lao_dong)) | DK ]),
    cac_phuong_an(nv, PAs),
    PAs == [cho_thoi_viec(f1)],
    % không hỏi tới việc "đã trao đổi" (nếu hỏi, bài kiểm thử sẽ lỗi can_hoi)
    \+ da_hoi(_, _).

test(cau_14_co_to_chuc_dai_dien_ma_chua_trao_doi_thi_khong_hop_phap) :-
    du_kien_thoi_viec(DK),
    dat_du_kien([ doanh_nghiep_co(to_chuc_dai_dien_nguoi_lao_dong),
                  khong(doanh_nghiep_co(da_trao_doi_voi_to_chuc_dai_dien)) | DK ]),
    cac_phuong_an(nv, PAs),
    PAs == [],
    ma_ly_do(phuong_an(nv, cho_thoi_viec(f1)), Ma),
    Ma == [f3].

test(cau_14_co_to_chuc_dai_dien_va_da_trao_doi_thi_hop_phap) :-
    du_kien_thoi_viec(DK),
    dat_du_kien([ doanh_nghiep_co(to_chuc_dai_dien_nguoi_lao_dong),
                  doanh_nghiep_co(da_trao_doi_voi_to_chuc_dai_dien) | DK ]),
    cac_phuong_an(nv, PAs),
    PAs == [cho_thoi_viec(f1)].

test(cau_14_chua_biet_co_to_chuc_dai_dien_thi_hoi,
     [ throws(can_hoi(doanh_nghiep_co(to_chuc_dai_dien_nguoi_lao_dong), _)) ]) :-
    du_kien_thoi_viec(DK),
    dat_du_kien(DK),
    cac_phuong_an(nv, _).

% --- Câu 3: khả năng lao động chưa hồi phục (B2) ---
du_kien_dieu_tri([ hop_dong(nv, xac_dinh(24)),
                   tham_nien(nv, 20), thoi_gian_bhtn(nv, 20),
                   su_viec(nv, dieu_tri_lien_tuc(7)),
                   tinh_trang(nv, dang_dieu_tri) ]).

test(cau_3_chua_hoi_phuc_thi_co_b2) :-
    du_kien_dieu_tri(DK),
    append(DK, [ tinh_trang(nv, chua_hoi_phuc_kha_nang_lao_dong),
                 khong(tinh_trang(nv, _)) ], DK1),
    dat_du_kien(DK1),
    cac_phuong_an(nv, PAs),
    PAs == [don_phuong(b2)].

test(cau_3_da_hoi_phuc_thi_khong_co_b2) :-
    du_kien_dieu_tri(DK),
    append(DK, [ khong(tinh_trang(nv, _)) ], DK1),
    dat_du_kien(DK1),
    cac_phuong_an(nv, PAs),
    PAs == [],
    ma_ly_do(phuong_an(nv, don_phuong(b2)), Ma),
    Ma == [b2].

test(cau_3_chua_biet_thi_hoi,
     [ throws(can_hoi(tinh_trang(nv, chua_hoi_phuc_kha_nang_lao_dong), _)) ]) :-
    du_kien_dieu_tri(DK),
    dat_du_kien(DK),
    cac_phuong_an(nv, _).

test(cau_3_chua_du_nguong_thi_khong_hoi) :-
    % điều trị 5 tháng, chưa tới ngưỡng 6 tháng của loại A2: không cần hỏi
    dat_du_kien([ hop_dong(nv, xac_dinh(24)),
                  su_viec(nv, dieu_tri_lien_tuc(5)),
                  tinh_trang(nv, dang_dieu_tri) ]),
    \+ can_cu_don_phuong(nv, b2),
    \+ da_hoi(_, _).

% --- Câu 1: hợp đồng xác định thời hạn trên 36 tháng là lỗi nhập liệu ---
test(cau_1_37_thang_bi_tu_choi,
     [ throws(error(loi_nhap_lieu(thoi_han_vuot_toi_da(37, 36)), _)) ]) :-
    dat_du_kien([ hop_dong(nv, xac_dinh(37)) ]).

test(cau_1_du_kien_sai_khong_duoc_luu) :-
    xoa_tat_ca_du_kien,
    catch(them_du_kien(hop_dong(nv, xac_dinh(48))), error(loi_nhap_lieu(_), _), true),
    \+ du_kien(hop_dong(nv, _)).

test(cau_1_36_thang_van_hop_le) :-
    dat_du_kien([ hop_dong(nv, xac_dinh(36)) ]),
    findall(L, loai_hop_dong(nv, L), Ls),
    Ls == [a2].

test(cau_1_thong_bao_loi_bang_tieng_viet) :-
    catch(them_du_kien(hop_dong(nv, xac_dinh(37))), Loi, true),
    nonvar(Loi),
    message_to_codes_chuoi(Loi, Chuoi),
    chua(Chuoi, "Lỗi nhập liệu"),
    chua(Chuoi, "Điều 20").

message_to_codes_chuoi(Loi, Chuoi) :-
    phrase(prolog:message(Loi), Dong),
    with_output_to(string(Chuoi),
                   print_message_lines(current_output, '', Dong)).

:- end_tests(quyet_dinh_da_chot).

/* ================================================================== */
:- begin_tests(bo_sung_nhom_e).
% Bổ sung nhóm E ngày 16/11/2026: E2 thêm xâm phạm quyền sở hữu trí tuệ và
% đổi tên hành vi đe dọa; E7 thêm hành vi đe dọa vào nhóm 12 tháng; E6 thêm
% tạm giam và chờ kết quả điều tra.

dat_du_kien(DanhSach) :-
    xoa_tat_ca_du_kien,
    dat_che_do_hoi(tra_loi_san),
    forall(member(F, DanhSach), them_du_kien(F)).

du_kien_hanh_vi(HanhVi, CachDay, [ hop_dong(nv, khong_xac_dinh),
                                   tham_nien(nv, 24), thoi_gian_bhtn(nv, 24),
                                   su_viec(nv, HanhVi),
                                   ngay_xay_ra(nv, HanhVi, CachDay) ]).

% --- Mục 1: E2 thêm "xâm phạm quyền sở hữu trí tuệ", thời hiệu tạm 6 tháng ---
test(muc_1_xam_pham_so_huu_tri_tue_la_hanh_vi_e2) :-
    du_kien_hanh_vi(xam_pham_quyen_so_huu_tri_tue, 3, DK),
    dat_du_kien([ khong(tinh_trang(nv, _)) | DK ]),
    ma_chung_minh(hanh_vi_sa_thai(nv, xam_pham_quyen_so_huu_tri_tue), Ma),
    Ma == [e2],
    cac_phuong_an(nv, PAs),
    PAs == [sa_thai(xam_pham_quyen_so_huu_tri_tue)].

test(muc_1_thoi_hieu_tam_dat_6_thang) :-
    findall(Han, thoi_hieu(xam_pham_quyen_so_huu_tri_tue, Han), Hans),
    Hans == [6].

test(muc_1_sau_8_thang_thi_het_thoi_hieu) :-
    du_kien_hanh_vi(xam_pham_quyen_so_huu_tri_tue, 8, DK),
    dat_du_kien([ khong(tinh_trang(nv, _)) | DK ]),
    cac_phuong_an(nv, PAs),
    PAs == [],
    ma_ly_do(phuong_an(nv, sa_thai(xam_pham_quyen_so_huu_tri_tue)), Ma),
    Ma == [e7].

test(muc_1_co_ten_tieng_viet) :-
    ten(xam_pham_quyen_so_huu_tri_tue, Ten),
    Ten == 'xâm phạm quyền sở hữu trí tuệ'.

% --- Mục 2: đổi tên thành de_doa_gay_thiet_hai_dac_biet_nghiem_trong ---
test(muc_2_ten_moi_la_hanh_vi_e2) :-
    du_kien_hanh_vi(de_doa_gay_thiet_hai_dac_biet_nghiem_trong, 3, DK),
    dat_du_kien([ khong(tinh_trang(nv, _)) | DK ]),
    ma_chung_minh(hanh_vi_sa_thai(nv, de_doa_gay_thiet_hai_dac_biet_nghiem_trong), Ma),
    Ma == [e2].

test(muc_2_ten_cu_khong_con_la_hanh_vi_sa_thai) :-
    \+ hanh_vi_khoan_2(de_doa_gay_thiet_hai_nghiem_trong),
    \+ ten(de_doa_gay_thiet_hai_nghiem_trong, _),
    du_kien_hanh_vi(de_doa_gay_thiet_hai_nghiem_trong, 3, DK),
    dat_du_kien([ khong(tinh_trang(nv, _)) | DK ]),
    cac_phuong_an(nv, PAs),
    PAs == [].

test(muc_2_cau_chu_hien_thi_co_chu_dac_biet) :-
    ten(de_doa_gay_thiet_hai_dac_biet_nghiem_trong, Ten),
    Ten == 'đe dọa gây thiệt hại đặc biệt nghiêm trọng',
    du_kien_hanh_vi(de_doa_gay_thiet_hai_dac_biet_nghiem_trong, 3, DK),
    dat_du_kien([ khong(tinh_trang(nv, _)) | DK ]),
    in_ra_chuoi(giai_thich(phuong_an(nv, sa_thai(de_doa_gay_thiet_hai_dac_biet_nghiem_trong))),
                Chuoi),
    chua(Chuoi, "đe dọa gây thiệt hại đặc biệt nghiêm trọng").

% --- Mục 3: hành vi đe dọa có thời hiệu 12 tháng ---
test(muc_3_thoi_hieu_12_thang) :-
    findall(Han, thoi_hieu(de_doa_gay_thiet_hai_dac_biet_nghiem_trong, Han), Hans),
    Hans == [12].

test(muc_3_cung_nhom_voi_gay_thiet_hai_nghiem_trong) :-
    findall(Han, thoi_hieu(gay_thiet_hai_nghiem_trong, Han), Hans),
    Hans == [12].

test(muc_3_sau_8_thang_van_sa_thai_duoc) :-
    du_kien_hanh_vi(de_doa_gay_thiet_hai_dac_biet_nghiem_trong, 8, DK),
    dat_du_kien([ khong(tinh_trang(nv, _)) | DK ]),
    cac_phuong_an(nv, PAs),
    PAs == [sa_thai(de_doa_gay_thiet_hai_dac_biet_nghiem_trong)].

test(muc_3_sau_13_thang_thi_het_thoi_hieu) :-
    du_kien_hanh_vi(de_doa_gay_thiet_hai_dac_biet_nghiem_trong, 13, DK),
    dat_du_kien([ khong(tinh_trang(nv, _)) | DK ]),
    cac_phuong_an(nv, PAs),
    PAs == [].

% --- Mục 4: E6 thêm tạm giam và chờ kết quả điều tra ---
test(muc_4_dang_bi_tam_giam_thi_khong_xu_ly_ky_luat) :-
    du_kien_hanh_vi(danh_bac, 2, DK),
    dat_du_kien([ tinh_trang(nv, bi_tam_giam), khong(tinh_trang(nv, _)) | DK ]),
    cac_phuong_an(nv, PAs),
    PAs == [],
    ma_ly_do(phuong_an(nv, sa_thai(danh_bac)), Ma),
    Ma == [e6].

test(muc_4_dang_cho_ket_qua_dieu_tra_thi_khong_xu_ly_ky_luat) :-
    du_kien_hanh_vi(danh_bac, 2, DK),
    dat_du_kien([ tinh_trang(nv, cho_ket_qua_dieu_tra), khong(tinh_trang(nv, _)) | DK ]),
    cac_phuong_an(nv, PAs),
    PAs == [],
    ma_ly_do(phuong_an(nv, sa_thai(danh_bac)), Ma),
    Ma == [e6].

test(muc_4_khong_thuoc_hai_tinh_trang_do_thi_sa_thai_duoc) :-
    du_kien_hanh_vi(danh_bac, 2, DK),
    dat_du_kien([ khong(tinh_trang(nv, _)) | DK ]),
    cac_phuong_an(nv, PAs),
    PAs == [sa_thai(danh_bac)].

test(muc_4_hai_tinh_trang_la_du_kien_hoi_duoc) :-
    hoi_duoc(tinh_trang(nv, bi_tam_giam), _),
    hoi_duoc(tinh_trang(nv, cho_ket_qua_dieu_tra), _).

test(muc_4_chua_biet_thi_hoi,
     [ throws(can_hoi(tinh_trang(nv, bi_tam_giam), _)) ]) :-
    du_kien_hanh_vi(danh_bac, 2, DK),
    dat_du_kien([ khong(tinh_trang(nv, nghi_om)),
                  khong(tinh_trang(nv, dang_nghi_duoc_dong_y)),
                  khong(tinh_trang(nv, bi_tam_giu)) | DK ]),
    cac_phuong_an(nv, _).

test(muc_4_khong_anh_huong_don_phuong_cham_dut) :-
    % tạm giam, chờ điều tra là tình trạng của E6, không phải của nhóm C
    dat_du_kien([ hop_dong(nv, khong_xac_dinh),
                  su_viec(nv, thuong_xuyen_khong_hoan_thanh),
                  doanh_nghiep_co(quy_che_danh_gia),
                  tinh_trang(nv, bi_tam_giam),
                  khong(tinh_trang(nv, _)) ]),
    cac_phuong_an(nv, PAs),
    PAs == [don_phuong(b1)].

:- end_tests(bo_sung_nhom_e).

/* ================================================================== */
:- begin_tests(cau_chu_dong_lenh).
% Câu chữ của bản dòng lệnh (CAU_HOI.md câu 36): không còn câu lặp "X: X",
% không còn cụm "(chưa xác định)" hay dấu "…"; con đường chưa nêu sự việc
% được báo là "Không áp dụng".

kich_ban_va_nhan_vien(kb1_an, an).
kich_ban_va_nhan_vien(kb2_chi, chi).
kich_ban_va_nhan_vien(kb3_binh, binh).
kich_ban_va_nhan_vien(kb4_dung, dung).
kich_ban_va_nhan_vien(kb5_em, em).
kich_ban_va_nhan_vien(kb7_giang, giang).

ban_in_tu_van(KichBan, NV, Chuoi) :-
    nap(KichBan),
    in_ra_chuoi(tu_van(NV), Chuoi).

khong_chua(Chuoi, Doan) :-
    \+ sub_string(Chuoi, _, _, _, Doan).

test(tu_van_khong_con_ba_cham_va_chua_xac_dinh) :-
    forall(kich_ban_va_nhan_vien(KB, NV),
           ( ban_in_tu_van(KB, NV, Chuoi),
             khong_chua(Chuoi, "…"),
             khong_chua(Chuoi, "chưa xác định") )).

test(vi_sao_khong_khong_con_ba_cham_va_chua_xac_dinh) :-
    nap(kb1_an),
    forall(member(PA, [don_phuong(_), sa_thai(_), cho_thoi_viec(_)]),
           ( in_ra_chuoi(vi_sao_khong(phuong_an(chi_khong_co, PA)), Chuoi),
             khong_chua(Chuoi, "…"),
             khong_chua(Chuoi, "chưa xác định") )).

test(con_duong_chua_neu_su_viec_bao_khong_ap_dung) :-
    ban_in_tu_van(kb4_dung, dung, Chuoi),
    chua(Chuoi, "Không áp dụng: Sa thải kỷ luật; Cho thôi việc vì cơ cấu hoặc kinh tế."),
    khong_chua(Chuoi, "Phương án bị loại").

test(co_can_cu_nhung_bi_chan_van_la_bi_loai) :-
    ban_in_tu_van(kb2_chi, chi, Chuoi),
    chua(Chuoi, "Phương án bị loại"),
    chua(Chuoi, "Có căn cứ nhưng bị luật chặn"),
    chua(Chuoi, "Điều 37 khoản 3").

test(su_viec_chua_du_dieu_kien_la_bi_loai_co_ma_luat) :-
    xoa_tat_ca_du_kien,
    dat_che_do_hoi(tra_loi_san),
    forall(member(F, [ hop_dong(nv, khong_xac_dinh), tham_nien(nv, 20),
                       su_viec(nv, bo_viec_lien_tuc(3)),
                       khong(su_viec(nv, ly_do_bo_viec(_))),
                       khong(tinh_trang(nv, _)) ]),
           them_du_kien(F)),
    in_ra_chuoi(tu_van(nv), Chuoi),
    chua(Chuoi, "Sự việc đã nêu chưa đủ điều kiện làm căn cứ"),
    chua(Chuoi, "Điều 36 khoản 1 điểm e"),      % B6
    chua(Chuoi, "Điều 125 khoản 4"),            % E4
    chua(Chuoi, "Không áp dụng: Cho thôi việc vì cơ cấu hoặc kinh tế.").

test(ly_do_khong_lap_cau) :-
    % đủ tuổi nghỉ hưu và đã đủ điều kiện hưởng lương hưu: không có trợ cấp
    % thôi việc, lý do chỉ được nêu một lần
    xoa_tat_ca_du_kien,
    dat_che_do_hoi(tra_loi_san),
    forall(member(F, [ hop_dong(nv, khong_xac_dinh), tham_nien(nv, 20),
                       thoi_gian_bhtn(nv, 2),
                       su_viec(nv, du_tuoi_nghi_huu),
                       tinh_trang(nv, du_dieu_kien_huong_luong_huu),
                       khong(tinh_trang(nv, _)) ]),
           them_du_kien(F)),
    in_ra_chuoi(tu_van(nv), Chuoi),
    chua(Chuoi, "Không có trợ cấp thôi việc. Nhân viên đã đủ điều kiện hưởng lương hưu (G1"),
    khong_chua(Chuoi, "lương hưu: Nhân viên").

:- end_tests(cau_chu_dong_lenh).

/* ================================================================== */
:- begin_tests(kiem_chung_hoi_va_nhap).

dat_du_kien(DanhSach) :-
    xoa_tat_ca_du_kien,
    dat_che_do_hoi(thu_thap),
    maplist(them_du_kien, DanhSach).

test(thieu_thoi_diem_sa_thai_neu_ro_va_khong_hoi_bao_ve) :-
    dat_du_kien([hop_dong(nv, khong_xac_dinh), su_viec(nv, danh_bac)]),
    cac_phuong_an(nv, []),
    in_ra_chuoi(tu_van(nv), Chuoi),
    chua(Chuoi, "Thiếu dữ kiện về thời điểm xảy ra hành vi"),
    chua(Chuoi, "E7"),
    \+ da_hoi(_, _).

test(het_thoi_hieu_sa_thai_khong_hoi_bao_ve) :-
    dat_du_kien([hop_dong(nv, khong_xac_dinh), su_viec(nv, danh_bac),
                 ngay_xay_ra(nv, danh_bac, 8)]),
    cac_phuong_an(nv, []),
    in_ra_chuoi(tu_van(nv), Chuoi),
    chua(Chuoi, "Đã hết thời hiệu xử lý kỷ luật"),
    chua(Chuoi, "E7"),
    \+ da_hoi(_, _).

test(dung_han_van_hoi_tinh_trang_bao_ve,
     [throws(can_hoi(tinh_trang(nv, nghi_om), _))]) :-
    dat_du_kien([hop_dong(nv, khong_xac_dinh), su_viec(nv, danh_bac),
                 ngay_xay_ra(nv, danh_bac, 6)]),
    cac_phuong_an(nv, _).

test(het_thoi_hieu_12_thang_khong_hoi_bao_ve) :-
    dat_du_kien([hop_dong(nv, khong_xac_dinh), su_viec(nv, trom_cap),
                 ngay_xay_ra(nv, trom_cap, 13)]),
    cac_phuong_an(nv, []).

test(chi_mac_dinh_phu_dinh_cac_tinh_trang_bao_ve) :-
    findall(T, tinh_trang_bao_ve(T), CacTinhTrang),
    msort(CacTinhTrang, DaXep),
    msort([dang_dieu_tri, nghi_om, dang_nghi_duoc_dong_y, bi_tam_giu, bi_tam_giam,
           cho_ket_qua_dieu_tra, mang_thai, nghi_thai_san, nuoi_con_duoi_12_thang], MongDoi),
    DaXep == MongDoi.

test(van_hoi_chua_hoi_phuc_sau_khi_phu_dinh_cac_bao_ve_khac,
     [throws(can_hoi(tinh_trang(nv, chua_hoi_phuc_kha_nang_lao_dong), _))]) :-
    findall(khong(tinh_trang(nv, T)),
            (tinh_trang_bao_ve(T), T \== dang_dieu_tri), PhuDinh),
    dat_du_kien([hop_dong(nv, xac_dinh(24)), su_viec(nv, dieu_tri_lien_tuc(7)),
                 tinh_trang(nv, dang_dieu_tri) | PhuDinh]),
    cac_phuong_an(nv, _).

tu_choi(F, Loi) :-
    catch((them_du_kien(F), fail), error(loi_nhap_lieu(Loi), _), true).

test(tu_choi_gia_tri_so_khong_hop_le) :-
    dat_du_kien([]),
    tu_choi(hop_dong(nv, xac_dinh(0)), thoi_han_bang_khong),
    forall(member(F, [hop_dong(nv, xac_dinh(-12)), hop_dong(nv, xac_dinh(abc)),
                      tham_nien(nv, -5), tham_nien(nv, abc), tham_nien(nv, 12.5),
                      thoi_gian_bhtn(nv, -1), ngay_xay_ra(nv, danh_bac, 2.5),
                      su_viec(nv, dieu_tri_lien_tuc(1.5)),
                      su_viec(nv, vang_mat_sau_tam_hoan(-1)),
                      su_viec(nv, bo_viec_lien_tuc(-3)),
                      su_viec(nv, bo_viec_cong_don(5.5, trong_30_ngay))]),
           tu_choi(F, so_lieu_khong_hop_le(_, _))),
    \+ du_kien(_).

test(bao_hiem_nhap_truoc_van_bao_loi_khi_them_tham_nien_qua_thap) :-
    dat_du_kien([thoi_gian_bhtn(nv, 20)]),
    tu_choi(tham_nien(nv, 18), bhtn_vuot_tham_nien(20, 18)),
    \+ du_kien(tham_nien(nv, _)),
    them_du_kien(tham_nien(nv, 20)),
    findall(Nam, nam_tinh_tro_cap(nv, Nam), [0]).

test(gop_du_kien_trung_ke_ca_phu_dinh_co_bien) :-
    dat_du_kien([tham_nien(nv, 12), tham_nien(nv, 12),
                 khong(tinh_trang(nv, _)), khong(tinh_trang(nv, _))]),
    findall(T, tham_nien(nv, T), [12]),
    findall(1, phu_dinh(tinh_trang(nv, _)), [1]),
    them_du_kien(tinh_trang(nv, mang_thai)),
    tinh_trang(nv, mang_thai).

test(tu_choi_gia_tri_khac_cho_cung_truong) :-
    dat_du_kien([hop_dong(nv, khong_xac_dinh), tham_nien(nv, 60),
                 ngay_xay_ra(nv, danh_bac, 2)]),
    tu_choi(hop_dong(nv, xac_dinh(24)), gia_tri_mau_thuan(_, _)),
    tu_choi(tham_nien(nv, 6), gia_tri_mau_thuan(_, _)),
    tu_choi(ngay_xay_ra(nv, danh_bac, 5), gia_tri_mau_thuan(_, _)),
    them_du_kien(ngay_xay_ra(nv, trom_cap, 5)),
    them_du_kien(hop_dong(nv_khac, xac_dinh(24))),
    findall(H, hop_dong(nv, H), [khong_xac_dinh]).

test(tu_choi_mau_thuan_co_khong_theo_ca_hai_thu_tu) :-
    F = tinh_trang(nv, mang_thai),
    dat_du_kien([F]),
    tu_choi(khong(F), mau_thuan_co_khong(F)),
    \+ phu_dinh(F),
    dat_du_kien([khong(F)]),
    tu_choi(F, mau_thuan_co_khong(F)),
    \+ du_kien(F).

test(thay_du_kien_khong_hop_le_giu_gia_tri_cu) :-
    dat_du_kien([tham_nien(nv, 20), thoi_gian_bhtn(nv, 18)]),
    catch((thay_du_kien(tham_nien(nv, _), tham_nien(nv, 10)), fail),
          error(loi_nhap_lieu(bhtn_vuot_tham_nien(18, 10)), _), true),
    findall(T, tham_nien(nv, T), [20]).

:- end_tests(kiem_chung_hoi_va_nhap).

/* ================================================================== */
:- begin_tests(doi_chieu_bang_luat).
% Kiểm tra cấu trúc: tệp luật có đúng 35 mã ở mục 4 của plan, mã nào cũng có
% nhãn nguồn, tên ngắn và ít nhất một mệnh đề mang nhãn luat(Ma).

ma_theo_plan([ a1, a2, a3,
               b1, b2, b3, b4, b5, b6, b7,
               c1, c2, c3, c4,
               d1, d2, d3, d4,
               e1, e2, e3, e4, e5, e6, e7, e8,
               f1, f2, f3, f4,
               g1, g2, g3, g4, g5 ]).

ma_trong_tep_luat(DanhSachMa) :-
    findall(Ma,
            ( predicate_property(user:Dau, file(Tep)),
              file_base_name(Tep, 'luat.pl'),
              clause(user:Dau, Than),
              tach_ma(Than, Ma, _),
              Ma \== '-' ),
            Ma0),
    sort(Ma0, DanhSachMa).

test(du_35_ma) :-
    ma_theo_plan(Plan),
    length(Plan, 35).

test(ma_nao_cung_co_nguon_va_ten) :-
    ma_theo_plan(Plan),
    forall(member(Ma, Plan), ( nguon(Ma, _), tieu_de(Ma, _) )),
    findall(Ma, nguon(Ma, _), CoNguon),
    msort(CoNguon, DaXep),
    msort(Plan, PlanXep),
    DaXep == PlanXep.

test(tep_luat_chi_co_dung_35_ma_cua_plan) :-
    ma_theo_plan(Plan),
    sort(Plan, PlanXep),
    ma_trong_tep_luat(TrongTep),
    TrongTep == PlanXep.

:- end_tests(doi_chieu_bang_luat).
