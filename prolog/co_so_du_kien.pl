:- encoding(utf8).
/*  co_so_du_kien.pl — CƠ SỞ SỰ KIỆN (Fact Base)

    Giữ dữ kiện về tình huống đang xét và cho tệp luật truy cập qua bảy vị
    từ: hop_dong/2, tham_nien/2, su_viec/2, tinh_trang/2, doanh_nghiep_co/1,
    ngay_xay_ra/3, thoi_gian_bhtn/2.

    Mỗi dữ kiện có ba trạng thái:
      - đã biết là có      : du_kien(F)
      - đã biết là không   : phu_dinh(F)   (tệp kịch bản viết khong(F).)
      - chưa biết          : nếu F là dữ kiện hỏi được (hoi_duoc/2) thì hỏi
                             người dùng; nếu không thì coi là không có.
    Nhờ vậy "thiếu dữ kiện" không bị hiểu thành "sai" với các dữ kiện
    hỏi được (mục 5 của plan, điểm 3).
*/

:- dynamic du_kien/1.        % du_kien(F): F đã biết là có
:- dynamic phu_dinh/1.       % phu_dinh(F): F đã biết là không (F có thể chứa biến)
:- dynamic da_hoi/2.         % da_hoi(F, co|khong): nhật ký câu đã hỏi
:- dynamic che_do_hoi/1.     % tuong_tac | tra_loi_san | thu_thap
:- dynamic tra_loi_san/2.    % tra_loi_san(F, co|khong): dùng cho kiểm thử

che_do_hoi(tuong_tac).

% vi_tu_du_kien(?Ten/SoDoi): các vị từ của cơ sở sự kiện.
vi_tu_du_kien(hop_dong/2).
vi_tu_du_kien(tham_nien/2).
vi_tu_du_kien(su_viec/2).
vi_tu_du_kien(tinh_trang/2).
vi_tu_du_kien(doanh_nghiep_co/1).
vi_tu_du_kien(ngay_xay_ra/3).
vi_tu_du_kien(thoi_gian_bhtn/2).

% la_du_kien(+Goal): Goal là lời gọi tới cơ sở sự kiện.
la_du_kien(Goal) :-
    callable(Goal),
    functor(Goal, Ten, SoDoi),
    vi_tu_du_kien(Ten/SoDoi).

/* ------------------------------------------------------------------
   Bảy vị từ truy cập mà tệp luật dùng
   ------------------------------------------------------------------ */

hop_dong(NV, Loai)            :- tra_cuu(hop_dong(NV, Loai)).
tham_nien(NV, Thang)          :- tra_cuu(tham_nien(NV, Thang)).
su_viec(NV, SuViec)           :- tra_cuu(su_viec(NV, SuViec)).
tinh_trang(NV, TinhTrang)     :- tra_cuu(tinh_trang(NV, TinhTrang)).
doanh_nghiep_co(DieuKien)     :- tra_cuu(doanh_nghiep_co(DieuKien)).
ngay_xay_ra(NV, HanhVi, Thang):- tra_cuu(ngay_xay_ra(NV, HanhVi, Thang)).
thoi_gian_bhtn(NV, Thang)     :- tra_cuu(thoi_gian_bhtn(NV, Thang)).

% tra_cuu(?F)
%   F còn biến  : liệt kê các dữ kiện đã biết là có, không hỏi.
%   F đầy đủ    : có -> đúng; đã phủ định -> sai; hỏi được -> hỏi; còn lại sai.
tra_cuu(F) :-
    ground(F), !,
    tra_cuu_cu_the(F).
tra_cuu(F) :-
    du_kien(F).

tra_cuu_cu_the(F) :-
    du_kien(F), !.
tra_cuu_cu_the(F) :-
    phu_dinh(F), !,
    fail.
tra_cuu_cu_the(F) :-
    hoi_duoc(F, CauHoi), !,
    hoi(F, CauHoi, TraLoi),
    ghi_tra_loi(F, TraLoi),
    TraLoi == co.

ghi_tra_loi(F, co) :-
    them_du_kien(F),
    assertz(da_hoi(F, co)).
ghi_tra_loi(F, khong) :-
    them_du_kien(khong(F)),
    assertz(da_hoi(F, khong)).

/* ------------------------------------------------------------------
   Hỏi người dùng
   ------------------------------------------------------------------ */

% hoi(+F, +CauHoi, -TraLoi)   TraLoi = co | khong
hoi(F, CauHoi, TraLoi) :-
    che_do_hoi(CheDo),
    hoi_theo_che_do(CheDo, F, CauHoi, TraLoi).

% Kiểm thử: lấy câu trả lời khai báo sẵn; thiếu thì báo lỗi.
hoi_theo_che_do(tra_loi_san, F, CauHoi, TraLoi) :-
    (   tra_loi_san(F, TraLoi0)
    ->  TraLoi = TraLoi0
    ;   throw(can_hoi(F, CauHoi))
    ).
% Giao diện web: dừng suy diễn và trả câu hỏi ra ngoài.
hoi_theo_che_do(thu_thap, F, CauHoi, _) :-
    throw(can_hoi(F, CauHoi)).
% Dòng lệnh: hỏi trực tiếp.
hoi_theo_che_do(tuong_tac, F, CauHoi, TraLoi) :-
    repeat,
    format(user_output, '~n[HỎI] ~w (c = có, k = không): ', [CauHoi]),
    flush_output(user_output),
    read_line_to_string(user_input, Dong),
    (   Dong == end_of_file
    ->  throw(can_hoi(F, CauHoi))
    ;   doc_tra_loi(Dong, TraLoi)
    ->  true
    ;   format(user_output, '      Chỉ gõ c hoặc k rồi nhấn Enter.~n', []),
        fail
    ),
    !.

doc_tra_loi(Dong, TraLoi) :-
    normalize_space(string(S0), Dong),
    string_lower(S0, S),
    (   memberchk(S, ["c", "co", "có", "y", "yes"]) -> TraLoi = co
    ;   memberchk(S, ["k", "khong", "không", "n", "no"]) -> TraLoi = khong
    ).

% dat_che_do_hoi(+CheDo)
dat_che_do_hoi(CheDo) :-
    must_be(oneof([tuong_tac, tra_loi_san, thu_thap]), CheDo),
    retractall(che_do_hoi(_)),
    assertz(che_do_hoi(CheDo)).

/* ------------------------------------------------------------------
   Thêm, xóa dữ kiện lúc chạy và nạp kịch bản
   ------------------------------------------------------------------ */

% xoa_tat_ca_du_kien: đưa cơ sở sự kiện về rỗng.
xoa_tat_ca_du_kien :-
    with_mutex(kho_du_kien,
        ( retractall(du_kien(_)),
          retractall(phu_dinh(_)),
          retractall(da_hoi(_, _)),
          retractall(tra_loi_san(_, _)) )).

% them_du_kien(+F): F là một dữ kiện, hoặc khong(F) để khẳng định không có.
them_du_kien(F) :-
    with_mutex(kho_du_kien, luu_du_kien(F)).

luu_du_kien(khong(F)) :- !,
    kiem_tra_du_kien(F),
    (   ground(F)
    ->  kiem_tra_gia_tri(F),
        ( du_kien(F) -> bao_loi_du_kien(mau_thuan_co_khong(F)) ; true )
    ;   true
    ),
    (   phu_dinh(P), P =@= F
    ->  true
    ;   assertz(phu_dinh(F))
    ).
luu_du_kien(F) :-
    kiem_tra_du_kien(F),
    (   ground(F) -> true
    ;   throw(error(instantiation_error, context(them_du_kien/1, F)))
    ),
    kiem_tra_gia_tri(F),
    (   du_kien(F)
    ->  true
    ;   kiem_tra_nhat_quan(F),
        assertz(du_kien(F))
    ).

kiem_tra_gia_tri(F) :-
    (   loi_nhap_lieu(F, Loi)
    ->  bao_loi_du_kien(Loi)
    ;   true
    ).

kiem_tra_nhat_quan(F) :-
    (   phu_dinh(P), P == F
    ->  bao_loi_du_kien(mau_thuan_co_khong(F))
    ;   mau_truong_don(F, Cu), du_kien(Cu), Cu \== F
    ->  bao_loi_du_kien(gia_tri_mau_thuan(Cu, F))
    ;   cap_thoi_gian(F, LamViec, BaoHiem), BaoHiem > LamViec
    ->  bao_loi_du_kien(bhtn_vuot_tham_nien(BaoHiem, LamViec))
    ;   true
    ).

% Những trường chỉ có một giá trị cho mỗi nhân viên, hành vi hoặc kỳ.
mau_truong_don(hop_dong(NV, _), hop_dong(NV, _)).
mau_truong_don(tham_nien(NV, _), tham_nien(NV, _)).
mau_truong_don(thoi_gian_bhtn(NV, _), thoi_gian_bhtn(NV, _)).
mau_truong_don(ngay_xay_ra(NV, HV, _), ngay_xay_ra(NV, HV, _)).
mau_truong_don(su_viec(NV, dieu_tri_lien_tuc(_)), su_viec(NV, dieu_tri_lien_tuc(_))).
mau_truong_don(su_viec(NV, vang_mat_sau_tam_hoan(_)), su_viec(NV, vang_mat_sau_tam_hoan(_))).
mau_truong_don(su_viec(NV, bo_viec_lien_tuc(_)), su_viec(NV, bo_viec_lien_tuc(_))).
mau_truong_don(su_viec(NV, bo_viec_cong_don(_, Ky)), su_viec(NV, bo_viec_cong_don(_, Ky))).

cap_thoi_gian(tham_nien(NV, LamViec), LamViec, BaoHiem) :-
    du_kien(thoi_gian_bhtn(NV, BaoHiem)).
cap_thoi_gian(thoi_gian_bhtn(NV, BaoHiem), LamViec, BaoHiem) :-
    du_kien(tham_nien(NV, LamViec)).

bao_loi_du_kien(Loi) :-
    throw(error(loi_nhap_lieu(Loi), _)).

% xoa_du_kien(+F): xóa mọi điều đã biết (có, không, đã hỏi) khớp với F.
xoa_du_kien(F) :-
    kiem_tra_du_kien(F),
    with_mutex(kho_du_kien,
        ( retractall(du_kien(F)),
          xoa_phu_dinh_khop(F),
          retractall(da_hoi(F, _)) )).

xoa_phu_dinh_khop(F) :-
    forall(( clause(phu_dinh(P), true, Ref), \+ P \= F ),
           erase(Ref)).

% thay_du_kien(+Cu, +Moi): thử thay đổi giả định (kịch bản 3).
thay_du_kien(Cu, Moi) :-
    with_mutex(kho_du_kien, transaction((xoa_du_kien(Cu), them_du_kien(Moi)))).

kiem_tra_du_kien(F) :-
    (   la_du_kien(F)
    ->  true
    ;   throw(error(domain_error(du_kien, F), _))
    ).

% nap_kich_ban(+Tep): xóa dữ kiện cũ rồi đọc tệp dữ kiện.
%   Tep là tên ngắn trong thư mục kich_ban (ví dụ kb1_an) hoặc một đường dẫn.
nap_kich_ban(Tep) :-
    tim_tep_kich_ban(Tep, DuongDan),
    with_mutex(kho_du_kien,
        transaction(
            ( xoa_tat_ca_du_kien,
              setup_call_cleanup(
                  open(DuongDan, read, Luong, [encoding(utf8)]),
                  doc_du_kien(Luong),
                  close(Luong)) ))).

doc_du_kien(Luong) :-
    read_term(Luong, Hang, []),
    (   Hang == end_of_file
    ->  true
    ;   them_du_kien(Hang),
        doc_du_kien(Luong)
    ).

tim_tep_kich_ban(Tep, DuongDan) :-
    (   exists_file(Tep)
    ->  DuongDan = Tep
    ;   thu_muc_goc(Goc),
        atomic_list_concat([Goc, '/kich_ban/', Tep, '.pl'], DuongDan),
        exists_file(DuongDan)
    ->  true
    ;   throw(error(existence_error(kich_ban, Tep), _))
    ).

% liet_ke_du_kien: in những gì đang biết.
liet_ke_du_kien :-
    format('Đã biết là có:~n'),
    forall(du_kien(F), format('  ~q~n', [F])),
    format('Đã biết là không:~n'),
    forall(phu_dinh(F), ( \+ \+ ( numbervars(F, 0, _),
                                 format('  ~p~n', [F]) ) )),
    format('Đã hỏi người dùng:~n'),
    forall(da_hoi(F, TL), format('  ~q -> ~w~n', [F, TL])).
