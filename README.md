# Hệ tư vấn chấm dứt hợp đồng lao động bằng Prolog

Đồ án môn **Hệ hỗ trợ ra quyết định** dùng SWI-Prolog để xét các phương án chấm dứt hợp đồng lao động từ phía người sử dụng lao động. Từ một hồ sơ, hệ thống tìm các phương án thỏa bộ luật đã mã hóa và chỉ ra dữ kiện, căn cứ hoặc ngoại lệ dẫn đến kết quả.

![Giao diện hồ sơ Dũng với phương án đơn phương, thời hạn báo trước và trợ cấp thôi việc](anh_chup/readme-ket-qua-dung.png)

*Hồ sơ Dũng trong bản web. Bảng kết quả hiển thị căn cứ B1, thời hạn báo trước và trợ cấp thôi việc.*

## Hệ thống làm được gì?

- Biểu diễn 35 luật có mã và điều khoản tham chiếu, tách khỏi dữ kiện của từng hồ sơ.
- Xét ba nhóm phương án: đơn phương chấm dứt, sa thải kỷ luật và cho thôi việc vì cơ cấu hoặc kinh tế. Với phương án thỏa điều kiện, hệ thống tổng hợp nghĩa vụ tương ứng.
- Phân biệt dữ kiện đã xác nhận có, đã xác nhận không và chưa biết. Với dữ kiện thuộc danh mục hỏi được, hệ thống chỉ hỏi khi luật cần đến.
- Dựng cây chứng minh cho phương án được chấp nhận và chỉ ra điều kiện khiến một phương án bị loại.

## Cài đặt và chạy

Cài [SWI-Prolog](https://www.swi-prolog.org/download/stable), thêm `swipl` vào `PATH` rồi mở lại terminal. Dự án đã được kiểm thử với SWI-Prolog 10.0.2. Bản web cần thêm [Python 3](https://www.python.org/downloads/) có `pip`.

```sh
git clone https://github.com/ThanhVu165/vn-employment-termination-prolog.git
cd vn-employment-termination-prolog
swipl --version
```

### Giao diện web

```sh
python -m pip install Flask
python giao_dien/app.py
```

Mở [http://127.0.0.1:5000](http://127.0.0.1:5000), nhập thông tin hợp đồng và sự việc rồi bấm **Tư vấn**. Trả lời các câu Có/Không nếu hệ thống hỏi thêm. Bấm vào phương án để mở cây suy diễn.

Ô **Không có hoàn cảnh đặc biệt nào khác** điền câu trả lời **Không** cho các tình trạng bảo vệ thuộc C1–C3 và E6 còn bỏ trống. Câu trả lời đã nhập được ưu tiên. Khả năng lao động chưa hồi phục vẫn được hỏi riêng khi cần.

Web gọi `swipl` như một tiến trình con. Nếu cần chỉ định đường dẫn riêng, đặt biến môi trường `SWIPL` trỏ đến tệp thực thi. Có thể đổi cổng bằng biến `PORT`.

### Dòng lệnh

```sh
swipl prolog/he_thong.pl
```

Hồ sơ An cho thấy một sự việc có thể dẫn đến hai phương án. Truy vấn dưới đây gom tất cả nghiệm của `phuong_an/2`.

```prolog
?- nap_kich_ban(kb1_an), findall(PA, phuong_an(an, PA), CacPA).
CacPA = [don_phuong(b6), sa_thai(bo_viec_cong_don)].
```

`nap_kich_ban/1` thay hồ sơ đang xét bằng dữ kiện trong tệp mới. Dùng `tu_van/1` để xem kết quả tổng hợp, `giai_thich/1` để xem cách chứng minh và `vi_sao_khong/1` để xem lý do thất bại. Ví dụ `giai_thich(phuong_an(an, don_phuong(b6))).`

<details>
<summary>Bảy kịch bản có sẵn và cách tạo hồ sơ mới</summary>

Chạy `nap_kich_ban(Ten).` với tên ở cột đầu, chẳng hạn `nap_kich_ban(kb2_chi).`

| Kịch bản | Truy vấn sau khi nạp | Điều có thể quan sát |
| --- | --- | --- |
| `kb1_an` | `tu_van(an).` | Một sự việc dẫn đến cả đơn phương và sa thải |
| `kb2_chi` | `vi_sao_khong(phuong_an(chi, don_phuong(b1))).` | Có B1 nhưng bị C3 chặn |
| `kb3_binh` | `tu_van(binh).` | B2 với hợp đồng 24 tháng, báo trước 3 ngày làm việc |
| `kb4_dung` | `tu_van(dung).` | B1, báo trước 45 ngày và trợ cấp thôi việc 1 tháng lương |
| `kb5_em` | `vi_sao_khong(phuong_an(em, sa_thai(danh_bac))).` | Phương án bị loại vì hết thời hiệu |
| `kb6_dung_thieu` | `tu_van(dung).` | Hỏi về quy chế và tình trạng thai sản. Trả lời lần lượt `c`, `k`, `k`, `k` để thu được kết quả như hồ sơ Dũng |
| `kb7_giang` | `tu_van(giang).` | F1 và mức sàn trợ cấp mất việc làm 2 tháng lương |

Với Bình, thử `thay_du_kien(hop_dong(binh, _), hop_dong(binh, khong_xac_dinh)), tu_van(binh).` để thấy kết quả đổi khi ngưỡng điều trị thay đổi theo loại hợp đồng.

Tạo `kich_ban/ho_so_lan.pl` với mỗi dữ kiện kết thúc bằng dấu chấm. Hồ sơ Lan dưới đây có căn cứ B1 nhưng thuộc một trường hợp bảo vệ.

```prolog
hop_dong(lan, xac_dinh(24)).
tham_nien(lan, 30).
thoi_gian_bhtn(lan, 24).
su_viec(lan, thuong_xuyen_khong_hoan_thanh).
doanh_nghiep_co(quy_che_danh_gia).
tinh_trang(lan, mang_thai).
khong(tinh_trang(lan, dang_dieu_tri)).
khong(tinh_trang(lan, dang_nghi_duoc_dong_y)).
```

Nạp và chạy `nap_kich_ban(ho_so_lan), tu_van(lan).` Dự án dùng `khong(...)` để ghi một dữ kiện đã xác nhận là không. Có thể bỏ trống dữ kiện hỏi được để hệ thống hỏi khi cần. Trong tệp Prolog, `khong(tinh_trang(lan, _)).` xác nhận mọi tình trạng chưa được khai là có đều vắng mặt. Cú pháp này có phạm vi rộng hơn ô trên web. Xem các mẫu dữ kiện trong [kich_ban/](kich_ban/) và danh mục câu hỏi trong [hoi_duoc.pl](prolog/hoi_duoc.pl).

</details>

## Vì sao Dũng và Chi có kết quả khác nhau?

Cả [Dũng](kich_ban/kb4_dung.pl) và [Chi](kich_ban/kb2_chi.pl) thỏa B1 vì họ thường xuyên không hoàn thành công việc và doanh nghiệp có quy chế đánh giá. Mệnh đề C4 trong [luat.pl](prolog/luat.pl) kiểm tra thêm các trường hợp bị cấm.

```prolog
phuong_an(NV, don_phuong(CanCu)) :-
    luat(c4),
    can_cu_don_phuong(NV, CanCu),
    \+ bi_cam_don_phuong(NV, CanCu).
```

Với Dũng, các điều kiện cấm đều thất bại nên C4 thành công. Với Chi, dữ kiện mang thai làm C3 thành công. Vì vậy điều kiện `\+ bi_cam_don_phuong(...)` thất bại, dù B1 đã thỏa.

![Cây suy diễn của Chi với B1 đạt, C3 được chứng minh và C4 thất bại](anh_chup/readme-cay-chi.png)

SWI-Prolog cung cấp suy diễn lùi, quay lui và phủ định theo thất bại (`\+`). Nhóm xây dựng lớp tra cứu dữ kiện để dừng và hỏi khi gặp một điều kiện cụ thể chưa biết. Trên web, Prolog trả câu hỏi qua JSON và suy diễn lại khi Flask gửi hồ sơ kèm câu trả lời. Mô-đun giải thích dùng `clause/2` để đọc thân luật và dựng cây theo mục tiêu con, gắn mã luật và diễn giải tiếng Việt.

## Cấu trúc mã nguồn

- [prolog/](prolog/) — `he_thong.pl` nạp hệ thống, `luat.pl` chứa bộ luật, `co_so_du_kien.pl` và `hoi_duoc.pl` xử lý dữ kiện, `giai_thich.pl` và `tu_van.pl` dựng lời giải và tổng hợp kết quả.
- [giao_dien/](giao_dien/) — Flask nhận dữ kiện và chuyển tiếp JSON. Biểu mẫu, câu hỏi và kết quả được sinh ở phía Prolog.
- [kich_ban/](kich_ban/) và [kiem_thu/](kiem_thu/) — bảy hồ sơ mẫu và bộ kiểm thử PlUnit.

## Kiểm thử

```sh
swipl -g run_tests -t halt kiem_thu/kiem_thu.pl
```

**99/99 bài kiểm thử đạt** trên SWI-Prolog 10.0.2. Bộ test kiểm tra bảy hồ sơ, nhánh hỏi bổ sung, kiểm tra dữ kiện nhập và đối chiếu 35 mã luật với bảng thiết kế. Xem [nhật ký chạy](KET_QUA_KIEM_THU.txt) và [biên bản kiểm chứng sau khi sửa](KIEM_CHUNG.md#kiểm-chứng-lại-sau-khi-sửa).

## Phạm vi và giới hạn

Dự án mô hình hóa một phần Bộ luật Lao động 45/2019/QH14 theo bảng luật của đồ án. Kết quả kiểm thử xác nhận hành vi theo các quy tắc đã mã hóa. Việc đối chiếu đầy đủ với toàn văn, văn bản hướng dẫn và hiệu lực pháp lý nằm ngoài phạm vi kiểm thử này. Ví dụ, hệ thống nhắc nghĩa vụ về thủ tục kỷ luật nhưng chưa xác minh trình tự thực tế.

Đây là dự án học thuật, không thay thế tư vấn pháp lý chuyên nghiệp.
