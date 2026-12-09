# CAU_HOI.md — Chỗ plan chưa rõ hoặc mâu thuẫn, quyết định đã chốt, và các điểm còn chờ nhóm quyết định nằm ở đây

**Trạng thái.** Câu 1 đến 32, câu 34, 36 và 39 đã chốt ngày 16/11/2026. Câu 37 đã chốt ngày 09/12/2026. Câu 33, 35, 38, 40, 41 và 42 đang chờ nhóm quyết định.

- Năm điểm **đổi so với phương án tạm**: câu 1, 3, 6, 14, 16. Quyết định ghi ở
  bảng ngay dưới đây; mã, tệp kịch bản và bài kiểm thử đã sửa theo.
- 27 điểm còn lại **giữ nguyên phương án tạm**; cột "Phương án tạm" trong các
  bảng A, B, C nay là quyết định chính thức.

Việc đối chiếu từng con số với toàn văn bộ luật (plan mục 10) vẫn là việc của
nhóm; tệp này chỉ ghi lại các lựa chọn khi mã hóa.

## Quyết định đã đổi

| # | Luật | Quyết định | Đã sửa ở đâu | Bài kiểm thử |
| --- | --- | --- | --- | --- |
| 1 | A2 | Hợp đồng xác định thời hạn **trên 36 tháng là lỗi nhập liệu**. Dữ kiện bị từ chối ngay khi nạp, kèm thông báo tiếng Việt dẫn Điều 20; giao diện web hiện thông báo này. Đúng 36 tháng vẫn hợp lệ. | `luat.pl`: `thoi_han_toi_da_hop_dong/1`, `loi_nhap_lieu/2`; `co_so_du_kien.pl`: `them_du_kien/1` | `cau_1_*` (4 bài) |
| 3 | B2 | Thêm dữ kiện hỏi được **"khả năng lao động chưa hồi phục"** (`tinh_trang(NV, chua_hoi_phuc_kha_nang_lao_dong)`) làm điều kiện cuối của B2. Chỉ hỏi khi thời gian điều trị đã đủ ngưỡng. | `luat.pl` B2; `hoi_duoc.pl`; `kich_ban/kb3_binh.pl` | `cau_3_*` (4 bài) |
| 6 | E7 | Thời hiệu **12 tháng** cho: trộm cắp, tham ô, tiết lộ bí mật kinh doanh, tiết lộ bí mật công nghệ, gây thiệt hại nghiêm trọng về tài sản. Các hành vi khác 6 tháng. | `luat.pl`: `lien_quan_tai_chinh_tai_san_bi_mat/1` | `cau_6_*` (3 bài) |
| 14 | F3 | Thêm dữ kiện hỏi được **"doanh nghiệp có tổ chức đại diện người lao động tại cơ sở"**. Có thì phải đã trao đổi với tổ chức đó; không có thì F3 chỉ cần phương án sử dụng lao động. | `luat.pl`: `dap_ung_viec_trao_doi_voi_to_chuc_dai_dien/0`; `hoi_duoc.pl`; `kich_ban/kb7_giang.pl` | `cau_14_*` (4 bài) |
| 16 | G2, G3 | **Làm tròn** thời gian tính trợ cấp theo Nghị định 145/2020/NĐ-CP Điều 8: tháng lẻ từ 1 đến 6 tháng tính nửa năm, trên 6 tháng tính một năm. | `luat.pl`: `nam_tinh_tro_cap/2`, `lam_tron_thang_le/2` | `cau_16_*` (9 bài) |

Ghi chú khi thực hiện:

- Câu 6: tệp luật chỉ có một hành vi `gay_thiet_hai_nghiem_trong` (theo chữ của
  E2 trong plan), không tách riêng "về tài sản". Hành vi này được xếp 12 tháng;
  hành vi đe dọa lúc đó vẫn 6 tháng, nay đã đổi tên và chuyển sang 12 tháng
  (câu 34).
- Câu 16: phép làm tròn giả định số tháng là số nguyên. Kịch bản 4 không đổi
  (24 tháng, không có tháng lẻ, vẫn 1 tháng lương).
- Ngày 09/12/2026 đã chốt báo lỗi nhập liệu nếu thời gian BHTN vượt thâm niên.
  Khi hai số bằng nhau, thời gian tính trợ cấp vẫn bằng 0.
- Câu 1: 36 là con số của Điều 20 nên nằm trong `luat.pl`, không nằm trong
  lớp nhập liệu hay giao diện.

Các bảng dưới đây giữ lại để tra cứu. Dòng của năm câu trên ghi phương án tạm
cũ, **đã được thay** bằng quyết định ở bảng trên.

## A. Ảnh hưởng trực tiếp đến kết luận

| # | Luật | Chỗ chưa rõ trong plan | Phương án tạm (nay là quyết định, trừ câu 1, 3, 6, 14, 16) | Sửa ở đâu |
| --- | --- | --- | --- | --- |
| 1 | A2, A3 | Hợp đồng xác định thời hạn **trên 36 tháng** thuộc loại nào? Plan chỉ nêu "12 đến 36" và "dưới 12". | **Đã thay, xem bảng "Quyết định đã đổi".** Phương án tạm cũ: Không xếp vào loại nào. Khi đó B2 không áp dụng và thời hạn báo trước hiện là "chưa xác định được". Hệ thống không báo lỗi nhập liệu. | `luat.pl` nhóm A |
| 2 | B2 | "Đã điều trị liên tục 12 tháng / 6 tháng" là `>=` hay `>`? "Quá nửa thời hạn" của A3 là `>` hay `>=`? Đoạn mã mẫu ở mục 5 dùng `>=` cho mọi loại. | A1, A2 dùng `>=` (theo mã mẫu). A3 dùng `>` (theo chữ "quá nửa"). Nửa thời hạn tính bằng thời hạn chia 2, không làm tròn. | `nguong_dieu_tri/3`, `dat_nguong/2` |
| 3 | B2 | Bảng luật có điều kiện "mà chưa hồi phục", mã mẫu ở mục 5 không có. | **Đã thay, xem bảng "Quyết định đã đổi".** Phương án tạm cũ: Theo mã mẫu: dữ kiện `dieu_tri_lien_tuc(Thang)` được hiểu là đã bao hàm "chưa hồi phục"; không hỏi riêng. | `luat.pl` B2 |
| 4 | B4 | "Không có mặt sau 15 ngày": đúng ngày thứ 15 đã đủ chưa? | Dùng `Ngay > 15`. | `luat.pl` B4 |
| 5 | E4 và kịch bản 1 | Kịch bản 1 đòi "bỏ việc 6 ngày **liên tục**" cũng ra sa thải theo E4, nhưng E4 nói về ngày **cộng dồn** trong 30 ngày. Plan mục 10 chỉ nói chiều ngược lại (rải rác thì không thỏa B6). | Thêm một mệnh đề phục vụ E4: số ngày bỏ việc liên tục được tính là ngày cộng dồn trong 30 ngày. Dữ kiện `ngay_xay_ra` của trường hợp này phải ghi với hành vi `bo_viec_cong_don`. | `bo_viec_cong_don_du_nguong/1` |
| 6 | E7 | Hành vi nào "liên quan trực tiếp đến tài chính, tài sản, bí mật kinh doanh" (thời hiệu 12 tháng)? Plan không liệt kê. Kịch bản 5 chỉ xác nhận đánh bạc là 6 tháng. | **Đã thay, xem bảng "Quyết định đã đổi".** Phương án tạm cũ: 12 tháng cho: trộm cắp, tham ô, tiết lộ bí mật kinh doanh. Mọi hành vi khác 6 tháng, **kể cả** tiết lộ bí mật công nghệ và gây thiệt hại nghiêm trọng. | `lien_quan_tai_chinh_tai_san_bi_mat/1` |
| 7 | E7 | Đúng tròn 6 (hoặc 12) tháng thì còn hay hết thời hiệu? Đơn vị của `ngay_xay_ra` là tháng nên không phân biệt được theo ngày. | Còn thời hiệu khi `Thang =< Han`. | `con_thoi_hieu/2` |
| 8 | E7 | Thiếu dữ kiện `ngay_xay_ra` thì sao? Đây là số, không phải câu hỏi có/không. | Không hỏi. Sa thải không kết luận được, `vi_sao_khong` ghi rõ "không có trong dữ kiện". | `co_so_du_kien.pl` |
| 9 | E2 | "Quấy rối tình dục tại nơi làm việc **theo nội quy**": cụm "theo nội quy" có phải một điều kiện không, và có áp dụng cho các hành vi khác của E2 không? | Chỉ áp dụng cho quấy rối tình dục: cần dữ kiện hỏi được "nội quy có quy định về quấy rối tình dục". | `luat.pl` E2 |
| 10 | E1 | "Tại nơi làm việc" áp dụng cho riêng ma túy hay cả năm hành vi? | Không kiểm tra riêng. Người nhập sự việc được hiểu là đã xác nhận hành vi xảy ra tại nơi làm việc. | `luat.pl` E1 |
| 11 | E3 | Cách biểu diễn "tái phạm khi đang bị kéo dài thời hạn nâng lương hoặc cách chức, chưa được xóa kỷ luật". | Sự việc `tai_pham_khi_dang_bi(HinhThuc)` cộng dữ kiện hỏi được `da_duoc_xoa_ky_luat` (trả lời "có" thì E3 không áp dụng). | `luat.pl` E3 |
| 12 | C1 và E6 | C1 nói "đang điều trị ốm đau, tai nạn theo chỉ định", E6 nói "đang nghỉ ốm". Có phải cùng một tình trạng? | Giữ **hai** tình trạng riêng (`dang_dieu_tri`, `nghi_om`), hỏi riêng. "Nghỉ được đồng ý" của C2 và E6 dùng **chung** một tình trạng `dang_nghi_duoc_dong_y`. | `luat.pl` C1, C2, E6; `hoi_duoc.pl` |
| 13 | D3, D4 | B2 trên hợp đồng A1/A2 thì báo trước theo loại hợp đồng hay 3 ngày? B4/B6 trên mọi loại hợp đồng đều không báo trước? | Căn cứ quyết định trước: B2 luôn 3 ngày làm việc (khớp kịch bản 3), B4/B6 luôn không báo trước (khớp kịch bản 1). Các căn cứ còn lại tính theo loại hợp đồng. | `bao_truoc/3` |
| 14 | F3 | Doanh nghiệp không có tổ chức đại diện người lao động thì sao? | **Đã thay, xem bảng "Quyết định đã đổi".** Phương án tạm cũ: Không xử lý. Thiếu một trong hai điều kiện (phương án sử dụng lao động, đã trao đổi) thì không hợp pháp. | `luat.pl` F3 |
| 15 | F4 | "Báo trước 30 ngày" là điều kiện hợp pháp hay nghĩa vụ kèm theo? | Nghĩa vụ kèm theo (giống nhóm D), không phải điều kiện của `phuong_an`. | `nghia_vu/3` |
| 16 | G2, G3 | Thời gian tính trợ cấp lẻ tháng có làm tròn không? Plan chỉ nói "tổng thời gian làm việc trừ thời gian đã tham gia bảo hiểm thất nghiệp" và có nhắc Nghị định 145/2020 nhưng không đưa quy tắc. | **Đã thay, xem bảng "Quyết định đã đổi".** Phương án tạm cũ: **Không làm tròn**: số năm = số tháng / 12, có thể lẻ. Nếu kết quả âm thì lấy 0. | `nam_tinh_tro_cap/2` |
| 17 | G1, G2 | Đủ điều kiện G1 nhưng thời gian tính trợ cấp bằng 0 (đã đóng bảo hiểm thất nghiệp suốt). | Vẫn báo "Trợ cấp thôi việc: 0 tháng lương" (như Bình ở kịch bản 3), không đổi thành "không có trợ cấp". | `tu_van.pl` |
| 18 | G1 | B5 (đủ tuổi nghỉ hưu) và điều kiện "chưa đủ điều kiện hưởng lương hưu" của G1 có liên hệ không? | Coi là hai dữ kiện độc lập; lương hưu là dữ kiện hỏi được riêng. | `luat.pl` G1 |
| 19 | G3 | Kịch bản 7 nói Giang làm 18 tháng nhưng không cho thời gian đóng bảo hiểm thất nghiệp. | Tệp kịch bản đặt 18 tháng đã đóng, để thời gian tính trợ cấp bằng 0 và mức sàn hai tháng lương được áp dụng. | `kich_ban/kb7_giang.pl` |

## B. Mô hình dữ kiện và cách hỏi

| # | Chỗ chưa rõ | Quyết định (giữ phương án tạm) |
| --- | --- | --- |
| 20 | Bảng dữ kiện ở mục 3 có 6 vị từ, nhưng G2/G3 cần thời gian đã tham gia bảo hiểm thất nghiệp. | Thêm vị từ thứ bảy `thoi_gian_bhtn(NV, Thang)`. Thiếu dữ kiện này thì hệ thống báo "đủ điều kiện nhưng chưa tính được mức", không tự coi là 0. |
| 21 | Plan chỉ cho hai ví dụ dữ kiện hỏi được. Dữ kiện nào hỏi được, dữ kiện nào không? | Hỏi được: 11 hoàn cảnh nhân viên, 7 điều kiện doanh nghiệp, 5 lý do bỏ việc chính đáng (E5), và "thông tin sai có ảnh hưởng tuyển dụng" (B7); danh sách ở `hoi_duoc.pl`. **Không** hỏi: các sự việc chính (lý do muốn chấm dứt) và mọi dữ kiện dạng số. |
| 22 | Tệp kịch bản phải nói "không mang thai" bằng cách nào, khi thiếu dữ kiện không còn nghĩa là "sai"? | Thêm cú pháp `khong(DuKien).` trong tệp dữ kiện; cho phép biến, ví dụ `khong(tinh_trang(an, _)).` nghĩa là "ngoài những gì đã nêu, không có hoàn cảnh nào khác". |
| 23 | E5: lý do chính đáng do người dùng xác nhận (plan mục 9, phần hạn chế). Hỏi một câu gộp hay từng lý do? | Hỏi từng lý do trong năm lý do của E5, dừng khi gặp câu trả lời "có". |
| 24 | Mục 5 mô tả câu hỏi How và Why. Có cần Why lúc hệ thống đang hỏi ("vì sao hỏi câu này") không? | Chưa làm. Đã có How (`giai_thich/1`) và Why-not (`vi_sao_khong/1`). |
| 25 | Kịch bản 6: "chưa nhập dữ kiện về quy chế đánh giá và tình trạng thai sản". | Tệp `kb6_dung_thieu.pl` bỏ đúng 4 dữ kiện đó; bài kiểm thử yêu cầu hệ thống hỏi đúng 4 câu theo thứ tự luật cần. |

## C. Cấu trúc mã và giao diện

| # | Chỗ chưa rõ | Quyết định (giữ phương án tạm) |
| --- | --- | --- |
| 26 | Mã mẫu mục 5 không có nhãn luật trong mệnh đề, nhưng mô-đun giải thích phải dẫn được điều khoản của từng mệnh đề (C1, C2, C3 cùng đầu `bi_cam_don_phuong/2`). | Mỗi mệnh đề luật mở đầu bằng `luat(Ma)` (luôn đúng). Phần còn lại của mệnh đề giữ như mã mẫu. Có bài kiểm thử xác nhận tệp luật mang đúng 35 mã của plan. |
| 27 | Mẫu in của `giai_thich` ở mục 5 là văn xuôi gọn. | Bản hiện tại in cây đầy đủ, mỗi dòng có `[thỏa]`/`[KHÔNG]` và mã luật; nội dung tương đương nhưng không trùng từng chữ với mẫu. |
| 28 | Plan nói "sa thải còn đòi hỏi thủ tục, hệ thống chỉ nhắc". Lời nhắc không phải một trong 35 luật. | Đặt ở `tu_van.pl` (`luu_y/2`), không nằm trong `luat.pl`. |
| 29 | Mục 11 liệt kê pyswip là rủi ro trên Windows. | Không dùng pyswip. Lớp Flask gọi `swipl` như một tiến trình con và nhận JSON. Mỗi lần tư vấn chạy lại từ đầu với các câu trả lời đã có. |
| 30 | "Giao diện không chứa luật": biểu mẫu vẫn cần biết có những sự việc nào để chọn. | Danh sách lựa chọn và mọi câu chữ do Prolog sinh (`giao_dien/cau_noi.pl`, lấy từ các bảng trong `luat.pl` và `hoi_duoc.pl`). JavaScript và Python chỉ điền số vào mẫu dữ kiện. |
| 31 | Trên giao diện, câu trả lời của người dùng được gửi lại như dữ kiện đã nhập. | Cây suy diễn trên web ghi "(dữ kiện đã nhập)" cho cả câu đã hỏi; danh sách câu đã hỏi hiện riêng phía trên cây. Bản dòng lệnh ghi đúng "(đã hỏi: có/không)". |
| 32 | Thử thay đổi giả định trên giao diện là mục mở rộng 12.1 (không làm), nhưng kịch bản 3 cần đổi loại hợp đồng. | Chỉ làm ở dòng lệnh: `thay_du_kien/2`. Trên web, người dùng sửa biểu mẫu rồi bấm "Tư vấn" lại. |

## D. Bổ sung nhóm E ngày 16/11/2026

| # | Luật | Nội dung | Trạng thái |
| --- | --- | --- | --- |
| 33 | E2, E7 | Thêm hành vi **xâm phạm quyền sở hữu trí tuệ** vào E2. Thời hiệu của hành vi này là 6 hay 12 tháng? | **CẦN NHÓM CHỐT.** Phương án tạm: 6 tháng (không nằm trong bảng `lien_quan_tai_chinh_tai_san_bi_mat/1`). Muốn đổi sang 12 tháng thì thêm một dòng vào bảng đó và sửa hai bài kiểm thử `muc_1_thoi_hieu_tam_dat_6_thang`, `muc_1_sau_8_thang_thi_het_thoi_hieu`. |
| 34 | E2, E6, E7 | (a) Đổi tên hành vi thành `de_doa_gay_thiet_hai_dac_biet_nghiem_trong`, câu hiển thị "đe dọa gây thiệt hại đặc biệt nghiêm trọng". (b) Hành vi này có thời hiệu 12 tháng, cùng nhóm với gây thiệt hại nghiêm trọng; nhóm 12 tháng nay có sáu hành vi. (c) E6 thêm hai tình trạng hỏi được: đang bị tạm giam, đang chờ kết quả điều tra của cơ quan có thẩm quyền. | Đã chốt theo yêu cầu của nhóm. Đã sửa `luat.pl`, `hoi_duoc.pl`, `dien_giai.pl`, bảng E2/E6/E7 trong tệp plan; 17 bài kiểm thử `muc_1_*` đến `muc_4_*`. |

Ghi chú: hai tình trạng mới của E6 chỉ chặn xử lý kỷ luật. Chúng không thuộc
nhóm C nên không chặn đơn phương chấm dứt (có bài kiểm thử
`muc_4_khong_anh_huong_don_phuong_cham_dut`).

## E. Giao diện mới: điểm đang chờ nhóm quyết định

Yêu cầu làm lại bố cục có vài chỗ chưa nói rõ. Mỗi dòng ghi phương án tạm đang
dùng; tôi không tự chốt.

| # | Chỗ chưa rõ | Phương án tạm |
| --- | --- | --- |
| 35 | Yêu cầu nêu ba trạng thái (hợp pháp; bị loại vì có căn cứ nhưng bị luật chặn; không áp dụng vì chưa nhập sự việc). Còn trường hợp thứ tư: **đã nhập sự việc của con đường nhưng chưa đủ điều kiện làm căn cứ** (ví dụ bỏ việc 3 ngày, hoặc không hoàn thành công việc mà công ty không có quy chế). | Xếp vào "Bị loại" (đỏ) với nhãn riêng "Sự việc đã nêu chưa đủ điều kiện làm căn cứ", khác nhãn "Có căn cứ nhưng bị luật chặn". Prolog quyết định trạng thái (`prolog/tu_van.pl`, `phan_loai_bi_loai/2`); bản dòng lệnh cũng in như vậy. |
| 36 | Yêu cầu vừa nói "chỉ sửa `giao_dien/`" vừa nói sửa câu chữ (câu bị lặp, "(chưa xác định)", dấu "…"). Các câu đó sinh ở `prolog/dien_giai.pl`, `prolog/giai_thich.pl`, `prolog/tu_van.pl`. | **ĐÃ CHỐT 16/11/2026: sửa cả `prolog/`.** Câu lặp sửa ở `giai_thich.pl` (`ly_do_nut/3`). Cụm "(chưa xác định)" và dấu "…" bỏ ở `dien_giai.pl`: điều kiện chưa gán căn cứ nay nói về cả nhóm luật, sự việc chưa nêu dùng câu nói chung. Lệnh `tu_van/1` nay cũng tách "Phương án bị loại" với "Không áp dụng"; việc phân loại (`phan_loai_bi_loai/2`) chuyển về `tu_van.pl` để dòng lệnh và trang web dùng chung. Không đổi luật nào. Bài kiểm thử: nhóm `cau_chu_dong_lenh` (6 bài). |
| 37 | Ô "Không có hoàn cảnh đặc biệt nào khác" trước đây gửi `khong(tinh_trang(NV, _))` và có thể trả lời thay cho các điều kiện riêng của B2, B5, E3 và G1. | **ĐÃ CHỐT 09/12/2026.** Ô chỉ mặc định "Không" cho các tình trạng bảo vệ thuộc C1–C3 và E6. Trả lời trước có hiệu lực cho từng tình trạng. Khả năng hồi phục, xóa kỷ luật, quyền hưởng lương hưu và thỏa thuận về nghỉ hưu được hỏi riêng khi cần. Cú pháp phủ định tổng quát trong các tệp kịch bản Prolog vẫn dùng được. |
| 38 | "Cây suy diễn mở ở khung bên cạnh": khung nằm cạnh hay đè lên kết quả? | Ngăn cố định ở mép phải màn hình, đè lên một phần bảng, có nút "Đóng". Trên màn hình rộng khoảng 1300px không đủ chỗ đặt bảng và cây cạnh nhau mà không thu hẹp cột. |
| 39 | Bảng so sánh có cột "Báo trước", nhưng bảng luật nhóm E không đặt thời hạn báo trước cho sa thải. | **ĐÃ CHỐT 16/11/2026:** ô ghi "Không có thời hạn báo trước" (câu do Prolog trả, `giao_dien/trinh_bay.pl`). Câu này chỉ dùng khi bảng luật không có luật báo trước cho phương án (sa thải); căn cứ B4, B6 vẫn ghi "Không phải báo trước" kèm mã D4. |
| 40 | Biểu mẫu chọn con đường trước: sự việc "tự ý bỏ việc nhiều ngày liên tục" nằm dưới con đường đơn phương (B6), nhưng theo câu 5 nó cũng làm căn cứ sa thải (E4). | Chỉ liệt kê một lần, dưới đơn phương. Kết quả vẫn hiện cả hai phương án vì Prolog suy ra, không phụ thuộc người dùng tích con đường nào. |
| 41 | Yêu cầu: cột "Phương án" rộng khoảng 180px, không xuống dòng, có nhãn "Hợp pháp" cạnh tên. Tên đầy đủ ("Đơn phương chấm dứt hợp đồng") cùng nhãn không vừa 180px trên một dòng. | Prolog trả thêm **tên ngắn** cho cột này ("Đơn phương", "Sa thải", "Cho thôi việc"); tên đầy đủ vẫn dùng làm tiêu đề cây suy diễn và hiện khi rê chuột. Cột rộng 210px, vì "Cho thôi việc" cùng nhãn cần chừng đó để không xuống dòng. |
| 42 | Yêu cầu: cột "Căn cứ" hiện đúng hành vi hoặc căn cứ cụ thể. Lấy "cụ thể" từ đâu khi một phương án dùng nhiều dữ kiện? | Lấy **sự việc đầu tiên** được dùng trong cây chứng minh của căn cứ, kèm mã luật và điều khoản. Hệ quả: ở kịch bản 1, hàng "Sa thải" ghi "Tự ý bỏ việc 6 ngày làm việc liên tục (Điều 125 khoản 4)", tức sự việc người dùng nhập, chứ không ghi "tự ý bỏ việc cộng dồn". |
