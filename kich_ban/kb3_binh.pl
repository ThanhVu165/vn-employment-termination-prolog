% Kịch bản 3: Bình điều trị liên tục 7 tháng, hợp đồng 24 tháng.
% Mong đợi: được chấm dứt theo B2, báo trước 3 ngày làm việc.
% Đổi sang hợp đồng không xác định thời hạn thì không được (ngưỡng 12 tháng):
%   ?- thay_du_kien(hop_dong(binh, _), hop_dong(binh, khong_xac_dinh)).

hop_dong(binh, xac_dinh(24)).
tham_nien(binh, 20).
thoi_gian_bhtn(binh, 20).

su_viec(binh, dieu_tri_lien_tuc(7)).

tinh_trang(binh, dang_dieu_tri).
tinh_trang(binh, chua_hoi_phuc_kha_nang_lao_dong).
% Ngoài hai điều trên, đã xác nhận không có hoàn cảnh đặc biệt nào khác.
khong(tinh_trang(binh, _)).
