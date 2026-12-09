:- encoding(utf8).
/*  luat.pl — CƠ SỞ TRI THỨC (Knowledge Base)

    35 luật ở mục 4 của plan, chia 7 nhóm A–G, mã hóa từ Bộ luật Lao động
    số 45/2019/QH14. Tệp này KHÔNG chứa dữ kiện về nhân viên nào; dữ kiện
    nằm trong các tệp các tệp trong kich_ban và được truy cập qua co_so_du_kien.pl.

    Quy ước:
      - Mỗi mệnh đề luật mở đầu bằng luat(Ma). Đây là nhãn, luôn đúng;
        bộ thông dịch giải thích (giai_thich.pl) đọc nhãn này để dẫn lại
        điều khoản qua nguon/2.
      - Không dùng cắt (!) hay if-then-else trong tệp này, để bộ thông dịch
        giải thích chứng minh lại được từng mệnh đề.
      - Mệnh đề không có luat(Ma) là bảng tra phục vụ một luật, mã luật mà
        nó phục vụ ghi ở chú thích.
*/

% luat(+Ma): nhãn mã luật, luôn đúng.
luat(_).

/* ------------------------------------------------------------------
   Nhãn nguồn và tên ngắn của 35 luật
   ------------------------------------------------------------------ */

% nguon(?Ma, ?DieuKhoan)
nguon(a1, 'Điều 20').
nguon(a2, 'Điều 20').
nguon(a3, 'Điều 20').
nguon(b1, 'Điều 36 khoản 1 điểm a').
nguon(b2, 'Điều 36 khoản 1 điểm b').
nguon(b3, 'Điều 36 khoản 1 điểm c').
nguon(b4, 'Điều 36 khoản 1 điểm d').
nguon(b5, 'Điều 36 khoản 1 điểm đ').
nguon(b6, 'Điều 36 khoản 1 điểm e').
nguon(b7, 'Điều 36 khoản 1 điểm g').
nguon(c1, 'Điều 37 khoản 1').
nguon(c2, 'Điều 37 khoản 2').
nguon(c3, 'Điều 37 khoản 3, Điều 137').
nguon(c4, 'Tổng hợp Điều 36 và Điều 37').
nguon(d1, 'Điều 36 khoản 2').
nguon(d2, 'Điều 36 khoản 2').
nguon(d3, 'Điều 36 khoản 2').
nguon(d4, 'Điều 36 khoản 3').
nguon(e1, 'Điều 125 khoản 1').
nguon(e2, 'Điều 125 khoản 2').
nguon(e3, 'Điều 125 khoản 3').
nguon(e4, 'Điều 125 khoản 4').
nguon(e5, 'Điều 125 khoản 4').
nguon(e6, 'Điều 122 khoản 4').
nguon(e7, 'Điều 123').
nguon(e8, 'Tổng hợp Điều 122, 123 và 125').
nguon(f1, 'Điều 42').
nguon(f2, 'Điều 42').
nguon(f3, 'Điều 42, Điều 44').
nguon(f4, 'Điều 42').
nguon(g1, 'Điều 46').
nguon(g2, 'Điều 46').
nguon(g3, 'Điều 47').
nguon(g4, 'Điều 46, Điều 47').
nguon(g5, 'Điều 48').

% tieu_de(?Ma, ?TenNgan): tên ngắn của luật, dùng khi in giải thích.
tieu_de(a1, 'Hợp đồng không xác định thời hạn').
tieu_de(a2, 'Hợp đồng xác định thời hạn dài').
tieu_de(a3, 'Hợp đồng xác định thời hạn ngắn').
tieu_de(b1, 'Thường xuyên không hoàn thành công việc theo quy chế').
tieu_de(b2, 'Ốm đau, tai nạn đã điều trị liên tục quá ngưỡng').
tieu_de(b3, 'Thiên tai, hỏa hoạn, dịch bệnh hoặc thu hẹp sản xuất theo yêu cầu').
tieu_de(b4, 'Không có mặt sau khi hết thời hạn tạm hoãn hợp đồng').
tieu_de(b5, 'Đủ tuổi nghỉ hưu').
tieu_de(b6, 'Tự ý bỏ việc nhiều ngày làm việc liên tục').
tieu_de(b7, 'Cung cấp thông tin không trung thực khi ký hợp đồng').
tieu_de(c1, 'Cấm đơn phương khi đang điều trị ốm đau, tai nạn').
tieu_de(c2, 'Cấm đơn phương khi đang nghỉ được công ty đồng ý').
tieu_de(c3, 'Cấm đơn phương khi mang thai, nghỉ thai sản, nuôi con nhỏ').
tieu_de(c4, 'Đơn phương chấm dứt hợp pháp').
tieu_de(d1, 'Báo trước với hợp đồng không xác định thời hạn').
tieu_de(d2, 'Báo trước với hợp đồng xác định thời hạn dài').
tieu_de(d3, 'Báo trước với hợp đồng ngắn hoặc căn cứ B2').
tieu_de(d4, 'Không phải báo trước với căn cứ B4, B6').
tieu_de(e1, 'Trộm cắp, tham ô, đánh bạc, cố ý gây thương tích, dùng ma túy').
tieu_de(e2, 'Tiết lộ bí mật, xâm phạm sở hữu trí tuệ, gây thiệt hại nghiêm trọng, quấy rối tình dục').
tieu_de(e3, 'Tái phạm khi chưa được xóa kỷ luật').
tieu_de(e4, 'Tự ý bỏ việc cộng dồn').
tieu_de(e5, 'Lý do chính đáng khi bỏ việc').
tieu_de(e6, 'Thời gian không được xử lý kỷ luật').
tieu_de(e7, 'Thời hiệu xử lý kỷ luật').
tieu_de(e8, 'Sa thải hợp pháp').
tieu_de(f1, 'Thay đổi cơ cấu, công nghệ').
tieu_de(f2, 'Lý do kinh tế').
tieu_de(f3, 'Phương án sử dụng lao động và trao đổi với tổ chức đại diện').
tieu_de(f4, 'Báo trước cho Ủy ban nhân dân cấp tỉnh và người lao động').
tieu_de(g1, 'Điều kiện hưởng trợ cấp thôi việc').
tieu_de(g2, 'Mức trợ cấp thôi việc').
tieu_de(g3, 'Trợ cấp mất việc làm').
tieu_de(g4, 'Sa thải thì không có trợ cấp').
tieu_de(g5, 'Thời hạn thanh toán').


/* ==================================================================
   BA CON ĐƯỜNG CHẤM DỨT HỢP ĐỒNG
   phuong_an(?NV, ?PhuongAn)
   ================================================================== */

% C4 (Tổng hợp Điều 36, 37): đơn phương hợp pháp khi có ít nhất một căn cứ
% nhóm B và không rơi vào C1 đến C3.
phuong_an(NV, don_phuong(CanCu)) :-
    luat(c4),
    can_cu_don_phuong(NV, CanCu),
    \+ bi_cam_don_phuong(NV, CanCu).

% E8 (Tổng hợp Điều 122, 123, 125): sa thải hợp pháp khi có hành vi E1 đến
% E4, không rơi vào E6 và còn thời hiệu E7.
phuong_an(NV, sa_thai(HanhVi)) :-
    luat(e8),
    hanh_vi_sa_thai(NV, HanhVi),
    con_thoi_hieu(NV, HanhVi),
    \+ dang_duoc_bao_ve(NV).

% F3 (Điều 42, 44): cho thôi việc vì cơ cấu hoặc kinh tế chỉ hợp pháp khi
% đã lập phương án sử dụng lao động và trao đổi với tổ chức đại diện
% người lao động.
phuong_an(NV, cho_thoi_viec(CanCu)) :-
    luat(f3),
    can_cu_thoi_viec(NV, CanCu),
    doanh_nghiep_co(phuong_an_su_dung_lao_dong),
    dap_ung_viec_trao_doi_voi_to_chuc_dai_dien.


/* ==================================================================
   NHÓM A. PHÂN LOẠI HỢP ĐỒNG (Điều 20)
   loai_hop_dong(?NV, ?Loai)   Loai thuộc a1, a2, a3
   ================================================================== */

% A1 (Điều 20): hợp đồng không ghi thời hạn là loại không xác định thời hạn.
loai_hop_dong(NV, a1) :-
    luat(a1),
    hop_dong(NV, khong_xac_dinh).

% A2 (Điều 20): thời hạn từ 12 đến 36 tháng là loại xác định thời hạn dài.
loai_hop_dong(NV, a2) :-
    luat(a2),
    hop_dong(NV, xac_dinh(Thang)),
    Thang >= 12,
    thoi_han_toi_da_hop_dong(ToiDa),
    Thang =< ToiDa.

% A3 (Điều 20): thời hạn dưới 12 tháng là loại xác định thời hạn ngắn.
loai_hop_dong(NV, a3) :-
    luat(a3),
    hop_dong(NV, xac_dinh(Thang)),
    Thang < 12.


% Bảng của A2 (Điều 20): hợp đồng xác định thời hạn tối đa 36 tháng.
thoi_han_toi_da_hop_dong(36).

% loi_nhap_lieu(+DuKien, -Loi): kiểm tra giá trị của một dữ kiện đầy đủ.
loi_nhap_lieu(F, so_lieu_khong_hop_le(Nhan, So)) :-
    so_lieu_nhap(F, Nhan, So),
    \+ (integer(So), So >= 0).
loi_nhap_lieu(hop_dong(_, xac_dinh(0)), thoi_han_bang_khong).
loi_nhap_lieu(hop_dong(_, xac_dinh(Thang)),
              thoi_han_vuot_toi_da(Thang, ToiDa)) :-
    integer(Thang),
    thoi_han_toi_da_hop_dong(ToiDa),
    Thang > ToiDa.

so_lieu_nhap(hop_dong(_, xac_dinh(So)), 'Thời hạn hợp đồng (tháng)', So).
so_lieu_nhap(tham_nien(_, So), 'Số tháng đã làm việc', So).
so_lieu_nhap(thoi_gian_bhtn(_, So), 'Số tháng đã tham gia bảo hiểm thất nghiệp', So).
so_lieu_nhap(ngay_xay_ra(_, _, So), 'Số tháng kể từ khi xảy ra hành vi', So).
so_lieu_nhap(su_viec(_, dieu_tri_lien_tuc(So)), 'Số tháng điều trị liên tục', So).
so_lieu_nhap(su_viec(_, vang_mat_sau_tam_hoan(So)), 'Số ngày vắng mặt sau tạm hoãn', So).
so_lieu_nhap(su_viec(_, bo_viec_lien_tuc(So)), 'Số ngày làm việc bỏ liên tục', So).
so_lieu_nhap(su_viec(_, bo_viec_cong_don(So, _)), 'Số ngày bỏ việc cộng dồn', So).


/* ==================================================================
   NHÓM B. CĂN CỨ ĐƠN PHƯƠNG CHẤM DỨT (Điều 36 khoản 1)
   can_cu_don_phuong(?NV, ?CanCu)   CanCu thuộc b1 … b7
   ================================================================== */

% B1 (Điều 36 khoản 1 điểm a): thường xuyên không hoàn thành công việc theo
% tiêu chí trong quy chế của công ty.
can_cu_don_phuong(NV, b1) :-
    luat(b1),
    su_viec(NV, thuong_xuyen_khong_hoan_thanh),
    doanh_nghiep_co(quy_che_danh_gia).

% B2 (Điều 36 khoản 1 điểm b): ốm đau, tai nạn đã điều trị liên tục quá
% ngưỡng mà khả năng lao động chưa hồi phục (đã chốt, CAU_HOI.md câu 3);
% ngưỡng phụ thuộc loại hợp đồng.
can_cu_don_phuong(NV, b2) :-
    luat(b2),
    loai_hop_dong(NV, Loai),
    su_viec(NV, dieu_tri_lien_tuc(Thang)),
    nguong_dieu_tri(NV, Loai, Nguong),
    dat_nguong(Thang, Nguong),
    tinh_trang(NV, chua_hoi_phuc_kha_nang_lao_dong).

% B3 (Điều 36 khoản 1 điểm c): thiên tai, hỏa hoạn, dịch bệnh hoặc phải thu
% hẹp sản xuất theo yêu cầu cơ quan nhà nước, đã tìm mọi cách khắc phục
% nhưng vẫn phải giảm chỗ làm.
can_cu_don_phuong(NV, b3) :-
    luat(b3),
    su_viec(NV, bat_kha_khang(LyDo)),
    ly_do_bat_kha_khang(LyDo),
    doanh_nghiep_co(da_tim_moi_bien_phap_khac_phuc),
    doanh_nghiep_co(buoc_phai_giam_cho_lam_viec).

% B4 (Điều 36 khoản 1 điểm d): không có mặt sau 15 ngày kể từ khi hết thời
% hạn tạm hoãn hợp đồng.
can_cu_don_phuong(NV, b4) :-
    luat(b4),
    su_viec(NV, vang_mat_sau_tam_hoan(Ngay)),
    Ngay > 15.

% B5 (Điều 36 khoản 1 điểm đ): đủ tuổi nghỉ hưu, trừ khi có thỏa thuận khác.
can_cu_don_phuong(NV, b5) :-
    luat(b5),
    su_viec(NV, du_tuoi_nghi_huu),
    \+ tinh_trang(NV, co_thoa_thuan_khac_ve_nghi_huu).

% B6 (Điều 36 khoản 1 điểm e): tự ý bỏ việc từ 5 ngày làm việc liên tục trở
% lên mà không có lý do chính đáng.
can_cu_don_phuong(NV, b6) :-
    luat(b6),
    su_viec(NV, bo_viec_lien_tuc(Ngay)),
    Ngay >= 5,
    \+ co_ly_do_chinh_dang(NV).

% B7 (Điều 36 khoản 1 điểm g): cung cấp thông tin không trung thực khi ký
% hợp đồng, làm ảnh hưởng việc tuyển dụng.
can_cu_don_phuong(NV, b7) :-
    luat(b7),
    su_viec(NV, thong_tin_khong_trung_thuc),
    su_viec(NV, thong_tin_sai_anh_huong_tuyen_dung).

% Bảng ngưỡng điều trị của B2 (Điều 36 khoản 1 điểm b):
%   loại A1: 12 tháng; loại A2: 6 tháng; loại A3: quá nửa thời hạn hợp đồng.
% nguong_dieu_tri(+NV, +Loai, -Nguong)   Nguong = tu(Thang) hoặc qua(Thang)
nguong_dieu_tri(_, a1, tu(12)).
nguong_dieu_tri(_, a2, tu(6)).
nguong_dieu_tri(NV, a3, qua(NuaThoiHan)) :-
    hop_dong(NV, xac_dinh(ThoiHan)),
    NuaThoiHan is ThoiHan / 2.

% dat_nguong(+ThangDieuTri, +Nguong): phục vụ B2.
dat_nguong(Thang, tu(Nguong))  :- Thang >= Nguong.
dat_nguong(Thang, qua(Nguong)) :- Thang > Nguong.

% Bảng lý do của B3 (Điều 36 khoản 1 điểm c).
ly_do_bat_kha_khang(thien_tai).
ly_do_bat_kha_khang(hoa_hoan).
ly_do_bat_kha_khang(dich_benh).
ly_do_bat_kha_khang(thu_hep_theo_yeu_cau_co_quan_nha_nuoc).


/* ==================================================================
   NHÓM C. TRƯỜNG HỢP BỊ CẤM ĐƠN PHƯƠNG (Điều 37, Điều 137)
   bi_cam_don_phuong(+NV, +CanCu)
   (C4 là mệnh đề phuong_an thứ nhất ở trên.)
   ================================================================== */

% C1 (Điều 37 khoản 1): đang điều trị ốm đau, tai nạn theo chỉ định thì
% không được chấm dứt, trừ khi căn cứ là B2.
bi_cam_don_phuong(NV, CanCu) :-
    luat(c1),
    tinh_trang(NV, dang_dieu_tri),
    CanCu \== b2.

% C2 (Điều 37 khoản 2): đang nghỉ hằng năm, nghỉ việc riêng hoặc nghỉ khác
% được công ty đồng ý thì không được chấm dứt.
bi_cam_don_phuong(NV, _) :-
    luat(c2),
    tinh_trang(NV, dang_nghi_duoc_dong_y).

% C3 (Điều 37 khoản 3, Điều 137): đang mang thai, nghỉ thai sản hoặc nuôi
% con dưới 12 tháng tuổi thì không được chấm dứt.
bi_cam_don_phuong(NV, _) :-
    luat(c3),
    tinh_trang_thai_san(TinhTrang),
    tinh_trang(NV, TinhTrang).

% Bảng tình trạng thai sản, dùng chung cho C3 và E6.
tinh_trang_thai_san(mang_thai).
tinh_trang_thai_san(nghi_thai_san).
tinh_trang_thai_san(nuoi_con_duoi_12_thang).


/* ==================================================================
   NHÓM D. THỜI HẠN BÁO TRƯỚC (Điều 36 khoản 2 và 3)
   bao_truoc(+NV, +CanCu, -ThoiHan)
   ThoiHan = ngay(N) | ngay_lam_viec(N) | khong_can
   ================================================================== */

% D1 (Điều 36 khoản 2): hợp đồng loại A1 báo trước ít nhất 45 ngày.
bao_truoc(NV, CanCu, ngay(45)) :-
    luat(d1),
    bao_truoc_theo_loai_hop_dong(CanCu),
    loai_hop_dong(NV, a1).

% D2 (Điều 36 khoản 2): hợp đồng loại A2 báo trước ít nhất 30 ngày.
bao_truoc(NV, CanCu, ngay(30)) :-
    luat(d2),
    bao_truoc_theo_loai_hop_dong(CanCu),
    loai_hop_dong(NV, a2).

% D3 (Điều 36 khoản 2): hợp đồng loại A3 báo trước ít nhất 3 ngày làm việc.
bao_truoc(NV, CanCu, ngay_lam_viec(3)) :-
    luat(d3),
    bao_truoc_theo_loai_hop_dong(CanCu),
    loai_hop_dong(NV, a3).

% D3 (Điều 36 khoản 2): căn cứ là B2 thì báo trước ít nhất 3 ngày làm việc.
bao_truoc(_, CanCu, ngay_lam_viec(3)) :-
    luat(d3),
    CanCu == b2.

% D4 (Điều 36 khoản 3): căn cứ là B4 hoặc B6 thì không phải báo trước.
bao_truoc(_, CanCu, khong_can) :-
    luat(d4),
    can_cu_khong_phai_bao_truoc(CanCu).

% Bảng của D4.
can_cu_khong_phai_bao_truoc(b4).
can_cu_khong_phai_bao_truoc(b6).

% Phục vụ D1–D3: thời hạn chỉ tính theo loại hợp đồng khi căn cứ không thuộc
% phần riêng của D3 (B2) và D4 (B4, B6).
bao_truoc_theo_loai_hop_dong(CanCu) :-
    CanCu \== b2,
    \+ can_cu_khong_phai_bao_truoc(CanCu).


/* ==================================================================
   NHÓM E. SA THẢI KỶ LUẬT (Điều 122, 123, 125)
   (E8 là mệnh đề phuong_an thứ hai ở trên.)
   ================================================================== */

% hanh_vi_sa_thai(?NV, ?HanhVi)

% E1 (Điều 125 khoản 1): trộm cắp, tham ô, đánh bạc, cố ý gây thương tích,
% dùng ma túy tại nơi làm việc.
hanh_vi_sa_thai(NV, HanhVi) :-
    luat(e1),
    su_viec(NV, HanhVi),
    hanh_vi_khoan_1(HanhVi).

% E2 (Điều 125 khoản 2): tiết lộ bí mật kinh doanh, công nghệ; xâm phạm
% quyền sở hữu trí tuệ; gây thiệt hại nghiêm trọng hoặc đe dọa gây thiệt hại
% đặc biệt nghiêm trọng.
hanh_vi_sa_thai(NV, HanhVi) :-
    luat(e2),
    su_viec(NV, HanhVi),
    hanh_vi_khoan_2(HanhVi).

% E2 (Điều 125 khoản 2): quấy rối tình dục tại nơi làm việc theo nội quy.
hanh_vi_sa_thai(NV, quay_roi_tinh_duc) :-
    luat(e2),
    su_viec(NV, quay_roi_tinh_duc),
    doanh_nghiep_co(noi_quy_quy_dinh_quay_roi_tinh_duc).

% E3 (Điều 125 khoản 3): tái phạm khi đang bị kéo dài thời hạn nâng lương
% hoặc cách chức, chưa được xóa kỷ luật.
hanh_vi_sa_thai(NV, tai_pham) :-
    luat(e3),
    su_viec(NV, tai_pham_khi_dang_bi(HinhThuc)),
    hinh_thuc_ky_luat_khoan_3(HinhThuc),
    \+ tinh_trang(NV, da_duoc_xoa_ky_luat).

% E4 (Điều 125 khoản 4): tự ý bỏ việc cộng dồn 5 ngày trong 30 ngày, hoặc
% 20 ngày trong 365 ngày, không có lý do chính đáng.
hanh_vi_sa_thai(NV, bo_viec_cong_don) :-
    luat(e4),
    bo_viec_cong_don_du_nguong(NV),
    \+ co_ly_do_chinh_dang(NV).

% Bảng hành vi của E1.
hanh_vi_khoan_1(trom_cap).
hanh_vi_khoan_1(tham_o).
hanh_vi_khoan_1(danh_bac).
hanh_vi_khoan_1(co_y_gay_thuong_tich).
hanh_vi_khoan_1(su_dung_ma_tuy).

% Bảng hành vi của E2 (trừ quấy rối tình dục, có mệnh đề riêng).
hanh_vi_khoan_2(tiet_lo_bi_mat_kinh_doanh).
hanh_vi_khoan_2(tiet_lo_bi_mat_cong_nghe).
hanh_vi_khoan_2(xam_pham_quyen_so_huu_tri_tue).
hanh_vi_khoan_2(gay_thiet_hai_nghiem_trong).
hanh_vi_khoan_2(de_doa_gay_thiet_hai_dac_biet_nghiem_trong).

% Bảng hình thức kỷ luật của E3.
hinh_thuc_ky_luat_khoan_3(keo_dai_thoi_han_nang_luong).
hinh_thuc_ky_luat_khoan_3(cach_chuc).

% Bảng ngưỡng của E4: 5 ngày trong 30 ngày, 20 ngày trong 365 ngày.
nguong_bo_viec_cong_don(trong_30_ngay, 5).
nguong_bo_viec_cong_don(trong_365_ngay, 20).

% Phục vụ E4: số ngày bỏ việc cộng dồn đạt ngưỡng.
bo_viec_cong_don_du_nguong(NV) :-
    su_viec(NV, bo_viec_cong_don(Ngay, Ky)),
    nguong_bo_viec_cong_don(Ky, Nguong),
    Ngay >= Nguong.
% Phục vụ E4: các ngày bỏ việc liên tục cũng là ngày bỏ việc cộng dồn trong
% 30 ngày (kịch bản 1 của plan).
bo_viec_cong_don_du_nguong(NV) :-
    su_viec(NV, bo_viec_lien_tuc(Ngay)),
    nguong_bo_viec_cong_don(trong_30_ngay, Nguong),
    Ngay >= Nguong.

% E5 (Điều 125 khoản 4): lý do chính đáng gồm thiên tai, hỏa hoạn, bản thân
% hoặc thân nhân ốm có xác nhận, và trường hợp nội quy quy định.
% Dùng chung cho B6 và E4.
co_ly_do_chinh_dang(NV) :-
    luat(e5),
    ly_do_chinh_dang(LyDo),
    su_viec(NV, ly_do_bo_viec(LyDo)).

% Bảng lý do của E5.
ly_do_chinh_dang(thien_tai).
ly_do_chinh_dang(hoa_hoan).
ly_do_chinh_dang(ban_than_om_co_xac_nhan).
ly_do_chinh_dang(than_nhan_om_co_xac_nhan).
ly_do_chinh_dang(truong_hop_noi_quy_quy_dinh).

% E6 (Điều 122 khoản 4): không xử lý kỷ luật khi nhân viên đang nghỉ ốm,
% nghỉ được đồng ý, bị tạm giữ, bị tạm giam, chờ kết quả điều tra của cơ
% quan có thẩm quyền, mang thai, nghỉ thai sản, nuôi con dưới 12 tháng.
dang_duoc_bao_ve(NV) :-
    luat(e6),
    tinh_trang_khong_xu_ly_ky_luat(TinhTrang),
    tinh_trang(NV, TinhTrang).

% Bảng tình trạng của E6.
tinh_trang_khong_xu_ly_ky_luat(nghi_om).
tinh_trang_khong_xu_ly_ky_luat(dang_nghi_duoc_dong_y).
tinh_trang_khong_xu_ly_ky_luat(bi_tam_giu).
tinh_trang_khong_xu_ly_ky_luat(bi_tam_giam).
tinh_trang_khong_xu_ly_ky_luat(cho_ket_qua_dieu_tra).
tinh_trang_khong_xu_ly_ky_luat(TinhTrang) :-
    tinh_trang_thai_san(TinhTrang).

% Các tình trạng được ô xác nhận trên web phủ định theo mặc định.
tinh_trang_bao_ve(dang_dieu_tri). % C1
tinh_trang_bao_ve(TinhTrang) :-
    tinh_trang_khong_xu_ly_ky_luat(TinhTrang). % gồm C2, C3 và E6

% E7 (Điều 123): còn thời hiệu khi số tháng kể từ ngày vi phạm chưa vượt
% thời hiệu.
con_thoi_hieu(NV, HanhVi) :-
    luat(e7),
    ngay_xay_ra(NV, HanhVi, Thang),
    thoi_hieu(HanhVi, Han),
    Thang =< Han.

% E7 (Điều 123): thời hiệu là 12 tháng nếu hành vi liên quan trực tiếp đến
% tài chính, tài sản, tiết lộ bí mật kinh doanh, bí mật công nghệ. Các hành
% vi được xếp vào nhóm này liệt kê ở bảng lien_quan_tai_chinh_tai_san_bi_mat/1
% bên dưới.
thoi_hieu(HanhVi, 12) :-
    luat(e7),
    lien_quan_tai_chinh_tai_san_bi_mat(HanhVi).
% E7 (Điều 123): các hành vi không có trong bảng đó, thời hiệu là 6 tháng.
thoi_hieu(HanhVi, 6) :-
    luat(e7),
    \+ lien_quan_tai_chinh_tai_san_bi_mat(HanhVi).

% Bảng của E7: sáu hành vi có thời hiệu 12 tháng, vì liên quan trực tiếp đến
% tài chính, tài sản, bí mật kinh doanh, bí mật công nghệ (đã chốt, CAU_HOI.md
% câu 6 và câu 34). Hành vi không có trong bảng thì thời hiệu 6 tháng; trong
% đó xâm phạm quyền sở hữu trí tuệ đang TẠM đặt 6 tháng (CAU_HOI.md câu 33).
lien_quan_tai_chinh_tai_san_bi_mat(trom_cap).
lien_quan_tai_chinh_tai_san_bi_mat(tham_o).
lien_quan_tai_chinh_tai_san_bi_mat(tiet_lo_bi_mat_kinh_doanh).
lien_quan_tai_chinh_tai_san_bi_mat(tiet_lo_bi_mat_cong_nghe).
lien_quan_tai_chinh_tai_san_bi_mat(gay_thiet_hai_nghiem_trong).
lien_quan_tai_chinh_tai_san_bi_mat(de_doa_gay_thiet_hai_dac_biet_nghiem_trong).


/* ==================================================================
   NHÓM F. CHO THÔI VIỆC VÌ CƠ CẤU HOẶC KINH TẾ (Điều 42, 44)
   can_cu_thoi_viec(?NV, ?CanCu)   CanCu thuộc f1, f2
   (F3 là mệnh đề phuong_an thứ ba ở trên; F4 nằm trong nghia_vu/3.)
   ================================================================== */

% F1 (Điều 42): thay đổi cơ cấu tổ chức, quy trình, công nghệ, sản phẩm là
% căn cứ cho thôi việc.
can_cu_thoi_viec(NV, f1) :-
    luat(f1),
    su_viec(NV, thay_doi(DoiTuong)),
    doi_tuong_thay_doi(DoiTuong).

% F2 (Điều 42): khủng hoảng, suy thoái kinh tế hoặc thực hiện chính sách
% tái cơ cấu của Nhà nước là căn cứ cho thôi việc.
can_cu_thoi_viec(NV, f2) :-
    luat(f2),
    su_viec(NV, ly_do_kinh_te(LyDo)),
    ly_do_kinh_te(LyDo).

% F3 (Điều 42, 44; đã chốt, CAU_HOI.md câu 14): nơi có tổ chức đại diện
% người lao động tại cơ sở thì phải đã trao đổi với tổ chức đó.
dap_ung_viec_trao_doi_voi_to_chuc_dai_dien :-
    luat(f3),
    doanh_nghiep_co(to_chuc_dai_dien_nguoi_lao_dong),
    doanh_nghiep_co(da_trao_doi_voi_to_chuc_dai_dien).
% F3: nơi không có tổ chức đại diện thì chỉ cần phương án sử dụng lao động.
dap_ung_viec_trao_doi_voi_to_chuc_dai_dien :-
    luat(f3),
    \+ doanh_nghiep_co(to_chuc_dai_dien_nguoi_lao_dong).

% Bảng của F1.
doi_tuong_thay_doi(co_cau_to_chuc).
doi_tuong_thay_doi(quy_trinh).
doi_tuong_thay_doi(cong_nghe).
doi_tuong_thay_doi(san_pham).

% Bảng của F2.
ly_do_kinh_te(khung_hoang_kinh_te).
ly_do_kinh_te(suy_thoai_kinh_te).
ly_do_kinh_te(chinh_sach_tai_co_cau_cua_nha_nuoc).


/* ==================================================================
   NHÓM G. NGHĨA VỤ TÀI CHÍNH (Điều 46, 47, 48)
   ================================================================== */

% G1 (Điều 46): được trợ cấp thôi việc khi làm từ đủ 12 tháng, chấm dứt
% theo nhóm B, chưa đủ điều kiện hưởng lương hưu, và căn cứ không phải B6.
duoc_tro_cap_thoi_viec(NV, don_phuong(CanCu)) :-
    luat(g1),
    CanCu \== b6,
    tham_nien(NV, Thang),
    Thang >= 12,
    \+ tinh_trang(NV, du_dieu_kien_huong_luong_huu).

% G2 (Điều 46): mỗi năm tính trợ cấp bằng nửa tháng lương.
% Muc tính bằng số tháng lương.
muc_tro_cap_thoi_viec(NV, Muc) :-
    luat(g2),
    nam_tinh_tro_cap(NV, Nam),
    Muc is Nam / 2.

% G3 (Điều 47): được trợ cấp mất việc làm khi làm từ đủ 12 tháng và bị cho
% thôi việc theo nhóm F.
duoc_tro_cap_mat_viec_lam(NV, cho_thoi_viec(_)) :-
    luat(g3),
    tham_nien(NV, Thang),
    Thang >= 12.

% G3 (Điều 47): mỗi năm một tháng lương, tối thiểu hai tháng lương.
muc_tro_cap_mat_viec_lam(NV, Muc) :-
    luat(g3),
    nam_tinh_tro_cap(NV, Nam),
    Muc is max(2, Nam * 1).

% Phép tính phục vụ G2 và G3: thời gian tính trợ cấp bằng tổng thời gian
% làm việc trừ đi thời gian đã tham gia bảo hiểm thất nghiệp, tính theo năm
% (đủ 12 tháng); phần tháng lẻ làm tròn theo Nghị định 145/2020/NĐ-CP Điều 8
% (đã chốt, CAU_HOI.md câu 16).
nam_tinh_tro_cap(NV, Nam) :-
    tham_nien(NV, ThangLamViec),
    thoi_gian_bhtn(NV, ThangBaoHiem),
    Thang is max(0, ThangLamViec - ThangBaoHiem),
    NamTron is Thang // 12,
    ThangLe is Thang mod 12,
    lam_tron_thang_le(ThangLe, PhanNam),
    Nam is NamTron + PhanNam.

% Nghị định 145/2020/NĐ-CP Điều 8: tháng lẻ từ 1 đến 6 tháng tính nửa năm,
% trên 6 tháng tính một năm.
% lam_tron_thang_le(+ThangLe, -PhanNam)
lam_tron_thang_le(0, 0).
lam_tron_thang_le(ThangLe, 0.5) :- ThangLe >= 1, ThangLe =< 6.
lam_tron_thang_le(ThangLe, 1)   :- ThangLe > 6.

% tro_cap(+NV, +PhuongAn, -TroCap)
% TroCap = thoi_viec(SoThangLuong) | mat_viec_lam(SoThangLuong) | khong_co

% G1 + G2: trợ cấp thôi việc.
tro_cap(NV, PhuongAn, thoi_viec(Muc)) :-
    duoc_tro_cap_thoi_viec(NV, PhuongAn),
    muc_tro_cap_thoi_viec(NV, Muc).

% G3: trợ cấp mất việc làm.
tro_cap(NV, PhuongAn, mat_viec_lam(Muc)) :-
    duoc_tro_cap_mat_viec_lam(NV, PhuongAn),
    muc_tro_cap_mat_viec_lam(NV, Muc).

% G4 (Điều 46, 47): bị sa thải theo nhóm E thì không có trợ cấp thôi việc
% hay mất việc làm.
tro_cap(_, sa_thai(_), khong_co) :-
    luat(g4).


/* ==================================================================
   NGHĨA VỤ KÈM THEO MỘT PHƯƠNG ÁN
   nghia_vu(+NV, +PhuongAn, -NghiaVu)
   ================================================================== */

% Nhóm D: báo trước cho người lao động khi đơn phương chấm dứt.
nghia_vu(NV, don_phuong(CanCu), bao_truoc(ThoiHan, [nguoi_lao_dong])) :-
    bao_truoc(NV, CanCu, ThoiHan).

% F4 (Điều 42): cho thôi việc phải báo trước 30 ngày cho Ủy ban nhân dân
% cấp tỉnh và cho người lao động.
nghia_vu(_, cho_thoi_viec(_),
         bao_truoc(ngay(30), [uy_ban_nhan_dan_cap_tinh, nguoi_lao_dong])) :-
    luat(f4).

% G1–G4: trợ cấp.
nghia_vu(NV, PhuongAn, tro_cap(TroCap)) :-
    tro_cap(NV, PhuongAn, TroCap).

% G5 (Điều 48): mọi khoản phải thanh toán trong 14 ngày làm việc kể từ ngày
% chấm dứt.
nghia_vu(_, _, thanh_toan_trong(ngay_lam_viec(14))) :-
    luat(g5).
