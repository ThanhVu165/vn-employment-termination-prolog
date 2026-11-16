% Kịch bản 1: An bỏ việc 6 ngày làm việc liên tục, không lý do.
% Mong đợi: hai phương án, đơn phương theo B6 hoặc sa thải theo E4.

hop_dong(an, xac_dinh(24)).
tham_nien(an, 18).
thoi_gian_bhtn(an, 18).

su_viec(an, bo_viec_lien_tuc(6)).
ngay_xay_ra(an, bo_viec_cong_don, 0).

% Đã xác nhận: không có lý do chính đáng nào, không có hoàn cảnh đặc biệt nào.
khong(su_viec(an, ly_do_bo_viec(_))).
khong(tinh_trang(an, _)).
