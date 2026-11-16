% Kịch bản 2: Chi thường xuyên không hoàn thành công việc, đang mang thai.
% Mong đợi: có căn cứ B1 nhưng bị C3 chặn, không phương án nào hợp pháp.

hop_dong(chi, khong_xac_dinh).
tham_nien(chi, 30).
thoi_gian_bhtn(chi, 30).

su_viec(chi, thuong_xuyen_khong_hoan_thanh).
doanh_nghiep_co(quy_che_danh_gia).

tinh_trang(chi, mang_thai).
% Ngoài mang thai, đã xác nhận không có hoàn cảnh đặc biệt nào khác.
khong(tinh_trang(chi, _)).
