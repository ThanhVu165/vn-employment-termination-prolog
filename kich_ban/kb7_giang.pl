% Kịch bản 7: công ty đổi công nghệ, cho Giang (làm 18 tháng) thôi việc.
% Mong đợi: hợp pháp nếu có phương án sử dụng lao động; trợ cấp mất việc làm
% tối thiểu hai tháng lương.

hop_dong(giang, khong_xac_dinh).
tham_nien(giang, 18).
% Đã tham gia bảo hiểm thất nghiệp đủ 18 tháng: thời gian tính trợ cấp bằng 0,
% nên mức sàn hai tháng lương được áp dụng.
thoi_gian_bhtn(giang, 18).

su_viec(giang, thay_doi(cong_nghe)).
doanh_nghiep_co(phuong_an_su_dung_lao_dong).
doanh_nghiep_co(to_chuc_dai_dien_nguoi_lao_dong).
doanh_nghiep_co(da_trao_doi_voi_to_chuc_dai_dien).

% Đã xác nhận không có hoàn cảnh đặc biệt nào.
khong(tinh_trang(giang, _)).
