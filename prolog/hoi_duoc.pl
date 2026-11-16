:- encoding(utf8).
/*  hoi_duoc.pl — DỮ KIỆN HỎI ĐƯỢC

    hoi_duoc(?DuKien, ?CauHoi): khi luật cần DuKien mà cơ sở sự kiện chưa
    biết có hay không, hệ thống hỏi người dùng bằng CauHoi thay vì tự coi là
    sai (thuộc tính "Questionable" của Fact Base, sách mục 5.3.1).

    Chú thích cuối mỗi dòng ghi mã luật cần dữ kiện đó.
*/

% --- Hoàn cảnh hiện tại của nhân viên ---
hoi_duoc(tinh_trang(_, dang_dieu_tri),
         'Nhân viên có đang điều trị ốm đau, tai nạn theo chỉ định không?').            % C1
hoi_duoc(tinh_trang(_, dang_nghi_duoc_dong_y),
         'Nhân viên có đang nghỉ hằng năm, nghỉ việc riêng hoặc nghỉ khác được công ty đồng ý không?'). % C2, E6
hoi_duoc(tinh_trang(_, mang_thai),
         'Nhân viên có đang mang thai không?').                                          % C3, E6
hoi_duoc(tinh_trang(_, nghi_thai_san),
         'Nhân viên có đang nghỉ thai sản không?').                                      % C3, E6
hoi_duoc(tinh_trang(_, nuoi_con_duoi_12_thang),
         'Nhân viên có đang nuôi con dưới 12 tháng tuổi không?').                        % C3, E6
hoi_duoc(tinh_trang(_, chua_hoi_phuc_kha_nang_lao_dong),
         'Sau thời gian điều trị, khả năng lao động của nhân viên có phải vẫn chưa hồi phục không?'). % B2
hoi_duoc(tinh_trang(_, nghi_om),
         'Nhân viên có đang nghỉ ốm không?').                                            % E6
hoi_duoc(tinh_trang(_, bi_tam_giu),
         'Nhân viên có đang bị tạm giữ không?').                                         % E6
hoi_duoc(tinh_trang(_, bi_tam_giam),
         'Nhân viên có đang bị tạm giam không?').                                        % E6
hoi_duoc(tinh_trang(_, cho_ket_qua_dieu_tra),
         'Nhân viên có đang chờ kết quả điều tra của cơ quan có thẩm quyền không?').     % E6
hoi_duoc(tinh_trang(_, co_thoa_thuan_khac_ve_nghi_huu),
         'Hai bên có thỏa thuận khác về việc tiếp tục làm việc khi đủ tuổi nghỉ hưu không?'). % B5
hoi_duoc(tinh_trang(_, da_duoc_xoa_ky_luat),
         'Nhân viên đã được xóa kỷ luật của lần xử lý trước chưa?').                     % E3
hoi_duoc(tinh_trang(_, du_dieu_kien_huong_luong_huu),
         'Nhân viên đã đủ điều kiện hưởng lương hưu chưa?').                             % G1

% --- Điều kiện phía doanh nghiệp ---
hoi_duoc(doanh_nghiep_co(quy_che_danh_gia),
         'Công ty có quy chế đánh giá mức độ hoàn thành công việc không?').              % B1
hoi_duoc(doanh_nghiep_co(da_tim_moi_bien_phap_khac_phuc),
         'Công ty đã tìm mọi biện pháp khắc phục chưa?').                                % B3
hoi_duoc(doanh_nghiep_co(buoc_phai_giam_cho_lam_viec),
         'Sau khi khắc phục, công ty có vẫn buộc phải giảm chỗ làm việc không?').        % B3
hoi_duoc(doanh_nghiep_co(noi_quy_quy_dinh_quay_roi_tinh_duc),
         'Nội quy lao động có quy định về hành vi quấy rối tình dục tại nơi làm việc không?'). % E2
hoi_duoc(doanh_nghiep_co(phuong_an_su_dung_lao_dong),
         'Công ty đã lập phương án sử dụng lao động chưa?').                             % F3
hoi_duoc(doanh_nghiep_co(to_chuc_dai_dien_nguoi_lao_dong),
         'Doanh nghiệp có tổ chức đại diện người lao động tại cơ sở không?').            % F3
hoi_duoc(doanh_nghiep_co(da_trao_doi_voi_to_chuc_dai_dien),
         'Công ty đã trao đổi với tổ chức đại diện người lao động chưa?').               % F3

% --- Chi tiết của sự việc mà người dùng phải xác nhận ---
hoi_duoc(su_viec(_, ly_do_bo_viec(thien_tai)),
         'Nhân viên bỏ việc có phải vì thiên tai không?').                               % E5
hoi_duoc(su_viec(_, ly_do_bo_viec(hoa_hoan)),
         'Nhân viên bỏ việc có phải vì hỏa hoạn không?').                                % E5
hoi_duoc(su_viec(_, ly_do_bo_viec(ban_than_om_co_xac_nhan)),
         'Nhân viên bỏ việc có phải vì bản thân ốm, có xác nhận của cơ sở khám chữa bệnh không?'). % E5
hoi_duoc(su_viec(_, ly_do_bo_viec(than_nhan_om_co_xac_nhan)),
         'Nhân viên bỏ việc có phải vì thân nhân ốm, có xác nhận của cơ sở khám chữa bệnh không?'). % E5
hoi_duoc(su_viec(_, ly_do_bo_viec(truong_hop_noi_quy_quy_dinh)),
         'Nhân viên bỏ việc có thuộc trường hợp được nội quy lao động coi là có lý do chính đáng không?'). % E5
hoi_duoc(su_viec(_, thong_tin_sai_anh_huong_tuyen_dung),
         'Thông tin không trung thực đó có làm ảnh hưởng đến việc tuyển dụng không?').   % B7
