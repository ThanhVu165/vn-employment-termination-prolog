:- encoding(utf8).
/*  giai_thich.pl — MÔ-ĐUN GIẢI THÍCH (Explanation Module)

    Một bộ thông dịch nhỏ viết bằng chính Prolog (meta-interpreter).
      chung_minh(+Goal, -Cay) : chứng minh Goal như Prolog nhưng ghi lại cây
                                chứng minh (câu hỏi How).
      that_bai(+Goal, -Cay)   : với Goal không chứng minh được, dựng cây chỉ
                                ra từng luật hỏng ở điều kiện nào (Why not).
    Hai lệnh cho người dùng:
      giai_thich(+Goal)   và   vi_sao_khong(+Goal).

    Cây là nut(TrangThai, Goal, Nhan, CacNutCon)
      TrangThai : thoa | that_bai
      Nhan      : mã luật (b6, c3, …)       khi nút là một mệnh đề luật
                  '-'                        mệnh đề không mang mã (bảng tra)
                  muc_tieu                   nút gom các mệnh đề cùng thất bại
                  phu_dinh                   nút \+
                  phep_tinh                  so sánh, số học
                  nhap_san | da_hoi | da_phu_dinh | khong_co   nút dữ kiện
*/

/* ------------------------------------------------------------------
   Chứng minh có ghi cây
   ------------------------------------------------------------------ */

% chung_minh(+Goal, -Nut)
chung_minh(\+ Goal, nut(thoa, \+ Goal, phu_dinh, [Nut])) :- !,
    \+ chung_minh(Goal, _),
    that_bai(Goal, Nut).
chung_minh(Goal, nut(thoa, Goal, Nguon, [])) :-
    la_du_kien(Goal), !,
    call(Goal),
    nguon_du_kien_co(Goal, Nguon).
chung_minh(Goal, nut(thoa, Goal, Ma, Con)) :-
    la_luat(Goal), !,
    clause(Goal, Than),
    tach_ma(Than, Ma, ThanConLai),
    chung_minh_than(ThanConLai, Con).
chung_minh(Goal, nut(thoa, Goal, phep_tinh, [])) :-
    call(Goal).

% chung_minh_than(+Than, -DanhSachNut)
chung_minh_than(true, []) :- !.
chung_minh_than((A, B), Con) :- !,
    chung_minh_than(A, ConA),
    chung_minh_than(B, ConB),
    append(ConA, ConB, Con).
chung_minh_than((A ; B), Con) :- !,
    (   chung_minh_than(A, Con)
    ;   chung_minh_than(B, Con)
    ).
chung_minh_than(luat(_), []) :- !.
chung_minh_than(Goal, [Nut]) :-
    chung_minh(Goal, Nut).

% tach_ma(+Than, -Ma, -ThanConLai): đọc nhãn luat(Ma) ở đầu thân mệnh đề.
tach_ma((luat(Ma), Than), Ma, Than) :- !.
tach_ma(luat(Ma), Ma, true) :- !.
tach_ma(Than, '-', Than).

% la_luat(+Goal): Goal là vị từ định nghĩa trong tệp luật.
la_luat(Goal) :-
    callable(Goal),
    Goal \= luat(_),
    predicate_property(Goal, file(Tep)),
    file_base_name(Tep, 'luat.pl'), !.

nguon_du_kien_co(Goal, Nguon) :-
    (   ground(Goal), da_hoi(Goal, co) -> Nguon = da_hoi
    ;   Nguon = nhap_san
    ).

/* ------------------------------------------------------------------
   Giải thích thất bại
   ------------------------------------------------------------------ */

% that_bai(+Goal, -Nut): Goal phải là điều không chứng minh được.
that_bai(\+ Goal, nut(that_bai, \+ Goal, phu_dinh, [Nut])) :- !,
    once(chung_minh(Goal, Nut)).
that_bai(Goal, nut(that_bai, Goal, Nguon, [])) :-
    la_du_kien(Goal), !,
    nguon_du_kien_khong(Goal, Nguon).
that_bai(Goal, nut(that_bai, Goal, muc_tieu, Con)) :-
    la_luat(Goal), !,
    findall(Nut, menh_de_that_bai(Goal, Nut), Con).
that_bai(Goal, nut(that_bai, Goal, phep_tinh, [])).

% menh_de_that_bai(+Goal, -Nut): một mệnh đề khớp đầu với Goal và chỗ nó hỏng.
% Nếu các điều kiện đứng trước có nhiều lời giải thì mỗi lời giải cho một nút.
menh_de_that_bai(Goal, nut(that_bai, Dau, Ma, Con)) :-
    copy_term(Goal, Dau),
    clause(Dau, Than),
    tach_ma(Than, Ma, ThanConLai),
    than_that_bai(ThanConLai, Con).

% than_that_bai(+Than, -DanhSachNut): các điều kiện đã thỏa, rồi điều kiện
% đầu tiên thất bại.
than_that_bai((A, B), Con) :- !,
    (   \+ chung_minh_than(A, _)
    ->  than_that_bai(A, Con)
    ;   chung_minh_than(A, ConA),
        than_that_bai(B, ConB),
        append(ConA, ConB, Con)
    ).
than_that_bai((A ; B), Con) :- !,
    than_that_bai(A, ConA),
    than_that_bai(B, ConB),
    append(ConA, ConB, Con).
than_that_bai(Goal, [Nut]) :-
    that_bai(Goal, Nut).

nguon_du_kien_khong(Goal, Nguon) :-
    (   ground(Goal), da_hoi(Goal, khong) -> Nguon = da_hoi
    ;   ground(Goal), phu_dinh(Goal)      -> Nguon = da_phu_dinh
    ;   Nguon = khong_co
    ).

/* ------------------------------------------------------------------
   Đổi cây thành dạng hiển thị
   hien(TrangThai, Cau, Ma, CacConHien)   Ma = mã luật hoặc ''
   Dạng này dùng chung cho dòng lệnh và giao diện web.
   ------------------------------------------------------------------ */

% cay_hien_thi(+Nut, -DanhSachHien)
cay_hien_thi(Nut, DanhSach) :-
    hien_nut(Nut, '-', DanhSach).

% Nút gom của một mục tiêu thất bại
hien_nut(nut(that_bai, Goal, muc_tieu, Con), MaCha, DanhSach) :- !,
    (   Con = [nut(that_bai, Dau, Ma, ConMenhDe)]
    ->  % chỉ một mệnh đề: nhập làm một dòng
        hien_nut(nut(that_bai, Dau, Ma, ConMenhDe), MaCha, DanhSach0),
        (   DanhSach0 == []
        ->  cau_hoac_an(MaCha, Goal, that_bai, '', [], DanhSach)
        ;   DanhSach = DanhSach0
        )
    ;   maplist(hien_menh_de_that_bai, Con, ConHien0),
        append(ConHien0, ConHien),
        cau_hoac_an(MaCha, Goal, that_bai, '', ConHien, DanhSach)
    ).
% Nút dữ kiện
hien_nut(nut(TT, Goal, Nguon, []), MaCha, DanhSach) :-
    chu_thich_nguon(TT, Nguon, ChuThich), !,
    (   mo_ta(MaCha, Goal, Cau0)
    ->  format(atom(Cau), '~w ~w', [Cau0, ChuThich]),
        DanhSach = [hien(TT, Cau, '', [])]
    ;   DanhSach = []
    ).
% Nút khác
hien_nut(nut(TT, Goal, Nhan, Con), MaCha, DanhSach) :-
    (   la_ma_luat(Nhan) -> MaCon = Nhan, MaHien = Nhan
    ;   MaCon = MaCha, MaHien = ''
    ),
    hien_cac_con(Con, MaCon, ConHien),
    cau_hoac_an(MaCha, Goal, TT, MaHien, ConHien, DanhSach).

hien_cac_con([], _, []).
hien_cac_con([Nut|Con], Ma, ConHien) :-
    hien_nut(Nut, Ma, Dau),
    hien_cac_con(Con, Ma, Duoi),
    append(Dau, Duoi, ConHien).

% Một mệnh đề thất bại trong nhóm nhiều mệnh đề: hiện bằng tên ngắn của luật.
hien_menh_de_that_bai(nut(that_bai, Dau, Ma, Con), DanhSach) :-
    (   la_ma_luat(Ma)
    ->  hien_cac_con(Con, Ma, ConHien),
        tieu_de(Ma, Cau),
        DanhSach = [hien(that_bai, Cau, Ma, ConHien)]
    ;   hien_nut(nut(that_bai, Dau, Ma, Con), '-', DanhSach)
    ).

% Có câu diễn giải thì tạo một dòng; không có thì ẩn nút và đưa các con lên.
cau_hoac_an(MaCha, Goal, TT, Ma, ConHien, DanhSach) :-
    (   mo_ta(MaCha, Goal, Cau)
    ->  DanhSach = [hien(TT, Cau, Ma, ConHien)]
    ;   DanhSach = ConHien
    ).

la_ma_luat(Ma) :- atom(Ma), nguon(Ma, _).

chu_thich_nguon(thoa,     nhap_san,    '(dữ kiện đã nhập)').
chu_thich_nguon(thoa,     da_hoi,      '(đã hỏi: có)').
chu_thich_nguon(that_bai, da_hoi,      '(đã hỏi: không)').
chu_thich_nguon(that_bai, da_phu_dinh, '(dữ kiện đã nhập: không)').
chu_thich_nguon(that_bai, khong_co,    '(không có trong dữ kiện)').

/* ------------------------------------------------------------------
   Tóm tắt lý do thất bại: điều kiện đầu tiên thất bại và mã luật
   ly_do(Cau, DanhSachMa)
   ------------------------------------------------------------------ */

% ly_do_that_bai(+Nut, -DanhSachLyDo)
ly_do_that_bai(nut(that_bai, _, muc_tieu, Con), LyDo) :- !,
    findall(L, ( member(MD, Con), ly_do_menh_de(MD, '-', L) ), LyDo0),
    list_to_set(LyDo0, LyDo).
ly_do_that_bai(Nut, [LyDo]) :-
    ly_do_nut(Nut, '-', LyDo).

% Trong một mệnh đề thất bại, lấy nút thất bại đầu tiên. Mệnh đề không mang
% mã (bảng tra) thì dẫn mã của luật đang dùng nó.
ly_do_menh_de(nut(that_bai, _, Nhan, Con), MaCha, LyDo) :-
    (   la_ma_luat(Nhan) -> Ma = Nhan ; Ma = MaCha ),
    member(Nut, Con),
    Nut = nut(that_bai, _, _, _), !,
    ly_do_nut(Nut, Ma, LyDo).

% \+ G thất bại vì G chứng minh được: dẫn luật đã chứng minh G.
ly_do_nut(nut(that_bai, \+ _, phu_dinh, [Nut]), _, ly_do(Cau, Ma)) :- !,
    Nut = nut(thoa, Goal, Nhan, _),
    (   la_ma_luat(Nhan) -> Ma = [Nhan] ; Ma = [] ),
    mo_ta_chac('-', Goal, Cau0),
    la_thoa(Nut, La),
    (   ( La == [] ; La == [Cau0] )     % điều bị phủ định là một dữ kiện đơn
    ->  Cau = Cau0
    ;   atomic_list_concat(La, '; ', ChiTiet),
        format(atom(Cau), '~w: ~w', [Cau0, ChiTiet])
    ).
% Mục tiêu luật thất bại với đúng một mệnh đề: đi sâu vào mệnh đề đó.
ly_do_nut(nut(that_bai, _, muc_tieu, [MD]), MaCha, LyDo) :-
    ly_do_menh_de(MD, MaCha, LyDo), !.
% Mục tiêu luật thất bại ở nhiều mệnh đề: nêu mục tiêu và các mã luật đã thử.
ly_do_nut(nut(that_bai, Goal, muc_tieu, Con), MaCha, ly_do(Cau, Ma)) :- !,
    findall(M, ( member(nut(_, _, M, _), Con), la_ma_luat(M) ), Ma0),
    list_to_set(Ma0, Ma),
    mo_ta_chac(MaCha, Goal, Cau0),
    format(atom(Cau), 'Không thỏa điều kiện: ~w', [Cau0]).
% Dữ kiện hoặc phép so sánh thất bại: dẫn luật chứa nó.
ly_do_nut(nut(that_bai, Goal, Nhan, _), MaCha, ly_do(Cau, Ma)) :-
    (   la_ma_luat(MaCha) -> Ma = [MaCha] ; Ma = [] ),
    mo_ta_chac(MaCha, Goal, Cau0),
    (   chu_thich_nguon(that_bai, Nhan, ChuThich)
    ->  format(atom(Cau), 'Không thỏa điều kiện: ~w ~w', [Cau0, ChuThich])
    ;   format(atom(Cau), 'Không thỏa điều kiện: ~w', [Cau0])
    ).

mo_ta_chac(Ma, Goal, Cau) :-
    (   mo_ta(Ma, Goal, Cau) -> true
    ;   copy_term(Goal, Ban),
        numbervars(Ban, 0, _),
        format(atom(Cau), '~p', [Ban])
    ).

% la_thoa(+Nut, -CacCau): các dữ kiện ở lá của một cây chứng minh.
la_thoa(Nut, CacCau) :-
    findall(Cau, la_du_kien_thoa(Nut, '-', Cau), CacCau).

la_du_kien_thoa(nut(thoa, Goal, Nhan, Con), MaCha, Cau) :-
    (   Con == [], la_du_kien(Goal)
    ->  mo_ta(MaCha, Goal, Cau)
    ;   ( la_ma_luat(Nhan) -> Ma = Nhan ; Ma = MaCha ),
        member(N, Con),
        la_du_kien_thoa(N, Ma, Cau)
    ).

% ma_trong_cay(+Nut, -DanhSachMa): mọi mã luật xuất hiện trong cây.
ma_trong_cay(Nut, DanhSachMa) :-
    findall(Ma, ma_cua_nut(Nut, Ma), Ma0),
    list_to_set(Ma0, DanhSachMa).

ma_cua_nut(nut(_, _, Nhan, Con), Ma) :-
    (   la_ma_luat(Nhan), Ma = Nhan
    ;   member(N, Con), ma_cua_nut(N, Ma)
    ).

/* ------------------------------------------------------------------
   Lệnh cho người dùng
   ------------------------------------------------------------------ */

% giai_thich(+Goal): in cây chứng minh của Goal (câu hỏi How).
giai_thich(Goal) :-
    (   \+ chung_minh(Goal, _)
    ->  format('Không chứng minh được điều này. Gõ vi_sao_khong(...) để xem lý do.~n')
    ;   forall(chung_minh(Goal, Cay),
               (   cay_hien_thi(Cay, [hien(_, Cau, Ma, Con)|_])
               ->  in_dong_dau(Cau, Ma),
                   in_cac_con_danh_so(Con)
               ;   true
               ))
    ).

% vi_sao_khong(+Goal): in điều kiện đầu tiên thất bại và điều luật tương ứng.
vi_sao_khong(Goal) :-
    (   chung_minh(Goal, _)
    ->  format('Điều này chứng minh được. Gõ giai_thich(...) để xem lý do.~n')
    ;   that_bai(Goal, Cay),
        mo_ta_chac('-', Goal, Cau),
        format('KHÔNG kết luận được: ~w~n', [Cau]),
        ly_do_that_bai(Cay, LyDo),
        format('Điều kiện đầu tiên thất bại:~n'),
        forall(member(ly_do(C, Ma), LyDo),
               ( ten_cac_ma(Ma, TenMa),
                 format('  - ~w~w~n', [C, TenMa]) )),
        format('Chi tiết:~n'),
        cay_hien_thi(Cay, Hien),
        forall(member(H, Hien), in_hien(H, 1))
    ).

in_dong_dau(Cau, Ma) :-
    ten_cac_ma([Ma], TenMa),
    format('~w~w, vì:~n', [Cau, TenMa]).

in_cac_con_danh_so(Con) :-
    forall(nth1(I, Con, hien(TT, Cau, Ma, ConCon)),
           ( dau(TT, Dau),
             ten_cac_ma([Ma], TenMa),
             format('  ~d. ~w ~w~w~n', [I, Dau, Cau, TenMa]),
             forall(member(H, ConCon), in_hien(H, 3)) )).

% in_hien(+Hien, +MucThut)
in_hien(hien(TT, Cau, Ma, Con), Muc) :-
    Thut is Muc * 2,
    dau(TT, Dau),
    ten_cac_ma([Ma], TenMa),
    format('~t~*|- ~w ~w~w~n', [Thut, Dau, Cau, TenMa]),
    Muc1 is Muc + 1,
    forall(member(H, Con), in_hien(H, Muc1)).

dau(thoa, '[thỏa]').
dau(that_bai, '[KHÔNG]').

% ten_cac_ma(+DanhSachMa, -Chuoi): " (B6 — Điều 36 khoản 1 điểm e)"
ten_cac_ma(DanhSachMa, Chuoi) :-
    findall(Ten,
            ( member(Ma, DanhSachMa), la_ma_luat(Ma),
              nguon(Ma, Nguon), upcase_atom(Ma, MaHoa),
              format(atom(Ten), '~w — ~w', [MaHoa, Nguon]) ),
            Tens),
    (   Tens == []
    ->  Chuoi = ''
    ;   atomic_list_concat(Tens, '; ', Noi),
        format(atom(Chuoi), ' (~w)', [Noi])
    ).
