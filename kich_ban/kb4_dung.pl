% Kịch bản 4: Dũng không hoàn thành công việc, hợp đồng không xác định thời
% hạn, làm 5 năm, công ty có quy chế đánh giá.
% Mong đợi: hợp pháp theo B1, báo trước 45 ngày, có trợ cấp thôi việc.

hop_dong(dung, khong_xac_dinh).
tham_nien(dung, 60).
% 36 tháng đã tham gia bảo hiểm thất nghiệp, còn 24 tháng tính trợ cấp
% (plan mục 10: cần khoảng thời gian chưa đóng để trợ cấp khác 0).
thoi_gian_bhtn(dung, 36).

su_viec(dung, thuong_xuyen_khong_hoan_thanh).
doanh_nghiep_co(quy_che_danh_gia).

% Đã xác nhận không có hoàn cảnh đặc biệt nào.
khong(tinh_trang(dung, _)).
