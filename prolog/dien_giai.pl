:- encoding(utf8).
/*  dien_giai.pl — DIỄN GIẢI BẰNG TIẾNG VIỆT

    Đổi một điều kiện (goal) thành câu tiếng Việt để in giải thích.
    Tệp này không quyết định điều gì: mọi con số trong câu đều lấy từ chính
    điều kiện đã được tệp luật chứng minh, không viết cứng ở đây.
*/

% mo_ta(+MaLuatCha, +Goal, -Cau)
%   MaLuatCha: mã của luật chứa điều kiện, dùng để diễn giải các phép so sánh.
%   Thất bại nếu điều kiện không cần hiện (bảng tra, phép tính trung gian).
mo_ta(Ma, Goal, Cau) :-
    mo_ta_theo_luat(Ma, Goal, Cau), !.
mo_ta(_, Goal, Cau) :-
    mo_ta_chung(Goal, Cau), !.

/* ------------------------------------------------------------------
   Diễn giải phụ thuộc luật chứa điều kiện (chủ yếu là phép so sánh)
   ------------------------------------------------------------------ */

mo_ta_theo_luat(a2, T >= N, C) :- dien('Thời hạn ~w tháng, từ ~w tháng trở lên', [T, N], C).
mo_ta_theo_luat(a2, T =< N, C) :- dien('Thời hạn ~w tháng, không quá ~w tháng', [T, N], C).
mo_ta_theo_luat(a3, T < N,  C) :- dien('Thời hạn ~w tháng, dưới ~w tháng', [T, N], C).
mo_ta_theo_luat(b4, D > N,  C) :- dien('Đã ~w ngày chưa có mặt, quá ~w ngày', [D, N], C).
mo_ta_theo_luat(b6, D >= N, C) :- dien('Bỏ việc ~w ngày liên tục, từ ~w ngày trở lên', [D, N], C).
mo_ta_theo_luat(c1, X \== b2, C) :-
    ma_hien_thi(X, MX),
    dien('Căn cứ đang xét (~w) không phải là B2; C1 không áp dụng cho căn cứ B2', [MX], C).
mo_ta_theo_luat(e7, T =< H, C) :- dien('Đã qua ~w tháng kể từ ngày vi phạm, chưa vượt thời hiệu ~w tháng', [T, H], C).
mo_ta_theo_luat(g1, X \== b6, C) :-
    ma_hien_thi(X, MX),
    dien('Căn cứ chấm dứt (~w) không phải là B6', [MX], C).
mo_ta_theo_luat(g1, T >= N, C) :- dien('Đã làm việc ~w tháng, từ đủ ~w tháng', [T, N], C).
mo_ta_theo_luat(g3, T >= N, C) :- dien('Đã làm việc ~w tháng, từ đủ ~w tháng', [T, N], C).
mo_ta_theo_luat(d3, X == b2, C) :-
    ma_hien_thi(X, MX),
    dien('Căn cứ chấm dứt (~w) là B2', [MX], C).

/* ------------------------------------------------------------------
   Diễn giải chung
   ------------------------------------------------------------------ */

% Phủ định
mo_ta_chung(\+ bi_cam_don_phuong(_, _), 'Không thuộc trường hợp bị cấm đơn phương chấm dứt').
mo_ta_chung(\+ dang_duoc_bao_ve(_), 'Không đang trong thời gian không được xử lý kỷ luật').
mo_ta_chung(\+ co_ly_do_chinh_dang(_), 'Không có lý do chính đáng cho việc bỏ việc').
mo_ta_chung(\+ can_cu_khong_phai_bao_truoc(X), C) :-
    ma_hien_thi(X, MX),
    dien('Căn cứ ~w không thuộc diện không phải báo trước', [MX], C).
mo_ta_chung(\+ lien_quan_tai_chinh_tai_san_bi_mat(HV), C) :-
    ten_hanh_vi(HV, Ten),
    dien('Hành vi ~w không thuộc nhóm liên quan trực tiếp đến tài chính, tài sản, bí mật kinh doanh, bí mật công nghệ', [Ten], C).
mo_ta_chung(\+ Goal, C) :-
    mo_ta_chung(Goal, C0),
    dien('Không có điều sau: ~w', [C0], C).

% Phương án (căn cứ hoặc hành vi chưa gán: nói về cả con đường)
mo_ta_chung(phuong_an(NV, don_phuong(CC)), C) :- var(CC), !,
    dien('Được đơn phương chấm dứt hợp đồng với ~w', [NV], C).
mo_ta_chung(phuong_an(NV, sa_thai(HV)), C) :- var(HV), !,
    dien('Được sa thải ~w', [NV], C).
mo_ta_chung(phuong_an(NV, cho_thoi_viec(CC)), C) :- var(CC), !,
    dien('Được cho ~w thôi việc vì cơ cấu hoặc kinh tế', [NV], C).
mo_ta_chung(phuong_an(NV, don_phuong(CC)), C) :-
    ma_hien_thi(CC, M),
    dien('Được đơn phương chấm dứt hợp đồng với ~w theo căn cứ ~w', [NV, M], C).
mo_ta_chung(phuong_an(NV, sa_thai(HV)), C) :-
    ten_hanh_vi(HV, Ten),
    dien('Được sa thải ~w vì hành vi: ~w', [NV, Ten], C).
mo_ta_chung(phuong_an(NV, cho_thoi_viec(CC)), C) :-
    ma_hien_thi(CC, M),
    dien('Được cho ~w thôi việc theo căn cứ ~w', [NV, M], C).

% Nhóm A
mo_ta_chung(loai_hop_dong(_, Loai), C) :- var(Loai), !,
    C = 'Xác định được loại hợp đồng theo nhóm A'.
mo_ta_chung(loai_hop_dong(_, Loai), C) :-
    ma_hien_thi(Loai, M),
    dien('Hợp đồng thuộc loại ~w', [M], C).
mo_ta_chung(hop_dong(_, HD), C) :-
    (   var(HD) -> C = 'Có dữ kiện về loại hợp đồng'
    ;   HD == khong_xac_dinh -> C = 'Hợp đồng không ghi thời hạn'
    ;   HD = xac_dinh(T) -> dien('Hợp đồng có thời hạn ~w tháng', [T], C)
    ).

% Nhóm B, C
mo_ta_chung(can_cu_don_phuong(_, CC), C) :- var(CC), !,
    C = 'Có căn cứ đơn phương chấm dứt thuộc nhóm B'.
mo_ta_chung(can_cu_don_phuong(_, CC), C) :-
    ma_hien_thi(CC, M),
    dien('Có căn cứ đơn phương chấm dứt ~w', [M], C).
mo_ta_chung(nguong_dieu_tri(_, Loai, Nguong), C) :-
    ma_hien_thi(Loai, M),
    (   Nguong = tu(N)  -> dien('Ngưỡng điều trị của loại ~w là ~w tháng', [M, N], C)
    ;   Nguong = qua(N) -> dien('Ngưỡng điều trị của loại ~w là quá nửa thời hạn hợp đồng, tức quá ~w tháng', [M, N], C)
    ;   dien('Xác định được ngưỡng điều trị của loại ~w', [M], C)
    ).
mo_ta_chung(dat_nguong(T, tu(N)), C)  :- dien('Đã điều trị liên tục ~w tháng, đủ ngưỡng ~w tháng', [T, N], C).
mo_ta_chung(dat_nguong(T, qua(N)), C) :- dien('Đã điều trị liên tục ~w tháng, quá ngưỡng ~w tháng', [T, N], C).
mo_ta_chung(ly_do_bat_kha_khang(L), C) :-
    nonvar(L), ten(L, Ten),
    dien('"~w" là lý do được nêu ở điểm c', [Ten], C).
mo_ta_chung(bi_cam_don_phuong(_, _), 'Thuộc trường hợp bị cấm đơn phương chấm dứt').
mo_ta_chung(co_ly_do_chinh_dang(_), 'Có lý do chính đáng cho việc bỏ việc').

% Nhóm D
mo_ta_chung(bao_truoc(_, CC, ThoiHan), C) :-
    ma_hien_thi(CC, M),
    ten_thoi_han(ThoiHan, TH),
    dien('Thời hạn báo trước với căn cứ ~w: ~w', [M, TH], C).
mo_ta_chung(bao_truoc_theo_loai_hop_dong(CC), C) :-
    ma_hien_thi(CC, M),
    dien('Căn cứ ~w tính thời hạn báo trước theo loại hợp đồng', [M], C).
mo_ta_chung(can_cu_khong_phai_bao_truoc(CC), C) :-
    ma_hien_thi(CC, M),
    dien('Căn cứ ~w thuộc diện không phải báo trước', [M], C).

% Nhóm E
mo_ta_chung(hanh_vi_sa_thai(_, HV), C) :- var(HV), !,
    C = 'Có hành vi thuộc trường hợp được sa thải (E1 đến E4)'.
mo_ta_chung(hanh_vi_sa_thai(_, HV), C) :-
    ten_hanh_vi(HV, Ten),
    dien('Có hành vi thuộc trường hợp được sa thải: ~w', [Ten], C).
mo_ta_chung(hanh_vi_khoan_1(HV), C) :-
    ten_hanh_vi(HV, Ten),
    dien('"~w" là hành vi nêu tại khoản 1', [Ten], C).
mo_ta_chung(hanh_vi_khoan_2(HV), C) :-
    ten_hanh_vi(HV, Ten),
    dien('"~w" là hành vi nêu tại khoản 2', [Ten], C).
mo_ta_chung(hinh_thuc_ky_luat_khoan_3(H), C) :-
    nonvar(H), ten(H, Ten),
    dien('"~w" là hình thức kỷ luật nêu tại khoản 3', [Ten], C).
mo_ta_chung(bo_viec_cong_don_du_nguong(_), 'Số ngày tự ý bỏ việc cộng dồn đạt ngưỡng').
mo_ta_chung(nguong_bo_viec_cong_don(Ky, N), C) :-
    nonvar(Ky), ten(Ky, TenKy),
    dien('Ngưỡng bỏ việc cộng dồn ~w là ~w ngày', [TenKy, N], C).
mo_ta_chung(dang_duoc_bao_ve(_), 'Đang trong thời gian không được xử lý kỷ luật').
mo_ta_chung(con_thoi_hieu(_, HV), C) :- var(HV), !,
    C = 'Còn thời hiệu xử lý kỷ luật'.
mo_ta_chung(con_thoi_hieu(_, HV), C) :-
    ten_hanh_vi(HV, Ten),
    dien('Còn thời hiệu xử lý kỷ luật đối với hành vi: ~w', [Ten], C).
mo_ta_chung(thoi_hieu(HV, Han), C) :-
    ten_hanh_vi(HV, Ten),
    dien('Thời hiệu xử lý hành vi ~w là ~w tháng', [Ten, Han], C).
mo_ta_chung(lien_quan_tai_chinh_tai_san_bi_mat(HV), C) :-
    ten_hanh_vi(HV, Ten),
    dien('Hành vi ~w thuộc nhóm liên quan trực tiếp đến tài chính, tài sản, bí mật kinh doanh, bí mật công nghệ', [Ten], C).
mo_ta_chung(ngay_xay_ra(_, HV, T), C) :-
    ten_hanh_vi(HV, Ten),
    (   var(T) -> dien('Có dữ kiện về thời điểm xảy ra hành vi ~w', [Ten], C)
    ;   dien('Hành vi ~w xảy ra cách đây ~w tháng', [Ten, T], C)
    ).

% Nhóm F
mo_ta_chung(dap_ung_viec_trao_doi_voi_to_chuc_dai_dien,
            'Đáp ứng yêu cầu trao đổi với tổ chức đại diện người lao động').
mo_ta_chung(can_cu_thoi_viec(_, CC), C) :- var(CC), !,
    C = 'Có căn cứ cho thôi việc thuộc nhóm F'.
mo_ta_chung(can_cu_thoi_viec(_, CC), C) :-
    ma_hien_thi(CC, M),
    dien('Có căn cứ cho thôi việc ~w', [M], C).
mo_ta_chung(doi_tuong_thay_doi(X), C) :-
    nonvar(X), ten(X, Ten),
    dien('"~w" là loại thay đổi nêu tại Điều 42', [Ten], C).
mo_ta_chung(ly_do_kinh_te(X), C) :-
    nonvar(X), ten(X, Ten),
    dien('"~w" là lý do kinh tế nêu tại Điều 42', [Ten], C).

% Nhóm G và nghĩa vụ
mo_ta_chung(duoc_tro_cap_thoi_viec(_, _), 'Đủ điều kiện hưởng trợ cấp thôi việc').
mo_ta_chung(muc_tro_cap_thoi_viec(_, Muc), C) :-
    so_gon(Muc, M),
    dien('Mức trợ cấp thôi việc: ~w tháng lương', [M], C).
mo_ta_chung(duoc_tro_cap_mat_viec_lam(_, _), 'Đủ điều kiện hưởng trợ cấp mất việc làm').
mo_ta_chung(muc_tro_cap_mat_viec_lam(_, Muc), C) :-
    so_gon(Muc, M),
    dien('Mức trợ cấp mất việc làm: ~w tháng lương', [M], C).
mo_ta_chung(nam_tinh_tro_cap(_, Nam), C) :-
    so_gon(Nam, N),
    dien('Thời gian tính trợ cấp: ~w năm (thời gian làm việc trừ thời gian đã tham gia bảo hiểm thất nghiệp, tháng lẻ đã làm tròn)', [N], C).
mo_ta_chung(lam_tron_thang_le(Le, Phan), C) :-
    so_gon(Phan, P),
    dien('Phần lẻ ~w tháng được tính là ~w năm', [Le, P], C).
mo_ta_chung(tham_nien(_, T), C) :-
    (   var(T) -> C = 'Có dữ kiện về thời gian đã làm việc'
    ;   dien('Đã làm việc ~w tháng', [T], C)
    ).
mo_ta_chung(thoi_gian_bhtn(_, T), C) :-
    (   var(T) -> C = 'Có dữ kiện về thời gian đã tham gia bảo hiểm thất nghiệp'
    ;   dien('Đã tham gia bảo hiểm thất nghiệp ~w tháng', [T], C)
    ).
mo_ta_chung(tro_cap(_, _, TroCap), C) :-
    ten_tro_cap(TroCap, C).
mo_ta_chung(nghia_vu(_, _, NghiaVu), C) :-
    ten_nghia_vu(NghiaVu, Ten),
    dien('Nghĩa vụ: ~w', [Ten], C).

% Dữ kiện
mo_ta_chung(su_viec(_, SV), C) :-
    (   var(SV) -> C = 'Có sự việc được nêu làm lý do chấm dứt'
    ;   ten_su_viec(SV, C)
    ).
mo_ta_chung(tinh_trang(_, T), C) :-
    nonvar(T), ten(T, Ten),
    dien('Nhân viên ~w', [Ten], C).
mo_ta_chung(doanh_nghiep_co(D), C) :-
    nonvar(D), ten(D, Ten),
    dien('Công ty ~w', [Ten], C).

% Phép so sánh không có diễn giải riêng
mo_ta_chung(A >= B, C) :- dien('~w từ ~w trở lên', [A, B], C).
mo_ta_chung(A > B,  C) :- dien('~w lớn hơn ~w', [A, B], C).
mo_ta_chung(A =< B, C) :- dien('~w không quá ~w', [A, B], C).
mo_ta_chung(A < B,  C) :- dien('~w nhỏ hơn ~w', [A, B], C).

/* ------------------------------------------------------------------
   Tên gọi
   ------------------------------------------------------------------ */

% ten_su_viec(+SuViec, -Cau)
% Sự việc còn tham số chưa gán (khi giải thích một luật không có sự việc
% tương ứng): dùng câu nói chung về loại sự việc.
ten_su_viec(SuViec, Cau) :-
    \+ ground(SuViec), !,
    functor(SuViec, Ten, _),
    ten_su_viec_noi_chung(Ten, Cau).
ten_su_viec(thuong_xuyen_khong_hoan_thanh, 'Thường xuyên không hoàn thành công việc').
ten_su_viec(dieu_tri_lien_tuc(T), C) :- dien('Ốm đau, tai nạn đã điều trị liên tục ~w tháng', [T], C).
ten_su_viec(bat_kha_khang(L), C) :-
    ten_hoac_chua_ro(L, Ten),
    dien('Doanh nghiệp gặp sự kiện: ~w', [Ten], C).
ten_su_viec(vang_mat_sau_tam_hoan(D), C) :- dien('Đã ~w ngày kể từ khi hết thời hạn tạm hoãn hợp đồng mà chưa có mặt', [D], C).
ten_su_viec(du_tuoi_nghi_huu, 'Nhân viên đủ tuổi nghỉ hưu').
ten_su_viec(bo_viec_lien_tuc(D), C) :- dien('Tự ý bỏ việc ~w ngày làm việc liên tục', [D], C).
ten_su_viec(bo_viec_cong_don(D, Ky), C) :-
    ten_hoac_chua_ro(Ky, TenKy),
    dien('Tự ý bỏ việc cộng dồn ~w ngày ~w', [D, TenKy], C).
ten_su_viec(ly_do_bo_viec(L), C) :-
    ten_hoac_chua_ro(L, Ten),
    dien('Bỏ việc vì lý do: ~w', [Ten], C).
ten_su_viec(thong_tin_khong_trung_thuc, 'Cung cấp thông tin không trung thực khi ký hợp đồng').
ten_su_viec(thong_tin_sai_anh_huong_tuyen_dung, 'Thông tin không trung thực làm ảnh hưởng việc tuyển dụng').
ten_su_viec(tai_pham_khi_dang_bi(H), C) :-
    ten_hoac_chua_ro(H, Ten),
    dien('Tái phạm khi đang bị kỷ luật: ~w', [Ten], C).
ten_su_viec(thay_doi(X), C) :-
    ten_hoac_chua_ro(X, Ten),
    dien('Doanh nghiệp thay đổi ~w', [Ten], C).
ten_su_viec(ly_do_kinh_te(X), C) :-
    ten_hoac_chua_ro(X, Ten),
    dien('Doanh nghiệp gặp lý do kinh tế: ~w', [Ten], C).
ten_su_viec(HV, C) :-
    atom(HV), ten(HV, Ten),
    dien('Có hành vi: ~w', [Ten], C).

% ten_su_viec_noi_chung(+TenVịTừ, -Cau)
ten_su_viec_noi_chung(dieu_tri_lien_tuc, 'Ốm đau, tai nạn đã điều trị liên tục nhiều tháng').
ten_su_viec_noi_chung(bat_kha_khang, 'Doanh nghiệp gặp thiên tai, hỏa hoạn, dịch bệnh hoặc phải thu hẹp sản xuất theo yêu cầu cơ quan nhà nước').
ten_su_viec_noi_chung(vang_mat_sau_tam_hoan, 'Chưa có mặt sau khi hết thời hạn tạm hoãn hợp đồng').
ten_su_viec_noi_chung(bo_viec_lien_tuc, 'Tự ý bỏ việc nhiều ngày làm việc liên tục').
ten_su_viec_noi_chung(bo_viec_cong_don, 'Tự ý bỏ việc cộng dồn').
ten_su_viec_noi_chung(ly_do_bo_viec, 'Bỏ việc có lý do').
ten_su_viec_noi_chung(tai_pham_khi_dang_bi, 'Tái phạm khi đang bị kéo dài thời hạn nâng lương hoặc cách chức').
ten_su_viec_noi_chung(thay_doi, 'Doanh nghiệp thay đổi cơ cấu tổ chức, quy trình, công nghệ hoặc sản phẩm').
ten_su_viec_noi_chung(ly_do_kinh_te, 'Doanh nghiệp gặp khủng hoảng, suy thoái kinh tế hoặc thực hiện chính sách tái cơ cấu của Nhà nước').

% ten_hanh_vi(+HanhVi, -Ten)
ten_hanh_vi(HV, Ten) :-
    (   var(HV) -> Ten = 'đang xét'
    ;   ten(HV, Ten) -> true
    ;   term_to_atom(HV, Ten)
    ).

ten_hoac_chua_ro(X, Ten) :-
    (   var(X) -> Ten = 'chưa nêu'
    ;   ten(X, Ten) -> true
    ;   term_to_atom(X, Ten)
    ).

% ten(?Ma, ?TenTiengViet)
% Hành vi kỷ luật
ten(trom_cap, 'trộm cắp').
ten(tham_o, 'tham ô').
ten(danh_bac, 'đánh bạc').
ten(co_y_gay_thuong_tich, 'cố ý gây thương tích').
ten(su_dung_ma_tuy, 'sử dụng ma túy tại nơi làm việc').
ten(tiet_lo_bi_mat_kinh_doanh, 'tiết lộ bí mật kinh doanh').
ten(tiet_lo_bi_mat_cong_nghe, 'tiết lộ bí mật công nghệ').
ten(gay_thiet_hai_nghiem_trong, 'gây thiệt hại nghiêm trọng').
ten(de_doa_gay_thiet_hai_dac_biet_nghiem_trong, 'đe dọa gây thiệt hại đặc biệt nghiêm trọng').
ten(xam_pham_quyen_so_huu_tri_tue, 'xâm phạm quyền sở hữu trí tuệ').
ten(quay_roi_tinh_duc, 'quấy rối tình dục tại nơi làm việc').
ten(tai_pham, 'tái phạm khi chưa được xóa kỷ luật').
ten(bo_viec_cong_don, 'tự ý bỏ việc cộng dồn').
ten(keo_dai_thoi_han_nang_luong, 'kéo dài thời hạn nâng lương').
ten(cach_chuc, 'cách chức').
ten(trong_30_ngay, 'trong 30 ngày').
ten(trong_365_ngay, 'trong 365 ngày').
% Lý do
ten(thien_tai, 'thiên tai').
ten(hoa_hoan, 'hỏa hoạn').
ten(dich_benh, 'dịch bệnh').
ten(thu_hep_theo_yeu_cau_co_quan_nha_nuoc, 'thu hẹp sản xuất theo yêu cầu cơ quan nhà nước').
ten(ban_than_om_co_xac_nhan, 'bản thân ốm có xác nhận').
ten(than_nhan_om_co_xac_nhan, 'thân nhân ốm có xác nhận').
ten(truong_hop_noi_quy_quy_dinh, 'trường hợp nội quy quy định').
ten(co_cau_to_chuc, 'cơ cấu tổ chức').
ten(quy_trinh, 'quy trình').
ten(cong_nghe, 'công nghệ').
ten(san_pham, 'sản phẩm').
ten(khung_hoang_kinh_te, 'khủng hoảng kinh tế').
ten(suy_thoai_kinh_te, 'suy thoái kinh tế').
ten(chinh_sach_tai_co_cau_cua_nha_nuoc, 'thực hiện chính sách tái cơ cấu của Nhà nước').
% Tình trạng nhân viên (đọc sau chữ "Nhân viên")
ten(dang_dieu_tri, 'đang điều trị ốm đau, tai nạn theo chỉ định').
ten(dang_nghi_duoc_dong_y, 'đang nghỉ hằng năm, nghỉ việc riêng hoặc nghỉ khác được công ty đồng ý').
ten(mang_thai, 'đang mang thai').
ten(nghi_thai_san, 'đang nghỉ thai sản').
ten(nuoi_con_duoi_12_thang, 'đang nuôi con dưới 12 tháng tuổi').
ten(nghi_om, 'đang nghỉ ốm').
ten(chua_hoi_phuc_kha_nang_lao_dong, 'chưa hồi phục khả năng lao động').
ten(bi_tam_giu, 'đang bị tạm giữ').
ten(bi_tam_giam, 'đang bị tạm giam').
ten(cho_ket_qua_dieu_tra, 'đang chờ kết quả điều tra của cơ quan có thẩm quyền').
ten(co_thoa_thuan_khac_ve_nghi_huu, 'có thỏa thuận khác về việc đủ tuổi nghỉ hưu').
ten(da_duoc_xoa_ky_luat, 'đã được xóa kỷ luật').
ten(du_dieu_kien_huong_luong_huu, 'đã đủ điều kiện hưởng lương hưu').
% Điều kiện doanh nghiệp (đọc sau chữ "Công ty")
ten(quy_che_danh_gia, 'có quy chế đánh giá mức độ hoàn thành công việc').
ten(da_tim_moi_bien_phap_khac_phuc, 'đã tìm mọi biện pháp khắc phục').
ten(buoc_phai_giam_cho_lam_viec, 'vẫn buộc phải giảm chỗ làm việc').
ten(noi_quy_quy_dinh_quay_roi_tinh_duc, 'có nội quy quy định về quấy rối tình dục tại nơi làm việc').
ten(phuong_an_su_dung_lao_dong, 'đã lập phương án sử dụng lao động').
ten(to_chuc_dai_dien_nguoi_lao_dong, 'có tổ chức đại diện người lao động tại cơ sở').
ten(da_trao_doi_voi_to_chuc_dai_dien, 'đã trao đổi với tổ chức đại diện người lao động').
% Đối tượng nhận thông báo
ten(nguoi_lao_dong, 'người lao động').
ten(uy_ban_nhan_dan_cap_tinh, 'Ủy ban nhân dân cấp tỉnh').

% ten_loi_nhap_lieu(+Loi, -Cau)
ten_loi_nhap_lieu(thoi_han_vuot_toi_da(Thang, ToiDa), C) :-
    dien('Lỗi nhập liệu: hợp đồng xác định thời hạn ~w tháng vượt thời hạn tối đa ~w tháng (Điều 20). Hãy kiểm tra lại thời hạn hợp đồng.', [Thang, ToiDa], C).
ten_loi_nhap_lieu(thoi_han_bang_khong,
                 'Lỗi nhập liệu: hợp đồng xác định thời hạn phải dài ít nhất 1 tháng.').
ten_loi_nhap_lieu(so_lieu_khong_hop_le(Nhan, GiaTri), C) :-
    format(atom(C), 'Lỗi nhập liệu: ~w phải là số nguyên không âm (đã nhập ~q).',
           [Nhan, GiaTri]).
ten_loi_nhap_lieu(bhtn_vuot_tham_nien(BaoHiem, LamViec), C) :-
    dien('Lỗi nhập liệu: số tháng tham gia bảo hiểm thất nghiệp (~w) vượt số tháng đã làm việc (~w).',
         [BaoHiem, LamViec], C).
ten_loi_nhap_lieu(mau_thuan_co_khong(F), C) :-
    mo_ta_chac('-', F, MoTa),
    dien('Lỗi nhập liệu: cùng một dữ kiện được xác nhận cả Có và Không. ~w', [MoTa], C).
ten_loi_nhap_lieu(gia_tri_mau_thuan(Cu, Moi), C) :-
    mo_ta_chac('-', Cu, MoTaCu),
    mo_ta_chac('-', Moi, MoTaMoi),
    dien('Lỗi nhập liệu: hai giá trị khác nhau cho cùng một trường. Đã có: ~w. Giá trị mới: ~w.',
         [MoTaCu, MoTaMoi], C).

:- multifile prolog:message//1.
prolog:message(error(loi_nhap_lieu(Loi), _)) -->
    { ten_loi_nhap_lieu(Loi, Cau) },
    [ '~w'-[Cau] ].

% ten_con_duong(?Ma, ?Ten)
ten_con_duong(don_phuong, 'Đơn phương chấm dứt hợp đồng').
ten_con_duong(sa_thai, 'Sa thải kỷ luật').
ten_con_duong(cho_thoi_viec, 'Cho thôi việc vì cơ cấu hoặc kinh tế').

% ten_phuong_an(+PhuongAn, -Ten)
ten_phuong_an(don_phuong(CC), C) :-
    (   var(CC) -> C = 'Đơn phương chấm dứt hợp đồng'
    ;   ma_hien_thi(CC, M), tieu_de(CC, TD),
        dien('Đơn phương chấm dứt theo căn cứ ~w: ~w', [M, TD], C)
    ).
ten_phuong_an(sa_thai(HV), C) :-
    (   var(HV) -> C = 'Sa thải kỷ luật'
    ;   ten_hanh_vi(HV, Ten),
        dien('Sa thải vì hành vi ~w', [Ten], C)
    ).
ten_phuong_an(cho_thoi_viec(CC), C) :-
    (   var(CC) -> C = 'Cho thôi việc vì cơ cấu hoặc kinh tế'
    ;   ma_hien_thi(CC, M), tieu_de(CC, TD),
        dien('Cho thôi việc theo căn cứ ~w: ~w', [M, TD], C)
    ).

% ten_thoi_han(+ThoiHan, -Ten)
ten_thoi_han(TH, Ten) :-
    (   var(TH) -> Ten = 'chưa tính được'
    ;   TH == khong_can -> Ten = 'không phải báo trước'
    ;   TH = ngay(N) -> dien('ít nhất ~w ngày', [N], Ten)
    ;   TH = ngay_lam_viec(N) -> dien('ít nhất ~w ngày làm việc', [N], Ten)
    ).

% ten_tro_cap(+TroCap, -Ten)
ten_tro_cap(TC, Ten) :-
    (   var(TC) -> Ten = 'Có trợ cấp'
    ;   TC = thoi_viec(M) -> so_gon(M, S), dien('Trợ cấp thôi việc: ~w tháng lương', [S], Ten)
    ;   TC = mat_viec_lam(M) -> so_gon(M, S), dien('Trợ cấp mất việc làm: ~w tháng lương', [S], Ten)
    ;   TC == khong_co -> Ten = 'Không có trợ cấp thôi việc hay trợ cấp mất việc làm'
    ).

% ten_nghia_vu(+NghiaVu, -Ten)
ten_nghia_vu(NV, Ten) :-
    (   var(NV) -> Ten = 'chưa tính được'
    ;   NV = bao_truoc(TH, _), TH == khong_can -> Ten = 'Không phải báo trước'
    ;   NV = bao_truoc(TH, DoiTuong) ->
            ten_thoi_han(TH, TenTH),
            ten_danh_sach(DoiTuong, TenDT),
            dien('Báo trước ~w cho ~w', [TenTH, TenDT], Ten)
    ;   NV = tro_cap(TC) -> ten_tro_cap(TC, Ten)
    ;   NV = thanh_toan_trong(ngay_lam_viec(N)) ->
            dien('Thanh toán mọi khoản trong ~w ngày làm việc kể từ ngày chấm dứt', [N], Ten)
    ).

ten_danh_sach(DS, Ten) :-
    (   is_list(DS)
    ->  maplist(ten_hoac_chua_ro, DS, Tens),
        atomic_list_concat(Tens, ' và ', Ten)
    ;   Ten = 'chưa nêu'
    ).


/* ------------------------------------------------------------------
   Tiện ích
   ------------------------------------------------------------------ */

% ma_hien_thi(+Ma, -ChuHoa): b6 -> 'B6'
ma_hien_thi(Ma, Hien) :-
    (   var(Ma) -> Hien = 'đang xét'
    ;   atom(Ma) -> upcase_atom(Ma, Hien)
    ;   term_to_atom(Ma, Hien)
    ).

% so_gon(+So, -Hien): số nguyên giữ nguyên, số thực làm tròn hai chữ số.
so_gon(X, Hien) :-
    (   var(X) -> Hien = 'chưa tính được'
    ;   integer(X) -> Hien = X
    ;   number(X), X =:= round(X) -> Hien is round(X)
    ;   number(X) -> format(atom(Hien), '~2f', [X])
    ;   Hien = X
    ).

% dien(+Mau, +DoiSo, -Cau): như format/3, biến chưa gán hiện thành chữ 'chưa rõ'.
dien(Mau, DoiSo, Cau) :-
    maplist(the_bien, DoiSo, DoiSo1),
    format(atom(Cau), Mau, DoiSo1).

the_bien(X, Y) :-
    (   var(X) -> Y = 'chưa rõ'
    ;   float(X) -> so_gon(X, Y)
    ;   Y = X
    ).
