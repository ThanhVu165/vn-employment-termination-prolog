# Hệ tư vấn chấm dứt hợp đồng lao động bằng Prolog

Hệ chuyên gia SWI-Prolog tư vấn và giải thích các phương án chấm dứt hợp đồng lao động theo Bộ luật Lao động Việt Nam., mã hóa 35 luật ở mục 4 của plan
(Bộ luật Lao động 45/2019/QH14). Bản dòng lệnh là bản chính; trang web là
lớp trình bày thêm.

Hệ thống phục vụ học tập, chỉ khuyến nghị và giải thích, không thay cho tư
vấn pháp lý. Các điểm plan chưa rõ, quyết định đã chốt, và các điểm còn chờ nhóm quyết
định nằm ở [CAU_HOI.md](CAU_HOI.md).

## Cấu trúc thư mục

| Đường dẫn | Vai trò | Ứng với sách mục 5.3 |
| --- | --- | --- |
| `prolog/luat.pl` | 35 luật, mỗi mệnh đề có mã luật và điều khoản nguồn | Knowledge Base |
| `prolog/co_so_du_kien.pl` | Lưu dữ kiện, hỏi người dùng khi thiếu, thêm và xóa dữ kiện lúc chạy | Fact Base |
| `prolog/hoi_duoc.pl` | Danh sách dữ kiện hỏi được và câu hỏi | Fact Base (Questionable) |
| `prolog/giai_thich.pl` | Bộ thông dịch giải thích, `giai_thich/1`, `vi_sao_khong/1` | Explanation Module |
| `prolog/dien_giai.pl` | Đổi điều kiện thành câu tiếng Việt | Explanation Module |
| `prolog/tu_van.pl` | Gom phương án, nghĩa vụ, phương án bị loại; lệnh `tu_van/1` | |
| `prolog/he_thong.pl` | Tệp nạp chính | |
| `kich_ban/kb1_an.pl` … `kb7_giang.pl` | Bảy tệp dữ kiện của bảy kịch bản mục 6 | Fact Base |
| `kiem_thu/kiem_thu.pl` | Bài kiểm thử plunit cho bảy kịch bản | |
| `giao_dien/` | Trang web (`static/`), lớp Flask (`app.py`), cầu nối JSON và biểu mẫu (`cau_noi.pl`), sắp xếp kết quả cho trang web (`trinh_bay.pl`) | |
| `anh_chup/` | Ảnh chụp màn hình giao diện với kịch bản 1 và 4 (mép phải bị cắt do khung trình duyệt lúc chụp hẹp) | |
| `KET_QUA_KIEM_THU.txt` | Kết quả lần chạy kiểm thử gần nhất | |

Bộ suy diễn (Inference Engine) là cơ chế suy diễn lùi và quay lui có sẵn của
Prolog; đồ án không tự viết bộ suy diễn.

## Cài đặt trên Windows

1. **SWI-Prolog** (bắt buộc). Mở PowerShell và chạy:

   ```bash
   winget install SWI-Prolog.SWI-Prolog
   ```

   Hoặc tải bộ cài tại https://www.swi-prolog.org/download/stable và tích ô
   "Add swipl to the system PATH". Đã thử với bản 10.0.2. Mở lại cửa sổ dòng
   lệnh rồi kiểm tra bằng `swipl --version`.

2. **Python 3 và Flask** (chỉ cần cho giao diện web):

   ```bash
   python -m pip install flask
   ```

   Dùng `python -m pip` thay vì `pip` trần, để Flask được cài đúng vào bản
   Python mà lệnh `python` gọi.

Không cần pyswip: lớp Python gọi    `swipl` như một chương trình con. Nếu
`swipl` không nằm trong PATH, các tệp `.bat` và `app.py` tự thử
`C:\Program Files\swipl\bin\swipl.exe`; có thể chỉ đường khác bằng biến môi
trường `SWIPL`.

## Chạy kiểm thử

Bấm đúp `chay_kiem_thu.bat`, hoặc từ thư mục gốc của đồ án:

```bash
swipl -g run_tests -t halt kiem_thu/kiem_thu.pl
```

Kết quả mong đợi ở dòng cuối là `All 99 tests passed`. Có 37 bài cho bảy kịch
bản, 24 bài cho năm quyết định đã chốt trong `CAU_HOI.md`, 17 bài cho phần bổ
sung nhóm E (E2, E6, E7), 6 bài cho câu chữ của bản dòng lệnh, 12 bài cho
luồng hỏi và kiểm tra dữ kiện sau rà soát, và 3 bài đối chiếu bảng 35 mã.

## Chạy bản dòng lệnh

Bấm đúp `chay_dong_lenh.bat`, hoặc:

```bash
swipl prolog/he_thong.pl
```

Trong cửa sổ `cmd` hoặc PowerShell, nếu chữ tiếng Việt hiện sai thì gõ
`chcp 65001` trước khi chạy `swipl`, hoặc dùng Windows Terminal.

Các lệnh dùng khi demo:

```prolog
?- nap_kich_ban(kb1_an).            % nạp một tệp trong thư mục kich_ban
?- phuong_an(an, PA).               % gõ ; để Prolog quay lui tìm phương án khác
?- tu_van(an).                      % phương án hợp pháp, bị loại, không áp dụng
?- giai_thich(phuong_an(an, don_phuong(b6))).        % vì sao được (How)
?- vi_sao_khong(phuong_an(an, cho_thoi_viec(_))).    % vì sao không (Why not)
?- liet_ke_du_kien.                 % xem cơ sở sự kiện hiện tại
?- trace, phuong_an(an, PA).        % xem Prolog suy diễn từng bước
```

Gợi ý cho từng kịch bản:

| # | Lệnh | Điều cần thấy |
| --- | --- | --- |
| 1 | `nap_kich_ban(kb1_an), phuong_an(an, PA).` rồi gõ `;` | `don_phuong(b6)`, sau đó `sa_thai(bo_viec_cong_don)` |
| 2 | `nap_kich_ban(kb2_chi), vi_sao_khong(phuong_an(chi, don_phuong(b1))).` | Có B1 nhưng bị C3 chặn |
| 3 | `nap_kich_ban(kb3_binh), tu_van(binh).` rồi `thay_du_kien(hop_dong(binh, _), hop_dong(binh, khong_xac_dinh)), tu_van(binh).` | B2 hợp pháp, báo trước 3 ngày làm việc; đổi hợp đồng thì không còn |
| 4 | `nap_kich_ban(kb4_dung), tu_van(dung).` | B1, báo trước 45 ngày, trợ cấp thôi việc 1 tháng lương |
| 5 | `nap_kich_ban(kb5_em), vi_sao_khong(phuong_an(em, sa_thai(danh_bac))).` | Hết thời hiệu 6 tháng (E7) |
| 6 | `nap_kich_ban(kb6_dung_thieu), tu_van(dung).` | Hệ thống hỏi 4 câu (gõ `c` hoặc `k`) rồi mới kết luận |
| 7 | `nap_kich_ban(kb7_giang), tu_van(giang).` | Cho thôi việc theo F1, trợ cấp mất việc làm 2 tháng lương |

### Viết một tình huống mới

Tạo tệp trong `kich_ban/`, mỗi dòng một dữ kiện:

```prolog
hop_dong(lan, xac_dinh(24)).        % hoặc khong_xac_dinh; trên 36 tháng bị từ chối
tham_nien(lan, 30).                 % số tháng đã làm việc
thoi_gian_bhtn(lan, 30).            % số tháng đã tham gia bảo hiểm thất nghiệp
su_viec(lan, bo_viec_lien_tuc(6)).  % lý do muốn chấm dứt
tinh_trang(lan, mang_thai).         % hoàn cảnh đã biết là có
khong(tinh_trang(lan, nghi_om)).    % hoàn cảnh đã biết là không
doanh_nghiep_co(quy_che_danh_gia).
ngay_xay_ra(lan, bo_viec_cong_don, 1).
```

Dữ kiện hỏi được mà tệp không nêu (không có cả dạng `khong(...)`) sẽ được
hỏi khi luật cần đến. `khong(tinh_trang(lan, _)).` nghĩa là "ngoài những gì
đã nêu, không có hoàn cảnh nào khác". Tên các sự việc, tình trạng, điều kiện
xem trong `prolog/luat.pl` và `prolog/hoi_duoc.pl`.

Các trường tháng và ngày nhận số nguyên không âm. Hợp đồng xác định thời hạn
nhận từ 1 đến 36 tháng. Nếu cả số tháng làm việc và số tháng BHTN đã được nhập,
số tháng BHTN vượt thâm niên là lỗi nhập liệu. Thêm lại cùng dữ kiện chỉ lưu
một lần. Để sửa trường đã có giá trị ở CLI, dùng `thay_du_kien/2`.

## Chạy giao diện web

Bấm đúp `chay_giao_dien.bat`, hoặc:

```bash
python giao_dien/app.py
```

rồi mở http://127.0.0.1:5000. Cổng đổi được bằng biến môi trường `PORT`.

Cách dùng:

1. Nhập tên, chọn loại hợp đồng và thời gian làm việc.
2. Tích con đường chấm dứt đang cân nhắc; sự việc của con đường đó mới hiện
   ra để chọn.
3. Ô "Không có hoàn cảnh đặc biệt nào khác" mặc định trả lời "Không" cho
   các tình trạng bảo vệ chưa được trả lời riêng. Những dữ kiện như khả năng
   lao động chưa hồi phục vẫn được hỏi khi luật cần.
4. Bấm "Tư vấn". Khi luật cần một dữ kiện chưa có, trang hiện từng câu hỏi
   Có/Không và cho biết đang ở câu thứ mấy. Khi xem xét sa thải, hệ thống báo
   nếu thiếu thời điểm xảy ra hành vi hoặc đã hết thời hiệu trước khi hỏi
   về các tình trạng bảo vệ của phương án đó.

Kết quả gồm: một dòng kết luận; bảng so sánh mỗi hàng một phương án hợp pháp
(căn cứ cụ thể kèm điều khoản, báo trước, trợ cấp); nghĩa vụ chung hiện một lần dưới bảng; các
phương án bị loại (đỏ) kèm lý do; và một dòng xám cho các con đường không áp
dụng. Bấm vào một phương án để mở cây suy diễn ở khung bên phải; cây mở sẵn
hai tầng, nhánh "không thuộc trường hợp bị cấm" thu thành một dòng tóm tắt,
bấm mũi tên để bung. Bấm vào mã luật để xem điều khoản.

Trang không tải gì từ mạng (phông chữ của máy), nên demo không cần Internet.

Giao diện không chứa luật: `app.py` và `static/app.js` không có điều kiện
nghiệp vụ hay ngưỡng số nào. Biểu mẫu, câu hỏi, dòng kết luận, trạng thái
(hợp pháp, bị loại, không áp dụng), nghĩa vụ và cây suy diễn đều do Prolog
sinh qua `giao_dien/cau_noi.pl` và `giao_dien/trinh_bay.pl`.

## Đã kiểm tra gì, chưa kiểm tra gì

- Đã chạy: 87 bài kiểm thử qua hết (xem `KET_QUA_KIEM_THU.txt`); bản dòng
  lệnh in đúng cho cả bảy kịch bản; giao diện web đã thử trong trình duyệt
  với kịch bản 1 và 4 sau lần chỉnh bố cục gần nhất (ảnh trong `anh_chup/`).
- Ba tệp `.bat` đã chạy thử bằng lệnh `cmd /c` với đầu vào chuyển hướng:
  `chay_kiem_thu.bat` in đủ các bài qua (lúc thử là 81 bài, trước khi thêm 6
  bài câu chữ), `chay_dong_lenh.bat` mở được SWI-Prolog
  và nạp hệ thống, `chay_giao_dien.bat` khởi động máy chủ ở cổng 5000 và trả
  trang chủ cùng biểu mẫu.
- Chưa thử: bấm đúp tệp `.bat` trong Explorer; gõ `c`/`k` và hiển thị tiếng
  Việt trong cửa sổ `cmd` thật. Nên thử trên đúng máy sẽ demo.
- Chưa đối chiếu: nội dung 35 luật lấy nguyên từ bảng của plan, chưa so với
  toàn văn bộ luật. Danh sách việc phải đối chiếu ở mục 10 của plan vẫn còn
  nguyên. Các lựa chọn khi mã hóa đã được nhóm chốt trong `CAU_HOI.md`.
