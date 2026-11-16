% Kịch bản 6: giống kịch bản 4 nhưng CHƯA nhập dữ kiện về quy chế đánh giá
% và tình trạng thai sản.
% Mong đợi: hệ thống hỏi lại từng câu rồi mới kết luận.

hop_dong(dung, khong_xac_dinh).
tham_nien(dung, 60).
thoi_gian_bhtn(dung, 36).

su_viec(dung, thuong_xuyen_khong_hoan_thanh).

% Các hoàn cảnh đã xác nhận là không (không gồm ba tình trạng thai sản).
khong(tinh_trang(dung, dang_dieu_tri)).
khong(tinh_trang(dung, dang_nghi_duoc_dong_y)).
khong(tinh_trang(dung, du_dieu_kien_huong_luong_huu)).
