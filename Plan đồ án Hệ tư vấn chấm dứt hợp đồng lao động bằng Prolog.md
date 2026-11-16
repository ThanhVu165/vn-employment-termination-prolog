# Plan đồ án: Hệ tư vấn chấm dứt hợp đồng lao động bằng Prolog

Nov 15, 2026 · @Thành Vũ

## 1. Tóm tắt và phạm vi

Nhóm xây một hệ chuyên gia bằng SWI-Prolog giúp người phụ trách nhân sự quyết định có được chấm dứt hợp đồng lao động với một nhân viên hay không, theo căn cứ nào, và phải làm gì để đúng luật.

| Hạng mục | Nội dung chốt |
| --- | --- |
| Người ra quyết định | Trưởng phòng nhân sự hoặc chủ doanh nghiệp nhỏ |
| Câu hỏi cần trả lời | Có được chấm dứt không, theo những căn cứ nào, báo trước bao lâu, trả trợ cấp gì |
| Đầu vào | Loại hợp đồng, thâm niên, lý do muốn chấm dứt, hoàn cảnh hiện tại của nhân viên |
| Đầu ra | Danh sách phương án hợp pháp, nghĩa vụ kèm theo, điều luật làm căn cứ, lý do các phương án khác bị loại |
| Công cụ | SWI-Prolog cho toàn bộ phần suy diễn; một trang web mỏng để nhập liệu và hiển thị (mục 11) |
| Quy mô | Khoảng 35 luật chia 7 nhóm, 7 kịch bản demo |

**Trong phạm vi:** doanh nghiệp chủ động chấm dứt hợp đồng theo ba con đường: đơn phương chấm dứt, sa thải kỷ luật, cho thôi việc vì thay đổi cơ cấu hoặc lý do kinh tế.

**Ngoài phạm vi:** người lao động tự nghỉ, hợp đồng hết hạn, thử việc, lao động nước ngoài, tính tiền bồi thường khi chấm dứt trái luật. Một số mục này nằm trong danh sách mở rộng ở mục 12.

Hệ thống chỉ khuyến nghị và giải thích. Quyết định cuối cùng vẫn thuộc về con người, và kết quả không thay cho tư vấn của luật sư.

## 2. Căn cứ pháp lý

Toàn bộ luật được mã hóa từ Bộ luật Lao động số 45/2019/QH14, có hiệu lực từ 01/01/2021. Nhóm nên dùng bản hợp nhất mới nhất là [Văn bản hợp nhất 18/VBHN-VPQH ngày 12/02/2026](https://thuvienphapluat.vn/van-ban/Lao-dong-Tien-luong/Integrated-document-18-VBHN-VPQH-2026-The-Labor-Code-699248.aspx), vì bộ luật đã được vài luật ban hành năm 2025 sửa đổi một số điều.

| Điều | Nội dung | Dùng cho nhóm luật |
| --- | --- | --- |
| 20 | Hai loại hợp đồng: không xác định thời hạn, xác định thời hạn tối đa 36 tháng | A |
| 34 | Danh sách các trường hợp chấm dứt hợp đồng | Khung chung |
| 36 | Bảy căn cứ doanh nghiệp được đơn phương chấm dứt, thời hạn báo trước | B, D |
| 37 | Ba trường hợp doanh nghiệp không được đơn phương chấm dứt | C |
| 42, 44 | Cho thôi việc vì thay đổi cơ cấu, công nghệ hoặc lý do kinh tế; phương án sử dụng lao động | F |
| 46, 47, 48 | Trợ cấp thôi việc, trợ cấp mất việc làm, thời hạn thanh toán | G |
| 122, 123 | Nguyên tắc và thời hiệu xử lý kỷ luật | E |
| 125 | Bốn trường hợp được sa thải | E |
| 137 | Bảo vệ lao động nữ mang thai, nghỉ thai sản, nuôi con dưới 12 tháng | C, E |

Nguồn đã đối chiếu khi lập plan: [tóm tắt Điều 36](https://luatvietnam.vn/lao-dong-tien-luong/dieu-36-bo-luat-lao-dong-2019-562-99431-article.html), [Điều 125](https://hethongphapluat.com/bo-luat-lao-dong-2019/dieu-125), [so sánh trợ cấp thôi việc và mất việc làm](https://luatvietnam.vn/lao-dong-tien-luong/phan-biet-tro-cap-thoi-viec-va-tro-cap-mat-viec-lam-562-27445-article.html). Đây là các trang tóm tắt, nên từng con số trong mục 4 vẫn phải được nhóm so lại với toàn văn (xem mục 10).

## 3. Mô hình tri thức

Cơ sở sự kiện mô tả một nhân viên cụ thể, cơ sở tri thức là các điều luật. Hai phần nằm ở hai tệp riêng để đổi tình huống mà không đụng vào luật.

| Dữ kiện | Ý nghĩa | Ví dụ |
| --- | --- | --- |
| `hop_dong(NV, Loai)` | Loại hợp đồng | `hop_dong(an, xac_dinh(24))` |
| `tham_nien(NV, Thang)` | Số tháng đã làm việc | `tham_nien(an, 60)` |
| `su_viec(NV, SuViec)` | Lý do doanh nghiệp muốn chấm dứt | `su_viec(an, bo_viec_lien_tuc(6))` |
| `tinh_trang(NV, T)` | Hoàn cảnh hiện tại của nhân viên | `tinh_trang(an, dang_dieu_tri)` |
| `doanh_nghiep_co(DK)` | Điều kiện phía doanh nghiệp | `doanh_nghiep_co(quy_che_danh_gia)` |
| `ngay_xay_ra(NV, HanhVi, Thang)` | Hành vi xảy ra cách đây bao nhiêu tháng | `ngay_xay_ra(an, danh_bac, 8)` |

Một số dữ kiện được khai báo là **hỏi được**. Khi luật cần mà chưa có, hệ thống hỏi người dùng thay vì tự coi là sai. Cách này bám theo thuộc tính "Questionable" của Fact Base trong sách môn học, mục 5.3.1.

```prolog
% Dữ kiện hỏi được: thiếu thì hỏi, không tự suy ra
hoi_duoc(tinh_trang(_, mang_thai),
         'Nhân viên có đang mang thai không?').
hoi_duoc(doanh_nghiep_co(quy_che_danh_gia),
         'Công ty có quy chế đánh giá mức độ hoàn thành công việc không?').
```

Mỗi luật mang một nhãn nguồn để mô-đun giải thích dẫn lại được điều khoản:

```prolog
nguon(b6, 'Điều 36 khoản 1 điểm e').
nguon(c3, 'Điều 37 khoản 3').
```

## 4. Danh mục luật

Có 35 luật trong 7 nhóm, mỗi luật ứng với một điều khoản. Kết luận của nhóm A, B, C là tiền đề cho nhóm D và G, nên chuỗi suy diễn dài 3 đến 4 tầng.

### Nhóm A. Phân loại hợp đồng (Điều 20)

| Mã | Luật |
| --- | --- |
| A1 | Hợp đồng không ghi thời hạn là loại không xác định thời hạn |
| A2 | Hợp đồng có thời hạn từ 12 đến 36 tháng là loại xác định thời hạn dài |
| A3 | Hợp đồng có thời hạn dưới 12 tháng là loại xác định thời hạn ngắn |

### Nhóm B. Căn cứ đơn phương chấm dứt (Điều 36 khoản 1)

| Mã | Luật | Điểm |
| --- | --- | --- |
| B1 | Thường xuyên không hoàn thành công việc theo tiêu chí trong quy chế của công ty | a |
| B2 | Ốm đau, tai nạn đã điều trị liên tục 12 tháng (loại A1), 6 tháng (A2) hoặc quá nửa thời hạn hợp đồng (A3) mà chưa hồi phục | b |
| B3 | Thiên tai, hỏa hoạn, dịch bệnh hoặc phải thu hẹp sản xuất theo yêu cầu cơ quan nhà nước, đã tìm mọi cách khắc phục nhưng vẫn phải giảm chỗ làm | c |
| B4 | Không có mặt sau 15 ngày kể từ khi hết thời hạn tạm hoãn hợp đồng | d |
| B5 | Đủ tuổi nghỉ hưu, trừ khi có thỏa thuận khác | đ |
| B6 | Tự ý bỏ việc từ 5 ngày làm việc liên tục trở lên mà không có lý do chính đáng | e |
| B7 | Cung cấp thông tin không trung thực khi ký hợp đồng, làm ảnh hưởng việc tuyển dụng | g |

### Nhóm C. Trường hợp bị cấm đơn phương (Điều 37, Điều 137)

| Mã | Luật | Nguồn |
| --- | --- | --- |
| C1 | Đang điều trị ốm đau, tai nạn theo chỉ định thì không được chấm dứt, trừ khi căn cứ là B2 | Điều 37 khoản 1 |
| C2 | Đang nghỉ hằng năm, nghỉ việc riêng hoặc nghỉ khác được công ty đồng ý thì không được chấm dứt | Điều 37 khoản 2 |
| C3 | Đang mang thai, nghỉ thai sản hoặc nuôi con dưới 12 tháng tuổi thì không được chấm dứt | Điều 37 khoản 3, Điều 137 |
| C4 | Đơn phương hợp pháp khi có ít nhất một căn cứ nhóm B và không rơi vào C1 đến C3 | Tổng hợp |

### Nhóm D. Thời hạn báo trước (Điều 36 khoản 2 và 3)

| Mã | Luật |
| --- | --- |
| D1 | Hợp đồng loại A1: báo trước ít nhất 45 ngày |
| D2 | Hợp đồng loại A2: báo trước ít nhất 30 ngày |
| D3 | Hợp đồng loại A3, hoặc căn cứ là B2: báo trước ít nhất 3 ngày làm việc |
| D4 | Căn cứ là B4 hoặc B6: không phải báo trước |

### Nhóm E. Sa thải kỷ luật (Điều 122, 123, 125)

| Mã | Luật | Nguồn |
| --- | --- | --- |
| E1 | Trộm cắp, tham ô, đánh bạc, cố ý gây thương tích, dùng ma túy tại nơi làm việc | Điều 125 khoản 1 |
| E2 | Tiết lộ bí mật kinh doanh, công nghệ; xâm phạm quyền sở hữu trí tuệ; gây thiệt hại nghiêm trọng hoặc đe dọa gây thiệt hại đặc biệt nghiêm trọng; quấy rối tình dục tại nơi làm việc theo nội quy | Điều 125 khoản 2 |
| E3 | Tái phạm khi đang bị kéo dài thời hạn nâng lương hoặc cách chức, chưa được xóa kỷ luật | Điều 125 khoản 3 |
| E4 | Tự ý bỏ việc cộng dồn 5 ngày trong 30 ngày, hoặc 20 ngày trong 365 ngày, không có lý do chính đáng | Điều 125 khoản 4 |
| E5 | Lý do chính đáng gồm thiên tai, hỏa hoạn, bản thân hoặc thân nhân ốm có xác nhận, và trường hợp nội quy quy định | Điều 125 khoản 4 |
| E6 | Không xử lý kỷ luật khi nhân viên đang nghỉ ốm, nghỉ được đồng ý, bị tạm giữ, bị tạm giam, chờ kết quả điều tra của cơ quan có thẩm quyền, mang thai, nghỉ thai sản, nuôi con dưới 12 tháng | Điều 122 khoản 4 |
| E7 | Thời hiệu là 6 tháng kể từ ngày vi phạm; 12 tháng nếu hành vi liên quan trực tiếp đến tài chính, tài sản, tiết lộ bí mật kinh doanh, bí mật công nghệ. Hệ thống xếp vào nhóm 12 tháng: trộm cắp, tham ô, tiết lộ bí mật kinh doanh, tiết lộ bí mật công nghệ, gây thiệt hại nghiêm trọng, đe dọa gây thiệt hại đặc biệt nghiêm trọng. Xâm phạm quyền sở hữu trí tuệ tạm đặt 6 tháng, chờ nhóm chốt | Điều 123 |
| E8 | Sa thải hợp pháp khi có hành vi E1 đến E4, không rơi vào E6 và còn thời hiệu E7 | Tổng hợp |

### Nhóm F. Cho thôi việc vì cơ cấu hoặc kinh tế (Điều 42, 44)

| Mã | Luật |
| --- | --- |
| F1 | Thay đổi cơ cấu tổ chức, quy trình, công nghệ, sản phẩm là căn cứ cho thôi việc |
| F2 | Khủng hoảng, suy thoái kinh tế hoặc thực hiện chính sách tái cơ cấu của Nhà nước là căn cứ cho thôi việc |
| F3 | Chỉ hợp pháp khi đã lập phương án sử dụng lao động và trao đổi với tổ chức đại diện người lao động |
| F4 | Phải báo trước 30 ngày cho Ủy ban nhân dân cấp tỉnh và cho người lao động |

### Nhóm G. Nghĩa vụ tài chính (Điều 46, 47, 48)

| Mã | Luật |
| --- | --- |
| G1 | Được trợ cấp thôi việc khi làm từ đủ 12 tháng, chấm dứt theo nhóm B, chưa đủ điều kiện hưởng lương hưu, và căn cứ không phải B6 |
| G2 | Mức trợ cấp thôi việc: mỗi năm tính trợ cấp bằng nửa tháng lương |
| G3 | Được trợ cấp mất việc làm khi làm từ đủ 12 tháng và bị cho thôi việc theo nhóm F: mỗi năm một tháng lương, tối thiểu hai tháng lương |
| G4 | Bị sa thải theo nhóm E thì không có trợ cấp thôi việc hay mất việc làm |
| G5 | Mọi khoản phải thanh toán trong 14 ngày làm việc kể từ ngày chấm dứt |

Thời gian tính trợ cấp ở G2 và G3 bằng tổng thời gian làm việc trừ đi thời gian đã tham gia bảo hiểm thất nghiệp. Đây là phép tính phục vụ suy diễn, không thay cho suy diễn.

## 5. Cơ chế suy diễn và giải thích

Hệ thống dùng đúng cơ chế có sẵn của Prolog là suy diễn lùi kết hợp quay lui, không tự xây bộ suy diễn tiến. Người dùng đặt một mục tiêu, Prolog tìm luật có kết luận khớp, rồi lần lượt chứng minh từng điều kiện của luật đó.

```prolog
% Phương án 1: đơn phương chấm dứt (Điều 36, 37)
phuong_an(NV, don_phuong(CanCu)) :-
    can_cu_don_phuong(NV, CanCu),
    \+ bi_cam_don_phuong(NV, CanCu).

% Phương án 2: sa thải kỷ luật (Điều 122, 123, 125)
phuong_an(NV, sa_thai(HanhVi)) :-
    hanh_vi_sa_thai(NV, HanhVi),
    \+ dang_duoc_bao_ve(NV),
    con_thoi_hieu(NV, HanhVi).

% B6: bỏ việc từ 5 ngày làm việc liên tục
can_cu_don_phuong(NV, b6) :-
    su_viec(NV, bo_viec_lien_tuc(Ngay)),
    Ngay >= 5,
    \+ co_ly_do_chinh_dang(NV).

% B2: ốm đau quá ngưỡng, ngưỡng phụ thuộc loại hợp đồng
can_cu_don_phuong(NV, b2) :-
    loai_hop_dong(NV, Loai),
    su_viec(NV, dieu_tri_lien_tuc(Thang)),
    nguong_dieu_tri(Loai, Nguong),
    Thang >= Nguong.

% C1: đang điều trị thì bị cấm, trừ khi căn cứ chính là B2
bi_cam_don_phuong(NV, CanCu) :-
    tinh_trang(NV, dang_dieu_tri),
    CanCu \== b2.
% C3
bi_cam_don_phuong(NV, _) :-
    tinh_trang(NV, mang_thai).
```

Hỏi `?- phuong_an(an, PA).` với nhân viên bỏ việc 6 ngày liên tục, Prolog trả `PA = don_phuong(b6)`. Gõ `;` để yêu cầu đáp án khác, Prolog quay lui và trả tiếp `PA = sa_thai(bo_viec_cong_don)`. Hai phương án này là thứ để người quản lý so sánh và chọn.

### Ba điểm phải trình bày được khi bảo vệ

1. **Nhiều luật cho một kết luận.** `can_cu_don_phuong` có 7 mệnh đề, `phuong_an` có 3. Prolog thử theo thứ tự viết, thất bại thì quay lui sang mệnh đề kế. Đây chính là chiến lược "luật đầu tiên theo thứ tự" trong ví dụ suy diễn lùi của sách, mục 5.3.3.
2. **Ngoại lệ của ngoại lệ.** C1 cấm chấm dứt khi đang điều trị, nhưng lại nhường cho B2. Viết bằng Prolog chỉ cần một điều kiện `CanCu \== b2`.
3. **Phủ định trong Prolog không phải phủ định logic.** `\+ X` đúng khi Prolog không chứng minh được X. Thiếu dữ kiện "mang thai" không có nghĩa là không mang thai. Vì vậy các tình trạng được bảo vệ phải là dữ kiện hỏi được, hệ thống hỏi rõ rồi mới kết luận.

### Mô-đun giải thích

Mô-đun giải thích là một bộ thông dịch nhỏ viết bằng chính Prolog (meta-interpreter). Nó chứng minh mục tiêu giống Prolog nhưng ghi lại cây chứng minh, rồi in ra kèm nhãn nguồn của từng luật. Sách môn học mục 5.3.6 gọi hai loại câu hỏi này là How và Why.

```text
?- giai_thich(phuong_an(binh, don_phuong(b2))).
Được đơn phương chấm dứt với binh theo căn cứ B2, vì:
  1. Có căn cứ B2 (Điều 36 khoản 1 điểm b)
       - hợp đồng xác định thời hạn 24 tháng, thuộc loại A2
       - đã điều trị liên tục 7 tháng, ngưỡng của loại A2 là 6 tháng
  2. Không bị cấm
       - đang điều trị, nhưng C1 không áp dụng cho căn cứ B2 (Điều 37 khoản 1)
       - đã hỏi: không mang thai, không nuôi con dưới 12 tháng
```

Cần thêm lệnh `vi_sao_khong/1` cho phương án bị loại: chỉ ra điều kiện đầu tiên thất bại và điều luật tương ứng. Người quản lý nhân sự cần biết điều này nhất, vì nó cho biết phải chờ gì hoặc bổ sung gì.

## 6. Kịch bản demo

Bảy kịch bản, mỗi cái chứng minh một năng lực khác nhau của Prolog. Nếu thời gian thuyết trình ngắn, chạy trực tiếp kịch bản 1, 2, 3 và 6.

| # | Tình huống | Kết quả mong đợi | Chứng minh điều gì |
| --- | --- | --- | --- |
| 1 | An bỏ việc 6 ngày làm việc liên tục, không lý do | Hai phương án: đơn phương theo B6 (không báo trước, không trợ cấp thôi việc) hoặc sa thải theo E4 | Quay lui sinh nhiều phương án |
| 2 | Chi thường xuyên không hoàn thành công việc, đang mang thai | Có căn cứ B1 nhưng bị C3 chặn, không phương án nào hợp pháp | Ngoại lệ và giải thích vì sao bị loại |
| 3 | Bình điều trị liên tục 7 tháng, hợp đồng 24 tháng | Được chấm dứt theo B2, báo trước 3 ngày làm việc. Đổi sang hợp đồng không xác định thời hạn thì không được, vì ngưỡng thành 12 tháng | Ngoại lệ của ngoại lệ, và thử thay đổi giả định |
| 4 | Dũng không hoàn thành công việc, hợp đồng không xác định thời hạn, làm 5 năm, công ty có quy chế đánh giá | Hợp pháp theo B1, báo trước 45 ngày, có trợ cấp thôi việc | Suy diễn 4 tầng: A1, B1, C4, rồi D1 và G1 |
| 5 | Em đánh bạc tại nơi làm việc cách đây 8 tháng | Sa thải thất bại vì hết thời hiệu 6 tháng | Mục tiêu thất bại và lệnh `vi_sao_khong` |
| 6 | Giống kịch bản 4 nhưng chưa nhập dữ kiện về quy chế đánh giá và tình trạng thai sản | Hệ thống hỏi lại từng câu rồi mới kết luận | Dữ kiện hỏi được, không kết luận khi thiếu căn cứ |
| 7 | Công ty đổi công nghệ, cho Giang (làm 18 tháng) thôi việc | Hợp pháp nếu có phương án sử dụng lao động; trợ cấp mất việc làm tối thiểu hai tháng lương | Con đường thứ ba và mức sàn trong luật |

Mỗi kịch bản là một tệp dữ kiện riêng. Trước buổi bảo vệ, quay sẵn video cả bảy kịch bản để dự phòng máy lỗi.

## 7. Cấu trúc báo cáo và thuyết trình

Báo cáo có đúng bốn phần theo bốn yêu cầu của thầy, để không bị thiếu mục nào.

| Yêu cầu của thầy | Nội dung nhóm trình bày |
| --- | --- |
| Tìm hiểu và giới thiệu công cụ | Prolog là gì, lập trình logic khác lập trình thông thường ở đâu, vì sao chọn SWI-Prolog, vị trí của hệ luật trong môn học (sách mục 5.3) |
| Chức năng, nhiệm vụ | Sự kiện, luật, truy vấn; hợp nhất; suy diễn lùi; quay lui; phủ định do thất bại; thêm và xóa sự kiện lúc chạy; bộ thông dịch viết bằng chính Prolog |
| Một ví dụ nhóm luật và suy diễn | Bài toán chấm dứt hợp đồng, bảng 35 luật, cây suy diễn vẽ tay cho kịch bản 1 và 3 |
| Demo bằng công cụ | Chạy trực tiếp các kịch bản, có lệnh giải thích và `vi_sao_khong` |

Mỗi chức năng ở phần hai nên được minh họa bằng đúng một luật trong đề tài, không dùng ví dụ cây gia phả. Ví dụ: giải thích quay lui bằng kịch bản 1, giải thích phủ định bằng luật C3.

Thêm một trang đối chiếu hệ thống với kiến trúc hệ luật trong sách: Fact Base là tệp dữ kiện, Knowledge Base là tệp luật, Inference Engine là bộ máy của Prolog, Explanation Module là bộ thông dịch giải thích.

## 8. Lộ trình

Vì AI viết code, công sức của nhóm dồn vào hai việc: viết đúng bảng luật và hiểu từng dòng code. Chia tỉ lệ thời gian theo bốn giai đoạn, co giãn theo hạn nộp.

1. **Đọc luật và chốt bảng luật (khoảng 30% thời gian).** Mỗi thành viên nhận một hoặc hai nhóm luật, đọc toàn văn điều tương ứng và sửa bảng ở mục 4 cho khớp từng chữ số.
2. **Sinh code và đọc hiểu (30%).** Đưa bảng luật cho AI viết từng nhóm một. Người phụ trách nhóm luật nào phải giải thích được từng mệnh đề của nhóm đó cho cả nhóm nghe.
3. **Kiểm thử và giải thích (20%).** Viết bảy kịch bản thành bộ kiểm thử, thêm dữ kiện hỏi được, bộ thông dịch giải thích và lệnh `vi_sao_khong`.
4. **Báo cáo, slide, tập bảo vệ (20%).** Viết theo cấu trúc mục 7, hỏi đáp chéo theo mục 9, quay video dự phòng.

Khi nhờ AI viết code, luôn đưa bảng luật làm đầu vào và yêu cầu giữ mã luật (B6, C3) trong chú thích. Không để AI tự thêm luật không có trong bảng.

## 9. Câu hỏi thầy có thể hỏi

| Câu hỏi | Hướng trả lời |
| --- | --- |
| Vì sao không viết bằng Python? | Luật lao động có nhiều căn cứ cho một kết luận và ngoại lệ chồng ngoại lệ. Prolog tự thử từng căn cứ và quay lui; Python phải tự viết vòng lặp và if lồng nhau. Chỉ vào kịch bản 1 và 3 |
| Prolog suy diễn tiến hay lùi? | Lùi. Đi từ mục tiêu `phuong_an` ngược về dữ kiện. Hệ thống không có suy diễn tiến, đó là cách của CLIPS |
| Khi nhiều luật cùng áp dụng được thì chọn luật nào? | Theo thứ tự viết trong tệp. Luật sau vẫn được thử khi người dùng yêu cầu đáp án khác, nên không phương án nào bị bỏ sót |
| Tri thức lấy từ đâu? | Từ Bộ luật Lao động. Mỗi luật có nhãn điều khoản, mở code chỉ được ngay |
| Thiếu dữ kiện thì hệ thống làm gì? | Hỏi lại người dùng với dữ kiện hỏi được. Nêu luôn vì sao không được coi "không có dữ kiện" là "sai" |
| Luật thay đổi thì sao? | Sửa đúng mệnh đề tương ứng, không đụng vào bộ suy diễn. Đây là lợi ích của việc tách tri thức khỏi cơ chế suy diễn |
| Đây có phải hệ hỗ trợ ra quyết định không? | Có người ra quyết định, có nhiều phương án, hệ thống nêu nghĩa vụ của từng phương án và giải thích, con người chọn |
| Hạn chế của hệ thống? | Không tự đánh giá được khái niệm định tính như "thường xuyên" hay "lý do chính đáng", người dùng phải xác nhận. Chưa kiểm tra thủ tục họp kỷ luật. Không xử lý độ không chắc chắn |
| AI viết code, vậy nhóm làm gì? | Nhóm đọc luật, lập bảng 35 luật, thiết kế kịch bản kiểm thử và kiểm tra code so với bảng. Mỗi người giải thích được nhóm luật của mình |

## 10. Rủi ro và việc phải tự kiểm tra

Rủi ro lớn nhất là mã hóa sai luật. Bảng ở mục 4 được lập từ các trang tóm tắt; toàn văn bản hợp nhất chưa mở được lúc lập plan. Nhóm phải đối chiếu lại trước khi viết code.

- [ ] So từng con số trong nhóm B, D, E với toàn văn: 45, 30, 3 ngày báo trước; ngưỡng điều trị 12 và 6 tháng; 5 ngày trong 30 và 20 ngày trong 365; thời hiệu 6 và 12 tháng
- [ ] Đọc toàn văn Điều 37, Điều 122 khoản 4, Điều 123, Điều 42 và Điều 48, vì các điều này chưa được đối chiếu trực tiếp
- [ ] Kiểm tra bộ luật có bản sửa đổi mới không. Dự án sửa đổi Bộ luật Lao động nằm trong chương trình lập pháp năm 2026
- [ ] Xem nghị định hướng dẫn (Nghị định 145/2020/NĐ-CP) về cách tính thời gian hưởng trợ cấp và khái niệm "lý do kinh tế", và xác nhận nghị định còn hiệu lực
- [ ] Thầy không yêu cầu giao diện; nhóm chọn làm một trang web mỏng theo mục 11, bản dòng lệnh vẫn là bản chính

Ba điểm dễ sai khi mã hóa:

- **Trợ cấp thôi việc thường bằng 0 với người đi làm gần đây.** Thời gian tính trợ cấp đã trừ thời gian đóng bảo hiểm thất nghiệp. Kịch bản 4 cần dữ kiện rõ về khoảng thời gian chưa đóng để ra số khác 0.
- **B6 và E4 khác nhau.** B6 là 5 ngày làm việc liên tục, E4 là 5 ngày cộng dồn trong 30 ngày. Bỏ việc 5 ngày rải rác chỉ thỏa E4.
- **Sa thải còn đòi hỏi thủ tục.** Ngoài điều kiện trong nhóm E, luật yêu cầu họp xử lý kỷ luật đúng trình tự. Hệ thống chỉ nhắc nghĩa vụ này, không kiểm tra được.

Báo cáo nên ghi rõ hệ thống phục vụ học tập, không thay cho tư vấn pháp lý.

## 11. Giao diện

Giao diện là một trang web duy nhất, chỉ thu dữ kiện và hiển thị kết quả; mọi luật vẫn nằm trong các tệp Prolog. Thầy không yêu cầu giao diện, nên bản dòng lệnh là bản chính và giao diện là lớp trình bày thêm.

Luồng xử lý:

1. Trang web (HTML/CSS/JavaScript hoặc React) gửi tình huống người dùng nhập.
2. Một lớp Python mỏng (Flask hoặc FastAPI) chuyển tình huống thành dữ kiện và gọi SWI-Prolog.
3. Prolog trả về các phương án, nghĩa vụ và cây chứng minh; trang web chỉ vẽ lại.

| Vùng trên trang | Nội dung | Mức đầu tư |
| --- | --- | --- |
| Nhập tình huống | Loại hợp đồng, thâm niên, sự việc, hoàn cảnh nhân viên; câu hỏi bổ sung khi thiếu dữ kiện | Vừa đủ |
| Thẻ phương án | Đơn phương, sa thải, cho thôi việc vì cơ cấu đặt cạnh nhau; mỗi thẻ ghi thời hạn báo trước, trợ cấp, việc phải làm | Cao |
| Phương án bị loại | Vẫn hiện, kèm điều kiện thất bại và điều khoản | Cao |
| Cây suy diễn | Mỗi nút là một điều kiện, xanh là thỏa, đỏ là thất bại, bấm vào hiện điều khoản | Cao nhất |

Ba nguyên tắc bắt buộc:

- **Giao diện không chứa luật.** Không có if-else nghiệp vụ nào trong JavaScript hay Python. Nếu thầy mở code giao diện, phải không tìm thấy con số 45 hay 30 ngày ở đó.
- **Làm sau khi bảy kịch bản chạy đúng trên dòng lệnh.** Giao diện hỏng thì vẫn demo được bằng dòng lệnh.
- **Demo dòng lệnh trước, giao diện sau.** Dòng lệnh cho thấy Prolog suy diễn thật (gõ `;` để quay lui, bật `trace` để xem từng bước); giao diện cho thấy người quản lý nhân sự dùng thế nào.

Không làm: đăng nhập, cơ sở dữ liệu, bảng thống kê, hoạt ảnh. Thử cài đặt phần nối Python với SWI-Prolog trên đúng máy sẽ demo từ sớm, vì thư viện pyswip hay lỗi trên Windows.

## 12. Mở rộng nếu xong sớm

Năm hướng mở rộng, xếp theo mức đáng làm. Hướng nào cũng phải thêm vào bảng luật ở mục 4 và đối chiếu điều khoản trước khi viết code.

| Ưu tiên | Mở rộng | Điều khoản | Vì sao đáng làm |
| --- | --- | --- | --- |
| 1 | Thử thay đổi giả định ngay trên giao diện: đổi loại hợp đồng hoặc thêm một tình trạng, xem phương án đổi theo | Không thêm luật | Là tính năng what-if đặc trưng của hệ hỗ trợ ra quyết định |
| 2 | Chiều ngược lại: người lao động tự nghỉ việc | Điều 35 | Thêm một nhóm luật cùng cấu trúc, hệ thống thành hai chiều |
| 3 | Hậu quả khi doanh nghiệp chấm dứt trái luật | Điều 41 | So sánh được phương án bằng chi phí rủi ro |
| 4 | Kiểm tra thủ tục họp xử lý kỷ luật | Điều 122 | Lấp hạn chế đang ghi ở mục 9 và 10 |
| 5 | Viết lại một nhóm luật bằng CLIPS để so sánh suy diễn tiến với suy diễn lùi | Không | Chỉ làm nếu thầy quan tâm phần lý thuyết công cụ |
