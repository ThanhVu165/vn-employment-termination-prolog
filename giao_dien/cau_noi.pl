:- encoding(utf8).
/*  cau_noi.pl — CẦU NỐI GIỮA PROLOG VÀ GIAO DIỆN WEB

    Lớp Python (app.py) gọi SWI-Prolog với một trong hai mục tiêu:
      swipl -g xuat_bieu_mau -t halt cau_noi.pl
          In ra JSON mô tả biểu mẫu nhập liệu. Mọi lựa chọn trên biểu mẫu
          được sinh từ các bảng trong tệp luật và tệp hoi_duoc.
      swipl -g tu_van_tu_dau_vao -t halt cau_noi.pl
          Đọc dữ kiện từ đầu vào chuẩn (cùng cú pháp tệp kịch bản), suy diễn
          rồi in ra JSON: hoặc một câu hỏi cần người dùng trả lời, hoặc kết
          quả tư vấn (do trinh_bay.pl sắp xếp).

    Tệp này không có luật nghiệp vụ.
*/

:- ensure_loaded('../prolog/he_thong').
:- ensure_loaded(trinh_bay).
:- (   exists_source(library(json))
   ->  use_module(library(json))          % SWI-Prolog 9.3 trở lên
   ;   use_module(library(http/json))
   ).

:- initialization(set_stream(user_input, encoding(utf8))).

/* ------------------------------------------------------------------
   Tư vấn
   ------------------------------------------------------------------ */

tu_van_tu_dau_vao :-
    catch(tu_van_json(JSON), Loi, loi_json(Loi, JSON)),
    in_json(JSON).

tu_van_json(JSON) :-
    xoa_tat_ca_du_kien,
    doc_du_kien(user_input),
    dat_che_do_hoi(thu_thap),
    (   du_kien(hop_dong(NV, _))
    ->  true
    ;   throw(thieu_hop_dong)
    ),
    catch(ket_qua_web(NV, JSON),
          can_hoi(F, CauHoi),
          cau_hoi_json(NV, F, CauHoi, JSON)).

% Hệ thống cần hỏi: trả về câu hỏi và mẫu dữ kiện để giao diện gửi lại.
cau_hoi_json(NV, F, CauHoi,
             json([trang_thai = can_hoi,
                   cau_hoi = json([noi_dung = CauHoi, mau = Mau])])) :-
    mau_du_kien(NV, F, Mau).

loi_json(thieu_hop_dong,
         json([trang_thai = loi, thong_bao = 'Chưa chọn loại hợp đồng.'])) :- !.
loi_json(error(loi_nhap_lieu(Loi), _),
         json([trang_thai = loi, thong_bao = ThongBao])) :- !,
    ten_loi_nhap_lieu(Loi, ThongBao).
loi_json(Loi, json([trang_thai = loi, thong_bao = ThongBao])) :-
    format(atom(ThongBao), 'Prolog báo lỗi: ~q', [Loi]).

in_json(JSON) :-
    json_write(user_output, JSON, [width(0)]),
    nl(user_output).

/* ------------------------------------------------------------------
   Biểu mẫu nhập liệu
   Mỗi mục có "mau": một dữ kiện Prolog với chỗ trống {nv} (nhân viên) và
   {0}, {1} (số do người dùng nhập). Giao diện chỉ điền số vào chỗ trống.
   Kiểu nhóm: chon_mot | nhap_so | chon_duong | phu_dinh | ba_trang_thai
   ------------------------------------------------------------------ */

xuat_bieu_mau :-
    findall(Nhom, nhom_bieu_mau(Nhom), CacNhom),
    in_json(json([nhom = CacNhom])).

nhom_bieu_mau(json([tieu_de = 'Hợp đồng', kieu = chon_mot, muc = Muc])) :-
    Muc = [ json([nhan = 'Không xác định thời hạn', mau = M1, tham_so = []]),
            json([nhan = 'Xác định thời hạn', mau = M2,
                  tham_so = ['Thời hạn hợp đồng (tháng)']]) ],
    mau_du_kien('{nv}', hop_dong('{nv}', khong_xac_dinh), M1),
    mau_du_kien('{nv}', hop_dong('{nv}', xac_dinh('{0}')), M2).
nhom_bieu_mau(json([tieu_de = 'Thời gian làm việc', kieu = nhap_so, muc = Muc])) :-
    Muc = [ json([nhan = 'Số tháng đã làm việc', mau = M1]),
            json([nhan = 'Số tháng đã tham gia bảo hiểm thất nghiệp', mau = M2]) ],
    mau_du_kien('{nv}', tham_nien('{nv}', '{0}'), M1),
    mau_du_kien('{nv}', thoi_gian_bhtn('{nv}', '{0}'), M2).
% Chọn con đường trước, rồi mới hiện sự việc của con đường đó.
nhom_bieu_mau(json([tieu_de = 'Con đường chấm dứt đang cân nhắc', kieu = chon_duong,
                    ghi_chu = 'Chọn một hoặc nhiều con đường, rồi chọn sự việc đã xảy ra.',
                    duong = Duong])) :-
    findall(json([ten = Ten, muc = Muc]),
            ( con_duong(Ma, _),
              ten_con_duong(Ma, Ten),
              findall(M, muc_su_viec_json(Ma, M), Muc) ),
            Duong).
% Một ô để mặc định "không" cho các tình trạng bảo vệ chưa trả lời.
nhom_bieu_mau(json([tieu_de = 'Hoàn cảnh của nhân viên', kieu = phu_dinh, muc = Muc])) :-
    Muc = [ json([ nhan = 'Không có hoàn cảnh đặc biệt nào khác',
                   ghi_chu = 'Ô này chỉ trả lời "Không" cho các tình trạng bảo vệ chưa được trả lời. Những dữ kiện khác, như khả năng lao động chưa hồi phục, vẫn được hỏi riêng khi cần.',
                   mau_phu_dinh = CacMau ]) ],
    findall(Mau,
            ( tinh_trang_bao_ve(TinhTrang),
              mau_du_kien('{nv}', tinh_trang('{nv}', TinhTrang), Mau) ),
            CacMau).
nhom_bieu_mau(json([tieu_de = 'Trả lời trước các câu hệ thống có thể hỏi (không bắt buộc)',
                    kieu = ba_trang_thai, muc = Muc])) :-
    findall(json([nhan = CauHoi, mau = Mau]),
            ( hoi_duoc(F, CauHoi),
              term_variables(F, Bien),
              maplist(=('{nv}'), Bien),
              mau_du_kien('{nv}', F, Mau) ),
            Muc).

muc_su_viec_json(Duong, json([nhan = Nhan, mau = Mau, tham_so = ThamSo, phu = Phu])) :-
    muc_su_viec(Duong, SuViec, ThamSo, HanhVi),
    nhan_su_viec(SuViec, Nhan),
    mau_du_kien('{nv}', su_viec('{nv}', SuViec), Mau),
    (   HanhVi == khong
    ->  Phu = []
    ;   mau_du_kien('{nv}', ngay_xay_ra('{nv}', HanhVi, '{0}'), MauPhu),
        Phu = [json([nhan = 'Hành vi xảy ra cách đây bao nhiêu tháng', mau = MauPhu])]
    ).

% muc_su_viec(?ConDuong, ?SuViec, ?NhanThamSo, ?HanhViCanNgayXayRa)
%   Liệt kê các sự việc người dùng có thể chọn. Danh sách lấy từ các bảng
%   trong tệp luật; '{0}' là chỗ người dùng nhập số.
muc_su_viec(don_phuong, thuong_xuyen_khong_hoan_thanh, [], khong).
muc_su_viec(don_phuong, dieu_tri_lien_tuc('{0}'), ['Số tháng đã điều trị liên tục'], khong).
muc_su_viec(don_phuong, bat_kha_khang(LyDo), [], khong) :-
    ly_do_bat_kha_khang(LyDo).
muc_su_viec(don_phuong, vang_mat_sau_tam_hoan('{0}'),
            ['Số ngày chưa có mặt kể từ khi hết thời hạn tạm hoãn'], khong).
muc_su_viec(don_phuong, du_tuoi_nghi_huu, [], khong).
muc_su_viec(don_phuong, bo_viec_lien_tuc('{0}'),
            ['Số ngày làm việc bỏ liên tục'], bo_viec_cong_don).
muc_su_viec(don_phuong, thong_tin_khong_trung_thuc, [], khong).
muc_su_viec(sa_thai, HanhVi, [], HanhVi) :-
    hanh_vi_khoan_1(HanhVi).
muc_su_viec(sa_thai, HanhVi, [], HanhVi) :-
    hanh_vi_khoan_2(HanhVi).
muc_su_viec(sa_thai, quay_roi_tinh_duc, [], quay_roi_tinh_duc).
muc_su_viec(sa_thai, tai_pham_khi_dang_bi(HinhThuc), [], tai_pham) :-
    hinh_thuc_ky_luat_khoan_3(HinhThuc).
muc_su_viec(sa_thai, bo_viec_cong_don('{0}', Ky),
            ['Số ngày bỏ việc cộng dồn'], bo_viec_cong_don) :-
    nguong_bo_viec_cong_don(Ky, _).
muc_su_viec(cho_thoi_viec, thay_doi(DoiTuong), [], khong) :-
    doi_tuong_thay_doi(DoiTuong).
muc_su_viec(cho_thoi_viec, ly_do_kinh_te(LyDo), [], khong) :-
    ly_do_kinh_te(LyDo).

% Nhãn của một sự việc trên biểu mẫu. Sự việc có ô nhập số dùng nhãn riêng
% (con số nằm ở ô nhập ngay dưới); còn lại dùng ten_su_viec/2.
nhan_su_viec(dieu_tri_lien_tuc(_), 'Ốm đau, tai nạn đã điều trị liên tục nhiều tháng') :- !.
nhan_su_viec(vang_mat_sau_tam_hoan(_), 'Chưa có mặt sau khi hết thời hạn tạm hoãn hợp đồng') :- !.
nhan_su_viec(bo_viec_lien_tuc(_), 'Tự ý bỏ việc nhiều ngày làm việc liên tục') :- !.
nhan_su_viec(bo_viec_cong_don(_, Ky), Nhan) :- !,
    ten(Ky, TenKy),
    format(atom(Nhan), 'Tự ý bỏ việc cộng dồn ~w', [TenKy]).
nhan_su_viec(SuViec, Nhan) :-
    ten_su_viec(SuViec, Nhan), !.

% mau_du_kien(+NV, +DuKien, -Mau): viết dữ kiện thành chuỗi, thay nhân viên
% bằng {nv}.
mau_du_kien(NV, F, Mau) :-
    thay_nv(NV, F, F2),
    format(atom(Mau), '~w', [F2]).

thay_nv(NV, T, '{nv}') :- T == NV, !.
thay_nv(_, T, T) :- ( var(T) ; atomic(T) ), !.
thay_nv(NV, T, T2) :-
    T =.. [Ten|DoiSo],
    maplist(thay_nv(NV), DoiSo, DoiSo2),
    T2 =.. [Ten|DoiSo2].
